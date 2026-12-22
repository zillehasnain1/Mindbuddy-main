import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/app_crypto.dart';
import '../../../core/crypto/encrypted_blob.dart';
import '../../../core/crypto/key_store.dart';
import '../../../core/env.dart';
import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../../../core/time/app_clock.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/chat_message.dart';

/// Stores the conversation in `users/{uid}/chat` (spec §11).
///
/// Every message — the user's and Buddy's — is inside an encrypted payload, so
/// Firestore holds ciphertext only and the project owner cannot read a
/// conversation. The only plaintext field is the timestamp, which the rules
/// need in order to order the collection.
abstract interface class ChatRepository {
  Stream<List<ChatMessage>> watch(String uid, {int limit = 200});

  Future<void> add(String uid, ChatMessage message);

  Future<void> delete(String uid, String id);

  /// "Clear all" in the chat header (spec §7.4), and part of account deletion.
  Future<void> deleteAll(String uid);
}

class FirestoreChatRepository implements ChatRepository {
  FirestoreChatRepository({
    required FirebaseFirestore firestore,
    required KeyManager keys,
    required AppCrypto crypto,
  }) : this._(firestore, keys, crypto);

  FirestoreChatRepository._(this._firestore, this._keys, this._crypto);

  final FirebaseFirestore _firestore;
  final KeyManager _keys;
  final AppCrypto _crypto;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('chat');

  static String documentPath(String uid, String id) => 'users/$uid/chat/$id';

  @override
  Stream<List<ChatMessage>> watch(String uid, {int limit = 200}) {
    return _collection(uid)
        .orderBy('at', descending: true)
        .limit(limit)
        .snapshots()
        .asyncMap((snapshot) async {
          final out = <ChatMessage>[];
          for (final doc in snapshot.docs) {
            final message = await _decode(uid, doc.id, doc.data());
            if (message != null) out.add(message);
          }
          // Oldest first, which is how a conversation reads.
          out.sort((a, b) => a.at.compareTo(b.at));
          return out;
        });
  }

  @override
  Future<void> add(String uid, ChatMessage message) async {
    final document = _collection(uid).doc(message.id);
    final key = await _keys.requireKey();
    final blob = await _crypto.encryptJson(
      payload: message.toPayload(),
      key: key,
      documentPath: documentPath(uid, message.id),
    );

    // Not awaited, for the same reason as a check-in: offline must not hang.
    unawaited(
      document
          .set({'at': Timestamp.fromDate(message.at), 'payload': blob.toMap()})
          .catchError((Object error) {
            Log.failure(
              'chat.add',
              error is FirebaseException ? error.code : 'unexpected',
            );
          }),
    );
  }

  @override
  Future<void> delete(String uid, String id) async {
    try {
      await _collection(uid).doc(id).delete();
    } on FirebaseException catch (error) {
      Log.failure('chat.delete', error.code);
      throw Failure(FailureKind.unexpected, debugHint: error.code);
    }
  }

  @override
  Future<void> deleteAll(String uid) async {
    while (true) {
      final page = await _collection(uid).limit(200).get();
      if (page.docs.isEmpty) return;

      final batch = _firestore.batch();
      for (final doc in page.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  Future<ChatMessage?> _decode(
    String uid,
    String id,
    Map<String, dynamic> data,
  ) async {
    final blob = EncryptedBlob.tryFromMap(
      (data['payload'] as Map<Object?, Object?>?)?.cast<String, Object?>(),
    );
    if (blob == null) return null;

    try {
      final key = await _keys.requireKey();
      final payload = await _crypto.decryptJson(
        blob: blob,
        key: key,
        documentPath: documentPath(uid, id),
      );
      return ChatMessage.fromPayload(
        id: id,
        at: (data['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
        payload: payload,
      );
    } on Failure catch (failure) {
      // This phone does not hold the key, or the blob was tampered with. The
      // message is skipped rather than shown as gibberish.
      Log.failure('chat.decrypt', failure.kind.name);
      return null;
    }
  }
}

/// In-memory chat, for demo mode and tests.
class FakeChatRepository implements ChatRepository {
  FakeChatRepository([List<ChatMessage>? seed]) {
    for (final message in seed ?? const <ChatMessage>[]) {
      _messages[message.id] = message;
    }
  }

  final Map<String, ChatMessage> _messages = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  Future<void> dispose() => _changes.close();

  @override
  Stream<List<ChatMessage>> watch(String uid, {int limit = 200}) async* {
    List<ChatMessage> read() =>
        _messages.values.toList()..sort((a, b) => a.at.compareTo(b.at));

    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Future<void> add(String uid, ChatMessage message) async {
    _messages[message.id] = message;
    _notify();
  }

  @override
  Future<void> delete(String uid, String id) async {
    _messages.remove(id);
    _notify();
  }

  @override
  Future<void> deleteAll(String uid) async {
    _messages.clear();
    _notify();
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  if (AppConfig.env.isDemo) {
    final clock = ref.watch(appClockProvider);
    final now = clock.now();
    final fake = FakeChatRepository([
      ChatMessage(
        id: 'demo-chat-1',
        role: ChatRole.buddy,
        text:
            'Hi. I am an AI, not a therapist — but I am good at listening. '
            'How has today been?',
        at: now.subtract(const Duration(minutes: 5)),
        source: ChatSource.bundled,
      ),
    ]);
    ref.onDispose(fake.dispose);
    return fake;
  }

  return FirestoreChatRepository(
    firestore: ref.watch(firestoreProvider),
    keys: ref.watch(keyManagerProvider),
    crypto: ref.watch(appCryptoProvider),
  );
});
