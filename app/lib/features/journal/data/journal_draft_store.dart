import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/crypto/app_crypto.dart';
import '../../../core/crypto/encrypted_blob.dart';
import '../../../core/crypto/key_store.dart';
import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';

/// An unsaved journal entry, kept on the phone (spec §7.5).
class JournalDraft {
  const JournalDraft({
    required this.text,
    this.title,
    this.entryId,
    this.promptId,
    this.savedAt,
  });

  final String text;
  final String? title;

  /// The entry being edited, or null for a new one.
  final String? entryId;

  final String? promptId;
  final DateTime? savedAt;

  bool get isEmpty => text.trim().isEmpty && (title?.trim().isEmpty ?? true);

  Map<String, Object?> toJson() => {
    'text': text,
    if (title != null) 'title': title,
    if (entryId != null) 'entryId': entryId,
    if (promptId != null) 'promptId': promptId,
    'savedAt': (savedAt ?? DateTime.now()).toIso8601String(),
  };

  static JournalDraft? tryFromJson(Map<String, Object?> json) {
    final text = json['text'];
    if (text is! String) return null;
    return JournalDraft(
      text: text,
      title: json['title'] as String?,
      entryId: json['entryId'] as String?,
      promptId: json['promptId'] as String?,
      savedAt: DateTime.tryParse((json['savedAt'] as String?) ?? ''),
    );
  }

  @override
  String toString() => 'JournalDraft(${text.length} chars)';
}

/// Autosaves the entry being written, **encrypted** (spec §7.5).
///
/// "Never lose text on a crash or incoming call" is the requirement, and the
/// obvious way to meet it — writing the text somewhere as the user types —
/// would otherwise put plaintext journal content on the device. So the draft
/// goes through the same AES-256-GCM as a stored entry, with its own associated
/// data, and the encrypted blob is what lands in secure storage.
///
/// If this phone has no data key, there is nowhere safe to put a draft, so
/// nothing is written at all. Losing an unsaved draft is far better than
/// writing a journal entry in the clear.
class JournalDraftStore {
  const JournalDraftStore({
    required this.storage,
    required this.keys,
    required this.crypto,
  });

  final FlutterSecureStorage storage;
  final KeyManager keys;
  final AppCrypto crypto;

  static const String _key = 'mindbuddy.journalDraft.v1';

  /// Not a Firestore path — but the associated data has to be *something*
  /// stable and distinct, so a draft blob cannot be moved into an entry's
  /// field and decrypt there.
  static const String _associatedData = 'local/journal-draft';

  Future<void> save(JournalDraft draft) async {
    if (draft.isEmpty) return clear();

    try {
      final key = await keys.requireKey();
      final blob = await crypto.encryptJson(
        payload: draft.toJson(),
        key: key,
        documentPath: _associatedData,
      );
      await storage.write(key: _key, value: jsonEncode(blob.toMap()));
    } on Failure catch (failure) {
      // No key on this phone: write nothing rather than plaintext.
      Log.failure('journal.draft.save', failure.kind.name);
    } on Object catch (_) {
      Log.failure('journal.draft.save', 'unexpected');
    }
  }

  Future<JournalDraft?> read() async {
    try {
      final raw = await storage.read(key: _key);
      if (raw == null || raw.isEmpty) return null;

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;

      final blob = EncryptedBlob.tryFromMap(decoded);
      if (blob == null) return null;

      final key = await keys.requireKey();
      final payload = await crypto.decryptJson(
        blob: blob,
        key: key,
        documentPath: _associatedData,
      );
      return JournalDraft.tryFromJson(payload);
    } on Object catch (_) {
      Log.failure('journal.draft.read', 'unreadable');
      return null;
    }
  }

  Future<void> clear() => storage.delete(key: _key);
}

final journalDraftStoreProvider = Provider<JournalDraftStore>((ref) {
  return JournalDraftStore(
    storage: const FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: false),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
        synchronizable: false,
      ),
    ),
    keys: ref.watch(keyManagerProvider),
    crypto: ref.watch(appCryptoProvider),
  );
});
