import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/env.dart';
import 'core/logging.dart';
import 'firebase_options.dart';

/// Starts the app for a given environment.
///
/// Kept separate from `main` so that an integration test can start the same app
/// with its own overrides, and so demo mode cannot accidentally reach a
/// backend: nothing here touches Firebase unless [AppEnv.usesFirebase] is true.
Future<void> bootstrap({List<Override> overrides = const []}) async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = Log.flutterError;
  PlatformDispatcher.instance.onError = (error, stack) {
    // Only the runtime type is recorded. An exception's message can carry a
    // document path, a URL or user text, none of which may be logged (spec §11).
    Log.failure('uncaught', error.runtimeType.toString());
    return true;
  };

  if (AppConfig.env.usesFirebase) {
    await _startFirebase();
  }

  Log.event('app_start', {'env': AppConfig.env.name});

  runApp(ProviderScope(overrides: overrides, child: const MindBuddyApp()));
}

/// Connects to the real project in prod, and to the local emulators in dev.
///
/// Must finish before `runApp`: the repositories read `FirebaseAuth.instance`
/// and `FirebaseFirestore.instance` as soon as the first screen builds.
Future<void> _startFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (AppConfig.env == AppEnv.dev) {
    await FirebaseAuth.instance.useAuthEmulator(
      AppConfig.emulatorHost,
      AppConfig.authEmulatorPort,
    );
    FirebaseFirestore.instance.useFirestoreEmulator(
      AppConfig.emulatorHost,
      AppConfig.firestoreEmulatorPort,
    );
  }
}
