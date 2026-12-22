/// Where the user is in signing in and setting up (spec §6, §7.1).
///
/// The router guards on this, so every state here is a state some screen must
/// handle — there is no "unknown" that silently falls through to Home.
enum AuthStage {
  /// Still working out whether anyone is signed in. Shows a splash, briefly.
  checking,

  /// Nobody is signed in. Welcome, sign-up, log-in and Support are reachable.
  signedOut,

  /// Signed in, but the email address has not been verified.
  ///
  /// The Firestore rules refuse everything in this state, so the app must not
  /// pretend otherwise — there is a dedicated screen that says what to do.
  needsEmailVerification,

  /// Verified, but has not yet agreed to what the app stores.
  needsConsent,

  /// Consented, but has not yet been shown the recovery code.
  ///
  /// This comes before anything can be written, because an encrypted item
  /// written before the user has the code could become unreadable.
  needsRecoveryCode,

  /// Signed in on a device that has no key, for an account that already has
  /// one. The only way forward is the recovery code — making a new key here
  /// would orphan everything the other device wrote.
  needsKeyRestore,

  /// Fully set up. Semester setup is skippable and is not a gate.
  ready,
}

/// What the user agreed to, and when (spec §7.1).
///
/// Stored so that a change to the wording can ask again rather than assume.
class ConsentRecord {
  const ConsentRecord({
    required this.version,
    required this.wellbeingData,
    required this.aiChat,
    required this.notifications,
    required this.at,
  });

  /// The version of the consent wording that was agreed to. Bump it whenever
  /// the text changes materially, and the app asks again.
  static const int currentVersion = 1;

  final int version;

  /// Required. Without it there is no app: the whole point is recording how
  /// the user feels.
  final bool wellbeingData;

  /// Optional, and **off by default** (spec §7.1). Chat is not available until
  /// this is on.
  final bool aiChat;

  /// Optional. Asked for in context after the first check-in, not up front
  /// (spec §12).
  final bool notifications;

  final DateTime at;

  bool get isCurrent => version == currentVersion && wellbeingData;

  Map<String, Object?> toMap() => {
    'version': version,
    'data': wellbeingData,
    'ai': aiChat,
    'notifications': notifications,
    'at': at.toIso8601String(),
  };

  static ConsentRecord? tryFromMap(Map<String, Object?>? map) {
    if (map == null) return null;

    final version = map['version'];
    final data = map['data'];
    if (version is! int || data is! bool) return null;

    final at = map['at'];
    return ConsentRecord(
      version: version,
      wellbeingData: data,
      aiChat: map['ai'] == true,
      notifications: map['notifications'] == true,
      at: at is String
          ? (DateTime.tryParse(at) ?? DateTime(2000))
          : DateTime(2000),
    );
  }
}

/// The signed-in user, reduced to what the app actually needs.
///
/// Note what is not here: no display name from the provider, no photo URL, no
/// phone number. The nickname is the user's own and lives in their profile.
class AppUser {
  const AppUser({required this.uid, required this.emailVerified});

  final String uid;
  final bool emailVerified;

  /// Never includes the email address, so it is safe in a log line.
  @override
  String toString() => 'AppUser(verified: $emailVerified)';
}

/// What the app knows about the current session.
class AuthSnapshot {
  const AuthSnapshot({
    required this.stage,
    this.user,
    this.consent,
    this.hasEncryptionKey = false,
  });

  const AuthSnapshot.checking() : this(stage: AuthStage.checking);
  const AuthSnapshot.signedOut() : this(stage: AuthStage.signedOut);

  final AuthStage stage;
  final AppUser? user;
  final ConsentRecord? consent;
  final bool hasEncryptionKey;

  bool get isSignedIn => user != null;

  /// Chat is only available once the user has turned it on (spec §7.1).
  bool get aiChatAllowed => consent?.aiChat ?? false;
}
