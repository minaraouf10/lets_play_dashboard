import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/constants/dev_flags.dart';
import 'core/dependency_injection/injection_container.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase first: the DI container resolves FirebaseAuth, Firestore and
  // Storage instances, all of which require an initialised app.
  //
  // Skipped under the fake backend — the placeholder keys in
  // `firebase_options.dart` would make initialisation throw.
  if (DevFlags.requiresFirebase) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  await configureDependencies();

  runApp(const LetsPlayApp());
}
