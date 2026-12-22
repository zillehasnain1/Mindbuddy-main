// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'MindBuddy';

  @override
  String get tabHome => 'Home';

  @override
  String get tabJournal => 'Journal';

  @override
  String get tabBuddy => 'Buddy';

  @override
  String get tabInsights => 'Insights';

  @override
  String get tabCalm => 'Calm';

  @override
  String get moodGreat => 'Great';

  @override
  String get moodCalm => 'Calm';

  @override
  String get moodMeh => 'Meh';

  @override
  String get moodLow => 'Low';

  @override
  String get moodStressed => 'Stressed';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionClose => 'Close';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionGetHelp => 'Get help';

  @override
  String get errorOffline =>
      'You\'re offline. Your work is saved on this phone and will sync when you\'re back.';

  @override
  String get errorChatUnreachable =>
      'Couldn\'t reach MindBuddy. Your message is saved. Try again.';

  @override
  String get errorSomethingWentWrong =>
      'Something went wrong on our side. Nothing you wrote was lost.';

  @override
  String get loading => 'One moment…';

  @override
  String get demoBannerTitle => 'Demo mode';

  @override
  String get demoBannerBody =>
      'Everything here is sample data. No account, no internet, nothing saved.';

  @override
  String get notificationCheckInTitle => 'Got 10 seconds for yourself?';

  @override
  String get actionBack => 'Back';

  @override
  String get actionSkipForNow => 'Skip for now';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionCopied => 'Copied';

  @override
  String get welcomeCheckInTitle => 'Check in, in 10 seconds';

  @override
  String get welcomeCheckInBody =>
      'Tap how you feel. That\'s the whole thing. Everything else is optional, always.';

  @override
  String get welcomeTalkTitle => 'Talk when you want to';

  @override
  String get welcomeTalkBody =>
      'Buddy listens in your language, including Roman Urdu. It\'s an AI, not a counsellor, and it says so.';

  @override
  String get welcomeUnderstandTitle => 'See your own patterns';

  @override
  String get welcomeUnderstandBody =>
      'Your moods, over weeks. No scores to chase, no streaks to lose.';

  @override
  String get welcomeCreateAccount => 'Create account';

  @override
  String get welcomeHaveAccount => 'I have an account';

  @override
  String get welcomeNeedHelpNow => 'Need help now?';

  @override
  String welcomePanelOf(int current, int total) {
    return 'Panel $current of $total';
  }

  @override
  String get signUpTitle => 'Create your account';

  @override
  String get signUpAction => 'Create account';

  @override
  String get fieldNickname => 'First name or nickname';

  @override
  String get fieldNicknameHelp => 'Optional. It\'s only used to greet you.';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get passwordStrengthWeak => 'Weak — add a few more characters';

  @override
  String get passwordStrengthFair => 'Fair';

  @override
  String get passwordStrengthStrong => 'Strong';

  @override
  String get fieldDateOfBirth => 'Date of birth';

  @override
  String get fieldDateOfBirthHelp =>
      'We check it on this phone and store only that you\'re 18 or over. The date itself is never saved or sent.';

  @override
  String get fieldDateOfBirthChoose => 'Choose your date of birth';

  @override
  String get errorEmailMissing => 'Enter your email address.';

  @override
  String get errorEmailInvalid => 'That doesn\'t look like an email address.';

  @override
  String get errorPasswordTooShort => 'Use at least 8 characters.';

  @override
  String get errorDateOfBirthMissing =>
      'Add your date of birth so we can check you\'re 18 or over.';

  @override
  String get errorSignUpFailed =>
      'We couldn\'t create an account with those details. If you already have one, log in instead.';

  @override
  String get underAgeTitle => 'MindBuddy is for students 18 and over';

  @override
  String get underAgeBody =>
      'We haven\'t created an account and nothing has been saved. That isn\'t a judgement about you — it\'s about what this app is checked and safe for.';

  @override
  String get underAgeHelpBody =>
      'If you need someone to talk to, these people are there now.';

  @override
  String get logInTitle => 'Welcome back';

  @override
  String get logInAction => 'Log in';

  @override
  String get logInForgot => 'Forgot your password?';

  @override
  String get errorSignInFailed =>
      'Those details didn\'t work. Check them and try again.';

  @override
  String get verifyTitle => 'Check your inbox';

  @override
  String get verifyBody =>
      'We sent a link to your email address. Open it, then come back here. Nothing can be saved until it\'s verified.';

  @override
  String get verifyCheckAgain => 'I\'ve verified';

  @override
  String get verifyNotYet =>
      'Not verified yet. Open the link in the email, then try again.';

  @override
  String get verifyResend => 'Send the email again';

  @override
  String verifyResendIn(int seconds) {
    return 'Send again in ${seconds}s';
  }

  @override
  String get verifySent => 'Sent. It can take a minute to arrive.';

  @override
  String get verifyCheckSpam => 'Can\'t see it? Check your spam folder.';

  @override
  String get verifyUseAnotherAccount => 'Use a different account';

  @override
  String get forgotTitle => 'Reset your password';

  @override
  String get forgotBody =>
      'Enter your email address and we\'ll send a link to set a new password.';

  @override
  String get forgotAction => 'Send the link';

  @override
  String get forgotSent =>
      'If that address has an account, a reset link is on its way.';

  @override
  String get consentTitle => 'What MindBuddy stores';

  @override
  String get consentIntro =>
      'Plainly, before you write anything. You can change all of this later in Settings.';

  @override
  String get consentDataTitle => 'Store my wellbeing data';

  @override
  String get consentDataBody =>
      'Your check-ins, journal, letters and burnout answers are saved to your account so they\'re there tomorrow.';

  @override
  String get consentRequired => 'Required — without this there\'s no app.';

  @override
  String get consentAiTitle => 'Talk to Buddy (AI)';

  @override
  String get consentAiBody =>
      'Sends the message you type to be answered. Off until you turn it on. Everything else works without it.';

  @override
  String get consentOptional => 'Optional';

  @override
  String get consentNotificationsTitle => 'Gentle reminders';

  @override
  String get consentNotificationsBody =>
      'One quiet nudge a day, at a time you pick, and now and then one about an exam or a letter you added. Never between 11pm and 8am, except on the morning of an exam. Nothing about your mood appears on the lock screen.';

  @override
  String get consentWhereTitle => 'Where it goes';

  @override
  String get consentWhereEncryptedTitle => 'Only you can see this';

  @override
  String get consentWhereEncryptedBody =>
      'Mood notes, journal entries, letters, chat and burnout answers are encrypted on this phone before they\'re saved. We can\'t read them.';

  @override
  String get consentWherePlainTitle => 'Stored as ordinary data';

  @override
  String get consentWherePlainBody =>
      'Your email, nickname, settings, exam dates, mood, stress, sleep and tags. Whoever runs this app\'s Firebase project could technically read these.';

  @override
  String get consentWhereChatTitle => 'Your chat message, while it\'s answered';

  @override
  String get consentWhereChatBody =>
      'Sent over HTTPS to our server and the AI model. We don\'t store it and we don\'t log it. We never send your name, email, journal text or burnout scores.';

  @override
  String get consentNoUniversity =>
      'Your university never sees any of this. There is no such feature and no export to them.';

  @override
  String get consentNotTherapy =>
      'MindBuddy screens and supports. It never diagnoses, and it\'s never a replacement for a real person.';

  @override
  String get consentAgree => 'I agree — let\'s start';

  @override
  String get consentReadPrivacy => 'Read the full privacy page';

  @override
  String get recoveryTitle => 'Your recovery code';

  @override
  String get recoveryWhy =>
      'This code is the key to everything you write. It\'s made on your phone and never sent to us.';

  @override
  String get recoveryWarn =>
      'Write it down somewhere safe. If you lose it and change phones, your notes, journal, letters and chat can\'t be opened again — not by us either.';

  @override
  String get recoverySaveSomewhere =>
      'Copy it into your password manager, or write it on paper.';

  @override
  String get recoveryIveSavedIt => 'I\'ve saved it';

  @override
  String get recoveryConfirmTitle => 'Just to be sure';

  @override
  String recoveryConfirmBody(int first, int second) {
    return 'Type group $first and group $second of your code.';
  }

  @override
  String recoveryGroupLabel(int number) {
    return 'Group $number';
  }

  @override
  String get recoveryConfirmWrong =>
      'That doesn\'t match. Check the code above and try again.';

  @override
  String get recoveryConfirmAction => 'Finish setting up';

  @override
  String get recoveryShowAgain => 'Show the code again';

  @override
  String get restoreTitle => 'Enter your recovery code';

  @override
  String get restoreBody =>
      'This account already has a key, made on another phone. Enter the code you saved and everything you wrote will open again.';

  @override
  String get restoreAction => 'Restore my data';

  @override
  String get restoreInvalid =>
      'That code doesn\'t look right. Check for a missed or swapped character.';

  @override
  String get restoreStartFresh => 'I don\'t have the code';

  @override
  String get restoreStartFreshTitle => 'Start fresh instead?';

  @override
  String get restoreStartFreshBody =>
      'Everything already saved stays locked, for good. New check-ins, notes and letters will work normally, with a new code. We can\'t undo this and we can\'t recover the old entries.';

  @override
  String get restoreStartFreshConfirm => 'Start fresh';

  @override
  String get setupSemesterTitle => 'A few optional details';

  @override
  String get setupSemesterBody =>
      'These make the suggestions fit your term better. Skip them and nothing breaks.';

  @override
  String get fieldUniversity => 'University';

  @override
  String get universityOther => 'Other';

  @override
  String get fieldSemesterEnd => 'Semester ends';

  @override
  String get fieldSemesterEndHelp =>
      'Used for Exam Mode and the wind-down suggestions.';

  @override
  String get fieldChatLanguage => 'Buddy replies in';

  @override
  String get chatLanguageAuto => 'Whatever I write in';

  @override
  String get chatLanguageEnglish => 'English';

  @override
  String get chatLanguageUrdu => 'Urdu';

  @override
  String get chatLanguageRomanUrdu => 'Roman Urdu';

  @override
  String get fieldReminderTime => 'Daily reminder';

  @override
  String get reminderOff => 'Off';

  @override
  String get setupSemesterSave => 'Save and continue';

  @override
  String get setupDone => 'You\'re all set';

  @override
  String get splashSettingUp => 'Getting things ready…';

  @override
  String get errorMissingKey =>
      'This phone doesn\'t have your recovery code yet, so encrypted entries can\'t be opened here. You can enter it in Settings.';

  @override
  String get errorDecryptionFailed =>
      'That entry couldn\'t be opened on this phone. The recovery code used here may belong to a different account.';

  @override
  String get errorPermissionDenied =>
      'Your phone didn\'t allow that. You can change it in your phone\'s settings.';

  @override
  String get errorNotSignedIn =>
      'You\'ve been signed out. Log in again and nothing will be lost.';

  @override
  String homeGreeting(String name) {
    return 'Hi $name';
  }

  @override
  String get homeGreetingNoName => 'Hi there';

  @override
  String get homeQuestion => 'How are you doing today?';

  @override
  String get homeHeadlineGreat => 'Love that. What made today good?';

  @override
  String get homeHeadlineCalm => 'Steady. That counts for a lot.';

  @override
  String get homeHeadlineMeh => 'A flat day is still a day.';

  @override
  String get homeHeadlineLow => 'Today feels heavy. I\'m here.';

  @override
  String get homeHeadlineStressed => 'That\'s a lot to hold at once.';

  @override
  String homeCheckedInAt(String time) {
    return 'Checked in at $time';
  }

  @override
  String homeCheckedInAgain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins today',
      one: '1 check-in today',
    );
    return '$_temp0';
  }

  @override
  String get homeUpdate => 'Update';

  @override
  String get homeSuggestionTitle => 'One small thing';

  @override
  String homeSuggestionMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get homeSuggestionDoIt => 'Open it';

  @override
  String get homeSuggestionHelpful => 'Did that help?';

  @override
  String get homeSuggestionYes => 'Yes';

  @override
  String get homeSuggestionNo => 'Not really';

  @override
  String get homeSuggestionThanks => 'Noted. I\'ll offer more like that.';

  @override
  String get homeSuggestionNoted => 'Noted. I\'ll offer fewer like that.';

  @override
  String get homeCheckInFailed =>
      'That didn\'t save. Your phone may be offline — try once more.';

  @override
  String get checkInDetailsTitle => 'Anything else about today?';

  @override
  String get checkInDetailsBody => 'All optional. Your mood is already saved.';

  @override
  String get checkInStress => 'Stress';

  @override
  String get checkInStressNotSaid => 'Not said';

  @override
  String checkInStressValue(int value) {
    return '$value out of 10';
  }

  @override
  String get checkInStressAdd => 'Add stress';

  @override
  String get checkInSleep => 'Sleep';

  @override
  String checkInSleepValue(String hours) {
    return '$hours hours';
  }

  @override
  String get checkInSleepAdd => 'Add sleep';

  @override
  String get checkInTags => 'What\'s it about?';

  @override
  String checkInTagsHelp(int max) {
    return 'Up to $max, including your own.';
  }

  @override
  String checkInTagsFull(int max) {
    return 'That\'s $max. Remove one to add another.';
  }

  @override
  String get checkInCustomTag => 'Add your own';

  @override
  String get checkInCustomTagAdd => 'Add';

  @override
  String get checkInNote => 'A note, if you want';

  @override
  String get checkInNoteOnlyYou => 'Only you can see this';

  @override
  String checkInNoteRemaining(int remaining) {
    return '$remaining characters left';
  }

  @override
  String get checkInDelete => 'Delete this check-in';

  @override
  String get checkInDeleteTitle => 'Delete it?';

  @override
  String get checkInDeleteBody =>
      'This removes today\'s entry. Nothing else changes, and you can check in again whenever you like.';

  @override
  String get checkInDeleted => 'Deleted.';

  @override
  String get checkInSaved => 'Saved.';

  @override
  String get checkInSavedOffline =>
      'Saved on this phone. It\'ll sync when you\'re back online.';

  @override
  String get tagExams => 'Exams';

  @override
  String get tagAssignments => 'Assignments';

  @override
  String get tagGpa => 'GPA';

  @override
  String get tagGroupProject => 'Group project';

  @override
  String get tagClasses => 'Classes';

  @override
  String get tagHostel => 'Hostel';

  @override
  String get tagHomesick => 'Homesick';

  @override
  String get tagFamily => 'Family';

  @override
  String get tagFriends => 'Friends';

  @override
  String get tagRelationship => 'Relationship';

  @override
  String get tagMoney => 'Money';

  @override
  String get tagCareer => 'Career';

  @override
  String get tagHealth => 'Health';

  @override
  String get tagSleep => 'Sleep';

  @override
  String get tagFaith => 'Faith';

  @override
  String get tagOutdoors => 'Outdoors';

  @override
  String get safetyUrgentHeadlineFallback => 'I\'m really glad you told me';

  @override
  String get safetyUrgentBodyFallback =>
      'You deserve support from a real person right now. Please call one of these. If you might be in danger, call emergency services or go to someone near you.';

  @override
  String get safetyConcernHeadlineFallback =>
      'Would it help to talk to someone?';

  @override
  String get safetyConcernBodyFallback =>
      'You don\'t have to explain everything, and you don\'t have to be in a crisis to call.';

  @override
  String get safetyCallHelpline => 'Call the helpline';

  @override
  String get safetyCallEmergency => 'Call emergency services';

  @override
  String get safetyMessageTrusted => 'Message someone you trust';

  @override
  String get safetyAddTrustedContact => 'Add someone you trust';

  @override
  String get safetyNoteSupport =>
      'That sounded like a hard thing to write down.';

  @override
  String get trustedContactTitle => 'Someone you trust';

  @override
  String get trustedContactBody =>
      'One person the app can help you reach quickly on a bad day.';

  @override
  String get trustedContactPrivacy =>
      'This stays on this phone. It is never uploaded, and MindBuddy never messages or calls anyone by itself — it only opens your messaging app with a draft you can change.';

  @override
  String get trustedContactName => 'Their name';

  @override
  String get trustedContactPhone => 'Their number';

  @override
  String get trustedContactPhoneHelp =>
      'With the country code if you have it, like +92.';

  @override
  String get trustedContactInvalid =>
      'That doesn\'t look like a phone number yet.';

  @override
  String get trustedContactSaved => 'Saved on this phone.';

  @override
  String get trustedContactRemove => 'Remove this contact';

  @override
  String get chatTitle => 'MindBuddy';

  @override
  String get chatNotATherapist => 'AI friend, not a therapist';

  @override
  String get chatMenu => 'Chat options';

  @override
  String get chatClearAll => 'Clear all messages';

  @override
  String get chatClearAllTitle => 'Clear this conversation?';

  @override
  String get chatClearAllBody =>
      'Every message goes, on this phone and in your account. This can\'t be undone.';

  @override
  String get chatSend => 'Send';

  @override
  String get chatStop => 'Stop';

  @override
  String get chatDelete => 'Delete';

  @override
  String get chatReportReply => 'Report this reply';

  @override
  String get chatReported => 'Reported';

  @override
  String get chatInputHint => 'Say anything';

  @override
  String get chatEmptyHeadline => 'I\'m listening';

  @override
  String get chatEmptyBody =>
      'Tell me how today went, or just say hello. I\'m an AI, so I won\'t always get it right — but I won\'t rush you.';

  @override
  String get chatBundledLabel => 'Written into the app, not by the AI';

  @override
  String get chatFixedSafetyLabel => 'A fixed message from the app, not the AI';

  @override
  String get chatConsentTitle => 'Want to talk to MindBuddy?';

  @override
  String get chatConsentBody =>
      'Chatting sends your message to our server and on to an AI model. It\'s off until you turn it on, and the rest of the app works without it.';

  @override
  String get chatConsentWhatIsSent =>
      'What goes: the message you type, and your mood, stress level and local hour. What never goes: your name, your email, your journal, your notes and your burnout scores.';

  @override
  String get chatConsentTurnOn =>
      'You can turn this on in Settings, under AI chat.';

  @override
  String get chatConsentOpenJournal => 'Write in the journal instead';

  @override
  String get chatConsentOpenCalm => 'Open the Calm Corner instead';

  @override
  String get chatLimitReached =>
      'That\'s today\'s messages used up. I\'ll be back tomorrow.';

  @override
  String get journalTitle => 'Journal';

  @override
  String get journalOnlyYou =>
      'Only you can see this — encrypted on this phone';

  @override
  String get journalNew => 'Write something';

  @override
  String get journalPromptToday => 'Today\'s prompt';

  @override
  String get journalSearch => 'Search your journal';

  @override
  String get journalFilterAll => 'All';

  @override
  String get journalEmptyHeadline => 'Nothing here yet';

  @override
  String get journalEmptyBody =>
      'This is yours. Write a line, a page, or nothing at all — there is no streak to keep.';

  @override
  String get journalNoMatchHeadline => 'No entries match that';

  @override
  String get journalNoMatchBody =>
      'Search looks through your own words on this phone. Try a different word.';

  @override
  String get journalErrorHeadline => 'Your journal couldn\'t be opened';

  @override
  String get journalErrorBody =>
      'Nothing has been lost. This usually means the connection dropped mid-read.';

  @override
  String get journalDelete => 'Delete this entry';

  @override
  String get journalDeleted => 'Entry deleted';

  @override
  String get journalUndo => 'Undo';

  @override
  String get journalSaved => 'Saved';

  @override
  String get journalTitleOptional => 'Title (optional)';

  @override
  String get journalWriteHint =>
      'Whatever is on your mind. Nobody reads this but you.';

  @override
  String get journalHowWasIt => 'How was it?';

  @override
  String get journalDraftRestored => 'Picked up where you left off.';

  @override
  String get actionNext => 'Next';

  @override
  String get burnoutTitle => 'Burnout check';

  @override
  String get burnoutIntroHeadline => 'A screening, not a diagnosis';

  @override
  String get burnoutIntroBody =>
      'Twenty-five questions in four parts, about five minutes. You can go back, and you can stop at any point.';

  @override
  String get burnoutWhatItIs => 'What this measures';

  @override
  String get burnoutWhatItIsBody =>
      'How worn out you have been feeling — in yourself, about your studies, around your classmates, and with your teachers. It cannot tell you whether you have anything, and it is not a medical result.';

  @override
  String get burnoutOverallIsAppOnly =>
      'The single overall number is this app\'s own summary of the twenty-five answers. The published instrument scores the four parts, not a total.';

  @override
  String get burnoutSourceTitle => 'Where the questions come from';

  @override
  String get burnoutDraftWording =>
      'Draft wording: these questions are stand-ins written from the published themes, not the published items. The result is for trying the app out, not for relying on.';

  @override
  String get burnoutStart => 'Start the check';

  @override
  String get burnoutContinue => 'Continue where you left off';

  @override
  String get burnoutProgressKept =>
      'Your answers stay on this phone while you work through it, for up to seven days.';

  @override
  String get burnoutLastResult => 'Your last result';

  @override
  String get burnoutOpenLastResult => 'Open that result';

  @override
  String get burnoutTakenToday => 'Taken today';

  @override
  String burnoutTakenDaysAgo(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Taken $days days ago, $date',
      one: 'Taken yesterday, $date',
    );
    return '$_temp0';
  }

  @override
  String burnoutEarlyNote(String date) {
    return 'You last did this recently — the next one is due $date. You can do it now if you want to, but two checks close together say very little.';
  }

  @override
  String get burnoutLoadFailed =>
      'The questions couldn\'t be loaded. Nothing you have answered before is affected.';

  @override
  String get burnoutResumed => 'Picked up where you left off.';

  @override
  String burnoutQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String burnoutPartOf(String part) {
    return 'Part: $part';
  }

  @override
  String get burnoutAnswerAlways => 'Always';

  @override
  String get burnoutAnswerOften => 'Often';

  @override
  String get burnoutAnswerSometimes => 'Sometimes';

  @override
  String get burnoutAnswerRarely => 'Rarely';

  @override
  String get burnoutAnswerNever => 'Never';

  @override
  String get burnoutSeeResult => 'See your result';

  @override
  String get burnoutResultTitle => 'Your result';

  @override
  String get burnoutOverall => 'Overall';

  @override
  String get burnoutScalePersonal => 'Personal';

  @override
  String get burnoutScaleStudies => 'Studies';

  @override
  String get burnoutScaleClassmates => 'Classmates';

  @override
  String get burnoutScaleTeachers => 'Teachers';

  @override
  String get burnoutBandLow => 'lower';

  @override
  String get burnoutBandModerate => 'moderate';

  @override
  String get burnoutBandHigh => 'high';

  @override
  String get burnoutBandSevere => 'severe';

  @override
  String burnoutBarSemantics(String scale, String score, String band) {
    return '$scale: $score out of 100, $band';
  }

  @override
  String get burnoutHoldingUp => 'Holding up okay';

  @override
  String get burnoutHoldingUpBody =>
      'Whatever you are doing is working. Worth knowing what that is, so you can keep it.';

  @override
  String get burnoutRunningHot => 'Running a bit hot';

  @override
  String get burnoutRunningHotBody =>
      'There is more weight on you than usual. Three small things are below — not a plan, just somewhere to start.';

  @override
  String get burnoutRunningVeryHot => 'Running very hot';

  @override
  String get burnoutRunningVeryHotBody =>
      'This is a lot to be carrying. Talking to a counsellor is worth doing, and the three small things below are still worth doing too.';

  @override
  String burnoutStepsTitle(String part) {
    return 'Three small steps for $part';
  }

  @override
  String get burnoutTalkItThrough => 'Talk it through';

  @override
  String get burnoutFindAPerson => 'Find a person';

  @override
  String get burnoutNotADiagnosis =>
      'This is a screening questionnaire. It describes how you have been feeling lately — it does not say you have anything, and only a professional can tell you that.';

  @override
  String get burnoutPreviousResult => 'Last time';

  @override
  String burnoutPreviousOn(String date, String score) {
    return '$date: $score overall';
  }

  @override
  String get burnoutPreviousNote =>
      'Two checks are two moments, not a direction. A term\'s worth of them starts to mean something.';

  @override
  String get burnoutResultMissingHeadline => 'That result isn\'t here';

  @override
  String get burnoutResultMissingBody =>
      'It may still be syncing, or it may have been written with a different recovery code. Your other results are unaffected.';

  @override
  String get burnoutCardReady => 'Ready when you are';

  @override
  String get burnoutCardContinue => 'Continue';

  @override
  String burnoutCardNext(String date) {
    return 'Next one due $date';
  }

  @override
  String get insightsTitle => 'Insights';

  @override
  String get insightsRangeWeek => 'This week';

  @override
  String get insightsRangeMonth => 'This month';

  @override
  String get insightsRangeSemester => 'This semester';

  @override
  String get insightsEmptyHeadline => 'Nothing to show yet';

  @override
  String get insightsEmptyBody =>
      'Check in a few times and this fills up with how your weeks actually went.';

  @override
  String get insightsGoCheckIn => 'Go and check in';

  @override
  String get insightsErrorHeadline => 'Some days couldn\'t be loaded';

  @override
  String get insightsErrorBody =>
      'What you see below may be incomplete. Nothing has been lost.';

  @override
  String insightsNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more check-ins and I can show you a pattern',
      one: 'One more check-in and I can show you a pattern',
    );
    return '$_temp0';
  }

  @override
  String get insightsNeedMoreBody =>
      'There is no rush and nothing is lost by skipping days.';

  @override
  String get insightsLiftedLater =>
      'Your mood lifted in the second half of this stretch';

  @override
  String get insightsDippedLater =>
      'Your mood dipped in the second half of this stretch';

  @override
  String insightsBrightestWeekday(String day) {
    return '${day}s have been your lightest days';
  }

  @override
  String insightsHeaviestWeekday(String day) {
    return '${day}s have been your heaviest days';
  }

  @override
  String get insightsStressEased => 'Your stress came down across this stretch';

  @override
  String get insightsStressRose => 'Your stress went up across this stretch';

  @override
  String insightsMostlyOneMood(String mood) {
    return 'Mostly $mood days this stretch';
  }

  @override
  String get insightsSteady => 'Fairly steady, taken as a whole';

  @override
  String get insightsMoodByDay => 'Mood by day';

  @override
  String get insightsStress => 'Stress';

  @override
  String get insightsMoodShare => 'Mood share';

  @override
  String get insightsCalendar => 'The last few weeks';

  @override
  String get insightsPatterns => 'What tends to go together';

  @override
  String get insightsPatternsNone =>
      'No clear pattern yet. That is a perfectly ordinary result.';

  @override
  String insightsPatternsNeedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count more days with a check-in and I can start looking for patterns',
      one: 'One more day with a check-in and I can start looking for patterns',
    );
    return '$_temp0';
  }

  @override
  String get insightsPatternShortSleepWorse =>
      'On nights under six hours, your days tend to be heavier.';

  @override
  String get insightsPatternShortSleepBetter =>
      'On nights under six hours, your days tend to be a little lighter — which is worth a second look rather than a conclusion.';

  @override
  String insightsPatternTagWorse(String tag) {
    return 'Days you tagged $tag tend to be heavier than days you didn\'t.';
  }

  @override
  String insightsPatternTagBetter(String tag) {
    return 'Days you tagged $tag tend to be lighter than days you didn\'t.';
  }

  @override
  String insightsPatternWeekdayWorse(String day) {
    return '${day}s tend to be heavier than your other days.';
  }

  @override
  String insightsPatternWeekdayBetter(String day) {
    return '${day}s tend to be lighter than your other days.';
  }

  @override
  String get insightsBurnoutHistory => 'Burnout checks';

  @override
  String get insightsBurnoutEmpty => 'No burnout check in this stretch.';

  @override
  String insightsBurnoutPoint(String date, String score) {
    return '$date, overall $score';
  }

  @override
  String get insightsMoodChartEmpty =>
      'Mood by day. No check-ins in this stretch.';

  @override
  String insightsMoodChartSummary(int days, int total, String average) {
    return 'Mood by day. $days of $total days have a check-in, averaging $average on the one to five display scale.';
  }

  @override
  String get insightsStressChartEmpty =>
      'You haven\'t answered the stress question in this stretch. It is always optional.';

  @override
  String insightsStressChartSummary(int days, String average) {
    return 'Stress out of ten. $days days answered, averaging $average.';
  }

  @override
  String get insightsShareEmpty => 'No check-ins in this stretch yet.';

  @override
  String insightsSharePart(String mood, int percent) {
    return '$mood $percent percent';
  }

  @override
  String insightsCalendarSummary(int days, int total) {
    return 'A calendar of the last $total days. $days of them have a check-in.';
  }

  @override
  String get insightsAboutTitle => 'About these numbers';

  @override
  String get insightsAboutScale =>
      'The one-to-five mood scale is only a way of drawing the chart: stressed is 1 and great is 5. It is not a score for your day, and a 2 is not a failure.';

  @override
  String get insightsAboutPatterns =>
      'A pattern is only shown once there are at least fourteen days with a check-in, at least five days on each side of the comparison, and a clear enough difference. Even then it says \"tend to\" — it cannot tell you what caused what.';

  @override
  String get insightsAboutOnDevice =>
      'All of this is worked out on your phone from your own check-ins. None of it is sent anywhere.';

  @override
  String get calmTitle => 'Calm Corner';

  @override
  String get calmSubtitle =>
      'Short things that help, all of them available with no signal.';

  @override
  String get calmOffline =>
      'These all work offline. Nothing you do here is sent anywhere.';

  @override
  String calmMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get calmLongerExhale => 'Longer exhale';

  @override
  String get calmLongerExhaleBody =>
      'In for four, out for six. The easier of the two — reach for this one when your breathing is already tight.';

  @override
  String get calmBoxBreathing => 'Box breathing';

  @override
  String get calmBoxBreathingBody =>
      'In for four, hold four, out for four, hold four. Steadying when your head is racing.';

  @override
  String get calmGrounding => 'Five senses';

  @override
  String get calmGroundingBody =>
      'Five things you can see, four you can feel, three you can hear, two you can smell, one you can taste.';

  @override
  String get calmDizzyNote =>
      'Stop if you feel dizzy. Breathing exercises can make some people light-headed, and there is nothing wrong with stopping.';

  @override
  String get calmStart => 'Start';

  @override
  String get calmPause => 'Pause';

  @override
  String get calmFinishNow => 'Finish here';

  @override
  String get calmAgain => 'Go again';

  @override
  String get calmBreatheIn => 'Breathe in';

  @override
  String get calmBreatheOut => 'Breathe out';

  @override
  String get calmHold => 'Hold';

  @override
  String get calmDone => 'Done';

  @override
  String calmRoundOf(int current, int total) {
    return 'Round $current of $total';
  }

  @override
  String calmRoundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: 'One round',
    );
    return '$_temp0';
  }

  @override
  String get calmHaptics => 'Buzz at each change';

  @override
  String get calmDidThatHelp => 'Did that help?';

  @override
  String get calmHelpedYes => 'Yes';

  @override
  String get calmHelpedABit => 'A bit';

  @override
  String get calmHelpedNo => 'Not really';

  @override
  String get calmThanks => 'Noted, thank you.';

  @override
  String calmGroundingStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String calmGroundingSee(int count) {
    return '$count things you can see';
  }

  @override
  String get calmGroundingSeeBody =>
      'Look around and name them to yourself. Ordinary things count — a door handle, a crack in the paint.';

  @override
  String calmGroundingFeel(int count) {
    return '$count things you can feel';
  }

  @override
  String get calmGroundingFeelBody =>
      'Your feet on the floor, the chair, the fabric of your sleeve, the air on your hands.';

  @override
  String calmGroundingHear(int count) {
    return '$count things you can hear';
  }

  @override
  String get calmGroundingHearBody =>
      'Listen past the obvious one. A fan, traffic, someone else\'s footsteps.';

  @override
  String calmGroundingSmell(int count) {
    return '$count things you can smell';
  }

  @override
  String get calmGroundingSmellBody =>
      'If you can\'t find any, that\'s fine — just take two slow breaths through your nose instead.';

  @override
  String calmGroundingTaste(int count) {
    return '$count thing you can taste';
  }

  @override
  String get calmGroundingTasteBody =>
      'Tea, toothpaste, or just the inside of your own mouth. It does not have to be interesting.';

  @override
  String get calmGroundingNoTyping =>
      'Nothing to type and nothing saved. Say them in your head and move on.';

  @override
  String get calmGroundingFinish => 'Done';

  @override
  String get calmGroundingDone => 'You\'re back in the room';

  @override
  String get calmGroundingDoneBody =>
      'That is the whole exercise. You can do it again any time, and nobody has to know you did.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsProfile => 'You';

  @override
  String get settingsNickname => 'What should I call you?';

  @override
  String get settingsNicknameNote =>
      'Optional. Leave it empty and the app just won\'t use a name.';

  @override
  String get settingsSemesterEnd => 'Semester ends';

  @override
  String get settingsNotSet => 'Not set';

  @override
  String get settingsAppearance => 'Look and feel';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsFollowPhone => 'Follow my phone';

  @override
  String get settingsAppLanguage => 'App language';

  @override
  String get settingsChatLanguage => 'What Buddy replies in';

  @override
  String get settingsChatLanguageNote =>
      'Separate from the app language, so you can have an English app and Roman Urdu replies.';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageUrdu => 'اردو';

  @override
  String get settingsLanguageRomanUrdu => 'Roman Urdu';

  @override
  String get settingsReducedMotion => 'Hold still';

  @override
  String get settingsReducedMotionNote =>
      'Stops Buddy breathing and the screens sliding. Your phone\'s own setting turns this on too.';

  @override
  String get settingsSafety => 'If things get hard';

  @override
  String get settingsTrustedContact => 'Trusted contact';

  @override
  String get settingsTrustedContactNote =>
      'One person, kept on this phone only';

  @override
  String get settingsSupportNote => 'Helplines and campus contacts';

  @override
  String get settingsAiAndPrivacy => 'AI and privacy';

  @override
  String get settingsAiConsent => 'Let Buddy reply with AI';

  @override
  String get settingsAiConsentNote =>
      'Turn this off and nothing is ever sent to the server. The rest of the app still works.';

  @override
  String get settingsRecoveryCode => 'Recovery code';

  @override
  String get settingsRecoveryCodeNote => 'Shown again after your phone unlocks';

  @override
  String get settingsPrivacy => 'What\'s stored where';

  @override
  String get settingsPrivacyNote => 'The honest version, not a policy';

  @override
  String get settingsYourData => 'Your data';

  @override
  String get settingsYourDataNote => 'Export it, or delete it';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutAndLicences => 'About and licences';

  @override
  String get settingsAboutNote => 'What this is, and what it is built on';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get dataExportTitle => 'Export my data';

  @override
  String get dataExportBody =>
      'A JSON file, made on this phone, with everything readable — your check-ins, your journal, your letters, your exams, your messages and your burnout results.';

  @override
  String get dataExportWarning =>
      'The file is not encrypted. Anything that can read your files can read it. Delete it when you are done with it.';

  @override
  String get dataExportAction => 'Make the file';

  @override
  String get dataExporting => 'Making it…';

  @override
  String dataExportDone(String name) {
    return 'Saved as $name';
  }

  @override
  String get dataExportShare => 'Send it somewhere';

  @override
  String get dataDeleteTitle => 'Delete';

  @override
  String get dataDeleteBody =>
      'Both of these walk through every collection and then your encryption key. Neither can be undone, and neither tells your university anything, because there was never a way to.';

  @override
  String get dataDeletePassword => 'Your password';

  @override
  String get dataDeletePasswordNote =>
      'Asked for because deleting is permanent, and because someone holding your unlocked phone should not be able to do it.';

  @override
  String get dataDeleteDataOnly => 'Delete my data, keep my account';

  @override
  String get dataDeleteAccount => 'Delete my account and everything in it';

  @override
  String get dataDeleteDataConfirm =>
      'Every check-in, journal entry, message and burnout result goes, along with your encryption key. Your sign-in stays, and the app will set up a new key next time you use it. Anything written before today will not open again.';

  @override
  String get dataDeleteAccountConfirm =>
      'Everything above, and then the account itself. You will not be able to sign in with this email again.';

  @override
  String get dataDeleteGoAhead => 'Delete';

  @override
  String dataDeleteStep(String step) {
    return 'Deleting $step…';
  }

  @override
  String get dataDeleteFinished => 'All done.';

  @override
  String get dataDeleteResumable =>
      'What was already deleted is gone for good. Nothing is in a half state — press the same button again and it picks up from where it stopped.';

  @override
  String get dataStepCheckIns => 'your check-ins';

  @override
  String get dataStepJournal => 'your journal';

  @override
  String get dataStepChat => 'your messages';

  @override
  String get dataStepBurnout => 'your burnout results';

  @override
  String get dataStepExercises => 'your breathing records';

  @override
  String get dataStepProfile => 'your profile';

  @override
  String get dataStepLocal => 'what was kept on this phone';

  @override
  String get dataStepKey => 'your encryption key';

  @override
  String get dataStepAccount => 'your account';

  @override
  String get privacyHeadline => 'What\'s stored where';

  @override
  String get privacyIntro =>
      'Written to match the code, not to sound reassuring. If a line here is wrong, it is a bug.';

  @override
  String get privacyRowEncryptedWhat => 'Encrypted before it leaves this phone';

  @override
  String get privacyRowEncryptedWhere =>
      'Your journal, your letters to yourself, your mood notes, your messages to Buddy, your burnout answers and scores, and any tag you typed yourself. The server holds these as unreadable blocks. Nobody running this app can read them, and neither can we.';

  @override
  String get privacyRowClearWhat => 'Stored readable on the server';

  @override
  String get privacyRowClearWhere =>
      'Your mood taps, your stress and sleep answers, the preset tags you chose, the calm exercises you finished, the names and dates of exams you added, when a letter should open, and the dates. Whoever runs this project\'s database can read these. That is why the journal is separate.';

  @override
  String get privacyRowPhoneOnlyWhat => 'Never leaves this phone';

  @override
  String get privacyRowPhoneOnlyWhere =>
      'Your encryption key, your recovery code, your trusted contact, and a half-finished burnout check.';

  @override
  String get privacyRowWorkerWhat =>
      'Sent to the AI server, only when you chat';

  @override
  String get privacyRowWorkerWhere =>
      'Your message, and five things about the moment: your mood, your stress, how many days until an exam, the hour where you are, and which language to reply in. Not your name, not your email, not your journal, not your burnout scores.';

  @override
  String get privacyNeverTitle => 'Never stored at all';

  @override
  String get privacyNeverAge =>
      'Your date of birth or your age. Only that you confirmed you are old enough.';

  @override
  String get privacyNeverUniversity =>
      'Anything your university can see. There is no such view and no such export.';

  @override
  String get privacyNeverAnalytics =>
      'Anything from an analytics, advertising or crash-reporting company. There are none in this app.';

  @override
  String get privacyNeverKey =>
      'Your encryption key, on any server. Lose the recovery code and even we cannot get your journal back.';

  @override
  String get recoveryHeadline => 'Your recovery code';

  @override
  String get recoveryBody =>
      'This is the only way to open your journal, notes and messages on another phone, or after reinstalling. It is not stored on any server.';

  @override
  String get recoveryShow => 'Show it to me';

  @override
  String get recoveryChecking => 'Asking your phone…';

  @override
  String get recoveryUnlockReason => 'Unlock to see your recovery code';

  @override
  String get recoveryUnlockFailed =>
      'Your phone didn\'t confirm it was you, so the code hasn\'t been shown. You can try again.';

  @override
  String get recoveryNoDeviceLock =>
      'Your phone has no lock set up, so it couldn\'t be asked. The code is below anyway — setting a screen lock would protect it.';

  @override
  String get recoveryNoCode =>
      'There is no key on this phone yet, so there is no code to show.';

  @override
  String get recoveryKeepItSafe =>
      'Write it down somewhere that is not this phone. Nobody can give it to you again if both the phone and the note are gone.';

  @override
  String get aboutAppName => 'MindBuddy';

  @override
  String get aboutWhatItIs =>
      'A ten-second check-in, a private journal, a burnout screening, and a companion to talk to. Built as a university project.';

  @override
  String get aboutNotMedical =>
      'This is not a medical device and it does not diagnose anything. In a crisis, a real person is the right thing — the Support screen has the numbers.';

  @override
  String get aboutQuestionnaire => 'The burnout questionnaire';

  @override
  String get aboutQuestionnaireUnavailable =>
      'The questionnaire file could not be read.';

  @override
  String get aboutLicences => 'Built on';

  @override
  String get aboutLicencesBody =>
      'Flutter and a handful of open-source packages. Their licences are listed in full below.';

  @override
  String get aboutOpenLicences => 'Open-source licences';

  @override
  String get gardenTitle => 'Your garden';

  @override
  String get gardenSubtitle =>
      'Every day you check in grows one plant. They stay, whatever happens next.';

  @override
  String get gardenErrorHeadline => 'The garden didn\'t load';

  @override
  String get gardenErrorBody => 'Your plants are safe. Try again in a moment.';

  @override
  String get gardenEmptyHeadline => 'Bare soil, for now';

  @override
  String get gardenEmptyBody => 'Your first check-in plants the first one.';

  @override
  String gardenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plants',
      one: 'One plant',
    );
    return '$_temp0';
  }

  @override
  String get gardenHint =>
      'Tap a plant to see its day. The shape shows the mood.';

  @override
  String gardenSpring(String year) {
    return 'Spring $year';
  }

  @override
  String gardenSummer(String year) {
    return 'Summer $year';
  }

  @override
  String gardenAutumn(String year) {
    return 'Autumn $year';
  }

  @override
  String gardenStress(int level) {
    return 'Stress $level of 5';
  }

  @override
  String gardenSleep(String hours) {
    return '$hours hours of sleep';
  }

  @override
  String get gardenNewPlant => 'Something new is growing in your garden.';

  @override
  String get gardenSee => 'See it';

  @override
  String get wrappedTitle => 'Mood Wrapped';

  @override
  String get wrappedNotReadyHeadline => 'Not enough days yet';

  @override
  String get wrappedNotReadyBody =>
      'A month gets a recap once it is over and has at least eight check-ins in it.';

  @override
  String get wrappedChoose => 'What goes on the card';

  @override
  String get wrappedNeverIncluded =>
      'Your notes, journal, tags, stress and burnout results are never on this card.';

  @override
  String get wrappedShareFailed => 'The picture couldn\'t be made. Try again.';

  @override
  String get wrappedMaking => 'Making the picture…';

  @override
  String get wrappedShare => 'Share this card';

  @override
  String get wrappedFactDays => 'Days';

  @override
  String get wrappedFactMood => 'Most common mood';

  @override
  String get wrappedFactWeekday => 'Lightest weekday';

  @override
  String get wrappedFactSleep => 'Sleep';

  @override
  String get wrappedFactGarden => 'Garden';

  @override
  String wrappedMonthTitle(String month) {
    return 'Your $month';
  }

  @override
  String get wrappedHardMonth =>
      'That was a heavy month, and you came back to it anyway.';

  @override
  String get wrappedGoodMonth => 'Here is how it went.';

  @override
  String wrappedDaysLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days you checked in',
      one: 'day you checked in',
    );
    return '$_temp0';
  }

  @override
  String get wrappedMoodLine => 'the mood you tapped most';

  @override
  String get wrappedWeekdayLine => 'tended to be your lightest day';

  @override
  String wrappedHours(String hours) {
    return '$hours h';
  }

  @override
  String get wrappedSleepLine => 'of sleep on an average night';

  @override
  String get wrappedFooter => 'Made with MindBuddy';

  @override
  String get wrappedReady => 'Your month in one card.';

  @override
  String get lettersTitle => 'Letters to future you';

  @override
  String get lettersSubtitle =>
      'Write to yourself on a good day. It comes back on a hard one, or on a date you pick.';

  @override
  String get lettersWrite => 'Write a letter';

  @override
  String get lettersErrorHeadline => 'Your letters didn\'t load';

  @override
  String get lettersErrorBody => 'They are still there. Try again in a moment.';

  @override
  String get lettersEmptyHeadline => 'No letters yet';

  @override
  String get lettersEmptyBody =>
      'What would you want to hear on a bad day? Start there.';

  @override
  String lettersOpenedOn(String date) {
    return 'Opened $date';
  }

  @override
  String get lettersReady => 'Ready to open';

  @override
  String get lettersForHardDay => 'Waiting for a hard day';

  @override
  String lettersOpensOn(String date) {
    return 'Opens $date';
  }

  @override
  String get lettersSealed => 'Sealed';

  @override
  String get lettersOne => 'A letter from you';

  @override
  String lettersWrittenOn(String date) {
    return 'Written $date';
  }

  @override
  String get lettersEarlyTitle => 'Open it early?';

  @override
  String get lettersEarlyBody =>
      'It isn\'t time yet, but it is your letter. You can open it whenever you like.';

  @override
  String get lettersKeepSealed => 'Keep it sealed';

  @override
  String get lettersOpenNow => 'Open it now';

  @override
  String get lettersDelete => 'Delete letter';

  @override
  String get lettersDeleteTitle => 'Delete this letter?';

  @override
  String get lettersDeleteBody => 'It can\'t be brought back.';

  @override
  String get lettersWriteTitle => 'Dear future me';

  @override
  String get lettersWriteBody =>
      'A few lines are enough. Tell yourself what helps, or what you got through before.';

  @override
  String get lettersHint => 'If you\'re reading this on a rough day…';

  @override
  String get lettersWhen => 'When should it come back?';

  @override
  String get lettersRuleHardDay => 'On a hard day';

  @override
  String get lettersRuleDate => 'On a date';

  @override
  String get lettersRuleHardDayNote =>
      'You will be offered it the next time you check in as low, stressed or drained.';

  @override
  String get lettersRuleDateNote => 'It will be waiting on Home that day.';

  @override
  String get lettersSeal => 'Seal it';

  @override
  String get lettersDiscardTitle => 'Leave without saving?';

  @override
  String get lettersKeepWriting => 'Keep writing';

  @override
  String get lettersDiscard => 'Leave';

  @override
  String get lettersHomeTitle => 'A letter from you is ready';

  @override
  String get lettersHomeBody => 'You wrote this for a day like today.';

  @override
  String get examTypeExam => 'Exam';

  @override
  String get examTypeQuiz => 'Quiz';

  @override
  String get examTypeAssignment => 'Assignment';

  @override
  String get examTypeProject => 'Project';

  @override
  String get examTypePresentation => 'Presentation';

  @override
  String get examTitle => 'Exam Mode';

  @override
  String get examSubtitle =>
      'Add what is coming up. The week before, MindBuddy keeps things short and helps you plan your breaks.';

  @override
  String get examReset => '60-second reset';

  @override
  String get examErrorHeadline => 'Your exams didn\'t load';

  @override
  String get examErrorBody => 'They are still saved. Try again in a moment.';

  @override
  String get examEmptyHeadline => 'Nothing coming up';

  @override
  String get examEmptyBody =>
      'Add an exam, quiz or deadline and it will count down here.';

  @override
  String get examComingUp => 'Coming up';

  @override
  String get examAdd => 'Add an exam or deadline';

  @override
  String get examBehindYou => 'Behind you';

  @override
  String get examModeOn => 'Exam Mode is on';

  @override
  String get examModeOff => 'Exam Mode is off';

  @override
  String get examModeOnBody =>
      'Buddy knows an exam is near, but not which one.';

  @override
  String get examModeOffBody =>
      'It turns itself on seven days before an exam, and off again after the last one.';

  @override
  String examFinished(String title) {
    return '$title is behind you';
  }

  @override
  String get examHowFeel => 'How did it feel?';

  @override
  String get examWriteAboutIt => 'Write about it';

  @override
  String get examTellBuddy => 'Tell Buddy';

  @override
  String get examPlanTitle => 'A plan for today';

  @override
  String get examPlanRest =>
      'It is late enough. Rest counts as preparation too.';

  @override
  String examPlanStop(String time) {
    return 'Stop at $time. Sleep helps you remember what you studied.';
  }

  @override
  String examPlanFocus(int minutes) {
    return 'Focus, $minutes min';
  }

  @override
  String examPlanBreak(int minutes) {
    return 'Break, $minutes min';
  }

  @override
  String examPlanLongBreak(int minutes) {
    return 'Long break, $minutes min';
  }

  @override
  String examInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get examEdit => 'Edit';

  @override
  String get examName => 'Name';

  @override
  String get examNameHelp =>
      'For example, Calculus. Exam names and dates are not encrypted, so keep it simple.';

  @override
  String get examDate => 'Date';

  @override
  String get examTime => 'Time';

  @override
  String get examDelete => 'Delete';

  @override
  String get examCardAdd =>
      'Add your exams and get a countdown and a break plan.';

  @override
  String examCardNext(int days, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$title in $days days',
      one: '$title is tomorrow',
      zero: '$title is today',
    );
    return '$_temp0';
  }

  @override
  String get examCardFar => 'Plenty of time. Exam Mode starts a week before.';

  @override
  String get focusTitle => 'Focus timer';

  @override
  String get focusCard =>
      'Work for a while, then stop on purpose. You choose both lengths.';

  @override
  String get focusNotifyFocusTitle => 'Break is over';

  @override
  String get focusNotifyFocusBody => 'Ready for another round when you are.';

  @override
  String get focusNotifyRestTitle => 'Time for a break';

  @override
  String get focusNotifyRestBody =>
      'That round is done. Stand up for a minute.';

  @override
  String get focusRestDone => 'Break done';

  @override
  String get focusRoundDone => 'Round done';

  @override
  String get focusRest => 'Break';

  @override
  String get focusFocus => 'Focus';

  @override
  String focusMinutesLeft(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes left',
      one: 'One minute left',
    );
    return '$_temp0';
  }

  @override
  String focusRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds done',
      one: 'One round done',
    );
    return '$_temp0';
  }

  @override
  String get focusResume => 'Carry on';

  @override
  String get focusStartFocus => 'Start focusing';

  @override
  String get focusStartRest => 'Start the break';

  @override
  String get focusEnd => 'Finish here';

  @override
  String get focusLength => 'Focus for';

  @override
  String get focusBreakLength => 'Break for';

  @override
  String get focusBackgroundNote =>
      'You can lock your phone. If notifications are allowed, it will tell you when the time is up.';

  @override
  String get focusLess => 'Shorter';

  @override
  String get focusMore => 'Longer';

  @override
  String get stretchTitle => 'Desk stretch';

  @override
  String get stretchCard =>
      'Eight gentle stretches for shoulders that have been studying. You stay in your chair.';

  @override
  String get stretchSafety =>
      'Move slowly and stop if anything hurts. Skip any step you like.';

  @override
  String get stretchDone => 'All eight. Your shoulders say thanks.';

  @override
  String get stretch1 => 'Neck tilt';

  @override
  String get stretch1Body =>
      'Let one ear drop towards your shoulder. Halfway through, change sides.';

  @override
  String get stretch2 => 'Shoulder rolls';

  @override
  String get stretch2Body =>
      'Lift your shoulders, roll them back, and let them fall. Keep going slowly.';

  @override
  String get stretch3 => 'Reach up';

  @override
  String get stretch3Body =>
      'Link your fingers and stretch your hands towards the ceiling.';

  @override
  String get stretch4 => 'Side bend';

  @override
  String get stretch4Body =>
      'One arm over your head, lean gently to the other side. Halfway through, change sides.';

  @override
  String get stretch5 => 'Seated twist';

  @override
  String get stretch5Body =>
      'Hold the side of your chair and turn to look behind you. Halfway through, change sides.';

  @override
  String get stretch6 => 'Open your chest';

  @override
  String get stretch6Body => 'Hands behind your head, elbows wide. Breathe in.';

  @override
  String get stretch7 => 'Wrists';

  @override
  String get stretch7Body =>
      'Hold one arm out and gently draw the fingers back. Halfway through, change hands.';

  @override
  String get stretch8 => 'Fold forward';

  @override
  String get stretch8Body =>
      'Let your chest and head hang towards your knees. Come up slowly.';

  @override
  String get windDownTitle => 'Wind-down';

  @override
  String get windDownCard =>
      'Three quiet minutes before sleep. Nothing to type.';

  @override
  String get windDownDone =>
      'That was the day. You can put the phone down now.';

  @override
  String get wind1 => 'Dim the light';

  @override
  String get wind1Body => 'Turn off what you can. Turn your screen down.';

  @override
  String get wind2 => 'Let your jaw go';

  @override
  String get wind2Body => 'Unclench your teeth. Let your tongue rest.';

  @override
  String get wind3 => 'Drop your shoulders';

  @override
  String get wind3Body => 'Let them be heavy. Then your arms, then your hands.';

  @override
  String get wind4 => 'Breathe out slowly';

  @override
  String get wind4Body =>
      'In through the nose, and a longer breath out. No counting.';

  @override
  String get wind5 => 'Leave one thing for tomorrow';

  @override
  String get wind5Body =>
      'Pick the thought that is loudest. It can wait until morning.';

  @override
  String get wind6 => 'One ordinary good thing';

  @override
  String get wind6Body => 'Something small from today. Tea counts.';

  @override
  String get soundsTitle => 'Calming sounds';

  @override
  String get soundsCard =>
      'Rain, waves, a quiet night or a low hum, for studying or sleeping.';

  @override
  String get soundsSubtitle =>
      'They keep playing when you leave this screen or lock your phone.';

  @override
  String get soundsFailed => 'That sound wouldn\'t play. Try again.';

  @override
  String get soundRain => 'Rain';

  @override
  String get soundWaves => 'Waves';

  @override
  String get soundNight => 'Quiet night';

  @override
  String get soundBrown => 'Low hum';

  @override
  String get soundsVolume => 'Volume';

  @override
  String get soundsSleepTimer => 'Stop by itself';

  @override
  String get soundsTimerOff => 'Never';

  @override
  String soundsStopsAt(String time) {
    return 'Stops at $time';
  }

  @override
  String get soundsPlaying => 'Playing';

  @override
  String get soundsPlay => 'Play';

  @override
  String get voiceStart => 'Speak instead of typing';

  @override
  String get voiceStop => 'Stop listening';

  @override
  String get voiceNotAllowed =>
      'The microphone isn\'t allowed. You can change that in your phone\'s settings.';

  @override
  String get voiceUnsupported =>
      'This phone can\'t turn speech into text right now. Typing still works.';

  @override
  String get voiceTitle => 'Before you speak';

  @override
  String get voiceBody =>
      'Your phone\'s own speech service turns your voice into text. That is Apple or Google, and they may process the sound on their servers. MindBuddy never records or keeps it. You can read and change the words before you send them.';

  @override
  String get voiceAgree => 'OK, use my voice';

  @override
  String get voiceKeepTyping => 'Keep typing';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersIntro =>
      'A quiet nudge at a time you choose. Miss it and nothing happens.';

  @override
  String get remindersAll => 'Allow reminders';

  @override
  String get remindersAllNote => 'Turn this off and every reminder stops.';

  @override
  String get remindersDaily => 'Daily check-in';

  @override
  String get remindersDailyNote =>
      'Skipped on days you have already checked in.';

  @override
  String get remindersPickTime => 'Choose the time';

  @override
  String get remindersQuietHours =>
      'MindBuddy stays quiet between 11pm and 8am, so this one will not arrive. Pick a time in the day.';

  @override
  String get remindersBlocked =>
      'Your phone is blocking MindBuddy\'s notifications.';

  @override
  String get remindersOpenSettings => 'Open phone settings';

  @override
  String get remindersAlso => 'You may also hear about';

  @override
  String get remindersAlsoExams =>
      'An exam you added, the evening before and that morning';

  @override
  String get remindersAlsoLetters => 'A letter whose date has come';

  @override
  String get remindersAlsoMonthly => 'The monthly burnout check';

  @override
  String get remindersAlsoWrapped => 'A new monthly recap';

  @override
  String get remindersRules =>
      'Never more than two a day. Nothing between 11pm and 8am, except on the morning of an exam. What you write never appears on the lock screen.';

  @override
  String get remindersAskTitle => 'Want a quiet nudge tomorrow?';

  @override
  String get remindersAskBody =>
      'One a day, at 8pm unless you pick another time. You can turn it off whenever you like.';

  @override
  String get remindersAskYes => 'Yes, remind me';

  @override
  String get remindersAskNo => 'No thanks';

  @override
  String get notificationCheckInBody => 'Tap to open MindBuddy.';

  @override
  String get notificationMonthlyTitle => 'Your monthly check is ready';

  @override
  String get notificationMonthlyBody =>
      'It takes about three minutes, whenever suits you.';

  @override
  String get notificationExamEveTitle => 'Big day tomorrow';

  @override
  String get notificationExamEveBody => 'Pack your bag, then get some sleep.';

  @override
  String get notificationExamMorningTitle => 'Good luck today';

  @override
  String get notificationExamMorningBody =>
      'Eat something, and leave a little early.';

  @override
  String get notificationLetterTitle => 'Something is waiting for you';

  @override
  String get notificationLetterBody => 'You left it for today.';

  @override
  String get notificationWrappedTitle => 'Your month is ready';

  @override
  String get notificationWrappedBody => 'One card, only for you.';

  @override
  String get lateNightTitle => 'Still awake?';

  @override
  String get lateNightBody => 'Three quiet minutes might help. No rush.';

  @override
  String get settingsLateNight => 'Late-night mode';

  @override
  String get settingsLateNightNote =>
      'Dimmer and slower between midnight and 5am.';

  @override
  String get settingsRoutine => 'Your routine';

  @override
  String get settingsRemindersNote => 'When MindBuddy may nudge you';

  @override
  String get settingsExamNote => 'Exams, deadlines and break plans';

  @override
  String get dataStepLetters => 'Your letters';

  @override
  String get dataStepExams => 'Your exams';

  @override
  String get insightsPatternExamWorse =>
      'The week before an exam tends to be heavier than your other days.';

  @override
  String get insightsPatternExamBetter =>
      'The week before an exam tends to be lighter than your other days.';

  @override
  String get privacyRowVoiceWhat => 'Voice typing, only if you use it';

  @override
  String get privacyRowVoiceWhere =>
      'Your phone\'s speech service, run by Apple or Google, turns your voice into text and may process the sound on its own servers. MindBuddy never records or keeps the sound.';
}
