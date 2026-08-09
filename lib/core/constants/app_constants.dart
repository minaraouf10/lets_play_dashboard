/// App-wide, non-visual constants.
abstract final class AppConstants {
  static const String appName = "Let's Play";
  static const String dashboardTitle = "Let's Play · Impact Dashboard";
  static const String tagline =
      'Arabic early-literacy for young learners';

  /// The 28 letters of the Arabic alphabet, in teaching order.
  static const List<String> arabicAlphabet = <String>[
    'ا', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر',
    'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ع', 'غ', 'ف',
    'ق', 'ك', 'ل', 'م', 'ن', 'ه', 'و', 'ي',
  ];

  /// Learners must score at least this to pass a pronunciation attempt.
  static const int pronunciationPassThreshold = 60;

  /// Tiles per row in the alphabet grid (`grid-template-columns: repeat(7,1fr)`).
  static const int alphabetGridColumns = 7;

  /// The number of lesson stages a letter is broken into.
  static const int lessonStageCount = 6;
}

/// Firestore collection and Storage bucket paths, kept in one place so a
/// schema change never requires a project-wide search for string literals.
abstract final class FirestorePaths {
  static const String users = 'users';
  static const String learners = 'learners';
  static const String lessons = 'lessons';
  static const String lessonProgress = 'lesson_progress';
  static const String assessments = 'assessments';
  static const String games = 'games';
  static const String gameSessions = 'game_sessions';
  static const String settings = 'settings';

  /// Pre-aggregated dashboard documents, one per reporting window.
  static const String dashboardSnapshots = 'dashboard_snapshots';
}

/// Firebase Storage folder prefixes.
abstract final class StoragePaths {
  static const String avatars = 'avatars';
  static const String lessonMedia = 'lesson_media';
  static const String pronunciationRecordings = 'pronunciation_recordings';
}

/// Keys for values persisted with `SharedPreferences`.
abstract final class StorageKeys {
  static const String authToken = 'auth_token';
  static const String cachedUser = 'cached_user';
  static const String themeMode = 'theme_mode';
  static const String locale = 'locale';
  static const String onboardingComplete = 'onboarding_complete';
}
