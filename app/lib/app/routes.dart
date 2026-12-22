/// Every route path in the app, in one place (spec §6).
///
/// Paths are literals so that a notification payload, a deep link and a widget
/// all agree. Never write a path as a string anywhere else.
abstract final class Routes {
  /// Shown while Firebase Auth is still saying who, if anyone, is signed in.
  /// Nothing is reachable from here: the router moves on by itself.
  static const splash = '/';

  // Signed out
  static const welcome = '/welcome';
  static const signup = '/signup';
  static const login = '/login';
  static const verifyEmail = '/verify-email';
  static const forgotPassword = '/forgot-password';

  // First run
  static const consent = '/consent';
  static const setupSemester = '/setup/semester';
  static const setupRecovery = '/setup/recovery';

  /// Entering the recovery code on a phone that does not hold the key, for an
  /// account that already has one.
  static const setupRestore = '/setup/restore';

  // Tabs
  static const home = '/home';
  static const journal = '/journal';
  static const chat = '/chat';
  static const insights = '/insights';
  static const calm = '/calm';

  // Journal
  static const journalNew = '/journal/new';
  static String journalEntry(String id) => '/journal/$id';
  static const journalEntryPattern = '/journal/:id';

  // Future Me letters
  static const letters = '/letters';

  // Insights
  static String wrapped(String month) => '/wrapped/$month';
  static const wrappedPattern = '/wrapped/:month';

  // Calm Corner
  static String calmExercise(String exercise) => '/calm/$exercise';
  static const calmExercisePattern = '/calm/:exercise';

  // Burnout check
  static const burnout = '/burnout';
  static const burnoutQuestions = '/burnout/questions';
  static String burnoutResult(String id) => '/burnout/result/$id';
  static const burnoutResultPattern = '/burnout/result/:id';

  // Standout features
  static const exam = '/exam';
  static const garden = '/garden';

  /// Must be reachable signed out, offline, and from Chat, the burnout result,
  /// Settings and Home's menu (spec §6). Nothing may ever hide it.
  static const support = '/support';

  // Settings
  static const settings = '/settings';
  static const settingsPrivacy = '/settings/privacy';
  static const settingsRecovery = '/settings/recovery';
  static const settingsReminders = '/settings/reminders';
  static const settingsLanguage = '/settings/language';
  static const settingsTrustedContact = '/settings/trusted-contact';
  static const settingsData = '/settings/data';
  static const settingsAbout = '/settings/about';

  /// Debug-only component gallery (spec §14, phase 1).
  static const gallery = '/gallery';

  /// The five bottom-tab destinations, in tab-bar order.
  static const tabs = <String>[home, journal, chat, insights, calm];
}
