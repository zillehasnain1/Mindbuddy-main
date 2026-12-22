import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/env.dart';
import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/chat_message.dart';

/// One event from the Worker's stream.
sealed class ChatEvent {
  const ChatEvent();
}

class ChatMetaEvent extends ChatEvent {
  const ChatMetaEvent(this.meta);
  final ChatMeta meta;
}

class ChatDeltaEvent extends ChatEvent {
  const ChatDeltaEvent(this.text);
  final String text;
}

class ChatDoneEvent extends ChatEvent {
  const ChatDoneEvent();
}

/// The context the app is allowed to send (spec §8).
///
/// This class exists so there is exactly one place that decides what goes in
/// the body. Adding a field here is a deliberate act, and the Worker rejects
/// any key it does not know — so a mistake fails loudly rather than quietly
/// sending a nickname.
///
/// **Never** add: name, email, user ID, university, journal text, mood notes,
/// burnout scores (`CLAUDE.md`, hard rules).
class ChatContext {
  const ChatContext({
    this.mood,
    this.stress,
    this.examInDays,
    this.localHour,
    this.preferredLanguage,
  });

  final String? mood;
  final int? stress;
  final int? examInDays;
  final int? localHour;
  final String? preferredLanguage;

  Map<String, Object?> toJson() => {
    if (mood != null) 'mood': mood,
    if (stress != null) 'stress': stress,
    if (examInDays != null) 'examInDays': examInDays,
    if (localHour != null) 'localHour': localHour,
    if (preferredLanguage != null) 'preferredLanguage': preferredLanguage,
  };
}

/// Talks to the Cloudflare Worker (spec §8).
abstract interface class WorkerClient {
  /// Sends the last few turns and streams the reply.
  ///
  /// Throws [Failure] before the stream starts if the request cannot be made.
  Stream<ChatEvent> chat({
    required List<ChatMessage> history,
    required ChatContext context,
  });

  Future<bool> health();
}

class HttpWorkerClient implements WorkerClient {
  HttpWorkerClient({
    required AuthRepository auth,
    required String baseUrl,
    http.Client Function()? clientFactory,
  }) : this._(auth, baseUrl, clientFactory ?? http.Client.new);

  HttpWorkerClient._(this._auth, this._baseUrl, this._clientFactory);

  final AuthRepository _auth;
  final String _baseUrl;
  final http.Client Function() _clientFactory;

  /// At most the last ten messages (spec §8).
  static const int maxHistory = 10;

  /// Each message, in characters.
  static const int maxMessageChars = 1000;

  @override
  Stream<ChatEvent> chat({
    required List<ChatMessage> history,
    required ChatContext context,
  }) async* {
    if (_baseUrl.isEmpty) {
      throw const Failure(
        FailureKind.serverUnavailable,
        retryable: false,
        debugHint: 'no worker url',
      );
    }

    final token = await _auth.idToken();
    if (token == null) {
      throw const Failure(FailureKind.notSignedIn, retryable: false);
    }

    final body = jsonEncode({
      'messages': [
        for (final message in _trim(history))
          {
            'role': message.isUser ? 'user' : 'assistant',
            'content': message.text.length > maxMessageChars
                ? message.text.substring(0, maxMessageChars)
                : message.text,
          },
      ],
      if (context.toJson().isNotEmpty) 'context': context.toJson(),
    });

    final client = _clientFactory();
    try {
      final request = http.Request('POST', Uri.parse('$_baseUrl/v1/chat'))
        ..headers.addAll({
          'authorization': 'Bearer $token',
          'content-type': 'application/json; charset=utf-8',
          'accept': 'text/event-stream',
        })
        ..body = body;

      final response = await client.send(request);
      Log.event('worker_chat', {'status': response.statusCode});

      if (response.statusCode != 200) {
        throw _failureFor(await _errorCode(response));
      }

      yield* _parseSse(response.stream.transform(utf8.decoder));
    } on Failure {
      rethrow;
    } on Object catch (_) {
      // A socket error, a DNS failure, no signal. The user's own message is
      // already saved, which is what the message on screen says.
      Log.failure('worker.chat', 'transport');
      throw const Failure(FailureKind.offline);
    } finally {
      client.close();
    }
  }

  /// Only the turns the Worker accepts, oldest first, user last.
  ///
  /// Anything still streaming or failed is left out: a half-arrived reply is
  /// not part of the conversation yet.
  List<ChatMessage> _trim(List<ChatMessage> history) {
    final usable = history
        .where((m) => !m.streaming && !m.failed && m.text.trim().isNotEmpty)
        .toList();
    return usable.length <= maxHistory
        ? usable
        : usable.sublist(usable.length - maxHistory);
  }

  /// Reads the `error` field out of a non-200 body, without logging the body.
  Future<String> _errorCode(http.StreamedResponse response) async {
    try {
      final text = await response.stream.bytesToString();
      final decoded = jsonDecode(text);
      if (decoded is Map && decoded['error'] is String) {
        return decoded['error'] as String;
      }
    } on Object catch (_) {
      // An error body that is not JSON tells us nothing useful.
    }
    return switch (response.statusCode) {
      401 => 'unauthorized',
      400 => 'invalid_request',
      429 => 'user_limit',
      _ => 'unavailable',
    };
  }

  static Failure _failureFor(String code) => switch (code) {
    'unauthorized' => const Failure(FailureKind.notSignedIn, retryable: false),
    'invalid_request' => const Failure(
      FailureKind.unexpected,
      retryable: false,
      debugHint: 'invalid_request',
    ),
    'user_limit' => const Failure(
      FailureKind.dailyMessageLimit,
      retryable: false,
    ),
    'service_limit' => const Failure(
      FailureKind.serviceLimit,
      retryable: false,
    ),
    _ => const Failure(FailureKind.serverUnavailable),
  };

  /// Turns the server-sent event text into [ChatEvent]s.
  static Stream<ChatEvent> _parseSse(Stream<String> source) async* {
    var buffer = '';
    String? eventName;
    final data = StringBuffer();

    await for (final chunk in source) {
      buffer += chunk;

      var newline = buffer.indexOf('\n');
      while (newline != -1) {
        final line = buffer.substring(0, newline).trimRight();
        buffer = buffer.substring(newline + 1);
        newline = buffer.indexOf('\n');

        if (line.isEmpty) {
          // A blank line ends one event.
          final parsed = _event(eventName, data.toString());
          eventName = null;
          data.clear();
          if (parsed != null) yield parsed;
          continue;
        }

        if (line.startsWith('event:')) {
          eventName = line.substring(6).trim();
        } else if (line.startsWith('data:')) {
          data.write(line.substring(5).trim());
        }
      }
    }

    final parsed = _event(eventName, data.toString());
    if (parsed != null) yield parsed;
  }

  static ChatEvent? _event(String? name, String data) {
    if (name == null || data.isEmpty) return null;

    Map<String, Object?> json;
    try {
      final decoded = jsonDecode(data);
      if (decoded is! Map<String, Object?>) return null;
      json = decoded;
    } on FormatException {
      return null;
    }

    switch (name) {
      case 'meta':
        return ChatMetaEvent(ChatMeta.fromJson(json));
      case 'delta':
        final text = json['text'];
        return text is String ? ChatDeltaEvent(text) : null;
      case 'done':
        return const ChatDoneEvent();
      case 'error':
        throw _failureFor((json['code'] as String?) ?? 'unavailable');
      default:
        return null;
    }
  }

  @override
  Future<bool> health() async {
    if (_baseUrl.isEmpty) return false;
    final client = _clientFactory();
    try {
      final response = await client
          .get(Uri.parse('$_baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } on Object catch (_) {
      return false;
    } finally {
      client.close();
    }
  }
}

/// Demo mode's stand-in. **Makes no network call at all.**
///
/// It replies from the bundled content, so a demo on a laptop with no internet
/// behaves like the real thing. Everything it produces is marked
/// [ChatSource.bundled] by the controller, so the screen says plainly that it
/// did not come from the AI.
class FakeWorkerClient implements WorkerClient {
  const FakeWorkerClient();

  @override
  Stream<ChatEvent> chat({
    required List<ChatMessage> history,
    required ChatContext context,
  }) async* {
    throw const Failure(
      FailureKind.serverUnavailable,
      retryable: false,
      debugHint: 'demo mode has no worker',
    );
  }

  @override
  Future<bool> health() async => false;
}

final workerClientProvider = Provider<WorkerClient>((ref) {
  if (AppConfig.env.isDemo) return const FakeWorkerClient();
  return HttpWorkerClient(
    auth: ref.watch(authRepositoryProvider),
    baseUrl: AppConfig.workerUrl,
  );
});
