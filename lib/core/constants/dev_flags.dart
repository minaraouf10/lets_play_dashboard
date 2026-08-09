import 'package:flutter/foundation.dart';

/// Build-time switches for working without a provisioned backend.
///
/// Every flag here is hard-gated on [kReleaseMode] being false, so a release
/// build cannot enable them even if the `--dart-define` is passed by mistake.
abstract final class DevFlags {
  /// Raw value of `--dart-define=USE_FAKE_BACKEND=true`.
  static const bool _fakeBackendRequested =
      bool.fromEnvironment('USE_FAKE_BACKEND');

  /// When true, authentication and the dashboard are served from in-memory
  /// fakes and Firebase is never contacted.
  ///
  /// Any email and password signs in, so the app is usable before
  /// `flutterfire configure` has been run.
  static const bool useFakeBackend = _fakeBackendRequested && !kReleaseMode;

  /// True when the app must call `Firebase.initializeApp` at startup.
  ///
  /// Skipped under [useFakeBackend]: the placeholder API keys in
  /// `firebase_options.dart` make initialisation fail outright.
  static bool get requiresFirebase => !useFakeBackend;
}
