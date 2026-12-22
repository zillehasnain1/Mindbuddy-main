import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// The app's name. Not translated.
  ///
  /// In en, this message translates to:
  /// **'MindBuddy'**
  String get appName;

  /// Bottom tab label.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Bottom tab label.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get tabJournal;

  /// Bottom tab label. The AI companion.
  ///
  /// In en, this message translates to:
  /// **'Buddy'**
  String get tabBuddy;

  /// Bottom tab label. Mood and stress trends.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get tabInsights;

  /// Bottom tab label. Breathing and grounding exercises.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get tabCalm;

  /// Mood label. Always shown with the face, never colour alone.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get moodGreat;

  /// Mood label.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get moodCalm;

  /// Mood label. Neither good nor bad.
  ///
  /// In en, this message translates to:
  /// **'Meh'**
  String get moodMeh;

  /// Mood label. Sad or flat.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get moodLow;

  /// Mood label.
  ///
  /// In en, this message translates to:
  /// **'Stressed'**
  String get moodStressed;

  /// Button on an error state.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// Opens the Support screen. Must always be reachable.
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get actionGetHelp;

  /// Offline state. Says what happened and what to do.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Your work is saved on this phone and will sync when you\'re back.'**
  String get errorOffline;

  /// The chat Worker could not be reached.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach MindBuddy. Your message is saved. Try again.'**
  String get errorChatUnreachable;

  /// Generic error. Never blames the user.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Nothing you wrote was lost.'**
  String get errorSomethingWentWrong;

  /// Loading state.
  ///
  /// In en, this message translates to:
  /// **'One moment…'**
  String get loading;

  /// Shown while the app runs on seeded sample data.
  ///
  /// In en, this message translates to:
  /// **'Demo mode'**
  String get demoBannerTitle;

  /// Explains demo mode. Required so no number is mistaken for real.
  ///
  /// In en, this message translates to:
  /// **'Everything here is sample data. No account, no internet, nothing saved.'**
  String get demoBannerBody;

  /// Daily reminder. Must never reveal mental health content on a lock screen.
  ///
  /// In en, this message translates to:
  /// **'Got 10 seconds for yourself?'**
  String get notificationCheckInTitle;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionSkipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get actionSkipForNow;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get actionCopied;

  /// Welcome panel 1 of 3.
  ///
  /// In en, this message translates to:
  /// **'Check in, in 10 seconds'**
  String get welcomeCheckInTitle;

  /// No description provided for @welcomeCheckInBody.
  ///
  /// In en, this message translates to:
  /// **'Tap how you feel. That\'s the whole thing. Everything else is optional, always.'**
  String get welcomeCheckInBody;

  /// Welcome panel 2 of 3.
  ///
  /// In en, this message translates to:
  /// **'Talk when you want to'**
  String get welcomeTalkTitle;

  /// No description provided for @welcomeTalkBody.
  ///
  /// In en, this message translates to:
  /// **'Buddy listens in your language, including Roman Urdu. It\'s an AI, not a counsellor, and it says so.'**
  String get welcomeTalkBody;

  /// Welcome panel 3 of 3.
  ///
  /// In en, this message translates to:
  /// **'See your own patterns'**
  String get welcomeUnderstandTitle;

  /// No description provided for @welcomeUnderstandBody.
  ///
  /// In en, this message translates to:
  /// **'Your moods, over weeks. No scores to chase, no streaks to lose.'**
  String get welcomeUnderstandBody;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I have an account'**
  String get welcomeHaveAccount;

  /// Quiet link to Support. Must work signed out and offline.
  ///
  /// In en, this message translates to:
  /// **'Need help now?'**
  String get welcomeNeedHelpNow;

  /// Screen-reader label for the welcome carousel.
  ///
  /// In en, this message translates to:
  /// **'Panel {current} of {total}'**
  String welcomePanelOf(int current, int total);

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signUpTitle;

  /// No description provided for @signUpAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpAction;

  /// No description provided for @fieldNickname.
  ///
  /// In en, this message translates to:
  /// **'First name or nickname'**
  String get fieldNickname;

  /// No description provided for @fieldNicknameHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. It\'s only used to greet you.'**
  String get fieldNicknameHelp;

  /// No description provided for @fieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak — add a few more characters'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get passwordStrengthFair;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get passwordStrengthStrong;

  /// No description provided for @fieldDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get fieldDateOfBirth;

  /// Spec §7.1: only ageConfirmed is stored, never the date.
  ///
  /// In en, this message translates to:
  /// **'We check it on this phone and store only that you\'re 18 or over. The date itself is never saved or sent.'**
  String get fieldDateOfBirthHelp;

  /// No description provided for @fieldDateOfBirthChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose your date of birth'**
  String get fieldDateOfBirthChoose;

  /// No description provided for @errorEmailMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get errorEmailMissing;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like an email address.'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get errorPasswordTooShort;

  /// No description provided for @errorDateOfBirthMissing.
  ///
  /// In en, this message translates to:
  /// **'Add your date of birth so we can check you\'re 18 or over.'**
  String get errorDateOfBirthMissing;

  /// Deliberately vague: it must not confirm whether an email is registered.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t create an account with those details. If you already have one, log in instead.'**
  String get errorSignUpFailed;

  /// No description provided for @underAgeTitle.
  ///
  /// In en, this message translates to:
  /// **'MindBuddy is for students 18 and over'**
  String get underAgeTitle;

  /// No description provided for @underAgeBody.
  ///
  /// In en, this message translates to:
  /// **'We haven\'t created an account and nothing has been saved. That isn\'t a judgement about you — it\'s about what this app is checked and safe for.'**
  String get underAgeBody;

  /// No description provided for @underAgeHelpBody.
  ///
  /// In en, this message translates to:
  /// **'If you need someone to talk to, these people are there now.'**
  String get underAgeHelpBody;

  /// No description provided for @logInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get logInTitle;

  /// No description provided for @logInAction.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logInAction;

  /// No description provided for @logInForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get logInForgot;

  /// Must not reveal whether the email is registered.
  ///
  /// In en, this message translates to:
  /// **'Those details didn\'t work. Check them and try again.'**
  String get errorSignInFailed;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to your email address. Open it, then come back here. Nothing can be saved until it\'s verified.'**
  String get verifyBody;

  /// No description provided for @verifyCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified'**
  String get verifyCheckAgain;

  /// No description provided for @verifyNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet. Open the link in the email, then try again.'**
  String get verifyNotYet;

  /// No description provided for @verifyResend.
  ///
  /// In en, this message translates to:
  /// **'Send the email again'**
  String get verifyResend;

  /// Resend cooldown.
  ///
  /// In en, this message translates to:
  /// **'Send again in {seconds}s'**
  String verifyResendIn(int seconds);

  /// No description provided for @verifySent.
  ///
  /// In en, this message translates to:
  /// **'Sent. It can take a minute to arrive.'**
  String get verifySent;

  /// No description provided for @verifyCheckSpam.
  ///
  /// In en, this message translates to:
  /// **'Can\'t see it? Check your spam folder.'**
  String get verifyCheckSpam;

  /// No description provided for @verifyUseAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use a different account'**
  String get verifyUseAnotherAccount;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotTitle;

  /// No description provided for @forgotBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we\'ll send a link to set a new password.'**
  String get forgotBody;

  /// No description provided for @forgotAction.
  ///
  /// In en, this message translates to:
  /// **'Send the link'**
  String get forgotAction;

  /// Worded so it never confirms whether the email is registered.
  ///
  /// In en, this message translates to:
  /// **'If that address has an account, a reset link is on its way.'**
  String get forgotSent;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'What MindBuddy stores'**
  String get consentTitle;

  /// No description provided for @consentIntro.
  ///
  /// In en, this message translates to:
  /// **'Plainly, before you write anything. You can change all of this later in Settings.'**
  String get consentIntro;

  /// No description provided for @consentDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Store my wellbeing data'**
  String get consentDataTitle;

  /// No description provided for @consentDataBody.
  ///
  /// In en, this message translates to:
  /// **'Your check-ins, journal, letters and burnout answers are saved to your account so they\'re there tomorrow.'**
  String get consentDataBody;

  /// No description provided for @consentRequired.
  ///
  /// In en, this message translates to:
  /// **'Required — without this there\'s no app.'**
  String get consentRequired;

  /// No description provided for @consentAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk to Buddy (AI)'**
  String get consentAiTitle;

  /// No description provided for @consentAiBody.
  ///
  /// In en, this message translates to:
  /// **'Sends the message you type to be answered. Off until you turn it on. Everything else works without it.'**
  String get consentAiBody;

  /// No description provided for @consentOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get consentOptional;

  /// No description provided for @consentNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Gentle reminders'**
  String get consentNotificationsTitle;

  /// No description provided for @consentNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'One quiet nudge a day, at a time you pick, and now and then one about an exam or a letter you added. Never between 11pm and 8am, except on the morning of an exam. Nothing about your mood appears on the lock screen.'**
  String get consentNotificationsBody;

  /// No description provided for @consentWhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Where it goes'**
  String get consentWhereTitle;

  /// No description provided for @consentWhereEncryptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this'**
  String get consentWhereEncryptedTitle;

  /// Spec §11: this phrase may only appear beside data that is really encrypted.
  ///
  /// In en, this message translates to:
  /// **'Mood notes, journal entries, letters, chat and burnout answers are encrypted on this phone before they\'re saved. We can\'t read them.'**
  String get consentWhereEncryptedBody;

  /// No description provided for @consentWherePlainTitle.
  ///
  /// In en, this message translates to:
  /// **'Stored as ordinary data'**
  String get consentWherePlainTitle;

  /// No description provided for @consentWherePlainBody.
  ///
  /// In en, this message translates to:
  /// **'Your email, nickname, settings, exam dates, mood, stress, sleep and tags. Whoever runs this app\'s Firebase project could technically read these.'**
  String get consentWherePlainBody;

  /// No description provided for @consentWhereChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Your chat message, while it\'s answered'**
  String get consentWhereChatTitle;

  /// No description provided for @consentWhereChatBody.
  ///
  /// In en, this message translates to:
  /// **'Sent over HTTPS to our server and the AI model. We don\'t store it and we don\'t log it. We never send your name, email, journal text or burnout scores.'**
  String get consentWhereChatBody;

  /// No description provided for @consentNoUniversity.
  ///
  /// In en, this message translates to:
  /// **'Your university never sees any of this. There is no such feature and no export to them.'**
  String get consentNoUniversity;

  /// No description provided for @consentNotTherapy.
  ///
  /// In en, this message translates to:
  /// **'MindBuddy screens and supports. It never diagnoses, and it\'s never a replacement for a real person.'**
  String get consentNotTherapy;

  /// No description provided for @consentAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree — let\'s start'**
  String get consentAgree;

  /// No description provided for @consentReadPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Read the full privacy page'**
  String get consentReadPrivacy;

  /// No description provided for @recoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your recovery code'**
  String get recoveryTitle;

  /// No description provided for @recoveryWhy.
  ///
  /// In en, this message translates to:
  /// **'This code is the key to everything you write. It\'s made on your phone and never sent to us.'**
  String get recoveryWhy;

  /// Spec §11 requires saying this plainly, at setup.
  ///
  /// In en, this message translates to:
  /// **'Write it down somewhere safe. If you lose it and change phones, your notes, journal, letters and chat can\'t be opened again — not by us either.'**
  String get recoveryWarn;

  /// No description provided for @recoverySaveSomewhere.
  ///
  /// In en, this message translates to:
  /// **'Copy it into your password manager, or write it on paper.'**
  String get recoverySaveSomewhere;

  /// No description provided for @recoveryIveSavedIt.
  ///
  /// In en, this message translates to:
  /// **'I\'ve saved it'**
  String get recoveryIveSavedIt;

  /// No description provided for @recoveryConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Just to be sure'**
  String get recoveryConfirmTitle;

  /// The two groups the user must re-enter.
  ///
  /// In en, this message translates to:
  /// **'Type group {first} and group {second} of your code.'**
  String recoveryConfirmBody(int first, int second);

  /// Label on one of the recovery-code group fields.
  ///
  /// In en, this message translates to:
  /// **'Group {number}'**
  String recoveryGroupLabel(int number);

  /// No description provided for @recoveryConfirmWrong.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t match. Check the code above and try again.'**
  String get recoveryConfirmWrong;

  /// No description provided for @recoveryConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up'**
  String get recoveryConfirmAction;

  /// No description provided for @recoveryShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Show the code again'**
  String get recoveryShowAgain;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your recovery code'**
  String get restoreTitle;

  /// No description provided for @restoreBody.
  ///
  /// In en, this message translates to:
  /// **'This account already has a key, made on another phone. Enter the code you saved and everything you wrote will open again.'**
  String get restoreBody;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore my data'**
  String get restoreAction;

  /// No description provided for @restoreInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code doesn\'t look right. Check for a missed or swapped character.'**
  String get restoreInvalid;

  /// No description provided for @restoreStartFresh.
  ///
  /// In en, this message translates to:
  /// **'I don\'t have the code'**
  String get restoreStartFresh;

  /// No description provided for @restoreStartFreshTitle.
  ///
  /// In en, this message translates to:
  /// **'Start fresh instead?'**
  String get restoreStartFreshTitle;

  /// No description provided for @restoreStartFreshBody.
  ///
  /// In en, this message translates to:
  /// **'Everything already saved stays locked, for good. New check-ins, notes and letters will work normally, with a new code. We can\'t undo this and we can\'t recover the old entries.'**
  String get restoreStartFreshBody;

  /// No description provided for @restoreStartFreshConfirm.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get restoreStartFreshConfirm;

  /// No description provided for @setupSemesterTitle.
  ///
  /// In en, this message translates to:
  /// **'A few optional details'**
  String get setupSemesterTitle;

  /// No description provided for @setupSemesterBody.
  ///
  /// In en, this message translates to:
  /// **'These make the suggestions fit your term better. Skip them and nothing breaks.'**
  String get setupSemesterBody;

  /// No description provided for @fieldUniversity.
  ///
  /// In en, this message translates to:
  /// **'University'**
  String get fieldUniversity;

  /// No description provided for @universityOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get universityOther;

  /// No description provided for @fieldSemesterEnd.
  ///
  /// In en, this message translates to:
  /// **'Semester ends'**
  String get fieldSemesterEnd;

  /// No description provided for @fieldSemesterEndHelp.
  ///
  /// In en, this message translates to:
  /// **'Used for Exam Mode and the wind-down suggestions.'**
  String get fieldSemesterEndHelp;

  /// No description provided for @fieldChatLanguage.
  ///
  /// In en, this message translates to:
  /// **'Buddy replies in'**
  String get fieldChatLanguage;

  /// No description provided for @chatLanguageAuto.
  ///
  /// In en, this message translates to:
  /// **'Whatever I write in'**
  String get chatLanguageAuto;

  /// No description provided for @chatLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get chatLanguageEnglish;

  /// No description provided for @chatLanguageUrdu.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get chatLanguageUrdu;

  /// No description provided for @chatLanguageRomanUrdu.
  ///
  /// In en, this message translates to:
  /// **'Roman Urdu'**
  String get chatLanguageRomanUrdu;

  /// No description provided for @fieldReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get fieldReminderTime;

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderOff;

  /// No description provided for @setupSemesterSave.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get setupSemesterSave;

  /// No description provided for @setupDone.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set'**
  String get setupDone;

  /// No description provided for @splashSettingUp.
  ///
  /// In en, this message translates to:
  /// **'Getting things ready…'**
  String get splashSettingUp;

  /// Shown when the data key is not on this device (spec §11).
  ///
  /// In en, this message translates to:
  /// **'This phone doesn\'t have your recovery code yet, so encrypted entries can\'t be opened here. You can enter it in Settings.'**
  String get errorMissingKey;

  /// No description provided for @errorDecryptionFailed.
  ///
  /// In en, this message translates to:
  /// **'That entry couldn\'t be opened on this phone. The recovery code used here may belong to a different account.'**
  String get errorDecryptionFailed;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Your phone didn\'t allow that. You can change it in your phone\'s settings.'**
  String get errorPermissionDenied;

  /// No description provided for @errorNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been signed out. Log in again and nothing will be lost.'**
  String get errorNotSignedIn;

  /// Home greeting with the user's nickname.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}'**
  String homeGreeting(String name);

  /// Home greeting when no nickname was given. Never guessed from the email address.
  ///
  /// In en, this message translates to:
  /// **'Hi there'**
  String get homeGreetingNoName;

  /// Home headline before the first check-in of the day.
  ///
  /// In en, this message translates to:
  /// **'How are you doing today?'**
  String get homeQuestion;

  /// Home headline after a 'great' check-in.
  ///
  /// In en, this message translates to:
  /// **'Love that. What made today good?'**
  String get homeHeadlineGreat;

  /// No description provided for @homeHeadlineCalm.
  ///
  /// In en, this message translates to:
  /// **'Steady. That counts for a lot.'**
  String get homeHeadlineCalm;

  /// No description provided for @homeHeadlineMeh.
  ///
  /// In en, this message translates to:
  /// **'A flat day is still a day.'**
  String get homeHeadlineMeh;

  /// No description provided for @homeHeadlineLow.
  ///
  /// In en, this message translates to:
  /// **'Today feels heavy. I\'m here.'**
  String get homeHeadlineLow;

  /// No description provided for @homeHeadlineStressed.
  ///
  /// In en, this message translates to:
  /// **'That\'s a lot to hold at once.'**
  String get homeHeadlineStressed;

  /// Shown under today's mood.
  ///
  /// In en, this message translates to:
  /// **'Checked in at {time}'**
  String homeCheckedInAt(String time);

  /// Several check-ins a day are allowed (spec 7.2).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 check-in today} other{{count} check-ins today}}'**
  String homeCheckedInAgain(int count);

  /// Opens the details sheet for today's check-in again.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get homeUpdate;

  /// Heading above the single suggestion card.
  ///
  /// In en, this message translates to:
  /// **'One small thing'**
  String get homeSuggestionTitle;

  /// No description provided for @homeSuggestionMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String homeSuggestionMinutes(int minutes);

  /// Button on a suggestion that has a screen behind it.
  ///
  /// In en, this message translates to:
  /// **'Open it'**
  String get homeSuggestionDoIt;

  /// No description provided for @homeSuggestionHelpful.
  ///
  /// In en, this message translates to:
  /// **'Did that help?'**
  String get homeSuggestionHelpful;

  /// No description provided for @homeSuggestionYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get homeSuggestionYes;

  /// No description provided for @homeSuggestionNo.
  ///
  /// In en, this message translates to:
  /// **'Not really'**
  String get homeSuggestionNo;

  /// No description provided for @homeSuggestionThanks.
  ///
  /// In en, this message translates to:
  /// **'Noted. I\'ll offer more like that.'**
  String get homeSuggestionThanks;

  /// No description provided for @homeSuggestionNoted.
  ///
  /// In en, this message translates to:
  /// **'Noted. I\'ll offer fewer like that.'**
  String get homeSuggestionNoted;

  /// Says what happened and what to do (spec 5).
  ///
  /// In en, this message translates to:
  /// **'That didn\'t save. Your phone may be offline — try once more.'**
  String get homeCheckInFailed;

  /// Title of the optional details sheet (spec 7.3).
  ///
  /// In en, this message translates to:
  /// **'Anything else about today?'**
  String get checkInDetailsTitle;

  /// Makes clear the mood tap alone was enough.
  ///
  /// In en, this message translates to:
  /// **'All optional. Your mood is already saved.'**
  String get checkInDetailsBody;

  /// No description provided for @checkInStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get checkInStress;

  /// No description provided for @checkInStressNotSaid.
  ///
  /// In en, this message translates to:
  /// **'Not said'**
  String get checkInStressNotSaid;

  /// No description provided for @checkInStressValue.
  ///
  /// In en, this message translates to:
  /// **'{value} out of 10'**
  String checkInStressValue(int value);

  /// No description provided for @checkInStressAdd.
  ///
  /// In en, this message translates to:
  /// **'Add stress'**
  String get checkInStressAdd;

  /// No description provided for @checkInSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get checkInSleep;

  /// No description provided for @checkInSleepValue.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String checkInSleepValue(String hours);

  /// No description provided for @checkInSleepAdd.
  ///
  /// In en, this message translates to:
  /// **'Add sleep'**
  String get checkInSleepAdd;

  /// No description provided for @checkInTags.
  ///
  /// In en, this message translates to:
  /// **'What\'s it about?'**
  String get checkInTags;

  /// No description provided for @checkInTagsHelp.
  ///
  /// In en, this message translates to:
  /// **'Up to {max}, including your own.'**
  String checkInTagsHelp(int max);

  /// No description provided for @checkInTagsFull.
  ///
  /// In en, this message translates to:
  /// **'That\'s {max}. Remove one to add another.'**
  String checkInTagsFull(int max);

  /// No description provided for @checkInCustomTag.
  ///
  /// In en, this message translates to:
  /// **'Add your own'**
  String get checkInCustomTag;

  /// No description provided for @checkInCustomTagAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get checkInCustomTagAdd;

  /// No description provided for @checkInNote.
  ///
  /// In en, this message translates to:
  /// **'A note, if you want'**
  String get checkInNote;

  /// Allowed only beside an actually encrypted field (spec 11). The note is encrypted on the phone.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this'**
  String get checkInNoteOnlyYou;

  /// No description provided for @checkInNoteRemaining.
  ///
  /// In en, this message translates to:
  /// **'{remaining} characters left'**
  String checkInNoteRemaining(int remaining);

  /// No description provided for @checkInDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this check-in'**
  String get checkInDelete;

  /// No description provided for @checkInDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete it?'**
  String get checkInDeleteTitle;

  /// No description provided for @checkInDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes today\'s entry. Nothing else changes, and you can check in again whenever you like.'**
  String get checkInDeleteBody;

  /// No description provided for @checkInDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get checkInDeleted;

  /// No description provided for @checkInSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get checkInSaved;

  /// Offline is normal, not an error (spec 7.3).
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It\'ll sync when you\'re back online.'**
  String get checkInSavedOffline;

  /// Check-in tag.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get tagExams;

  /// No description provided for @tagAssignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get tagAssignments;

  /// No description provided for @tagGpa.
  ///
  /// In en, this message translates to:
  /// **'GPA'**
  String get tagGpa;

  /// No description provided for @tagGroupProject.
  ///
  /// In en, this message translates to:
  /// **'Group project'**
  String get tagGroupProject;

  /// No description provided for @tagClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get tagClasses;

  /// No description provided for @tagHostel.
  ///
  /// In en, this message translates to:
  /// **'Hostel'**
  String get tagHostel;

  /// No description provided for @tagHomesick.
  ///
  /// In en, this message translates to:
  /// **'Homesick'**
  String get tagHomesick;

  /// No description provided for @tagFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get tagFamily;

  /// No description provided for @tagFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get tagFriends;

  /// No description provided for @tagRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get tagRelationship;

  /// No description provided for @tagMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get tagMoney;

  /// No description provided for @tagCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get tagCareer;

  /// No description provided for @tagHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get tagHealth;

  /// No description provided for @tagSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get tagSleep;

  /// No description provided for @tagFaith.
  ///
  /// In en, this message translates to:
  /// **'Faith'**
  String get tagFaith;

  /// No description provided for @tagOutdoors.
  ///
  /// In en, this message translates to:
  /// **'Outdoors'**
  String get tagOutdoors;

  /// Shown only if the reviewed safety message file cannot be read. Must still point at a real person (spec 8).
  ///
  /// In en, this message translates to:
  /// **'I\'m really glad you told me'**
  String get safetyUrgentHeadlineFallback;

  /// No description provided for @safetyUrgentBodyFallback.
  ///
  /// In en, this message translates to:
  /// **'You deserve support from a real person right now. Please call one of these. If you might be in danger, call emergency services or go to someone near you.'**
  String get safetyUrgentBodyFallback;

  /// No description provided for @safetyConcernHeadlineFallback.
  ///
  /// In en, this message translates to:
  /// **'Would it help to talk to someone?'**
  String get safetyConcernHeadlineFallback;

  /// No description provided for @safetyConcernBodyFallback.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have to explain everything, and you don\'t have to be in a crisis to call.'**
  String get safetyConcernBodyFallback;

  /// No description provided for @safetyCallHelpline.
  ///
  /// In en, this message translates to:
  /// **'Call the helpline'**
  String get safetyCallHelpline;

  /// No description provided for @safetyCallEmergency.
  ///
  /// In en, this message translates to:
  /// **'Call emergency services'**
  String get safetyCallEmergency;

  /// No description provided for @safetyMessageTrusted.
  ///
  /// In en, this message translates to:
  /// **'Message someone you trust'**
  String get safetyMessageTrusted;

  /// Shown instead of the message button when no trusted contact has been set.
  ///
  /// In en, this message translates to:
  /// **'Add someone you trust'**
  String get safetyAddTrustedContact;

  /// Shown on Home after a mood note matched the on-phone phrase layer. Nothing was sent anywhere.
  ///
  /// In en, this message translates to:
  /// **'That sounded like a hard thing to write down.'**
  String get safetyNoteSupport;

  /// No description provided for @trustedContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone you trust'**
  String get trustedContactTitle;

  /// No description provided for @trustedContactBody.
  ///
  /// In en, this message translates to:
  /// **'One person the app can help you reach quickly on a bad day.'**
  String get trustedContactBody;

  /// Must stay true to the code: the contact is in device-only secure storage (spec 11).
  ///
  /// In en, this message translates to:
  /// **'This stays on this phone. It is never uploaded, and MindBuddy never messages or calls anyone by itself — it only opens your messaging app with a draft you can change.'**
  String get trustedContactPrivacy;

  /// No description provided for @trustedContactName.
  ///
  /// In en, this message translates to:
  /// **'Their name'**
  String get trustedContactName;

  /// No description provided for @trustedContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Their number'**
  String get trustedContactPhone;

  /// No description provided for @trustedContactPhoneHelp.
  ///
  /// In en, this message translates to:
  /// **'With the country code if you have it, like +92.'**
  String get trustedContactPhoneHelp;

  /// No description provided for @trustedContactInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a phone number yet.'**
  String get trustedContactInvalid;

  /// No description provided for @trustedContactSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone.'**
  String get trustedContactSaved;

  /// No description provided for @trustedContactRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this contact'**
  String get trustedContactRemove;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'MindBuddy'**
  String get chatTitle;

  /// Always visible in the chat header (spec 7.4). Never hidden.
  ///
  /// In en, this message translates to:
  /// **'AI friend, not a therapist'**
  String get chatNotATherapist;

  /// No description provided for @chatMenu.
  ///
  /// In en, this message translates to:
  /// **'Chat options'**
  String get chatMenu;

  /// No description provided for @chatClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all messages'**
  String get chatClearAll;

  /// No description provided for @chatClearAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear this conversation?'**
  String get chatClearAllTitle;

  /// No description provided for @chatClearAllBody.
  ///
  /// In en, this message translates to:
  /// **'Every message goes, on this phone and in your account. This can\'t be undone.'**
  String get chatClearAllBody;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get chatStop;

  /// No description provided for @chatDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatDelete;

  /// No description provided for @chatReportReply.
  ///
  /// In en, this message translates to:
  /// **'Report this reply'**
  String get chatReportReply;

  /// The flag is kept on this phone. The text is only sent if the user agrees separately (spec 7.4).
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get chatReported;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Say anything'**
  String get chatInputHint;

  /// No description provided for @chatEmptyHeadline.
  ///
  /// In en, this message translates to:
  /// **'I\'m listening'**
  String get chatEmptyHeadline;

  /// No description provided for @chatEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tell me how today went, or just say hello. I\'m an AI, so I won\'t always get it right — but I won\'t rush you.'**
  String get chatEmptyBody;

  /// Shown under a bundled fallback reply. Spec 7.4: never pretend it came from the AI.
  ///
  /// In en, this message translates to:
  /// **'Written into the app, not by the AI'**
  String get chatBundledLabel;

  /// No description provided for @chatFixedSafetyLabel.
  ///
  /// In en, this message translates to:
  /// **'A fixed message from the app, not the AI'**
  String get chatFixedSafetyLabel;

  /// No description provided for @chatConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Want to talk to MindBuddy?'**
  String get chatConsentTitle;

  /// No description provided for @chatConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Chatting sends your message to our server and on to an AI model. It\'s off until you turn it on, and the rest of the app works without it.'**
  String get chatConsentBody;

  /// Must stay true to ChatContext in worker_client.dart.
  ///
  /// In en, this message translates to:
  /// **'What goes: the message you type, and your mood, stress level and local hour. What never goes: your name, your email, your journal, your notes and your burnout scores.'**
  String get chatConsentWhatIsSent;

  /// No description provided for @chatConsentTurnOn.
  ///
  /// In en, this message translates to:
  /// **'You can turn this on in Settings, under AI chat.'**
  String get chatConsentTurnOn;

  /// No description provided for @chatConsentOpenJournal.
  ///
  /// In en, this message translates to:
  /// **'Write in the journal instead'**
  String get chatConsentOpenJournal;

  /// No description provided for @chatConsentOpenCalm.
  ///
  /// In en, this message translates to:
  /// **'Open the Calm Corner instead'**
  String get chatConsentOpenCalm;

  /// No description provided for @chatLimitReached.
  ///
  /// In en, this message translates to:
  /// **'That\'s today\'s messages used up. I\'ll be back tomorrow.'**
  String get chatLimitReached;

  /// No description provided for @journalTitle.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get journalTitle;

  /// Allowed only because journal payloads really are AES-256-GCM encrypted before storage (spec 11, spec 4 change 6).
  ///
  /// In en, this message translates to:
  /// **'Only you can see this — encrypted on this phone'**
  String get journalOnlyYou;

  /// No description provided for @journalNew.
  ///
  /// In en, this message translates to:
  /// **'Write something'**
  String get journalNew;

  /// No description provided for @journalPromptToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prompt'**
  String get journalPromptToday;

  /// No description provided for @journalSearch.
  ///
  /// In en, this message translates to:
  /// **'Search your journal'**
  String get journalSearch;

  /// No description provided for @journalFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get journalFilterAll;

  /// No description provided for @journalEmptyHeadline.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get journalEmptyHeadline;

  /// No description provided for @journalEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'This is yours. Write a line, a page, or nothing at all — there is no streak to keep.'**
  String get journalEmptyBody;

  /// No description provided for @journalNoMatchHeadline.
  ///
  /// In en, this message translates to:
  /// **'No entries match that'**
  String get journalNoMatchHeadline;

  /// No description provided for @journalNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Search looks through your own words on this phone. Try a different word.'**
  String get journalNoMatchBody;

  /// No description provided for @journalErrorHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your journal couldn\'t be opened'**
  String get journalErrorHeadline;

  /// No description provided for @journalErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been lost. This usually means the connection dropped mid-read.'**
  String get journalErrorBody;

  /// No description provided for @journalDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry'**
  String get journalDelete;

  /// No description provided for @journalDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get journalDeleted;

  /// No description provided for @journalUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get journalUndo;

  /// No description provided for @journalSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get journalSaved;

  /// No description provided for @journalTitleOptional.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get journalTitleOptional;

  /// No description provided for @journalWriteHint.
  ///
  /// In en, this message translates to:
  /// **'Whatever is on your mind. Nobody reads this but you.'**
  String get journalWriteHint;

  /// No description provided for @journalHowWasIt.
  ///
  /// In en, this message translates to:
  /// **'How was it?'**
  String get journalHowWasIt;

  /// An encrypted autosaved draft was restored (spec 7.5).
  ///
  /// In en, this message translates to:
  /// **'Picked up where you left off.'**
  String get journalDraftRestored;

  /// No description provided for @actionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// No description provided for @burnoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Burnout check'**
  String get burnoutTitle;

  /// No description provided for @burnoutIntroHeadline.
  ///
  /// In en, this message translates to:
  /// **'A screening, not a diagnosis'**
  String get burnoutIntroHeadline;

  /// No description provided for @burnoutIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Twenty-five questions in four parts, about five minutes. You can go back, and you can stop at any point.'**
  String get burnoutIntroBody;

  /// No description provided for @burnoutWhatItIs.
  ///
  /// In en, this message translates to:
  /// **'What this measures'**
  String get burnoutWhatItIs;

  /// No description provided for @burnoutWhatItIsBody.
  ///
  /// In en, this message translates to:
  /// **'How worn out you have been feeling — in yourself, about your studies, around your classmates, and with your teachers. It cannot tell you whether you have anything, and it is not a medical result.'**
  String get burnoutWhatItIsBody;

  /// No description provided for @burnoutOverallIsAppOnly.
  ///
  /// In en, this message translates to:
  /// **'The single overall number is this app\'s own summary of the twenty-five answers. The published instrument scores the four parts, not a total.'**
  String get burnoutOverallIsAppOnly;

  /// No description provided for @burnoutSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Where the questions come from'**
  String get burnoutSourceTitle;

  /// Shown whenever cbi_s.json has wordingVerified false. Spec section 9 forbids presenting draft wording as the instrument.
  ///
  /// In en, this message translates to:
  /// **'Draft wording: these questions are stand-ins written from the published themes, not the published items. The result is for trying the app out, not for relying on.'**
  String get burnoutDraftWording;

  /// No description provided for @burnoutStart.
  ///
  /// In en, this message translates to:
  /// **'Start the check'**
  String get burnoutStart;

  /// No description provided for @burnoutContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off'**
  String get burnoutContinue;

  /// No description provided for @burnoutProgressKept.
  ///
  /// In en, this message translates to:
  /// **'Your answers stay on this phone while you work through it, for up to seven days.'**
  String get burnoutProgressKept;

  /// No description provided for @burnoutLastResult.
  ///
  /// In en, this message translates to:
  /// **'Your last result'**
  String get burnoutLastResult;

  /// No description provided for @burnoutOpenLastResult.
  ///
  /// In en, this message translates to:
  /// **'Open that result'**
  String get burnoutOpenLastResult;

  /// No description provided for @burnoutTakenToday.
  ///
  /// In en, this message translates to:
  /// **'Taken today'**
  String get burnoutTakenToday;

  /// No description provided for @burnoutTakenDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Taken yesterday, {date}} other{Taken {days} days ago, {date}}}'**
  String burnoutTakenDaysAgo(int days, String date);

  /// No description provided for @burnoutEarlyNote.
  ///
  /// In en, this message translates to:
  /// **'You last did this recently — the next one is due {date}. You can do it now if you want to, but two checks close together say very little.'**
  String burnoutEarlyNote(String date);

  /// No description provided for @burnoutLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The questions couldn\'t be loaded. Nothing you have answered before is affected.'**
  String get burnoutLoadFailed;

  /// No description provided for @burnoutResumed.
  ///
  /// In en, this message translates to:
  /// **'Picked up where you left off.'**
  String get burnoutResumed;

  /// Spec section 4 change 1: count all 25, never '4 of 12'.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String burnoutQuestionOf(int current, int total);

  /// No description provided for @burnoutPartOf.
  ///
  /// In en, this message translates to:
  /// **'Part: {part}'**
  String burnoutPartOf(String part);

  /// No description provided for @burnoutAnswerAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get burnoutAnswerAlways;

  /// No description provided for @burnoutAnswerOften.
  ///
  /// In en, this message translates to:
  /// **'Often'**
  String get burnoutAnswerOften;

  /// No description provided for @burnoutAnswerSometimes.
  ///
  /// In en, this message translates to:
  /// **'Sometimes'**
  String get burnoutAnswerSometimes;

  /// No description provided for @burnoutAnswerRarely.
  ///
  /// In en, this message translates to:
  /// **'Rarely'**
  String get burnoutAnswerRarely;

  /// No description provided for @burnoutAnswerNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get burnoutAnswerNever;

  /// No description provided for @burnoutSeeResult.
  ///
  /// In en, this message translates to:
  /// **'See your result'**
  String get burnoutSeeResult;

  /// No description provided for @burnoutResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Your result'**
  String get burnoutResultTitle;

  /// No description provided for @burnoutOverall.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get burnoutOverall;

  /// No description provided for @burnoutScalePersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get burnoutScalePersonal;

  /// No description provided for @burnoutScaleStudies.
  ///
  /// In en, this message translates to:
  /// **'Studies'**
  String get burnoutScaleStudies;

  /// No description provided for @burnoutScaleClassmates.
  ///
  /// In en, this message translates to:
  /// **'Classmates'**
  String get burnoutScaleClassmates;

  /// No description provided for @burnoutScaleTeachers.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get burnoutScaleTeachers;

  /// Under 50. The paper gives no label here, so this is deliberately plain and not a band name.
  ///
  /// In en, this message translates to:
  /// **'lower'**
  String get burnoutBandLow;

  /// No description provided for @burnoutBandModerate.
  ///
  /// In en, this message translates to:
  /// **'moderate'**
  String get burnoutBandModerate;

  /// No description provided for @burnoutBandHigh.
  ///
  /// In en, this message translates to:
  /// **'high'**
  String get burnoutBandHigh;

  /// No description provided for @burnoutBandSevere.
  ///
  /// In en, this message translates to:
  /// **'severe'**
  String get burnoutBandSevere;

  /// No description provided for @burnoutBarSemantics.
  ///
  /// In en, this message translates to:
  /// **'{scale}: {score} out of 100, {band}'**
  String burnoutBarSemantics(String scale, String score, String band);

  /// No description provided for @burnoutHoldingUp.
  ///
  /// In en, this message translates to:
  /// **'Holding up okay'**
  String get burnoutHoldingUp;

  /// No description provided for @burnoutHoldingUpBody.
  ///
  /// In en, this message translates to:
  /// **'Whatever you are doing is working. Worth knowing what that is, so you can keep it.'**
  String get burnoutHoldingUpBody;

  /// No description provided for @burnoutRunningHot.
  ///
  /// In en, this message translates to:
  /// **'Running a bit hot'**
  String get burnoutRunningHot;

  /// No description provided for @burnoutRunningHotBody.
  ///
  /// In en, this message translates to:
  /// **'There is more weight on you than usual. Three small things are below — not a plan, just somewhere to start.'**
  String get burnoutRunningHotBody;

  /// No description provided for @burnoutRunningVeryHot.
  ///
  /// In en, this message translates to:
  /// **'Running very hot'**
  String get burnoutRunningVeryHot;

  /// No description provided for @burnoutRunningVeryHotBody.
  ///
  /// In en, this message translates to:
  /// **'This is a lot to be carrying. Talking to a counsellor is worth doing, and the three small things below are still worth doing too.'**
  String get burnoutRunningVeryHotBody;

  /// No description provided for @burnoutStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Three small steps for {part}'**
  String burnoutStepsTitle(String part);

  /// No description provided for @burnoutTalkItThrough.
  ///
  /// In en, this message translates to:
  /// **'Talk it through'**
  String get burnoutTalkItThrough;

  /// No description provided for @burnoutFindAPerson.
  ///
  /// In en, this message translates to:
  /// **'Find a person'**
  String get burnoutFindAPerson;

  /// No description provided for @burnoutNotADiagnosis.
  ///
  /// In en, this message translates to:
  /// **'This is a screening questionnaire. It describes how you have been feeling lately — it does not say you have anything, and only a professional can tell you that.'**
  String get burnoutNotADiagnosis;

  /// No description provided for @burnoutPreviousResult.
  ///
  /// In en, this message translates to:
  /// **'Last time'**
  String get burnoutPreviousResult;

  /// No description provided for @burnoutPreviousOn.
  ///
  /// In en, this message translates to:
  /// **'{date}: {score} overall'**
  String burnoutPreviousOn(String date, String score);

  /// No description provided for @burnoutPreviousNote.
  ///
  /// In en, this message translates to:
  /// **'Two checks are two moments, not a direction. A term\'s worth of them starts to mean something.'**
  String get burnoutPreviousNote;

  /// No description provided for @burnoutResultMissingHeadline.
  ///
  /// In en, this message translates to:
  /// **'That result isn\'t here'**
  String get burnoutResultMissingHeadline;

  /// No description provided for @burnoutResultMissingBody.
  ///
  /// In en, this message translates to:
  /// **'It may still be syncing, or it may have been written with a different recovery code. Your other results are unaffected.'**
  String get burnoutResultMissingBody;

  /// No description provided for @burnoutCardReady.
  ///
  /// In en, this message translates to:
  /// **'Ready when you are'**
  String get burnoutCardReady;

  /// No description provided for @burnoutCardContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get burnoutCardContinue;

  /// No description provided for @burnoutCardNext.
  ///
  /// In en, this message translates to:
  /// **'Next one due {date}'**
  String burnoutCardNext(String date);

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @insightsRangeWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get insightsRangeWeek;

  /// No description provided for @insightsRangeMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get insightsRangeMonth;

  /// No description provided for @insightsRangeSemester.
  ///
  /// In en, this message translates to:
  /// **'This semester'**
  String get insightsRangeSemester;

  /// No description provided for @insightsEmptyHeadline.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet'**
  String get insightsEmptyHeadline;

  /// No description provided for @insightsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Check in a few times and this fills up with how your weeks actually went.'**
  String get insightsEmptyBody;

  /// No description provided for @insightsGoCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Go and check in'**
  String get insightsGoCheckIn;

  /// No description provided for @insightsErrorHeadline.
  ///
  /// In en, this message translates to:
  /// **'Some days couldn\'t be loaded'**
  String get insightsErrorHeadline;

  /// No description provided for @insightsErrorBody.
  ///
  /// In en, this message translates to:
  /// **'What you see below may be incomplete. Nothing has been lost.'**
  String get insightsErrorBody;

  /// No description provided for @insightsNeedMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One more check-in and I can show you a pattern} other{{count} more check-ins and I can show you a pattern}}'**
  String insightsNeedMore(int count);

  /// No description provided for @insightsNeedMoreBody.
  ///
  /// In en, this message translates to:
  /// **'There is no rush and nothing is lost by skipping days.'**
  String get insightsNeedMoreBody;

  /// No description provided for @insightsLiftedLater.
  ///
  /// In en, this message translates to:
  /// **'Your mood lifted in the second half of this stretch'**
  String get insightsLiftedLater;

  /// No description provided for @insightsDippedLater.
  ///
  /// In en, this message translates to:
  /// **'Your mood dipped in the second half of this stretch'**
  String get insightsDippedLater;

  /// No description provided for @insightsBrightestWeekday.
  ///
  /// In en, this message translates to:
  /// **'{day}s have been your lightest days'**
  String insightsBrightestWeekday(String day);

  /// No description provided for @insightsHeaviestWeekday.
  ///
  /// In en, this message translates to:
  /// **'{day}s have been your heaviest days'**
  String insightsHeaviestWeekday(String day);

  /// No description provided for @insightsStressEased.
  ///
  /// In en, this message translates to:
  /// **'Your stress came down across this stretch'**
  String get insightsStressEased;

  /// No description provided for @insightsStressRose.
  ///
  /// In en, this message translates to:
  /// **'Your stress went up across this stretch'**
  String get insightsStressRose;

  /// No description provided for @insightsMostlyOneMood.
  ///
  /// In en, this message translates to:
  /// **'Mostly {mood} days this stretch'**
  String insightsMostlyOneMood(String mood);

  /// No description provided for @insightsSteady.
  ///
  /// In en, this message translates to:
  /// **'Fairly steady, taken as a whole'**
  String get insightsSteady;

  /// No description provided for @insightsMoodByDay.
  ///
  /// In en, this message translates to:
  /// **'Mood by day'**
  String get insightsMoodByDay;

  /// No description provided for @insightsStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get insightsStress;

  /// No description provided for @insightsMoodShare.
  ///
  /// In en, this message translates to:
  /// **'Mood share'**
  String get insightsMoodShare;

  /// No description provided for @insightsCalendar.
  ///
  /// In en, this message translates to:
  /// **'The last few weeks'**
  String get insightsCalendar;

  /// No description provided for @insightsPatterns.
  ///
  /// In en, this message translates to:
  /// **'What tends to go together'**
  String get insightsPatterns;

  /// No description provided for @insightsPatternsNone.
  ///
  /// In en, this message translates to:
  /// **'No clear pattern yet. That is a perfectly ordinary result.'**
  String get insightsPatternsNone;

  /// No description provided for @insightsPatternsNeedDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One more day with a check-in and I can start looking for patterns} other{{count} more days with a check-in and I can start looking for patterns}}'**
  String insightsPatternsNeedDays(int count);

  /// No description provided for @insightsPatternShortSleepWorse.
  ///
  /// In en, this message translates to:
  /// **'On nights under six hours, your days tend to be heavier.'**
  String get insightsPatternShortSleepWorse;

  /// No description provided for @insightsPatternShortSleepBetter.
  ///
  /// In en, this message translates to:
  /// **'On nights under six hours, your days tend to be a little lighter — which is worth a second look rather than a conclusion.'**
  String get insightsPatternShortSleepBetter;

  /// Spec section 7.6: worded as a tendency, never as a cause.
  ///
  /// In en, this message translates to:
  /// **'Days you tagged {tag} tend to be heavier than days you didn\'t.'**
  String insightsPatternTagWorse(String tag);

  /// No description provided for @insightsPatternTagBetter.
  ///
  /// In en, this message translates to:
  /// **'Days you tagged {tag} tend to be lighter than days you didn\'t.'**
  String insightsPatternTagBetter(String tag);

  /// No description provided for @insightsPatternWeekdayWorse.
  ///
  /// In en, this message translates to:
  /// **'{day}s tend to be heavier than your other days.'**
  String insightsPatternWeekdayWorse(String day);

  /// No description provided for @insightsPatternWeekdayBetter.
  ///
  /// In en, this message translates to:
  /// **'{day}s tend to be lighter than your other days.'**
  String insightsPatternWeekdayBetter(String day);

  /// No description provided for @insightsBurnoutHistory.
  ///
  /// In en, this message translates to:
  /// **'Burnout checks'**
  String get insightsBurnoutHistory;

  /// No description provided for @insightsBurnoutEmpty.
  ///
  /// In en, this message translates to:
  /// **'No burnout check in this stretch.'**
  String get insightsBurnoutEmpty;

  /// No description provided for @insightsBurnoutPoint.
  ///
  /// In en, this message translates to:
  /// **'{date}, overall {score}'**
  String insightsBurnoutPoint(String date, String score);

  /// No description provided for @insightsMoodChartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Mood by day. No check-ins in this stretch.'**
  String get insightsMoodChartEmpty;

  /// No description provided for @insightsMoodChartSummary.
  ///
  /// In en, this message translates to:
  /// **'Mood by day. {days} of {total} days have a check-in, averaging {average} on the one to five display scale.'**
  String insightsMoodChartSummary(int days, int total, String average);

  /// No description provided for @insightsStressChartEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t answered the stress question in this stretch. It is always optional.'**
  String get insightsStressChartEmpty;

  /// No description provided for @insightsStressChartSummary.
  ///
  /// In en, this message translates to:
  /// **'Stress out of ten. {days} days answered, averaging {average}.'**
  String insightsStressChartSummary(int days, String average);

  /// No description provided for @insightsShareEmpty.
  ///
  /// In en, this message translates to:
  /// **'No check-ins in this stretch yet.'**
  String get insightsShareEmpty;

  /// No description provided for @insightsSharePart.
  ///
  /// In en, this message translates to:
  /// **'{mood} {percent} percent'**
  String insightsSharePart(String mood, int percent);

  /// No description provided for @insightsCalendarSummary.
  ///
  /// In en, this message translates to:
  /// **'A calendar of the last {total} days. {days} of them have a check-in.'**
  String insightsCalendarSummary(int days, int total);

  /// No description provided for @insightsAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About these numbers'**
  String get insightsAboutTitle;

  /// No description provided for @insightsAboutScale.
  ///
  /// In en, this message translates to:
  /// **'The one-to-five mood scale is only a way of drawing the chart: stressed is 1 and great is 5. It is not a score for your day, and a 2 is not a failure.'**
  String get insightsAboutScale;

  /// No description provided for @insightsAboutPatterns.
  ///
  /// In en, this message translates to:
  /// **'A pattern is only shown once there are at least fourteen days with a check-in, at least five days on each side of the comparison, and a clear enough difference. Even then it says \"tend to\" — it cannot tell you what caused what.'**
  String get insightsAboutPatterns;

  /// No description provided for @insightsAboutOnDevice.
  ///
  /// In en, this message translates to:
  /// **'All of this is worked out on your phone from your own check-ins. None of it is sent anywhere.'**
  String get insightsAboutOnDevice;

  /// No description provided for @calmTitle.
  ///
  /// In en, this message translates to:
  /// **'Calm Corner'**
  String get calmTitle;

  /// No description provided for @calmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Short things that help, all of them available with no signal.'**
  String get calmSubtitle;

  /// No description provided for @calmOffline.
  ///
  /// In en, this message translates to:
  /// **'These all work offline. Nothing you do here is sent anywhere.'**
  String get calmOffline;

  /// No description provided for @calmMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String calmMinutes(int minutes);

  /// No description provided for @calmLongerExhale.
  ///
  /// In en, this message translates to:
  /// **'Longer exhale'**
  String get calmLongerExhale;

  /// No description provided for @calmLongerExhaleBody.
  ///
  /// In en, this message translates to:
  /// **'In for four, out for six. The easier of the two — reach for this one when your breathing is already tight.'**
  String get calmLongerExhaleBody;

  /// No description provided for @calmBoxBreathing.
  ///
  /// In en, this message translates to:
  /// **'Box breathing'**
  String get calmBoxBreathing;

  /// No description provided for @calmBoxBreathingBody.
  ///
  /// In en, this message translates to:
  /// **'In for four, hold four, out for four, hold four. Steadying when your head is racing.'**
  String get calmBoxBreathingBody;

  /// No description provided for @calmGrounding.
  ///
  /// In en, this message translates to:
  /// **'Five senses'**
  String get calmGrounding;

  /// No description provided for @calmGroundingBody.
  ///
  /// In en, this message translates to:
  /// **'Five things you can see, four you can feel, three you can hear, two you can smell, one you can taste.'**
  String get calmGroundingBody;

  /// Spec section 7.7 requires this note. It is shown before the exercise starts, not after.
  ///
  /// In en, this message translates to:
  /// **'Stop if you feel dizzy. Breathing exercises can make some people light-headed, and there is nothing wrong with stopping.'**
  String get calmDizzyNote;

  /// No description provided for @calmStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get calmStart;

  /// No description provided for @calmPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get calmPause;

  /// No description provided for @calmFinishNow.
  ///
  /// In en, this message translates to:
  /// **'Finish here'**
  String get calmFinishNow;

  /// No description provided for @calmAgain.
  ///
  /// In en, this message translates to:
  /// **'Go again'**
  String get calmAgain;

  /// No description provided for @calmBreatheIn.
  ///
  /// In en, this message translates to:
  /// **'Breathe in'**
  String get calmBreatheIn;

  /// No description provided for @calmBreatheOut.
  ///
  /// In en, this message translates to:
  /// **'Breathe out'**
  String get calmBreatheOut;

  /// No description provided for @calmHold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get calmHold;

  /// No description provided for @calmDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get calmDone;

  /// No description provided for @calmRoundOf.
  ///
  /// In en, this message translates to:
  /// **'Round {current} of {total}'**
  String calmRoundOf(int current, int total);

  /// No description provided for @calmRoundsDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One round} other{{count} rounds}}'**
  String calmRoundsDone(int count);

  /// No description provided for @calmHaptics.
  ///
  /// In en, this message translates to:
  /// **'Buzz at each change'**
  String get calmHaptics;

  /// No description provided for @calmDidThatHelp.
  ///
  /// In en, this message translates to:
  /// **'Did that help?'**
  String get calmDidThatHelp;

  /// No description provided for @calmHelpedYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get calmHelpedYes;

  /// No description provided for @calmHelpedABit.
  ///
  /// In en, this message translates to:
  /// **'A bit'**
  String get calmHelpedABit;

  /// No description provided for @calmHelpedNo.
  ///
  /// In en, this message translates to:
  /// **'Not really'**
  String get calmHelpedNo;

  /// No description provided for @calmThanks.
  ///
  /// In en, this message translates to:
  /// **'Noted, thank you.'**
  String get calmThanks;

  /// No description provided for @calmGroundingStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String calmGroundingStepOf(int current, int total);

  /// No description provided for @calmGroundingSee.
  ///
  /// In en, this message translates to:
  /// **'{count} things you can see'**
  String calmGroundingSee(int count);

  /// No description provided for @calmGroundingSeeBody.
  ///
  /// In en, this message translates to:
  /// **'Look around and name them to yourself. Ordinary things count — a door handle, a crack in the paint.'**
  String get calmGroundingSeeBody;

  /// No description provided for @calmGroundingFeel.
  ///
  /// In en, this message translates to:
  /// **'{count} things you can feel'**
  String calmGroundingFeel(int count);

  /// No description provided for @calmGroundingFeelBody.
  ///
  /// In en, this message translates to:
  /// **'Your feet on the floor, the chair, the fabric of your sleeve, the air on your hands.'**
  String get calmGroundingFeelBody;

  /// No description provided for @calmGroundingHear.
  ///
  /// In en, this message translates to:
  /// **'{count} things you can hear'**
  String calmGroundingHear(int count);

  /// No description provided for @calmGroundingHearBody.
  ///
  /// In en, this message translates to:
  /// **'Listen past the obvious one. A fan, traffic, someone else\'s footsteps.'**
  String get calmGroundingHearBody;

  /// No description provided for @calmGroundingSmell.
  ///
  /// In en, this message translates to:
  /// **'{count} things you can smell'**
  String calmGroundingSmell(int count);

  /// No description provided for @calmGroundingSmellBody.
  ///
  /// In en, this message translates to:
  /// **'If you can\'t find any, that\'s fine — just take two slow breaths through your nose instead.'**
  String get calmGroundingSmellBody;

  /// No description provided for @calmGroundingTaste.
  ///
  /// In en, this message translates to:
  /// **'{count} thing you can taste'**
  String calmGroundingTaste(int count);

  /// No description provided for @calmGroundingTasteBody.
  ///
  /// In en, this message translates to:
  /// **'Tea, toothpaste, or just the inside of your own mouth. It does not have to be interesting.'**
  String get calmGroundingTasteBody;

  /// No description provided for @calmGroundingNoTyping.
  ///
  /// In en, this message translates to:
  /// **'Nothing to type and nothing saved. Say them in your head and move on.'**
  String get calmGroundingNoTyping;

  /// No description provided for @calmGroundingFinish.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get calmGroundingFinish;

  /// No description provided for @calmGroundingDone.
  ///
  /// In en, this message translates to:
  /// **'You\'re back in the room'**
  String get calmGroundingDone;

  /// No description provided for @calmGroundingDoneBody.
  ///
  /// In en, this message translates to:
  /// **'That is the whole exercise. You can do it again any time, and nobody has to know you did.'**
  String get calmGroundingDoneBody;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get settingsProfile;

  /// No description provided for @settingsNickname.
  ///
  /// In en, this message translates to:
  /// **'What should I call you?'**
  String get settingsNickname;

  /// No description provided for @settingsNicknameNote.
  ///
  /// In en, this message translates to:
  /// **'Optional. Leave it empty and the app just won\'t use a name.'**
  String get settingsNicknameNote;

  /// No description provided for @settingsSemesterEnd.
  ///
  /// In en, this message translates to:
  /// **'Semester ends'**
  String get settingsSemesterEnd;

  /// No description provided for @settingsNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsNotSet;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Look and feel'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsFollowPhone.
  ///
  /// In en, this message translates to:
  /// **'Follow my phone'**
  String get settingsFollowPhone;

  /// No description provided for @settingsAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsAppLanguage;

  /// No description provided for @settingsChatLanguage.
  ///
  /// In en, this message translates to:
  /// **'What Buddy replies in'**
  String get settingsChatLanguage;

  /// No description provided for @settingsChatLanguageNote.
  ///
  /// In en, this message translates to:
  /// **'Separate from the app language, so you can have an English app and Roman Urdu replies.'**
  String get settingsChatLanguageNote;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageUrdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get settingsLanguageUrdu;

  /// No description provided for @settingsLanguageRomanUrdu.
  ///
  /// In en, this message translates to:
  /// **'Roman Urdu'**
  String get settingsLanguageRomanUrdu;

  /// No description provided for @settingsReducedMotion.
  ///
  /// In en, this message translates to:
  /// **'Hold still'**
  String get settingsReducedMotion;

  /// No description provided for @settingsReducedMotionNote.
  ///
  /// In en, this message translates to:
  /// **'Stops Buddy breathing and the screens sliding. Your phone\'s own setting turns this on too.'**
  String get settingsReducedMotionNote;

  /// No description provided for @settingsSafety.
  ///
  /// In en, this message translates to:
  /// **'If things get hard'**
  String get settingsSafety;

  /// No description provided for @settingsTrustedContact.
  ///
  /// In en, this message translates to:
  /// **'Trusted contact'**
  String get settingsTrustedContact;

  /// No description provided for @settingsTrustedContactNote.
  ///
  /// In en, this message translates to:
  /// **'One person, kept on this phone only'**
  String get settingsTrustedContactNote;

  /// No description provided for @settingsSupportNote.
  ///
  /// In en, this message translates to:
  /// **'Helplines and campus contacts'**
  String get settingsSupportNote;

  /// No description provided for @settingsAiAndPrivacy.
  ///
  /// In en, this message translates to:
  /// **'AI and privacy'**
  String get settingsAiAndPrivacy;

  /// No description provided for @settingsAiConsent.
  ///
  /// In en, this message translates to:
  /// **'Let Buddy reply with AI'**
  String get settingsAiConsent;

  /// No description provided for @settingsAiConsentNote.
  ///
  /// In en, this message translates to:
  /// **'Turn this off and nothing is ever sent to the server. The rest of the app still works.'**
  String get settingsAiConsentNote;

  /// No description provided for @settingsRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get settingsRecoveryCode;

  /// No description provided for @settingsRecoveryCodeNote.
  ///
  /// In en, this message translates to:
  /// **'Shown again after your phone unlocks'**
  String get settingsRecoveryCodeNote;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'What\'s stored where'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'The honest version, not a policy'**
  String get settingsPrivacyNote;

  /// No description provided for @settingsYourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsYourData;

  /// No description provided for @settingsYourDataNote.
  ///
  /// In en, this message translates to:
  /// **'Export it, or delete it'**
  String get settingsYourDataNote;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsAboutAndLicences.
  ///
  /// In en, this message translates to:
  /// **'About and licences'**
  String get settingsAboutAndLicences;

  /// No description provided for @settingsAboutNote.
  ///
  /// In en, this message translates to:
  /// **'What this is, and what it is built on'**
  String get settingsAboutNote;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @dataExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get dataExportTitle;

  /// No description provided for @dataExportBody.
  ///
  /// In en, this message translates to:
  /// **'A JSON file, made on this phone, with everything readable — your check-ins, your journal, your letters, your exams, your messages and your burnout results.'**
  String get dataExportBody;

  /// Spec section 11 requires this warning.
  ///
  /// In en, this message translates to:
  /// **'The file is not encrypted. Anything that can read your files can read it. Delete it when you are done with it.'**
  String get dataExportWarning;

  /// No description provided for @dataExportAction.
  ///
  /// In en, this message translates to:
  /// **'Make the file'**
  String get dataExportAction;

  /// No description provided for @dataExporting.
  ///
  /// In en, this message translates to:
  /// **'Making it…'**
  String get dataExporting;

  /// No description provided for @dataExportDone.
  ///
  /// In en, this message translates to:
  /// **'Saved as {name}'**
  String dataExportDone(String name);

  /// No description provided for @dataExportShare.
  ///
  /// In en, this message translates to:
  /// **'Send it somewhere'**
  String get dataExportShare;

  /// No description provided for @dataDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get dataDeleteTitle;

  /// No description provided for @dataDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Both of these walk through every collection and then your encryption key. Neither can be undone, and neither tells your university anything, because there was never a way to.'**
  String get dataDeleteBody;

  /// No description provided for @dataDeletePassword.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get dataDeletePassword;

  /// No description provided for @dataDeletePasswordNote.
  ///
  /// In en, this message translates to:
  /// **'Asked for because deleting is permanent, and because someone holding your unlocked phone should not be able to do it.'**
  String get dataDeletePasswordNote;

  /// No description provided for @dataDeleteDataOnly.
  ///
  /// In en, this message translates to:
  /// **'Delete my data, keep my account'**
  String get dataDeleteDataOnly;

  /// No description provided for @dataDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account and everything in it'**
  String get dataDeleteAccount;

  /// No description provided for @dataDeleteDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Every check-in, journal entry, message and burnout result goes, along with your encryption key. Your sign-in stays, and the app will set up a new key next time you use it. Anything written before today will not open again.'**
  String get dataDeleteDataConfirm;

  /// No description provided for @dataDeleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Everything above, and then the account itself. You will not be able to sign in with this email again.'**
  String get dataDeleteAccountConfirm;

  /// No description provided for @dataDeleteGoAhead.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get dataDeleteGoAhead;

  /// No description provided for @dataDeleteStep.
  ///
  /// In en, this message translates to:
  /// **'Deleting {step}…'**
  String dataDeleteStep(String step);

  /// No description provided for @dataDeleteFinished.
  ///
  /// In en, this message translates to:
  /// **'All done.'**
  String get dataDeleteFinished;

  /// No description provided for @dataDeleteResumable.
  ///
  /// In en, this message translates to:
  /// **'What was already deleted is gone for good. Nothing is in a half state — press the same button again and it picks up from where it stopped.'**
  String get dataDeleteResumable;

  /// No description provided for @dataStepCheckIns.
  ///
  /// In en, this message translates to:
  /// **'your check-ins'**
  String get dataStepCheckIns;

  /// No description provided for @dataStepJournal.
  ///
  /// In en, this message translates to:
  /// **'your journal'**
  String get dataStepJournal;

  /// No description provided for @dataStepChat.
  ///
  /// In en, this message translates to:
  /// **'your messages'**
  String get dataStepChat;

  /// No description provided for @dataStepBurnout.
  ///
  /// In en, this message translates to:
  /// **'your burnout results'**
  String get dataStepBurnout;

  /// No description provided for @dataStepExercises.
  ///
  /// In en, this message translates to:
  /// **'your breathing records'**
  String get dataStepExercises;

  /// No description provided for @dataStepProfile.
  ///
  /// In en, this message translates to:
  /// **'your profile'**
  String get dataStepProfile;

  /// No description provided for @dataStepLocal.
  ///
  /// In en, this message translates to:
  /// **'what was kept on this phone'**
  String get dataStepLocal;

  /// No description provided for @dataStepKey.
  ///
  /// In en, this message translates to:
  /// **'your encryption key'**
  String get dataStepKey;

  /// No description provided for @dataStepAccount.
  ///
  /// In en, this message translates to:
  /// **'your account'**
  String get dataStepAccount;

  /// No description provided for @privacyHeadline.
  ///
  /// In en, this message translates to:
  /// **'What\'s stored where'**
  String get privacyHeadline;

  /// No description provided for @privacyIntro.
  ///
  /// In en, this message translates to:
  /// **'Written to match the code, not to sound reassuring. If a line here is wrong, it is a bug.'**
  String get privacyIntro;

  /// No description provided for @privacyRowEncryptedWhat.
  ///
  /// In en, this message translates to:
  /// **'Encrypted before it leaves this phone'**
  String get privacyRowEncryptedWhat;

  /// No description provided for @privacyRowEncryptedWhere.
  ///
  /// In en, this message translates to:
  /// **'Your journal, your letters to yourself, your mood notes, your messages to Buddy, your burnout answers and scores, and any tag you typed yourself. The server holds these as unreadable blocks. Nobody running this app can read them, and neither can we.'**
  String get privacyRowEncryptedWhere;

  /// No description provided for @privacyRowClearWhat.
  ///
  /// In en, this message translates to:
  /// **'Stored readable on the server'**
  String get privacyRowClearWhat;

  /// No description provided for @privacyRowClearWhere.
  ///
  /// In en, this message translates to:
  /// **'Your mood taps, your stress and sleep answers, the preset tags you chose, the calm exercises you finished, the names and dates of exams you added, when a letter should open, and the dates. Whoever runs this project\'s database can read these. That is why the journal is separate.'**
  String get privacyRowClearWhere;

  /// No description provided for @privacyRowPhoneOnlyWhat.
  ///
  /// In en, this message translates to:
  /// **'Never leaves this phone'**
  String get privacyRowPhoneOnlyWhat;

  /// No description provided for @privacyRowPhoneOnlyWhere.
  ///
  /// In en, this message translates to:
  /// **'Your encryption key, your recovery code, your trusted contact, and a half-finished burnout check.'**
  String get privacyRowPhoneOnlyWhere;

  /// No description provided for @privacyRowWorkerWhat.
  ///
  /// In en, this message translates to:
  /// **'Sent to the AI server, only when you chat'**
  String get privacyRowWorkerWhat;

  /// No description provided for @privacyRowWorkerWhere.
  ///
  /// In en, this message translates to:
  /// **'Your message, and five things about the moment: your mood, your stress, how many days until an exam, the hour where you are, and which language to reply in. Not your name, not your email, not your journal, not your burnout scores.'**
  String get privacyRowWorkerWhere;

  /// No description provided for @privacyNeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Never stored at all'**
  String get privacyNeverTitle;

  /// No description provided for @privacyNeverAge.
  ///
  /// In en, this message translates to:
  /// **'Your date of birth or your age. Only that you confirmed you are old enough.'**
  String get privacyNeverAge;

  /// No description provided for @privacyNeverUniversity.
  ///
  /// In en, this message translates to:
  /// **'Anything your university can see. There is no such view and no such export.'**
  String get privacyNeverUniversity;

  /// No description provided for @privacyNeverAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Anything from an analytics, advertising or crash-reporting company. There are none in this app.'**
  String get privacyNeverAnalytics;

  /// No description provided for @privacyNeverKey.
  ///
  /// In en, this message translates to:
  /// **'Your encryption key, on any server. Lose the recovery code and even we cannot get your journal back.'**
  String get privacyNeverKey;

  /// No description provided for @recoveryHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your recovery code'**
  String get recoveryHeadline;

  /// No description provided for @recoveryBody.
  ///
  /// In en, this message translates to:
  /// **'This is the only way to open your journal, notes and messages on another phone, or after reinstalling. It is not stored on any server.'**
  String get recoveryBody;

  /// No description provided for @recoveryShow.
  ///
  /// In en, this message translates to:
  /// **'Show it to me'**
  String get recoveryShow;

  /// No description provided for @recoveryChecking.
  ///
  /// In en, this message translates to:
  /// **'Asking your phone…'**
  String get recoveryChecking;

  /// No description provided for @recoveryUnlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock to see your recovery code'**
  String get recoveryUnlockReason;

  /// No description provided for @recoveryUnlockFailed.
  ///
  /// In en, this message translates to:
  /// **'Your phone didn\'t confirm it was you, so the code hasn\'t been shown. You can try again.'**
  String get recoveryUnlockFailed;

  /// No description provided for @recoveryNoDeviceLock.
  ///
  /// In en, this message translates to:
  /// **'Your phone has no lock set up, so it couldn\'t be asked. The code is below anyway — setting a screen lock would protect it.'**
  String get recoveryNoDeviceLock;

  /// No description provided for @recoveryNoCode.
  ///
  /// In en, this message translates to:
  /// **'There is no key on this phone yet, so there is no code to show.'**
  String get recoveryNoCode;

  /// No description provided for @recoveryKeepItSafe.
  ///
  /// In en, this message translates to:
  /// **'Write it down somewhere that is not this phone. Nobody can give it to you again if both the phone and the note are gone.'**
  String get recoveryKeepItSafe;

  /// No description provided for @aboutAppName.
  ///
  /// In en, this message translates to:
  /// **'MindBuddy'**
  String get aboutAppName;

  /// No description provided for @aboutWhatItIs.
  ///
  /// In en, this message translates to:
  /// **'A ten-second check-in, a private journal, a burnout screening, and a companion to talk to. Built as a university project.'**
  String get aboutWhatItIs;

  /// No description provided for @aboutNotMedical.
  ///
  /// In en, this message translates to:
  /// **'This is not a medical device and it does not diagnose anything. In a crisis, a real person is the right thing — the Support screen has the numbers.'**
  String get aboutNotMedical;

  /// No description provided for @aboutQuestionnaire.
  ///
  /// In en, this message translates to:
  /// **'The burnout questionnaire'**
  String get aboutQuestionnaire;

  /// No description provided for @aboutQuestionnaireUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The questionnaire file could not be read.'**
  String get aboutQuestionnaireUnavailable;

  /// No description provided for @aboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Built on'**
  String get aboutLicences;

  /// No description provided for @aboutLicencesBody.
  ///
  /// In en, this message translates to:
  /// **'Flutter and a handful of open-source packages. Their licences are listed in full below.'**
  String get aboutLicencesBody;

  /// No description provided for @aboutOpenLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutOpenLicences;

  /// No description provided for @gardenTitle.
  ///
  /// In en, this message translates to:
  /// **'Your garden'**
  String get gardenTitle;

  /// No description provided for @gardenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every day you check in grows one plant. They stay, whatever happens next.'**
  String get gardenSubtitle;

  /// No description provided for @gardenErrorHeadline.
  ///
  /// In en, this message translates to:
  /// **'The garden didn\'t load'**
  String get gardenErrorHeadline;

  /// No description provided for @gardenErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Your plants are safe. Try again in a moment.'**
  String get gardenErrorBody;

  /// No description provided for @gardenEmptyHeadline.
  ///
  /// In en, this message translates to:
  /// **'Bare soil, for now'**
  String get gardenEmptyHeadline;

  /// No description provided for @gardenEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your first check-in plants the first one.'**
  String get gardenEmptyBody;

  /// No description provided for @gardenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One plant} other{{count} plants}}'**
  String gardenCount(int count);

  /// No description provided for @gardenHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a plant to see its day. The shape shows the mood.'**
  String get gardenHint;

  /// No description provided for @gardenSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring {year}'**
  String gardenSpring(String year);

  /// No description provided for @gardenSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer {year}'**
  String gardenSummer(String year);

  /// No description provided for @gardenAutumn.
  ///
  /// In en, this message translates to:
  /// **'Autumn {year}'**
  String gardenAutumn(String year);

  /// No description provided for @gardenStress.
  ///
  /// In en, this message translates to:
  /// **'Stress {level} of 5'**
  String gardenStress(int level);

  /// No description provided for @gardenSleep.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours of sleep'**
  String gardenSleep(String hours);

  /// No description provided for @gardenNewPlant.
  ///
  /// In en, this message translates to:
  /// **'Something new is growing in your garden.'**
  String get gardenNewPlant;

  /// No description provided for @gardenSee.
  ///
  /// In en, this message translates to:
  /// **'See it'**
  String get gardenSee;

  /// No description provided for @wrappedTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood Wrapped'**
  String get wrappedTitle;

  /// No description provided for @wrappedNotReadyHeadline.
  ///
  /// In en, this message translates to:
  /// **'Not enough days yet'**
  String get wrappedNotReadyHeadline;

  /// No description provided for @wrappedNotReadyBody.
  ///
  /// In en, this message translates to:
  /// **'A month gets a recap once it is over and has at least eight check-ins in it.'**
  String get wrappedNotReadyBody;

  /// No description provided for @wrappedChoose.
  ///
  /// In en, this message translates to:
  /// **'What goes on the card'**
  String get wrappedChoose;

  /// No description provided for @wrappedNeverIncluded.
  ///
  /// In en, this message translates to:
  /// **'Your notes, journal, tags, stress and burnout results are never on this card.'**
  String get wrappedNeverIncluded;

  /// No description provided for @wrappedShareFailed.
  ///
  /// In en, this message translates to:
  /// **'The picture couldn\'t be made. Try again.'**
  String get wrappedShareFailed;

  /// No description provided for @wrappedMaking.
  ///
  /// In en, this message translates to:
  /// **'Making the picture…'**
  String get wrappedMaking;

  /// No description provided for @wrappedShare.
  ///
  /// In en, this message translates to:
  /// **'Share this card'**
  String get wrappedShare;

  /// No description provided for @wrappedFactDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get wrappedFactDays;

  /// No description provided for @wrappedFactMood.
  ///
  /// In en, this message translates to:
  /// **'Most common mood'**
  String get wrappedFactMood;

  /// No description provided for @wrappedFactWeekday.
  ///
  /// In en, this message translates to:
  /// **'Lightest weekday'**
  String get wrappedFactWeekday;

  /// No description provided for @wrappedFactSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get wrappedFactSleep;

  /// No description provided for @wrappedFactGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get wrappedFactGarden;

  /// No description provided for @wrappedMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {month}'**
  String wrappedMonthTitle(String month);

  /// No description provided for @wrappedHardMonth.
  ///
  /// In en, this message translates to:
  /// **'That was a heavy month, and you came back to it anyway.'**
  String get wrappedHardMonth;

  /// No description provided for @wrappedGoodMonth.
  ///
  /// In en, this message translates to:
  /// **'Here is how it went.'**
  String get wrappedGoodMonth;

  /// No description provided for @wrappedDaysLine.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day you checked in} other{days you checked in}}'**
  String wrappedDaysLine(int count);

  /// No description provided for @wrappedMoodLine.
  ///
  /// In en, this message translates to:
  /// **'the mood you tapped most'**
  String get wrappedMoodLine;

  /// No description provided for @wrappedWeekdayLine.
  ///
  /// In en, this message translates to:
  /// **'tended to be your lightest day'**
  String get wrappedWeekdayLine;

  /// No description provided for @wrappedHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String wrappedHours(String hours);

  /// No description provided for @wrappedSleepLine.
  ///
  /// In en, this message translates to:
  /// **'of sleep on an average night'**
  String get wrappedSleepLine;

  /// No description provided for @wrappedFooter.
  ///
  /// In en, this message translates to:
  /// **'Made with MindBuddy'**
  String get wrappedFooter;

  /// No description provided for @wrappedReady.
  ///
  /// In en, this message translates to:
  /// **'Your month in one card.'**
  String get wrappedReady;

  /// No description provided for @lettersTitle.
  ///
  /// In en, this message translates to:
  /// **'Letters to future you'**
  String get lettersTitle;

  /// No description provided for @lettersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write to yourself on a good day. It comes back on a hard one, or on a date you pick.'**
  String get lettersSubtitle;

  /// No description provided for @lettersWrite.
  ///
  /// In en, this message translates to:
  /// **'Write a letter'**
  String get lettersWrite;

  /// No description provided for @lettersErrorHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your letters didn\'t load'**
  String get lettersErrorHeadline;

  /// No description provided for @lettersErrorBody.
  ///
  /// In en, this message translates to:
  /// **'They are still there. Try again in a moment.'**
  String get lettersErrorBody;

  /// No description provided for @lettersEmptyHeadline.
  ///
  /// In en, this message translates to:
  /// **'No letters yet'**
  String get lettersEmptyHeadline;

  /// No description provided for @lettersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'What would you want to hear on a bad day? Start there.'**
  String get lettersEmptyBody;

  /// No description provided for @lettersOpenedOn.
  ///
  /// In en, this message translates to:
  /// **'Opened {date}'**
  String lettersOpenedOn(String date);

  /// No description provided for @lettersReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to open'**
  String get lettersReady;

  /// No description provided for @lettersForHardDay.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a hard day'**
  String get lettersForHardDay;

  /// No description provided for @lettersOpensOn.
  ///
  /// In en, this message translates to:
  /// **'Opens {date}'**
  String lettersOpensOn(String date);

  /// No description provided for @lettersSealed.
  ///
  /// In en, this message translates to:
  /// **'Sealed'**
  String get lettersSealed;

  /// No description provided for @lettersOne.
  ///
  /// In en, this message translates to:
  /// **'A letter from you'**
  String get lettersOne;

  /// No description provided for @lettersWrittenOn.
  ///
  /// In en, this message translates to:
  /// **'Written {date}'**
  String lettersWrittenOn(String date);

  /// No description provided for @lettersEarlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Open it early?'**
  String get lettersEarlyTitle;

  /// No description provided for @lettersEarlyBody.
  ///
  /// In en, this message translates to:
  /// **'It isn\'t time yet, but it is your letter. You can open it whenever you like.'**
  String get lettersEarlyBody;

  /// No description provided for @lettersKeepSealed.
  ///
  /// In en, this message translates to:
  /// **'Keep it sealed'**
  String get lettersKeepSealed;

  /// No description provided for @lettersOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open it now'**
  String get lettersOpenNow;

  /// No description provided for @lettersDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete letter'**
  String get lettersDelete;

  /// No description provided for @lettersDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this letter?'**
  String get lettersDeleteTitle;

  /// No description provided for @lettersDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It can\'t be brought back.'**
  String get lettersDeleteBody;

  /// No description provided for @lettersWriteTitle.
  ///
  /// In en, this message translates to:
  /// **'Dear future me'**
  String get lettersWriteTitle;

  /// No description provided for @lettersWriteBody.
  ///
  /// In en, this message translates to:
  /// **'A few lines are enough. Tell yourself what helps, or what you got through before.'**
  String get lettersWriteBody;

  /// No description provided for @lettersHint.
  ///
  /// In en, this message translates to:
  /// **'If you\'re reading this on a rough day…'**
  String get lettersHint;

  /// No description provided for @lettersWhen.
  ///
  /// In en, this message translates to:
  /// **'When should it come back?'**
  String get lettersWhen;

  /// No description provided for @lettersRuleHardDay.
  ///
  /// In en, this message translates to:
  /// **'On a hard day'**
  String get lettersRuleHardDay;

  /// No description provided for @lettersRuleDate.
  ///
  /// In en, this message translates to:
  /// **'On a date'**
  String get lettersRuleDate;

  /// No description provided for @lettersRuleHardDayNote.
  ///
  /// In en, this message translates to:
  /// **'You will be offered it the next time you check in as low, stressed or drained.'**
  String get lettersRuleHardDayNote;

  /// No description provided for @lettersRuleDateNote.
  ///
  /// In en, this message translates to:
  /// **'It will be waiting on Home that day.'**
  String get lettersRuleDateNote;

  /// No description provided for @lettersSeal.
  ///
  /// In en, this message translates to:
  /// **'Seal it'**
  String get lettersSeal;

  /// No description provided for @lettersDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get lettersDiscardTitle;

  /// No description provided for @lettersKeepWriting.
  ///
  /// In en, this message translates to:
  /// **'Keep writing'**
  String get lettersKeepWriting;

  /// No description provided for @lettersDiscard.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get lettersDiscard;

  /// No description provided for @lettersHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'A letter from you is ready'**
  String get lettersHomeTitle;

  /// No description provided for @lettersHomeBody.
  ///
  /// In en, this message translates to:
  /// **'You wrote this for a day like today.'**
  String get lettersHomeBody;

  /// No description provided for @examTypeExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get examTypeExam;

  /// No description provided for @examTypeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get examTypeQuiz;

  /// No description provided for @examTypeAssignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get examTypeAssignment;

  /// No description provided for @examTypeProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get examTypeProject;

  /// No description provided for @examTypePresentation.
  ///
  /// In en, this message translates to:
  /// **'Presentation'**
  String get examTypePresentation;

  /// No description provided for @examTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam Mode'**
  String get examTitle;

  /// No description provided for @examSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add what is coming up. The week before, MindBuddy keeps things short and helps you plan your breaks.'**
  String get examSubtitle;

  /// No description provided for @examReset.
  ///
  /// In en, this message translates to:
  /// **'60-second reset'**
  String get examReset;

  /// No description provided for @examErrorHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your exams didn\'t load'**
  String get examErrorHeadline;

  /// No description provided for @examErrorBody.
  ///
  /// In en, this message translates to:
  /// **'They are still saved. Try again in a moment.'**
  String get examErrorBody;

  /// No description provided for @examEmptyHeadline.
  ///
  /// In en, this message translates to:
  /// **'Nothing coming up'**
  String get examEmptyHeadline;

  /// No description provided for @examEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add an exam, quiz or deadline and it will count down here.'**
  String get examEmptyBody;

  /// No description provided for @examComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get examComingUp;

  /// No description provided for @examAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an exam or deadline'**
  String get examAdd;

  /// No description provided for @examBehindYou.
  ///
  /// In en, this message translates to:
  /// **'Behind you'**
  String get examBehindYou;

  /// No description provided for @examModeOn.
  ///
  /// In en, this message translates to:
  /// **'Exam Mode is on'**
  String get examModeOn;

  /// No description provided for @examModeOff.
  ///
  /// In en, this message translates to:
  /// **'Exam Mode is off'**
  String get examModeOff;

  /// No description provided for @examModeOnBody.
  ///
  /// In en, this message translates to:
  /// **'Buddy knows an exam is near, but not which one.'**
  String get examModeOnBody;

  /// No description provided for @examModeOffBody.
  ///
  /// In en, this message translates to:
  /// **'It turns itself on seven days before an exam, and off again after the last one.'**
  String get examModeOffBody;

  /// No description provided for @examFinished.
  ///
  /// In en, this message translates to:
  /// **'{title} is behind you'**
  String examFinished(String title);

  /// No description provided for @examHowFeel.
  ///
  /// In en, this message translates to:
  /// **'How did it feel?'**
  String get examHowFeel;

  /// No description provided for @examWriteAboutIt.
  ///
  /// In en, this message translates to:
  /// **'Write about it'**
  String get examWriteAboutIt;

  /// No description provided for @examTellBuddy.
  ///
  /// In en, this message translates to:
  /// **'Tell Buddy'**
  String get examTellBuddy;

  /// No description provided for @examPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'A plan for today'**
  String get examPlanTitle;

  /// No description provided for @examPlanRest.
  ///
  /// In en, this message translates to:
  /// **'It is late enough. Rest counts as preparation too.'**
  String get examPlanRest;

  /// No description provided for @examPlanStop.
  ///
  /// In en, this message translates to:
  /// **'Stop at {time}. Sleep helps you remember what you studied.'**
  String examPlanStop(String time);

  /// No description provided for @examPlanFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus, {minutes} min'**
  String examPlanFocus(int minutes);

  /// No description provided for @examPlanBreak.
  ///
  /// In en, this message translates to:
  /// **'Break, {minutes} min'**
  String examPlanBreak(int minutes);

  /// No description provided for @examPlanLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break, {minutes} min'**
  String examPlanLongBreak(int minutes);

  /// No description provided for @examInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Today} =1{Tomorrow} other{In {days} days}}'**
  String examInDays(int days);

  /// No description provided for @examEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get examEdit;

  /// No description provided for @examName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get examName;

  /// No description provided for @examNameHelp.
  ///
  /// In en, this message translates to:
  /// **'For example, Calculus. Exam names and dates are not encrypted, so keep it simple.'**
  String get examNameHelp;

  /// No description provided for @examDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get examDate;

  /// No description provided for @examTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get examTime;

  /// No description provided for @examDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get examDelete;

  /// No description provided for @examCardAdd.
  ///
  /// In en, this message translates to:
  /// **'Add your exams and get a countdown and a break plan.'**
  String get examCardAdd;

  /// No description provided for @examCardNext.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{{title} is today} =1{{title} is tomorrow} other{{title} in {days} days}}'**
  String examCardNext(int days, String title);

  /// No description provided for @examCardFar.
  ///
  /// In en, this message translates to:
  /// **'Plenty of time. Exam Mode starts a week before.'**
  String get examCardFar;

  /// No description provided for @focusTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus timer'**
  String get focusTitle;

  /// No description provided for @focusCard.
  ///
  /// In en, this message translates to:
  /// **'Work for a while, then stop on purpose. You choose both lengths.'**
  String get focusCard;

  /// No description provided for @focusNotifyFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Break is over'**
  String get focusNotifyFocusTitle;

  /// No description provided for @focusNotifyFocusBody.
  ///
  /// In en, this message translates to:
  /// **'Ready for another round when you are.'**
  String get focusNotifyFocusBody;

  /// No description provided for @focusNotifyRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for a break'**
  String get focusNotifyRestTitle;

  /// No description provided for @focusNotifyRestBody.
  ///
  /// In en, this message translates to:
  /// **'That round is done. Stand up for a minute.'**
  String get focusNotifyRestBody;

  /// No description provided for @focusRestDone.
  ///
  /// In en, this message translates to:
  /// **'Break done'**
  String get focusRestDone;

  /// No description provided for @focusRoundDone.
  ///
  /// In en, this message translates to:
  /// **'Round done'**
  String get focusRoundDone;

  /// No description provided for @focusRest.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get focusRest;

  /// No description provided for @focusFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focusFocus;

  /// No description provided for @focusMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{One minute left} other{{minutes} minutes left}}'**
  String focusMinutesLeft(int minutes);

  /// No description provided for @focusRounds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One round done} other{{count} rounds done}}'**
  String focusRounds(int count);

  /// No description provided for @focusResume.
  ///
  /// In en, this message translates to:
  /// **'Carry on'**
  String get focusResume;

  /// No description provided for @focusStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focusing'**
  String get focusStartFocus;

  /// No description provided for @focusStartRest.
  ///
  /// In en, this message translates to:
  /// **'Start the break'**
  String get focusStartRest;

  /// No description provided for @focusEnd.
  ///
  /// In en, this message translates to:
  /// **'Finish here'**
  String get focusEnd;

  /// No description provided for @focusLength.
  ///
  /// In en, this message translates to:
  /// **'Focus for'**
  String get focusLength;

  /// No description provided for @focusBreakLength.
  ///
  /// In en, this message translates to:
  /// **'Break for'**
  String get focusBreakLength;

  /// No description provided for @focusBackgroundNote.
  ///
  /// In en, this message translates to:
  /// **'You can lock your phone. If notifications are allowed, it will tell you when the time is up.'**
  String get focusBackgroundNote;

  /// No description provided for @focusLess.
  ///
  /// In en, this message translates to:
  /// **'Shorter'**
  String get focusLess;

  /// No description provided for @focusMore.
  ///
  /// In en, this message translates to:
  /// **'Longer'**
  String get focusMore;

  /// No description provided for @stretchTitle.
  ///
  /// In en, this message translates to:
  /// **'Desk stretch'**
  String get stretchTitle;

  /// No description provided for @stretchCard.
  ///
  /// In en, this message translates to:
  /// **'Eight gentle stretches for shoulders that have been studying. You stay in your chair.'**
  String get stretchCard;

  /// No description provided for @stretchSafety.
  ///
  /// In en, this message translates to:
  /// **'Move slowly and stop if anything hurts. Skip any step you like.'**
  String get stretchSafety;

  /// No description provided for @stretchDone.
  ///
  /// In en, this message translates to:
  /// **'All eight. Your shoulders say thanks.'**
  String get stretchDone;

  /// No description provided for @stretch1.
  ///
  /// In en, this message translates to:
  /// **'Neck tilt'**
  String get stretch1;

  /// No description provided for @stretch1Body.
  ///
  /// In en, this message translates to:
  /// **'Let one ear drop towards your shoulder. Halfway through, change sides.'**
  String get stretch1Body;

  /// No description provided for @stretch2.
  ///
  /// In en, this message translates to:
  /// **'Shoulder rolls'**
  String get stretch2;

  /// No description provided for @stretch2Body.
  ///
  /// In en, this message translates to:
  /// **'Lift your shoulders, roll them back, and let them fall. Keep going slowly.'**
  String get stretch2Body;

  /// No description provided for @stretch3.
  ///
  /// In en, this message translates to:
  /// **'Reach up'**
  String get stretch3;

  /// No description provided for @stretch3Body.
  ///
  /// In en, this message translates to:
  /// **'Link your fingers and stretch your hands towards the ceiling.'**
  String get stretch3Body;

  /// No description provided for @stretch4.
  ///
  /// In en, this message translates to:
  /// **'Side bend'**
  String get stretch4;

  /// No description provided for @stretch4Body.
  ///
  /// In en, this message translates to:
  /// **'One arm over your head, lean gently to the other side. Halfway through, change sides.'**
  String get stretch4Body;

  /// No description provided for @stretch5.
  ///
  /// In en, this message translates to:
  /// **'Seated twist'**
  String get stretch5;

  /// No description provided for @stretch5Body.
  ///
  /// In en, this message translates to:
  /// **'Hold the side of your chair and turn to look behind you. Halfway through, change sides.'**
  String get stretch5Body;

  /// No description provided for @stretch6.
  ///
  /// In en, this message translates to:
  /// **'Open your chest'**
  String get stretch6;

  /// No description provided for @stretch6Body.
  ///
  /// In en, this message translates to:
  /// **'Hands behind your head, elbows wide. Breathe in.'**
  String get stretch6Body;

  /// No description provided for @stretch7.
  ///
  /// In en, this message translates to:
  /// **'Wrists'**
  String get stretch7;

  /// No description provided for @stretch7Body.
  ///
  /// In en, this message translates to:
  /// **'Hold one arm out and gently draw the fingers back. Halfway through, change hands.'**
  String get stretch7Body;

  /// No description provided for @stretch8.
  ///
  /// In en, this message translates to:
  /// **'Fold forward'**
  String get stretch8;

  /// No description provided for @stretch8Body.
  ///
  /// In en, this message translates to:
  /// **'Let your chest and head hang towards your knees. Come up slowly.'**
  String get stretch8Body;

  /// No description provided for @windDownTitle.
  ///
  /// In en, this message translates to:
  /// **'Wind-down'**
  String get windDownTitle;

  /// No description provided for @windDownCard.
  ///
  /// In en, this message translates to:
  /// **'Three quiet minutes before sleep. Nothing to type.'**
  String get windDownCard;

  /// No description provided for @windDownDone.
  ///
  /// In en, this message translates to:
  /// **'That was the day. You can put the phone down now.'**
  String get windDownDone;

  /// No description provided for @wind1.
  ///
  /// In en, this message translates to:
  /// **'Dim the light'**
  String get wind1;

  /// No description provided for @wind1Body.
  ///
  /// In en, this message translates to:
  /// **'Turn off what you can. Turn your screen down.'**
  String get wind1Body;

  /// No description provided for @wind2.
  ///
  /// In en, this message translates to:
  /// **'Let your jaw go'**
  String get wind2;

  /// No description provided for @wind2Body.
  ///
  /// In en, this message translates to:
  /// **'Unclench your teeth. Let your tongue rest.'**
  String get wind2Body;

  /// No description provided for @wind3.
  ///
  /// In en, this message translates to:
  /// **'Drop your shoulders'**
  String get wind3;

  /// No description provided for @wind3Body.
  ///
  /// In en, this message translates to:
  /// **'Let them be heavy. Then your arms, then your hands.'**
  String get wind3Body;

  /// No description provided for @wind4.
  ///
  /// In en, this message translates to:
  /// **'Breathe out slowly'**
  String get wind4;

  /// No description provided for @wind4Body.
  ///
  /// In en, this message translates to:
  /// **'In through the nose, and a longer breath out. No counting.'**
  String get wind4Body;

  /// No description provided for @wind5.
  ///
  /// In en, this message translates to:
  /// **'Leave one thing for tomorrow'**
  String get wind5;

  /// No description provided for @wind5Body.
  ///
  /// In en, this message translates to:
  /// **'Pick the thought that is loudest. It can wait until morning.'**
  String get wind5Body;

  /// No description provided for @wind6.
  ///
  /// In en, this message translates to:
  /// **'One ordinary good thing'**
  String get wind6;

  /// No description provided for @wind6Body.
  ///
  /// In en, this message translates to:
  /// **'Something small from today. Tea counts.'**
  String get wind6Body;

  /// No description provided for @soundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calming sounds'**
  String get soundsTitle;

  /// No description provided for @soundsCard.
  ///
  /// In en, this message translates to:
  /// **'Rain, waves, a quiet night or a low hum, for studying or sleeping.'**
  String get soundsCard;

  /// No description provided for @soundsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'They keep playing when you leave this screen or lock your phone.'**
  String get soundsSubtitle;

  /// No description provided for @soundsFailed.
  ///
  /// In en, this message translates to:
  /// **'That sound wouldn\'t play. Try again.'**
  String get soundsFailed;

  /// No description provided for @soundRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get soundRain;

  /// No description provided for @soundWaves.
  ///
  /// In en, this message translates to:
  /// **'Waves'**
  String get soundWaves;

  /// No description provided for @soundNight.
  ///
  /// In en, this message translates to:
  /// **'Quiet night'**
  String get soundNight;

  /// No description provided for @soundBrown.
  ///
  /// In en, this message translates to:
  /// **'Low hum'**
  String get soundBrown;

  /// No description provided for @soundsVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get soundsVolume;

  /// No description provided for @soundsSleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Stop by itself'**
  String get soundsSleepTimer;

  /// No description provided for @soundsTimerOff.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get soundsTimerOff;

  /// No description provided for @soundsStopsAt.
  ///
  /// In en, this message translates to:
  /// **'Stops at {time}'**
  String soundsStopsAt(String time);

  /// No description provided for @soundsPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get soundsPlaying;

  /// No description provided for @soundsPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get soundsPlay;

  /// No description provided for @voiceStart.
  ///
  /// In en, this message translates to:
  /// **'Speak instead of typing'**
  String get voiceStart;

  /// No description provided for @voiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get voiceStop;

  /// No description provided for @voiceNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'The microphone isn\'t allowed. You can change that in your phone\'s settings.'**
  String get voiceNotAllowed;

  /// No description provided for @voiceUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t turn speech into text right now. Typing still works.'**
  String get voiceUnsupported;

  /// No description provided for @voiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you speak'**
  String get voiceTitle;

  /// No description provided for @voiceBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s own speech service turns your voice into text. That is Apple or Google, and they may process the sound on their servers. MindBuddy never records or keeps it. You can read and change the words before you send them.'**
  String get voiceBody;

  /// No description provided for @voiceAgree.
  ///
  /// In en, this message translates to:
  /// **'OK, use my voice'**
  String get voiceAgree;

  /// No description provided for @voiceKeepTyping.
  ///
  /// In en, this message translates to:
  /// **'Keep typing'**
  String get voiceKeepTyping;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersIntro.
  ///
  /// In en, this message translates to:
  /// **'A quiet nudge at a time you choose. Miss it and nothing happens.'**
  String get remindersIntro;

  /// No description provided for @remindersAll.
  ///
  /// In en, this message translates to:
  /// **'Allow reminders'**
  String get remindersAll;

  /// No description provided for @remindersAllNote.
  ///
  /// In en, this message translates to:
  /// **'Turn this off and every reminder stops.'**
  String get remindersAllNote;

  /// No description provided for @remindersDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get remindersDaily;

  /// No description provided for @remindersDailyNote.
  ///
  /// In en, this message translates to:
  /// **'Skipped on days you have already checked in.'**
  String get remindersDailyNote;

  /// No description provided for @remindersPickTime.
  ///
  /// In en, this message translates to:
  /// **'Choose the time'**
  String get remindersPickTime;

  /// No description provided for @remindersQuietHours.
  ///
  /// In en, this message translates to:
  /// **'MindBuddy stays quiet between 11pm and 8am, so this one will not arrive. Pick a time in the day.'**
  String get remindersQuietHours;

  /// No description provided for @remindersBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your phone is blocking MindBuddy\'s notifications.'**
  String get remindersBlocked;

  /// No description provided for @remindersOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get remindersOpenSettings;

  /// No description provided for @remindersAlso.
  ///
  /// In en, this message translates to:
  /// **'You may also hear about'**
  String get remindersAlso;

  /// No description provided for @remindersAlsoExams.
  ///
  /// In en, this message translates to:
  /// **'An exam you added, the evening before and that morning'**
  String get remindersAlsoExams;

  /// No description provided for @remindersAlsoLetters.
  ///
  /// In en, this message translates to:
  /// **'A letter whose date has come'**
  String get remindersAlsoLetters;

  /// No description provided for @remindersAlsoMonthly.
  ///
  /// In en, this message translates to:
  /// **'The monthly burnout check'**
  String get remindersAlsoMonthly;

  /// No description provided for @remindersAlsoWrapped.
  ///
  /// In en, this message translates to:
  /// **'A new monthly recap'**
  String get remindersAlsoWrapped;

  /// No description provided for @remindersRules.
  ///
  /// In en, this message translates to:
  /// **'Never more than two a day. Nothing between 11pm and 8am, except on the morning of an exam. What you write never appears on the lock screen.'**
  String get remindersRules;

  /// No description provided for @remindersAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Want a quiet nudge tomorrow?'**
  String get remindersAskTitle;

  /// No description provided for @remindersAskBody.
  ///
  /// In en, this message translates to:
  /// **'One a day, at 8pm unless you pick another time. You can turn it off whenever you like.'**
  String get remindersAskBody;

  /// No description provided for @remindersAskYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, remind me'**
  String get remindersAskYes;

  /// No description provided for @remindersAskNo.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get remindersAskNo;

  /// No description provided for @notificationCheckInBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to open MindBuddy.'**
  String get notificationCheckInBody;

  /// No description provided for @notificationMonthlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your monthly check is ready'**
  String get notificationMonthlyTitle;

  /// No description provided for @notificationMonthlyBody.
  ///
  /// In en, this message translates to:
  /// **'It takes about three minutes, whenever suits you.'**
  String get notificationMonthlyBody;

  /// No description provided for @notificationExamEveTitle.
  ///
  /// In en, this message translates to:
  /// **'Big day tomorrow'**
  String get notificationExamEveTitle;

  /// No description provided for @notificationExamEveBody.
  ///
  /// In en, this message translates to:
  /// **'Pack your bag, then get some sleep.'**
  String get notificationExamEveBody;

  /// No description provided for @notificationExamMorningTitle.
  ///
  /// In en, this message translates to:
  /// **'Good luck today'**
  String get notificationExamMorningTitle;

  /// No description provided for @notificationExamMorningBody.
  ///
  /// In en, this message translates to:
  /// **'Eat something, and leave a little early.'**
  String get notificationExamMorningBody;

  /// No description provided for @notificationLetterTitle.
  ///
  /// In en, this message translates to:
  /// **'Something is waiting for you'**
  String get notificationLetterTitle;

  /// No description provided for @notificationLetterBody.
  ///
  /// In en, this message translates to:
  /// **'You left it for today.'**
  String get notificationLetterBody;

  /// No description provided for @notificationWrappedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your month is ready'**
  String get notificationWrappedTitle;

  /// No description provided for @notificationWrappedBody.
  ///
  /// In en, this message translates to:
  /// **'One card, only for you.'**
  String get notificationWrappedBody;

  /// No description provided for @lateNightTitle.
  ///
  /// In en, this message translates to:
  /// **'Still awake?'**
  String get lateNightTitle;

  /// No description provided for @lateNightBody.
  ///
  /// In en, this message translates to:
  /// **'Three quiet minutes might help. No rush.'**
  String get lateNightBody;

  /// No description provided for @settingsLateNight.
  ///
  /// In en, this message translates to:
  /// **'Late-night mode'**
  String get settingsLateNight;

  /// No description provided for @settingsLateNightNote.
  ///
  /// In en, this message translates to:
  /// **'Dimmer and slower between midnight and 5am.'**
  String get settingsLateNightNote;

  /// No description provided for @settingsRoutine.
  ///
  /// In en, this message translates to:
  /// **'Your routine'**
  String get settingsRoutine;

  /// No description provided for @settingsRemindersNote.
  ///
  /// In en, this message translates to:
  /// **'When MindBuddy may nudge you'**
  String get settingsRemindersNote;

  /// No description provided for @settingsExamNote.
  ///
  /// In en, this message translates to:
  /// **'Exams, deadlines and break plans'**
  String get settingsExamNote;

  /// No description provided for @dataStepLetters.
  ///
  /// In en, this message translates to:
  /// **'Your letters'**
  String get dataStepLetters;

  /// No description provided for @dataStepExams.
  ///
  /// In en, this message translates to:
  /// **'Your exams'**
  String get dataStepExams;

  /// No description provided for @insightsPatternExamWorse.
  ///
  /// In en, this message translates to:
  /// **'The week before an exam tends to be heavier than your other days.'**
  String get insightsPatternExamWorse;

  /// No description provided for @insightsPatternExamBetter.
  ///
  /// In en, this message translates to:
  /// **'The week before an exam tends to be lighter than your other days.'**
  String get insightsPatternExamBetter;

  /// No description provided for @privacyRowVoiceWhat.
  ///
  /// In en, this message translates to:
  /// **'Voice typing, only if you use it'**
  String get privacyRowVoiceWhat;

  /// No description provided for @privacyRowVoiceWhere.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s speech service, run by Apple or Google, turns your voice into text and may process the sound on its own servers. MindBuddy never records or keeps the sound.'**
  String get privacyRowVoiceWhere;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
