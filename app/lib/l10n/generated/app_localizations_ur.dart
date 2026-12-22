// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'MindBuddy';

  @override
  String get tabHome => 'ہوم';

  @override
  String get tabJournal => 'ڈائری';

  @override
  String get tabBuddy => 'بڈی';

  @override
  String get tabInsights => 'جائزہ';

  @override
  String get tabCalm => 'سکون';

  @override
  String get moodGreat => 'بہت اچھا';

  @override
  String get moodCalm => 'پُرسکون';

  @override
  String get moodMeh => 'ٹھیک ٹھاک';

  @override
  String get moodLow => 'دل بجھا ہوا';

  @override
  String get moodStressed => 'پریشان';

  @override
  String get actionRetry => 'دوبارہ کوشش کریں';

  @override
  String get actionClose => 'بند کریں';

  @override
  String get actionCancel => 'منسوخ کریں';

  @override
  String get actionSave => 'محفوظ کریں';

  @override
  String get actionContinue => 'آگے بڑھیں';

  @override
  String get actionGetHelp => 'مدد حاصل کریں';

  @override
  String get errorOffline =>
      'آپ آف لائن ہیں۔ آپ کا کام اِسی فون میں محفوظ ہے اور رابطہ بحال ہوتے ہی سِنک ہو جائے گا۔';

  @override
  String get errorChatUnreachable =>
      'MindBuddy تک رابطہ نہیں ہو سکا۔ آپ کا پیغام محفوظ ہے۔ دوبارہ کوشش کریں۔';

  @override
  String get errorSomethingWentWrong =>
      'ہماری طرف سے کچھ گڑبڑ ہو گئی۔ آپ کا لکھا ہوا کچھ ضائع نہیں ہوا۔';

  @override
  String get loading => 'ایک لمحہ…';

  @override
  String get demoBannerTitle => 'ڈیمو موڈ';

  @override
  String get demoBannerBody =>
      'یہاں سب کچھ نمونے کا ڈیٹا ہے۔ نہ اکاؤنٹ، نہ انٹرنیٹ، کچھ محفوظ نہیں ہوتا۔';

  @override
  String get notificationCheckInTitle => 'اپنے لیے دس سیکنڈ ہیں؟';

  @override
  String get actionBack => 'واپس';

  @override
  String get actionSkipForNow => 'ابھی رہنے دیں';

  @override
  String get actionCopy => 'کاپی کریں';

  @override
  String get actionCopied => 'کاپی ہو گیا';

  @override
  String get welcomeCheckInTitle => 'دس سیکنڈ میں اپنا حال بتائیں';

  @override
  String get welcomeCheckInBody =>
      'بس اپنے مُوڈ پر ٹیپ کریں۔ یہی سب کچھ ہے۔ باقی ہر چیز ہمیشہ اختیاری ہے۔';

  @override
  String get welcomeTalkTitle => 'جب دل چاہے، بات کریں';

  @override
  String get welcomeTalkBody =>
      'بڈی آپ کی زبان میں سنتا ہے، رومن اردو میں بھی۔ یہ ایک AI ہے، کوئی کاؤنسلر نہیں، اور یہ خود بھی یہی کہتا ہے۔';

  @override
  String get welcomeUnderstandTitle => 'اپنے رجحانات خود دیکھیں';

  @override
  String get welcomeUnderstandBody =>
      'ہفتوں کے دوران آپ کا مُوڈ۔ نہ کوئی اسکور بڑھانا ہے، نہ کوئی سلسلہ ٹوٹنے کا ڈر۔';

  @override
  String get welcomeCreateAccount => 'اکاؤنٹ بنائیں';

  @override
  String get welcomeHaveAccount => 'میرا اکاؤنٹ پہلے سے ہے';

  @override
  String get welcomeNeedHelpNow => 'ابھی مدد چاہیے؟';

  @override
  String welcomePanelOf(int current, int total) {
    return 'پینل $current از $total';
  }

  @override
  String get signUpTitle => 'اپنا اکاؤنٹ بنائیں';

  @override
  String get signUpAction => 'اکاؤنٹ بنائیں';

  @override
  String get fieldNickname => 'پہلا نام یا عرفی نام';

  @override
  String get fieldNicknameHelp =>
      'اختیاری۔ یہ صرف آپ کو سلام کہنے کے لیے استعمال ہوتا ہے۔';

  @override
  String get fieldEmail => 'ای میل';

  @override
  String get fieldPassword => 'پاس ورڈ';

  @override
  String get passwordShow => 'پاس ورڈ دکھائیں';

  @override
  String get passwordHide => 'پاس ورڈ چھپائیں';

  @override
  String get passwordStrengthWeak => 'کمزور — کچھ اور حروف شامل کریں';

  @override
  String get passwordStrengthFair => 'ٹھیک ہے';

  @override
  String get passwordStrengthStrong => 'مضبوط';

  @override
  String get fieldDateOfBirth => 'تاریخِ پیدائش';

  @override
  String get fieldDateOfBirthHelp =>
      'ہم اِسے اِسی فون پر جانچتے ہیں اور صرف یہ محفوظ کرتے ہیں کہ آپ ۱۸ سال یا اُس سے بڑے ہیں۔ تاریخ کبھی محفوظ یا بھیجی نہیں جاتی۔';

  @override
  String get fieldDateOfBirthChoose => 'اپنی تاریخِ پیدائش منتخب کریں';

  @override
  String get errorEmailMissing => 'اپنا ای میل پتہ لکھیں۔';

  @override
  String get errorEmailInvalid => 'یہ ای میل پتہ درست نہیں لگتا۔';

  @override
  String get errorPasswordTooShort => 'کم از کم ۸ حروف استعمال کریں۔';

  @override
  String get errorDateOfBirthMissing =>
      'اپنی تاریخِ پیدائش شامل کریں تاکہ ہم دیکھ سکیں کہ آپ ۱۸ سال یا اُس سے بڑے ہیں۔';

  @override
  String get errorSignUpFailed =>
      'اِن تفصیلات کے ساتھ اکاؤنٹ نہیں بن سکا۔ اگر آپ کا اکاؤنٹ پہلے سے ہے تو لاگ اِن کریں۔';

  @override
  String get underAgeTitle => 'MindBuddy ۱۸ سال اور اُس سے بڑے طلبہ کے لیے ہے';

  @override
  String get underAgeBody =>
      'ہم نے کوئی اکاؤنٹ نہیں بنایا اور کچھ محفوظ نہیں ہوا۔ یہ آپ پر کوئی فیصلہ نہیں — یہ اِس بارے میں ہے کہ یہ ایپ کس کے لیے جانچی اور محفوظ ہے۔';

  @override
  String get underAgeHelpBody =>
      'اگر آپ کو کسی سے بات کرنی ہے تو یہ لوگ ابھی موجود ہیں۔';

  @override
  String get logInTitle => 'خوش آمدید';

  @override
  String get logInAction => 'لاگ اِن کریں';

  @override
  String get logInForgot => 'پاس ورڈ بھول گئے؟';

  @override
  String get errorSignInFailed =>
      'یہ تفصیلات کام نہیں آئیں۔ اِنہیں دیکھ کر دوبارہ کوشش کریں۔';

  @override
  String get verifyTitle => 'اپنا اِن باکس دیکھیں';

  @override
  String get verifyBody =>
      'ہم نے آپ کے ای میل پتے پر ایک لنک بھیجا ہے۔ اُسے کھولیں، پھر یہاں واپس آئیں۔ تصدیق سے پہلے کچھ محفوظ نہیں ہو سکتا۔';

  @override
  String get verifyCheckAgain => 'میں نے تصدیق کر لی';

  @override
  String get verifyNotYet =>
      'ابھی تصدیق نہیں ہوئی۔ ای میل میں موجود لنک کھولیں، پھر دوبارہ کوشش کریں۔';

  @override
  String get verifyResend => 'ای میل دوبارہ بھیجیں';

  @override
  String verifyResendIn(int seconds) {
    return '$seconds سیکنڈ بعد دوبارہ بھیجیں';
  }

  @override
  String get verifySent => 'بھیج دیا گیا۔ پہنچنے میں ایک منٹ لگ سکتا ہے۔';

  @override
  String get verifyCheckSpam => 'نظر نہیں آ رہا؟ اپنا اسپام فولڈر دیکھیں۔';

  @override
  String get verifyUseAnotherAccount => 'کوئی اور اکاؤنٹ استعمال کریں';

  @override
  String get forgotTitle => 'اپنا پاس ورڈ دوبارہ بنائیں';

  @override
  String get forgotBody =>
      'اپنا ای میل پتہ لکھیں، ہم نیا پاس ورڈ بنانے کا لنک بھیج دیں گے۔';

  @override
  String get forgotAction => 'لنک بھیجیں';

  @override
  String get forgotSent =>
      'اگر اُس پتے پر اکاؤنٹ موجود ہے تو لنک راستے میں ہے۔';

  @override
  String get consentTitle => 'MindBuddy کیا محفوظ کرتا ہے';

  @override
  String get consentIntro =>
      'کچھ لکھنے سے پہلے، صاف لفظوں میں۔ یہ سب کچھ آپ بعد میں سیٹنگز سے بدل سکتے ہیں۔';

  @override
  String get consentDataTitle => 'میرا ویل بینگ ڈیٹا محفوظ کریں';

  @override
  String get consentDataBody =>
      'آپ کے چیک اِن، ڈائری، خطوط اور برن آؤٹ کے جواب آپ کے اکاؤنٹ میں محفوظ ہوتے ہیں تاکہ کل بھی موجود ہوں۔';

  @override
  String get consentRequired => 'ضروری — اِس کے بغیر ایپ کا کوئی مطلب نہیں۔';

  @override
  String get consentAiTitle => 'بڈی (AI) سے بات کریں';

  @override
  String get consentAiBody =>
      'آپ کا لکھا پیغام جواب کے لیے بھیجا جاتا ہے۔ جب تک آپ خود آن نہ کریں، بند رہتا ہے۔ باقی سب کچھ اِس کے بغیر بھی چلتا ہے۔';

  @override
  String get consentOptional => 'اختیاری';

  @override
  String get consentNotificationsTitle => 'نرم یاد دہانیاں';

  @override
  String get consentNotificationsBody =>
      'دن میں ایک خاموش یاد دہانی، آپ کے چُنے ہوئے وقت پر، اور کبھی کبھار آپ کے شامل کیے ہوئے امتحان یا خط کے بارے میں ایک۔ رات ۱۱ سے صبح ۸ بجے کے درمیان کبھی نہیں، سوائے امتحان کی صبح کے۔ لاک اسکرین پر آپ کے مُوڈ کا کچھ ظاہر نہیں ہوتا۔';

  @override
  String get consentWhereTitle => 'یہ کہاں جاتا ہے';

  @override
  String get consentWhereEncryptedTitle => 'یہ صرف آپ دیکھ سکتے ہیں';

  @override
  String get consentWhereEncryptedBody =>
      'مُوڈ کے نوٹ، ڈائری، خطوط، چیٹ اور برن آؤٹ کے جواب محفوظ ہونے سے پہلے اِسی فون پر اِنکرپٹ ہو جاتے ہیں۔ ہم اِنہیں پڑھ نہیں سکتے۔';

  @override
  String get consentWherePlainTitle => 'عام ڈیٹا کے طور پر محفوظ';

  @override
  String get consentWherePlainBody =>
      'آپ کا ای میل، عرفی نام، سیٹنگز، امتحان کی تاریخیں، مُوڈ، اسٹریس، نیند اور ٹیگز۔ جو شخص اِس ایپ کا Firebase پروجیکٹ چلا رہا ہے، وہ تکنیکی طور پر اِنہیں پڑھ سکتا ہے۔';

  @override
  String get consentWhereChatTitle => 'آپ کا چیٹ پیغام، جواب ملنے تک';

  @override
  String get consentWhereChatBody =>
      'HTTPS کے ذریعے ہمارے سرور اور AI ماڈل کو بھیجا جاتا ہے۔ ہم اِسے نہ محفوظ کرتے ہیں نہ لاگ کرتے ہیں۔ آپ کا نام، ای میل، ڈائری کا متن یا برن آؤٹ اسکور ہم کبھی نہیں بھیجتے۔';

  @override
  String get consentNoUniversity =>
      'آپ کی یونیورسٹی اِن میں سے کچھ نہیں دیکھتی۔ ایسی کوئی سہولت ہے ہی نہیں اور نہ اُن کے لیے کوئی ایکسپورٹ۔';

  @override
  String get consentNotTherapy =>
      'MindBuddy اسکریننگ اور سہارا دیتا ہے۔ یہ کبھی تشخیص نہیں کرتا، اور کسی اصل انسان کا متبادل نہیں۔';

  @override
  String get consentAgree => 'میں متفق ہوں — شروع کریں';

  @override
  String get consentReadPrivacy => 'مکمل پرائیویسی صفحہ پڑھیں';

  @override
  String get recoveryTitle => 'آپ کا ریکوری کوڈ';

  @override
  String get recoveryWhy =>
      'یہ کوڈ آپ کے لکھے ہوئے ہر لفظ کی چابی ہے۔ یہ آپ کے فون پر بنتا ہے اور ہمیں کبھی نہیں بھیجا جاتا۔';

  @override
  String get recoveryWarn =>
      'اِسے کسی محفوظ جگہ لکھ لیں۔ اگر یہ گم ہو گیا اور آپ نے فون بدل لیا تو آپ کے نوٹ، ڈائری، خطوط اور چیٹ دوبارہ نہیں کھل سکیں گے — ہم بھی نہیں کھول سکیں گے۔';

  @override
  String get recoverySaveSomewhere =>
      'اِسے اپنے پاس ورڈ مینیجر میں کاپی کریں، یا کاغذ پر لکھ لیں۔';

  @override
  String get recoveryIveSavedIt => 'میں نے محفوظ کر لیا';

  @override
  String get recoveryConfirmTitle => 'بس تصدیق کے لیے';

  @override
  String recoveryConfirmBody(int first, int second) {
    return 'اپنے کوڈ کا گروپ $first اور گروپ $second لکھیں۔';
  }

  @override
  String recoveryGroupLabel(int number) {
    return 'گروپ $number';
  }

  @override
  String get recoveryConfirmWrong =>
      'یہ مطابقت نہیں رکھتا۔ اوپر دیا کوڈ دیکھ کر دوبارہ کوشش کریں۔';

  @override
  String get recoveryConfirmAction => 'سیٹ اپ مکمل کریں';

  @override
  String get recoveryShowAgain => 'کوڈ دوبارہ دکھائیں';

  @override
  String get restoreTitle => 'اپنا ریکوری کوڈ لکھیں';

  @override
  String get restoreBody =>
      'اِس اکاؤنٹ کی چابی پہلے سے موجود ہے، جو کسی اور فون پر بنی تھی۔ وہ کوڈ لکھیں جو آپ نے محفوظ کیا تھا، آپ کا لکھا ہوا سب کچھ دوبارہ کھل جائے گا۔';

  @override
  String get restoreAction => 'میرا ڈیٹا بحال کریں';

  @override
  String get restoreInvalid =>
      'یہ کوڈ درست نہیں لگتا۔ دیکھیں کہیں کوئی حرف رہ تو نہیں گیا یا آگے پیچھے تو نہیں ہو گیا۔';

  @override
  String get restoreStartFresh => 'میرے پاس کوڈ نہیں ہے';

  @override
  String get restoreStartFreshTitle => 'نئے سرے سے شروع کریں؟';

  @override
  String get restoreStartFreshBody =>
      'پہلے سے محفوظ سب کچھ ہمیشہ کے لیے بند رہے گا۔ نئے چیک اِن، نوٹ اور خطوط نئے کوڈ کے ساتھ معمول کے مطابق چلیں گے۔ ہم نہ یہ واپس کر سکتے ہیں نہ پرانی تحریریں بحال کر سکتے ہیں۔';

  @override
  String get restoreStartFreshConfirm => 'نئے سرے سے شروع کریں';

  @override
  String get setupSemesterTitle => 'کچھ اختیاری تفصیلات';

  @override
  String get setupSemesterBody =>
      'اِن سے تجاویز آپ کے سمسٹر کے مطابق بہتر ہو جاتی ہیں۔ چھوڑ دیں تو بھی کچھ خراب نہیں ہوتا۔';

  @override
  String get fieldUniversity => 'یونیورسٹی';

  @override
  String get universityOther => 'دیگر';

  @override
  String get fieldSemesterEnd => 'سمسٹر ختم ہونے کی تاریخ';

  @override
  String get fieldSemesterEndHelp =>
      'یہ ایگزام موڈ اور آرام کی تجاویز کے لیے استعمال ہوتی ہے۔';

  @override
  String get fieldChatLanguage => 'بڈی جواب دے';

  @override
  String get chatLanguageAuto => 'جس زبان میں میں لکھوں';

  @override
  String get chatLanguageEnglish => 'انگریزی';

  @override
  String get chatLanguageUrdu => 'اردو';

  @override
  String get chatLanguageRomanUrdu => 'رومن اردو';

  @override
  String get fieldReminderTime => 'روزانہ یاد دہانی';

  @override
  String get reminderOff => 'بند';

  @override
  String get setupSemesterSave => 'محفوظ کر کے آگے بڑھیں';

  @override
  String get setupDone => 'سب تیار ہے';

  @override
  String get splashSettingUp => 'تیاری ہو رہی ہے…';

  @override
  String get errorMissingKey =>
      'اِس فون پر ابھی آپ کا ریکوری کوڈ موجود نہیں، اِس لیے اِنکرپٹ شدہ تحریریں یہاں نہیں کھل سکتیں۔ آپ اِسے سیٹنگز میں لکھ سکتے ہیں۔';

  @override
  String get errorDecryptionFailed =>
      'یہ تحریر اِس فون پر نہیں کھل سکی۔ ہو سکتا ہے یہاں استعمال ہونے والا ریکوری کوڈ کسی اور اکاؤنٹ کا ہو۔';

  @override
  String get errorPermissionDenied =>
      'آپ کے فون نے اِس کی اجازت نہیں دی۔ آپ اِسے فون کی سیٹنگز میں بدل سکتے ہیں۔';

  @override
  String get errorNotSignedIn =>
      'آپ سائن آؤٹ ہو گئے ہیں۔ دوبارہ لاگ اِن کریں، کچھ ضائع نہیں ہوگا۔';

  @override
  String homeGreeting(String name) {
    return 'ہیلو $name';
  }

  @override
  String get homeGreetingNoName => 'ہیلو';

  @override
  String get homeQuestion => 'آج آپ کیسے ہیں؟';

  @override
  String get homeHeadlineGreat => 'بہت خوب۔ آج کیا اچھا ہوا؟';

  @override
  String get homeHeadlineCalm => 'سکون ہے۔ یہ بھی بہت کچھ ہے۔';

  @override
  String get homeHeadlineMeh => 'پھیکا دن بھی ایک دن ہوتا ہے۔';

  @override
  String get homeHeadlineLow => 'آج دل بھاری ہے۔ میں یہیں ہوں۔';

  @override
  String get homeHeadlineStressed => 'ایک ساتھ بہت کچھ سنبھالنا پڑ رہا ہے۔';

  @override
  String homeCheckedInAt(String time) {
    return '$time بجے چیک اِن کیا';
  }

  @override
  String homeCheckedInAgain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آج $count چیک اِن',
      one: 'آج ۱ چیک اِن',
    );
    return '$_temp0';
  }

  @override
  String get homeUpdate => 'تبدیل کریں';

  @override
  String get homeSuggestionTitle => 'ایک چھوٹی سی بات';

  @override
  String homeSuggestionMinutes(int minutes) {
    return '$minutes منٹ';
  }

  @override
  String get homeSuggestionDoIt => 'کھولیں';

  @override
  String get homeSuggestionHelpful => 'کیا اِس سے فائدہ ہوا؟';

  @override
  String get homeSuggestionYes => 'ہاں';

  @override
  String get homeSuggestionNo => 'خاص نہیں';

  @override
  String get homeSuggestionThanks => 'نوٹ کر لیا۔ ایسی ہی مزید تجاویز دوں گا۔';

  @override
  String get homeSuggestionNoted => 'نوٹ کر لیا۔ ایسی تجاویز کم دوں گا۔';

  @override
  String get homeCheckInFailed =>
      'یہ محفوظ نہیں ہوا۔ شاید فون آف لائن ہے — ایک بار پھر کوشش کریں۔';

  @override
  String get checkInDetailsTitle => 'آج کے بارے میں کچھ اور؟';

  @override
  String get checkInDetailsBody =>
      'سب اختیاری ہے۔ آپ کا مُوڈ پہلے ہی محفوظ ہو چکا ہے۔';

  @override
  String get checkInStress => 'تناؤ';

  @override
  String get checkInStressNotSaid => 'نہیں بتایا';

  @override
  String checkInStressValue(int value) {
    return '۱۰ میں سے $value';
  }

  @override
  String get checkInStressAdd => 'تناؤ شامل کریں';

  @override
  String get checkInSleep => 'نیند';

  @override
  String checkInSleepValue(String hours) {
    return '$hours گھنٹے';
  }

  @override
  String get checkInSleepAdd => 'نیند شامل کریں';

  @override
  String get checkInTags => 'یہ کس بارے میں ہے؟';

  @override
  String checkInTagsHelp(int max) {
    return 'زیادہ سے زیادہ $max، اپنے بنائے ہوئے ملا کر۔';
  }

  @override
  String checkInTagsFull(int max) {
    return '$max ہو گئے۔ نیا شامل کرنے کے لیے ایک ہٹائیں۔';
  }

  @override
  String get checkInCustomTag => 'اپنا شامل کریں';

  @override
  String get checkInCustomTagAdd => 'شامل کریں';

  @override
  String get checkInNote => 'چاہیں تو کچھ لکھ لیں';

  @override
  String get checkInNoteOnlyYou => 'یہ صرف آپ دیکھ سکتے ہیں';

  @override
  String checkInNoteRemaining(int remaining) {
    return '$remaining حروف باقی';
  }

  @override
  String get checkInDelete => 'یہ چیک اِن حذف کریں';

  @override
  String get checkInDeleteTitle => 'حذف کر دیں؟';

  @override
  String get checkInDeleteBody =>
      'اِس سے آج کا اندراج ہٹ جائے گا۔ اور کچھ نہیں بدلے گا، اور آپ جب چاہیں دوبارہ چیک اِن کر سکتے ہیں۔';

  @override
  String get checkInDeleted => 'حذف ہو گیا۔';

  @override
  String get checkInSaved => 'محفوظ ہو گیا۔';

  @override
  String get checkInSavedOffline =>
      'اِس فون پر محفوظ ہو گیا۔ آن لائن ہوتے ہی سِنک ہو جائے گا۔';

  @override
  String get tagExams => 'امتحان';

  @override
  String get tagAssignments => 'اسائنمنٹس';

  @override
  String get tagGpa => 'جی پی اے';

  @override
  String get tagGroupProject => 'گروپ پروجیکٹ';

  @override
  String get tagClasses => 'کلاسیں';

  @override
  String get tagHostel => 'ہاسٹل';

  @override
  String get tagHomesick => 'گھر کی یاد';

  @override
  String get tagFamily => 'گھر والے';

  @override
  String get tagFriends => 'دوست';

  @override
  String get tagRelationship => 'تعلق';

  @override
  String get tagMoney => 'پیسے';

  @override
  String get tagCareer => 'کیریئر';

  @override
  String get tagHealth => 'صحت';

  @override
  String get tagSleep => 'نیند';

  @override
  String get tagFaith => 'ایمان';

  @override
  String get tagOutdoors => 'باہر کھلی فضا';

  @override
  String get safetyUrgentHeadlineFallback =>
      'آپ نے مجھے بتایا، یہ بہت اچھا کیا';

  @override
  String get safetyUrgentBodyFallback =>
      'اِس وقت آپ کو کسی حقیقی اِنسان کے ساتھ کی ضرورت ہے۔ براہِ کرم اِن میں سے کسی کو کال کریں۔ اگر آپ کو خطرہ محسوس ہو رہا ہے تو ایمرجنسی سروسز کو کال کریں یا اپنے قریب کسی کے پاس چلے جائیں۔';

  @override
  String get safetyConcernHeadlineFallback =>
      'کیا کسی سے بات کرنا اچھا رہے گا؟';

  @override
  String get safetyConcernBodyFallback =>
      'آپ کو سب کچھ بتانے کی ضرورت نہیں، اور کال کرنے کے لیے کسی بحران میں ہونا بھی ضروری نہیں۔';

  @override
  String get safetyCallHelpline => 'ہیلپ لائن پر کال کریں';

  @override
  String get safetyCallEmergency => 'ایمرجنسی سروسز کو کال کریں';

  @override
  String get safetyMessageTrusted => 'کسی بھروسے والے کو پیغام بھیجیں';

  @override
  String get safetyAddTrustedContact => 'کسی بھروسے والے کو شامل کریں';

  @override
  String get safetyNoteSupport => 'جو آپ نے لکھا، وہ لکھنا آسان نہیں ہوتا۔';

  @override
  String get trustedContactTitle => 'کوئی جس پر آپ کو بھروسہ ہو';

  @override
  String get trustedContactBody =>
      'ایک شخص، جس تک ایپ مشکل دن میں آپ کو جلدی پہنچا سکے۔';

  @override
  String get trustedContactPrivacy =>
      'یہ اِسی فون پر رہتا ہے۔ کہیں اَپ لوڈ نہیں ہوتا، اور مائنڈ بڈی خود سے کسی کو پیغام یا کال نہیں کرتا — یہ صرف آپ کی میسجنگ ایپ ایک مسودے کے ساتھ کھولتا ہے، جسے آپ بدل سکتے ہیں۔';

  @override
  String get trustedContactName => 'اُن کا نام';

  @override
  String get trustedContactPhone => 'اُن کا نمبر';

  @override
  String get trustedContactPhoneHelp =>
      'اگر معلوم ہو تو کنٹری کوڈ کے ساتھ، جیسے +92۔';

  @override
  String get trustedContactInvalid => 'یہ ابھی فون نمبر نہیں لگ رہا۔';

  @override
  String get trustedContactSaved => 'اِس فون پر محفوظ ہو گیا۔';

  @override
  String get trustedContactRemove => 'یہ رابطہ ہٹا دیں';

  @override
  String get chatTitle => 'مائنڈ بڈی';

  @override
  String get chatNotATherapist => 'اے آئی دوست، معالج نہیں';

  @override
  String get chatMenu => 'چیٹ کے اختیارات';

  @override
  String get chatClearAll => 'تمام پیغامات صاف کریں';

  @override
  String get chatClearAllTitle => 'یہ گفتگو صاف کر دیں؟';

  @override
  String get chatClearAllBody =>
      'ہر پیغام چلا جائے گا، اِس فون سے بھی اور آپ کے اکاؤنٹ سے بھی۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String get chatSend => 'بھیجیں';

  @override
  String get chatStop => 'روکیں';

  @override
  String get chatDelete => 'حذف کریں';

  @override
  String get chatReportReply => 'اِس جواب کی شکایت کریں';

  @override
  String get chatReported => 'شکایت درج ہو گئی';

  @override
  String get chatInputHint => 'جو دل میں ہے لکھیں';

  @override
  String get chatEmptyHeadline => 'میں سن رہا ہوں';

  @override
  String get chatEmptyBody =>
      'بتائیے آج کیسا گزرا، یا بس سلام کہہ دیجیے۔ میں اے آئی ہوں، اِس لیے ہر بار ٹھیک نہیں سمجھ پاؤں گا — مگر جلدی نہیں مچاؤں گا۔';

  @override
  String get chatBundledLabel =>
      'یہ ایپ میں پہلے سے لکھا ہے، اے آئی کا جواب نہیں';

  @override
  String get chatFixedSafetyLabel =>
      'یہ ایپ کا طے شدہ پیغام ہے، اے آئی کا نہیں';

  @override
  String get chatConsentTitle => 'مائنڈ بڈی سے بات کرنی ہے؟';

  @override
  String get chatConsentBody =>
      'بات چیت میں آپ کا پیغام ہمارے سرور اور پھر اے آئی ماڈل تک جاتا ہے۔ جب تک آپ خود نہ کھولیں یہ بند رہتا ہے، اور اِس کے بغیر بھی باقی ایپ پوری چلتی ہے۔';

  @override
  String get chatConsentWhatIsSent =>
      'کیا جاتا ہے: آپ کا لکھا پیغام، اور آپ کا مُوڈ، تناؤ کا درجہ اور مقامی وقت۔ کیا کبھی نہیں جاتا: آپ کا نام، ای میل، جرنل، نوٹس اور برن آؤٹ اسکور۔';

  @override
  String get chatConsentTurnOn =>
      'آپ اِسے سیٹنگز میں ’اے آئی چیٹ‘ کے نیچے کھول سکتے ہیں۔';

  @override
  String get chatConsentOpenJournal => 'اِس کے بجائے جرنل میں لکھیں';

  @override
  String get chatConsentOpenCalm => 'اِس کے بجائے کام ویلا کھولیں';

  @override
  String get chatLimitReached => 'آج کے پیغام ختم ہو گئے۔ کل پھر حاضر ہوں گا۔';

  @override
  String get journalTitle => 'جرنل';

  @override
  String get journalOnlyYou =>
      'یہ صرف آپ دیکھ سکتے ہیں — اِسی فون پر اِنکرپٹ شدہ';

  @override
  String get journalNew => 'کچھ لکھیں';

  @override
  String get journalPromptToday => 'آج کا سوال';

  @override
  String get journalSearch => 'اپنے جرنل میں تلاش کریں';

  @override
  String get journalFilterAll => 'سب';

  @override
  String get journalEmptyHeadline => 'ابھی یہاں کچھ نہیں';

  @override
  String get journalEmptyBody =>
      'یہ آپ کا اپنا ہے۔ ایک سطر لکھیں، ایک صفحہ، یا کچھ بھی نہیں — یہاں کوئی سلسلہ ٹوٹنے کا ڈر نہیں۔';

  @override
  String get journalNoMatchHeadline => 'اِس سے کوئی اندراج نہیں ملا';

  @override
  String get journalNoMatchBody =>
      'تلاش اِسی فون پر آپ کے اپنے الفاظ میں ہوتی ہے۔ کوئی اور لفظ آزمائیں۔';

  @override
  String get journalErrorHeadline => 'آپ کا جرنل نہیں کھل سکا';

  @override
  String get journalErrorBody =>
      'کچھ ضائع نہیں ہوا۔ عموماً اِس کا مطلب ہے کہ پڑھتے ہوئے رابطہ ٹوٹ گیا۔';

  @override
  String get journalDelete => 'یہ اندراج حذف کریں';

  @override
  String get journalDeleted => 'اندراج حذف ہو گیا';

  @override
  String get journalUndo => 'واپس لائیں';

  @override
  String get journalSaved => 'محفوظ ہو گیا';

  @override
  String get journalTitleOptional => 'عنوان (اختیاری)';

  @override
  String get journalWriteHint =>
      'جو دل میں ہے۔ اِسے آپ کے سوا کوئی نہیں پڑھتا۔';

  @override
  String get journalHowWasIt => 'کیسا رہا؟';

  @override
  String get journalDraftRestored => 'جہاں چھوڑا تھا وہیں سے اُٹھا لیا۔';

  @override
  String get actionNext => 'آگے';

  @override
  String get burnoutTitle => 'برن آؤٹ جانچ';

  @override
  String get burnoutIntroHeadline => 'یہ ایک جانچ ہے، تشخیص نہیں';

  @override
  String get burnoutIntroBody =>
      'چار حصوں میں پچیس سوال، تقریباً پانچ منٹ۔ آپ پیچھے جا سکتے ہیں، اور کسی بھی وقت رُک سکتے ہیں۔';

  @override
  String get burnoutWhatItIs => 'یہ کیا ناپتا ہے';

  @override
  String get burnoutWhatItIsBody =>
      'آپ کتنا تھکے ہوئے محسوس کر رہے ہیں — اپنے آپ میں، پڑھائی کے بارے میں، ہم جماعتوں کے ساتھ، اور اساتذہ کے ساتھ۔ یہ نہیں بتا سکتا کہ آپ کو کوئی بیماری ہے، اور یہ کوئی طبی نتیجہ نہیں۔';

  @override
  String get burnoutOverallIsAppOnly =>
      'مجموعی ایک عدد اِس ایپ کا اپنا خلاصہ ہے۔ اصل سوالنامہ چار حصوں کے نمبر دیتا ہے، کوئی کُل نہیں۔';

  @override
  String get burnoutSourceTitle => 'سوال کہاں سے لیے گئے ہیں';

  @override
  String get burnoutDraftWording =>
      'مسودہ الفاظ: یہ سوال شائع شدہ موضوعات سے لکھے گئے عارضی متبادل ہیں، اصل شائع شدہ سوال نہیں۔ نتیجہ ایپ آزمانے کے لیے ہے، اِس پر بھروسہ کرنے کے لیے نہیں۔';

  @override
  String get burnoutStart => 'جانچ شروع کریں';

  @override
  String get burnoutContinue => 'جہاں چھوڑا تھا وہیں سے جاری رکھیں';

  @override
  String get burnoutProgressKept =>
      'جب تک آپ اِسے مکمل کرتے ہیں، آپ کے جواب سات دن تک اِسی فون پر رہتے ہیں۔';

  @override
  String get burnoutLastResult => 'آپ کا پچھلا نتیجہ';

  @override
  String get burnoutOpenLastResult => 'وہ نتیجہ کھولیں';

  @override
  String get burnoutTakenToday => 'آج کی گئی';

  @override
  String burnoutTakenDaysAgo(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن پہلے کی گئی، $date',
      one: 'کل کی گئی، $date',
    );
    return '$_temp0';
  }

  @override
  String burnoutEarlyNote(String date) {
    return 'آپ نے یہ حال ہی میں کی تھی — اگلی $date کو متوقع ہے۔ آپ ابھی بھی کر سکتے ہیں، مگر قریب قریب دو جانچیں بہت کم بتاتی ہیں۔';
  }

  @override
  String get burnoutLoadFailed =>
      'سوال لوڈ نہیں ہو سکے۔ آپ کے پہلے کے جوابات پر کوئی اثر نہیں پڑا۔';

  @override
  String get burnoutResumed => 'جہاں چھوڑا تھا وہیں سے اُٹھا لیا۔';

  @override
  String burnoutQuestionOf(int current, int total) {
    return 'سوال $current، کل $total میں سے';
  }

  @override
  String burnoutPartOf(String part) {
    return 'حصہ: $part';
  }

  @override
  String get burnoutAnswerAlways => 'ہمیشہ';

  @override
  String get burnoutAnswerOften => 'اکثر';

  @override
  String get burnoutAnswerSometimes => 'کبھی کبھی';

  @override
  String get burnoutAnswerRarely => 'شاذ و نادر';

  @override
  String get burnoutAnswerNever => 'کبھی نہیں';

  @override
  String get burnoutSeeResult => 'اپنا نتیجہ دیکھیں';

  @override
  String get burnoutResultTitle => 'آپ کا نتیجہ';

  @override
  String get burnoutOverall => 'مجموعی';

  @override
  String get burnoutScalePersonal => 'ذاتی';

  @override
  String get burnoutScaleStudies => 'پڑھائی';

  @override
  String get burnoutScaleClassmates => 'ہم جماعت';

  @override
  String get burnoutScaleTeachers => 'اساتذہ';

  @override
  String get burnoutBandLow => 'کم';

  @override
  String get burnoutBandModerate => 'درمیانہ';

  @override
  String get burnoutBandHigh => 'زیادہ';

  @override
  String get burnoutBandSevere => 'شدید';

  @override
  String burnoutBarSemantics(String scale, String score, String band) {
    return '$scale: سو میں سے $score، $band';
  }

  @override
  String get burnoutHoldingUp => 'آپ ٹھیک سنبھالے ہوئے ہیں';

  @override
  String get burnoutHoldingUpBody =>
      'آپ جو بھی کر رہے ہیں وہ کام کر رہا ہے۔ جان لیں کہ وہ کیا ہے، تاکہ آپ اُسے جاری رکھ سکیں۔';

  @override
  String get burnoutRunningHot => 'کچھ دباؤ زیادہ ہے';

  @override
  String get burnoutRunningHotBody =>
      'آپ پر معمول سے زیادہ بوجھ ہے۔ نیچے تین چھوٹی باتیں ہیں — کوئی منصوبہ نہیں، بس شروعات کی جگہ۔';

  @override
  String get burnoutRunningVeryHot => 'دباؤ کافی زیادہ ہے';

  @override
  String get burnoutRunningVeryHotBody =>
      'یہ اُٹھانے کے لیے بہت کچھ ہے۔ کسی کاؤنسلر سے بات کرنا واقعی مفید ہو گا، اور نیچے دی گئی تین چھوٹی باتیں بھی کرنے کے قابل ہیں۔';

  @override
  String burnoutStepsTitle(String part) {
    return '$part کے لیے تین چھوٹے قدم';
  }

  @override
  String get burnoutTalkItThrough => 'بات کر لیں';

  @override
  String get burnoutFindAPerson => 'کسی سے رابطہ کریں';

  @override
  String get burnoutNotADiagnosis =>
      'یہ ایک جانچ کا سوالنامہ ہے۔ یہ بتاتا ہے کہ آپ اِن دنوں کیسا محسوس کر رہے ہیں — یہ نہیں کہتا کہ آپ کو کچھ ہے، اور یہ صرف ایک ماہر ہی بتا سکتا ہے۔';

  @override
  String get burnoutPreviousResult => 'پچھلی بار';

  @override
  String burnoutPreviousOn(String date, String score) {
    return '$date: مجموعی $score';
  }

  @override
  String get burnoutPreviousNote =>
      'دو جانچیں دو لمحے ہیں، کوئی رُخ نہیں۔ ایک سمسٹر بھر کی جانچیں کچھ معنی رکھنے لگتی ہیں۔';

  @override
  String get burnoutResultMissingHeadline => 'وہ نتیجہ یہاں نہیں ہے';

  @override
  String get burnoutResultMissingBody =>
      'ہو سکتا ہے یہ ابھی سِنک ہو رہا ہو، یا کسی اور ریکوری کوڈ سے لکھا گیا ہو۔ آپ کے باقی نتائج پر کوئی اثر نہیں۔';

  @override
  String get burnoutCardReady => 'جب آپ تیار ہوں';

  @override
  String get burnoutCardContinue => 'جاری رکھیں';

  @override
  String burnoutCardNext(String date) {
    return 'اگلی $date کو';
  }

  @override
  String get insightsTitle => 'جائزہ';

  @override
  String get insightsRangeWeek => 'اِس ہفتے';

  @override
  String get insightsRangeMonth => 'اِس مہینے';

  @override
  String get insightsRangeSemester => 'اِس سمسٹر';

  @override
  String get insightsEmptyHeadline => 'ابھی دکھانے کو کچھ نہیں';

  @override
  String get insightsEmptyBody =>
      'چند بار چیک اِن کریں، پھر یہاں دکھنے لگے گا کہ آپ کے ہفتے اصل میں کیسے گزرے۔';

  @override
  String get insightsGoCheckIn => 'جا کر چیک اِن کریں';

  @override
  String get insightsErrorHeadline => 'کچھ دن لوڈ نہیں ہو سکے';

  @override
  String get insightsErrorBody =>
      'نیچے جو ہے وہ ادھورا ہو سکتا ہے۔ کچھ ضائع نہیں ہوا۔';

  @override
  String insightsNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اور چیک اِن، پھر میں آپ کو کوئی پیٹرن دکھا سکوں گا',
      one: 'ایک اور چیک اِن، پھر میں آپ کو کوئی پیٹرن دکھا سکوں گا',
    );
    return '$_temp0';
  }

  @override
  String get insightsNeedMoreBody =>
      'کوئی جلدی نہیں، اور دن چھوڑ دینے سے کچھ ضائع نہیں ہوتا۔';

  @override
  String get insightsLiftedLater =>
      'اِس عرصے کے دوسرے حصے میں آپ کا مزاج بہتر ہوا';

  @override
  String get insightsDippedLater =>
      'اِس عرصے کے دوسرے حصے میں آپ کا مزاج کچھ گرا';

  @override
  String insightsBrightestWeekday(String day) {
    return '$day آپ کے سب سے ہلکے دن رہے ہیں';
  }

  @override
  String insightsHeaviestWeekday(String day) {
    return '$day آپ کے سب سے بھاری دن رہے ہیں';
  }

  @override
  String get insightsStressEased => 'اِس عرصے میں آپ کا دباؤ کم ہوا';

  @override
  String get insightsStressRose => 'اِس عرصے میں آپ کا دباؤ بڑھا';

  @override
  String insightsMostlyOneMood(String mood) {
    return 'اِس عرصے میں زیادہ تر $mood دن رہے';
  }

  @override
  String get insightsSteady => 'مجموعی طور پر کافی حد تک ایک جیسا';

  @override
  String get insightsMoodByDay => 'روز بہ روز مزاج';

  @override
  String get insightsStress => 'دباؤ';

  @override
  String get insightsMoodShare => 'مزاج کا تناسب';

  @override
  String get insightsCalendar => 'پچھلے چند ہفتے';

  @override
  String get insightsPatterns => 'کیا کس کے ساتھ چلتا ہے';

  @override
  String get insightsPatternsNone =>
      'ابھی کوئی واضح پیٹرن نہیں۔ یہ بالکل عام بات ہے۔';

  @override
  String insightsPatternsNeedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'چیک اِن والے $count اور دن، پھر میں پیٹرن ڈھونڈنا شروع کر سکوں گا',
      one: 'چیک اِن والا ایک اور دن، پھر میں پیٹرن ڈھونڈنا شروع کر سکوں گا',
    );
    return '$_temp0';
  }

  @override
  String get insightsPatternShortSleepWorse =>
      'جن راتوں میں نیند چھ گھنٹے سے کم ہوتی ہے، اُن دنوں آپ کا دن عموماً بھاری ہوتا ہے۔';

  @override
  String get insightsPatternShortSleepBetter =>
      'جن راتوں میں نیند چھ گھنٹے سے کم ہوتی ہے، اُن دنوں آپ کا دن کچھ ہلکا ہوتا ہے — یہ نتیجہ نہیں، دوبارہ دیکھنے کی بات ہے۔';

  @override
  String insightsPatternTagWorse(String tag) {
    return 'جن دنوں آپ نے $tag لگایا، وہ عموماً باقی دنوں سے بھاری رہے۔';
  }

  @override
  String insightsPatternTagBetter(String tag) {
    return 'جن دنوں آپ نے $tag لگایا، وہ عموماً باقی دنوں سے ہلکے رہے۔';
  }

  @override
  String insightsPatternWeekdayWorse(String day) {
    return '$day عموماً آپ کے باقی دنوں سے بھاری رہتے ہیں۔';
  }

  @override
  String insightsPatternWeekdayBetter(String day) {
    return '$day عموماً آپ کے باقی دنوں سے ہلکے رہتے ہیں۔';
  }

  @override
  String get insightsBurnoutHistory => 'برن آؤٹ جانچیں';

  @override
  String get insightsBurnoutEmpty => 'اِس عرصے میں کوئی برن آؤٹ جانچ نہیں۔';

  @override
  String insightsBurnoutPoint(String date, String score) {
    return '$date، مجموعی $score';
  }

  @override
  String get insightsMoodChartEmpty =>
      'روز بہ روز مزاج۔ اِس عرصے میں کوئی چیک اِن نہیں۔';

  @override
  String insightsMoodChartSummary(int days, int total, String average) {
    return 'روز بہ روز مزاج۔ $total میں سے $days دن چیک اِن والے ہیں، ایک سے پانچ کے ڈسپلے پیمانے پر اوسط $average۔';
  }

  @override
  String get insightsStressChartEmpty =>
      'آپ نے اِس عرصے میں دباؤ کا سوال نہیں بھرا۔ یہ ہمیشہ اختیاری ہے۔';

  @override
  String insightsStressChartSummary(int days, String average) {
    return 'دس میں سے دباؤ۔ $days دن بھرے گئے، اوسط $average۔';
  }

  @override
  String get insightsShareEmpty => 'اِس عرصے میں ابھی کوئی چیک اِن نہیں۔';

  @override
  String insightsSharePart(String mood, int percent) {
    return '$mood $percent فیصد';
  }

  @override
  String insightsCalendarSummary(int days, int total) {
    return 'پچھلے $total دنوں کا کیلنڈر۔ اُن میں سے $days دن چیک اِن والے ہیں۔';
  }

  @override
  String get insightsAboutTitle => 'اِن اعداد کے بارے میں';

  @override
  String get insightsAboutScale =>
      'ایک سے پانچ کا پیمانہ صرف چارٹ بنانے کا طریقہ ہے: دباؤ 1 اور بہترین 5۔ یہ آپ کے دن کا نمبر نہیں، اور 2 کوئی ناکامی نہیں۔';

  @override
  String get insightsAboutPatterns =>
      'پیٹرن تبھی دکھایا جاتا ہے جب کم از کم چودہ دن چیک اِن والے ہوں، موازنے کے ہر طرف کم از کم پانچ دن ہوں، اور فرق واضح ہو۔ تب بھی یہ \"عموماً\" کہتا ہے — یہ نہیں بتا سکتا کہ کس چیز نے کیا کیا۔';

  @override
  String get insightsAboutOnDevice =>
      'یہ سب آپ کے فون پر آپ کے اپنے چیک اِن سے نکالا جاتا ہے۔ اِس میں سے کچھ کہیں نہیں بھیجا جاتا۔';

  @override
  String get calmTitle => 'سکون کا گوشہ';

  @override
  String get calmSubtitle =>
      'چھوٹی چھوٹی باتیں جو مدد کرتی ہیں، سب بغیر سگنل کے دستیاب۔';

  @override
  String get calmOffline =>
      'یہ سب آف لائن کام کرتی ہیں۔ یہاں آپ جو کرتے ہیں وہ کہیں نہیں بھیجا جاتا۔';

  @override
  String calmMinutes(int minutes) {
    return '$minutes منٹ';
  }

  @override
  String get calmLongerExhale => 'لمبا سانس چھوڑنا';

  @override
  String get calmLongerExhaleBody =>
      'چار گن کر اندر، چھ گن کر باہر۔ دونوں میں آسان — جب سانس پہلے ہی تنگ ہو تو یہی کریں۔';

  @override
  String get calmBoxBreathing => 'باکس سانس';

  @override
  String get calmBoxBreathingBody =>
      'چار اندر، چار روکیں، چار باہر، چار روکیں۔ جب ذہن دوڑ رہا ہو تو سنبھالتا ہے۔';

  @override
  String get calmGrounding => 'پانچ حواس';

  @override
  String get calmGroundingBody =>
      'پانچ چیزیں جو آپ دیکھ سکتے ہیں، چار جو محسوس کر سکتے ہیں، تین جو سن سکتے ہیں، دو جو سونگھ سکتے ہیں، ایک جو چکھ سکتے ہیں۔';

  @override
  String get calmDizzyNote =>
      'اگر چکر آئے تو رُک جائیں۔ سانس کی ورزش سے کچھ لوگوں کا سر ہلکا ہو جاتا ہے، اور رُک جانے میں کوئی حرج نہیں۔';

  @override
  String get calmStart => 'شروع کریں';

  @override
  String get calmPause => 'روکیں';

  @override
  String get calmFinishNow => 'یہیں ختم کریں';

  @override
  String get calmAgain => 'دوبارہ کریں';

  @override
  String get calmBreatheIn => 'سانس اندر لیں';

  @override
  String get calmBreatheOut => 'سانس باہر چھوڑیں';

  @override
  String get calmHold => 'روکیں';

  @override
  String get calmDone => 'ہو گیا';

  @override
  String calmRoundOf(int current, int total) {
    return 'دور $current، کل $total میں سے';
  }

  @override
  String calmRoundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دور',
      one: 'ایک دور',
    );
    return '$_temp0';
  }

  @override
  String get calmHaptics => 'ہر تبدیلی پر ہلکا ارتعاش';

  @override
  String get calmDidThatHelp => 'کیا اِس سے کچھ مدد ملی؟';

  @override
  String get calmHelpedYes => 'ہاں';

  @override
  String get calmHelpedABit => 'کچھ حد تک';

  @override
  String get calmHelpedNo => 'خاص نہیں';

  @override
  String get calmThanks => 'نوٹ کر لیا، شکریہ۔';

  @override
  String calmGroundingStepOf(int current, int total) {
    return 'قدم $current، کل $total میں سے';
  }

  @override
  String calmGroundingSee(int count) {
    return '$count چیزیں جو آپ دیکھ سکتے ہیں';
  }

  @override
  String get calmGroundingSeeBody =>
      'اِدھر اُدھر دیکھیں اور دل میں اُن کے نام لیں۔ معمولی چیزیں بھی گنتی ہیں — دروازے کا ہینڈل، رنگ میں پڑی دراڑ۔';

  @override
  String calmGroundingFeel(int count) {
    return '$count چیزیں جو آپ محسوس کر سکتے ہیں';
  }

  @override
  String get calmGroundingFeelBody =>
      'فرش پر آپ کے پاؤں، کرسی، آستین کا کپڑا، ہاتھوں پر ہوا۔';

  @override
  String calmGroundingHear(int count) {
    return '$count چیزیں جو آپ سن سکتے ہیں';
  }

  @override
  String get calmGroundingHearBody =>
      'سب سے نمایاں آواز سے آگے سنیں۔ پنکھا، ٹریفک، کسی اور کے قدموں کی آہٹ۔';

  @override
  String calmGroundingSmell(int count) {
    return '$count چیزیں جو آپ سونگھ سکتے ہیں';
  }

  @override
  String get calmGroundingSmellBody =>
      'اگر کوئی نہ ملے تو کوئی بات نہیں — بس ناک سے دو آہستہ سانس لے لیں۔';

  @override
  String calmGroundingTaste(int count) {
    return '$count چیز جو آپ چکھ سکتے ہیں';
  }

  @override
  String get calmGroundingTasteBody =>
      'چائے، ٹوتھ پیسٹ، یا بس اپنے منہ کا اپنا ذائقہ۔ دلچسپ ہونا ضروری نہیں۔';

  @override
  String get calmGroundingNoTyping =>
      'کچھ لکھنا نہیں اور کچھ محفوظ نہیں ہوتا۔ دل میں کہیں اور آگے بڑھ جائیں۔';

  @override
  String get calmGroundingFinish => 'ہو گیا';

  @override
  String get calmGroundingDone => 'آپ واپس کمرے میں ہیں';

  @override
  String get calmGroundingDoneBody =>
      'بس یہی پوری ورزش ہے۔ آپ اِسے جب چاہیں دہرا سکتے ہیں، اور کسی کو جاننے کی ضرورت نہیں۔';

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get settingsProfile => 'آپ';

  @override
  String get settingsNickname => 'میں آپ کو کیا کہہ کر بلاؤں؟';

  @override
  String get settingsNicknameNote =>
      'اختیاری۔ خالی چھوڑ دیں تو ایپ کوئی نام استعمال نہیں کرے گی۔';

  @override
  String get settingsSemesterEnd => 'سمسٹر کب ختم ہوتا ہے';

  @override
  String get settingsNotSet => 'مقرر نہیں';

  @override
  String get settingsAppearance => 'شکل و صورت';

  @override
  String get settingsTheme => 'تھیم';

  @override
  String get settingsThemeLight => 'روشن';

  @override
  String get settingsThemeDark => 'گہرا';

  @override
  String get settingsFollowPhone => 'فون کے مطابق';

  @override
  String get settingsAppLanguage => 'ایپ کی زبان';

  @override
  String get settingsChatLanguage => 'بڈی کس زبان میں جواب دے';

  @override
  String get settingsChatLanguageNote =>
      'ایپ کی زبان سے الگ، تاکہ ایپ انگریزی میں ہو اور جواب رومن اردو میں۔';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageUrdu => 'اردو';

  @override
  String get settingsLanguageRomanUrdu => 'Roman Urdu';

  @override
  String get settingsReducedMotion => 'حرکت کم کریں';

  @override
  String get settingsReducedMotionNote =>
      'بڈی کا سانس اور اسکرینوں کا سرکنا روک دیتا ہے۔ فون کی اپنی ترتیب بھی اِسے آن کر دیتی ہے۔';

  @override
  String get settingsSafety => 'اگر حالات مشکل ہوں';

  @override
  String get settingsTrustedContact => 'قابلِ اعتماد رابطہ';

  @override
  String get settingsTrustedContactNote => 'ایک شخص، صرف اِسی فون پر محفوظ';

  @override
  String get settingsSupportNote => 'ہیلپ لائنیں اور کیمپس کے رابطے';

  @override
  String get settingsAiAndPrivacy => 'اے آئی اور رازداری';

  @override
  String get settingsAiConsent => 'بڈی کو اے آئی سے جواب دینے دیں';

  @override
  String get settingsAiConsentNote =>
      'اِسے بند کر دیں تو سرور کو کچھ نہیں بھیجا جاتا۔ باقی ایپ پھر بھی چلتی ہے۔';

  @override
  String get settingsRecoveryCode => 'ریکوری کوڈ';

  @override
  String get settingsRecoveryCodeNote =>
      'فون کے اَن لاک ہونے کے بعد دوبارہ دکھایا جاتا ہے';

  @override
  String get settingsPrivacy => 'کیا کہاں محفوظ ہوتا ہے';

  @override
  String get settingsPrivacyNote => 'سچی بات، کوئی پالیسی نہیں';

  @override
  String get settingsYourData => 'آپ کا ڈیٹا';

  @override
  String get settingsYourDataNote => 'برآمد کریں، یا حذف کریں';

  @override
  String get settingsAbout => 'تعارف';

  @override
  String get settingsAboutAndLicences => 'تعارف اور لائسنس';

  @override
  String get settingsAboutNote => 'یہ کیا ہے، اور کس چیز پر بنا ہے';

  @override
  String get settingsSignOut => 'سائن آؤٹ';

  @override
  String get dataExportTitle => 'میرا ڈیٹا برآمد کریں';

  @override
  String get dataExportBody =>
      'ایک JSON فائل، اِسی فون پر بنی، جس میں سب کچھ پڑھنے کے قابل ہے — آپ کے چیک اِن، جرنل، خط، امتحان، پیغامات اور برن آؤٹ نتائج۔';

  @override
  String get dataExportWarning =>
      'یہ فائل اِنکرپٹ شدہ نہیں۔ جو بھی آپ کی فائلیں پڑھ سکتا ہے وہ اِسے بھی پڑھ سکتا ہے۔ کام ہو جائے تو اِسے حذف کر دیں۔';

  @override
  String get dataExportAction => 'فائل بنائیں';

  @override
  String get dataExporting => 'بن رہی ہے…';

  @override
  String dataExportDone(String name) {
    return '$name کے نام سے محفوظ ہو گئی';
  }

  @override
  String get dataExportShare => 'کہیں بھیجیں';

  @override
  String get dataDeleteTitle => 'حذف کریں';

  @override
  String get dataDeleteBody =>
      'یہ دونوں ہر مجموعے سے گزرتے ہیں اور پھر آپ کی اِنکرپشن کی چابی حذف کرتے ہیں۔ دونوں واپس نہیں ہو سکتے، اور دونوں آپ کی یونیورسٹی کو کچھ نہیں بتاتے، کیونکہ ایسا کوئی راستہ کبھی تھا ہی نہیں۔';

  @override
  String get dataDeletePassword => 'آپ کا پاس ورڈ';

  @override
  String get dataDeletePasswordNote =>
      'اِس لیے پوچھا جاتا ہے کہ حذف کرنا مستقل ہے، اور آپ کا اَن لاک فون پکڑے ہوئے کوئی اور یہ نہ کر سکے۔';

  @override
  String get dataDeleteDataOnly => 'میرا ڈیٹا حذف کریں، اکاؤنٹ رہنے دیں';

  @override
  String get dataDeleteAccount => 'میرا اکاؤنٹ اور سب کچھ حذف کریں';

  @override
  String get dataDeleteDataConfirm =>
      'ہر چیک اِن، جرنل اندراج، پیغام اور برن آؤٹ نتیجہ چلا جائے گا، آپ کی اِنکرپشن کی چابی سمیت۔ آپ کا سائن اِن رہے گا، اور اگلی بار ایپ نئی چابی بنا لے گی۔ آج سے پہلے لکھا گیا کچھ دوبارہ نہیں کھلے گا۔';

  @override
  String get dataDeleteAccountConfirm =>
      'اوپر کا سب کچھ، اور پھر اکاؤنٹ بھی۔ آپ اِس ای میل سے دوبارہ سائن اِن نہیں کر سکیں گے۔';

  @override
  String get dataDeleteGoAhead => 'حذف کریں';

  @override
  String dataDeleteStep(String step) {
    return '$step حذف ہو رہا ہے…';
  }

  @override
  String get dataDeleteFinished => 'سب ہو گیا۔';

  @override
  String get dataDeleteResumable =>
      'جو حذف ہو چکا وہ ہمیشہ کے لیے گیا۔ کچھ ادھورا نہیں رہتا — وہی بٹن دوبارہ دبائیں اور یہ وہیں سے آگے بڑھے گا جہاں رُکا تھا۔';

  @override
  String get dataStepCheckIns => 'آپ کے چیک اِن';

  @override
  String get dataStepJournal => 'آپ کا جرنل';

  @override
  String get dataStepChat => 'آپ کے پیغامات';

  @override
  String get dataStepBurnout => 'آپ کے برن آؤٹ نتائج';

  @override
  String get dataStepExercises => 'سانس کی ورزشوں کا ریکارڈ';

  @override
  String get dataStepProfile => 'آپ کا پروفائل';

  @override
  String get dataStepLocal => 'جو اِس فون پر رکھا تھا';

  @override
  String get dataStepKey => 'آپ کی اِنکرپشن کی چابی';

  @override
  String get dataStepAccount => 'آپ کا اکاؤنٹ';

  @override
  String get privacyHeadline => 'کیا کہاں محفوظ ہوتا ہے';

  @override
  String get privacyIntro =>
      'یہ کوڈ کے مطابق لکھا گیا ہے، تسلی دینے کے لیے نہیں۔ اگر یہاں کوئی بات غلط ہے تو وہ ایک خرابی ہے۔';

  @override
  String get privacyRowEncryptedWhat =>
      'اِس فون سے نکلنے سے پہلے اِنکرپٹ ہوتا ہے';

  @override
  String get privacyRowEncryptedWhere =>
      'آپ کا جرنل، اپنے نام لکھے خط، مزاج کے نوٹ، بڈی کو بھیجے پیغامات، برن آؤٹ کے جواب اور نمبر، اور آپ کا اپنا لکھا ہوا کوئی بھی ٹیگ۔ سرور پر یہ ناقابلِ مطالعہ بلاک کی صورت میں ہوتے ہیں۔ اِس ایپ کو چلانے والا بھی اِنہیں نہیں پڑھ سکتا۔';

  @override
  String get privacyRowClearWhat => 'سرور پر پڑھنے کے قابل محفوظ ہوتا ہے';

  @override
  String get privacyRowClearWhere =>
      'آپ کے مزاج کے ٹیپ، دباؤ اور نیند کے جواب، چُنے ہوئے پہلے سے موجود ٹیگ، مکمل کی ہوئی سکون کی ورزشیں، شامل کیے ہوئے امتحانوں کے نام اور تاریخیں، خط کھلنے کا دن، اور تاریخیں۔ اِس منصوبے کا ڈیٹابیس چلانے والا اِنہیں پڑھ سکتا ہے۔ اِسی لیے جرنل الگ رکھا گیا ہے۔';

  @override
  String get privacyRowPhoneOnlyWhat => 'اِس فون سے کبھی باہر نہیں جاتا';

  @override
  String get privacyRowPhoneOnlyWhere =>
      'آپ کی اِنکرپشن کی چابی، ریکوری کوڈ، قابلِ اعتماد رابطہ، اور ادھوری برن آؤٹ جانچ۔';

  @override
  String get privacyRowWorkerWhat =>
      'اے آئی سرور کو بھیجا جاتا ہے، صرف جب آپ بات کرتے ہیں';

  @override
  String get privacyRowWorkerWhere =>
      'آپ کا پیغام، اور اُس لمحے کی پانچ باتیں: مزاج، دباؤ، امتحان میں کتنے دن، آپ کے ہاں کا وقت، اور جواب کس زبان میں ہو۔ نہ آپ کا نام، نہ ای میل، نہ جرنل، نہ برن آؤٹ کے نمبر۔';

  @override
  String get privacyNeverTitle => 'بالکل محفوظ نہیں ہوتا';

  @override
  String get privacyNeverAge =>
      'آپ کی تاریخِ پیدائش یا عمر۔ صرف یہ کہ آپ نے تصدیق کی کہ آپ کی عمر کافی ہے۔';

  @override
  String get privacyNeverUniversity =>
      'ایسا کچھ جو آپ کی یونیورسٹی دیکھ سکے۔ نہ ایسی کوئی سہولت ہے نہ کوئی برآمدگی۔';

  @override
  String get privacyNeverAnalytics =>
      'کسی اینالٹکس، اشتہاری یا کریش رپورٹنگ کمپنی کو جانے والی کوئی چیز۔ اِس ایپ میں ایسی کوئی چیز نہیں۔';

  @override
  String get privacyNeverKey =>
      'آپ کی اِنکرپشن کی چابی، کسی بھی سرور پر۔ ریکوری کوڈ کھو جائے تو ہم بھی آپ کا جرنل واپس نہیں لا سکتے۔';

  @override
  String get recoveryHeadline => 'آپ کا ریکوری کوڈ';

  @override
  String get recoveryBody =>
      'کسی دوسرے فون پر، یا دوبارہ اِنسٹال کرنے کے بعد، آپ کا جرنل، نوٹ اور پیغامات کھولنے کا یہی واحد راستہ ہے۔ یہ کسی سرور پر محفوظ نہیں۔';

  @override
  String get recoveryShow => 'مجھے دکھائیں';

  @override
  String get recoveryChecking => 'فون سے پوچھا جا رہا ہے…';

  @override
  String get recoveryUnlockReason => 'ریکوری کوڈ دیکھنے کے لیے اَن لاک کریں';

  @override
  String get recoveryUnlockFailed =>
      'آپ کے فون نے تصدیق نہیں کی کہ یہ آپ ہیں، اِس لیے کوڈ نہیں دکھایا گیا۔ آپ دوبارہ کوشش کر سکتے ہیں۔';

  @override
  String get recoveryNoDeviceLock =>
      'آپ کے فون پر کوئی لاک مقرر نہیں، اِس لیے پوچھا نہیں جا سکا۔ کوڈ پھر بھی نیچے ہے — اسکرین لاک لگانا اِس کی حفاظت کرے گا۔';

  @override
  String get recoveryNoCode =>
      'اِس فون پر ابھی کوئی چابی نہیں، اِس لیے دکھانے کو کوئی کوڈ نہیں۔';

  @override
  String get recoveryKeepItSafe =>
      'اِسے اِس فون کے علاوہ کہیں لکھ کر رکھیں۔ فون اور وہ پرچی دونوں چلے جائیں تو کوئی آپ کو یہ دوبارہ نہیں دے سکتا۔';

  @override
  String get aboutAppName => 'MindBuddy';

  @override
  String get aboutWhatItIs =>
      'دس سیکنڈ کا چیک اِن، ایک نجی جرنل، برن آؤٹ کی جانچ، اور بات کرنے کے لیے ایک ساتھی۔ ایک یونیورسٹی منصوبے کے طور پر بنایا گیا۔';

  @override
  String get aboutNotMedical =>
      'یہ کوئی طبی آلہ نہیں اور کسی چیز کی تشخیص نہیں کرتا۔ بحران میں ایک حقیقی انسان ہی صحیح راستہ ہے — سپورٹ کی اسکرین پر نمبر موجود ہیں۔';

  @override
  String get aboutQuestionnaire => 'برن آؤٹ کا سوالنامہ';

  @override
  String get aboutQuestionnaireUnavailable =>
      'سوالنامے کی فائل پڑھی نہیں جا سکی۔';

  @override
  String get aboutLicences => 'کس پر بنا ہے';

  @override
  String get aboutLicencesBody =>
      'فلٹر اور چند اوپن سورس پیکجز۔ اُن کے لائسنس نیچے مکمل درج ہیں۔';

  @override
  String get aboutOpenLicences => 'اوپن سورس لائسنس';

  @override
  String get gardenTitle => 'آپ کا باغ';

  @override
  String get gardenSubtitle =>
      'جس دن آپ چیک اِن کرتے ہیں، ایک پودا اُگتا ہے۔ آگے جو بھی ہو، یہ یہیں رہتے ہیں۔';

  @override
  String get gardenErrorHeadline => 'باغ نہیں کھل سکا';

  @override
  String get gardenErrorBody =>
      'آپ کے پودے محفوظ ہیں۔ تھوڑی دیر میں دوبارہ کوشش کریں۔';

  @override
  String get gardenEmptyHeadline => 'ابھی صرف مٹی ہے';

  @override
  String get gardenEmptyBody => 'آپ کا پہلا چیک اِن پہلا پودا لگائے گا۔';

  @override
  String gardenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پودے',
      one: 'ایک پودا',
    );
    return '$_temp0';
  }

  @override
  String get gardenHint =>
      'کسی پودے کو چھوئیں تو اُس کا دن نظر آئے گا۔ شکل سے مزاج کا پتا چلتا ہے۔';

  @override
  String gardenSpring(String year) {
    return 'بہار $year';
  }

  @override
  String gardenSummer(String year) {
    return 'گرمیاں $year';
  }

  @override
  String gardenAutumn(String year) {
    return 'خزاں $year';
  }

  @override
  String gardenStress(int level) {
    return 'دباؤ $level، پانچ میں سے';
  }

  @override
  String gardenSleep(String hours) {
    return '$hours گھنٹے نیند';
  }

  @override
  String get gardenNewPlant => 'آپ کے باغ میں کچھ نیا اُگ رہا ہے۔';

  @override
  String get gardenSee => 'دیکھیں';

  @override
  String get wrappedTitle => 'مہینے کی جھلک';

  @override
  String get wrappedNotReadyHeadline => 'ابھی دن کم ہیں';

  @override
  String get wrappedNotReadyBody =>
      'مہینہ پورا ہو جائے اور اُس میں کم از کم آٹھ چیک اِن ہوں، تو اُس کی جھلک بنتی ہے۔';

  @override
  String get wrappedChoose => 'کارڈ پر کیا ہو';

  @override
  String get wrappedNeverIncluded =>
      'آپ کے نوٹ، جرنل، ٹیگ، دباؤ اور برن آؤٹ کے نتائج اِس کارڈ پر کبھی نہیں آتے۔';

  @override
  String get wrappedShareFailed => 'تصویر نہیں بن سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get wrappedMaking => 'تصویر بن رہی ہے…';

  @override
  String get wrappedShare => 'یہ کارڈ شیئر کریں';

  @override
  String get wrappedFactDays => 'دن';

  @override
  String get wrappedFactMood => 'سب سے عام مزاج';

  @override
  String get wrappedFactWeekday => 'سب سے ہلکا دن';

  @override
  String get wrappedFactSleep => 'نیند';

  @override
  String get wrappedFactGarden => 'باغ';

  @override
  String wrappedMonthTitle(String month) {
    return 'آپ کا $month';
  }

  @override
  String get wrappedHardMonth => 'یہ مہینہ بھاری تھا، پھر بھی آپ لوٹ کر آئے۔';

  @override
  String get wrappedGoodMonth => 'یہ مہینہ ایسا گزرا۔';

  @override
  String wrappedDaysLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'دن آپ نے چیک اِن کیا',
      one: 'دن آپ نے چیک اِن کیا',
    );
    return '$_temp0';
  }

  @override
  String get wrappedMoodLine => 'مزاج جو آپ نے سب سے زیادہ چُنا';

  @override
  String get wrappedWeekdayLine => 'عموماً آپ کا سب سے ہلکا دن رہا';

  @override
  String wrappedHours(String hours) {
    return '$hours گھنٹے';
  }

  @override
  String get wrappedSleepLine => 'اوسط رات کی نیند';

  @override
  String get wrappedFooter => 'MindBuddy سے بنا';

  @override
  String get wrappedReady => 'آپ کا مہینہ، ایک کارڈ میں۔';

  @override
  String get lettersTitle => 'مستقبل کے آپ کے نام خط';

  @override
  String get lettersSubtitle =>
      'اچھے دن خود کو خط لکھیں۔ مشکل دن پر، یا آپ کی چُنی ہوئی تاریخ پر واپس ملے گا۔';

  @override
  String get lettersWrite => 'خط لکھیں';

  @override
  String get lettersErrorHeadline => 'خط نہیں کھل سکے';

  @override
  String get lettersErrorBody =>
      'وہ محفوظ ہیں۔ تھوڑی دیر میں دوبارہ کوشش کریں۔';

  @override
  String get lettersEmptyHeadline => 'ابھی کوئی خط نہیں';

  @override
  String get lettersEmptyBody =>
      'برے دن آپ کیا سننا چاہیں گے؟ وہیں سے شروع کریں۔';

  @override
  String lettersOpenedOn(String date) {
    return '$date کو کھولا گیا';
  }

  @override
  String get lettersReady => 'کھلنے کے لیے تیار';

  @override
  String get lettersForHardDay => 'مشکل دن کے انتظار میں';

  @override
  String lettersOpensOn(String date) {
    return '$date کو کھلے گا';
  }

  @override
  String get lettersSealed => 'بند ہے';

  @override
  String get lettersOne => 'آپ کی طرف سے ایک خط';

  @override
  String lettersWrittenOn(String date) {
    return '$date کو لکھا گیا';
  }

  @override
  String get lettersEarlyTitle => 'ابھی کھولنا ہے؟';

  @override
  String get lettersEarlyBody =>
      'ابھی وقت نہیں آیا، مگر خط آپ کا ہے۔ جب چاہیں کھول سکتے ہیں۔';

  @override
  String get lettersKeepSealed => 'بند رہنے دیں';

  @override
  String get lettersOpenNow => 'ابھی کھولیں';

  @override
  String get lettersDelete => 'خط مٹائیں';

  @override
  String get lettersDeleteTitle => 'یہ خط مٹانا ہے؟';

  @override
  String get lettersDeleteBody => 'یہ واپس نہیں آ سکے گا۔';

  @override
  String get lettersWriteTitle => 'پیارے مستقبل کے میں';

  @override
  String get lettersWriteBody =>
      'چند سطریں کافی ہیں۔ خود کو بتائیں کہ کیا مدد کرتا ہے، یا پہلے آپ کس مشکل سے گزر چکے ہیں۔';

  @override
  String get lettersHint => 'اگر آپ یہ کسی مشکل دن پڑھ رہے ہیں…';

  @override
  String get lettersWhen => 'یہ کب واپس آئے؟';

  @override
  String get lettersRuleHardDay => 'مشکل دن پر';

  @override
  String get lettersRuleDate => 'کسی تاریخ کو';

  @override
  String get lettersRuleHardDayNote =>
      'اگلی بار جب آپ کا مزاج بجھا ہوا، دباؤ والا یا تھکا ہوا ہو، تو یہ خط پیش کیا جائے گا۔';

  @override
  String get lettersRuleDateNote => 'اُس دن یہ ہوم پر آپ کا انتظار کرے گا۔';

  @override
  String get lettersSeal => 'بند کریں';

  @override
  String get lettersDiscardTitle => 'محفوظ کیے بغیر جانا ہے؟';

  @override
  String get lettersKeepWriting => 'لکھتے رہیں';

  @override
  String get lettersDiscard => 'جائیں';

  @override
  String get lettersHomeTitle => 'آپ کا اپنا ایک خط تیار ہے';

  @override
  String get lettersHomeBody => 'آپ نے یہ ایسے ہی دن کے لیے لکھا تھا۔';

  @override
  String get examTypeExam => 'امتحان';

  @override
  String get examTypeQuiz => 'کوئز';

  @override
  String get examTypeAssignment => 'اسائنمنٹ';

  @override
  String get examTypeProject => 'پروجیکٹ';

  @override
  String get examTypePresentation => 'پریزنٹیشن';

  @override
  String get examTitle => 'امتحان موڈ';

  @override
  String get examSubtitle =>
      'جو آنے والا ہے وہ شامل کریں۔ ایک ہفتہ پہلے سے MindBuddy باتیں مختصر رکھتا ہے اور وقفے طے کرنے میں مدد دیتا ہے۔';

  @override
  String get examReset => 'ساٹھ سیکنڈ کا وقفہ';

  @override
  String get examErrorHeadline => 'امتحانات نہیں کھل سکے';

  @override
  String get examErrorBody => 'وہ محفوظ ہیں۔ تھوڑی دیر میں دوبارہ کوشش کریں۔';

  @override
  String get examEmptyHeadline => 'ابھی کچھ نہیں آ رہا';

  @override
  String get examEmptyBody =>
      'کوئی امتحان، کوئز یا آخری تاریخ شامل کریں، یہاں دن گنے جائیں گے۔';

  @override
  String get examComingUp => 'آنے والے';

  @override
  String get examAdd => 'امتحان یا آخری تاریخ شامل کریں';

  @override
  String get examBehindYou => 'گزر چکے';

  @override
  String get examModeOn => 'امتحان موڈ چل رہا ہے';

  @override
  String get examModeOff => 'امتحان موڈ بند ہے';

  @override
  String get examModeOnBody =>
      'بڈی کو معلوم ہے کہ امتحان قریب ہے، یہ نہیں کہ کون سا۔';

  @override
  String get examModeOffBody =>
      'یہ امتحان سے سات دن پہلے خود چلتا ہے، اور آخری امتحان کے بعد خود بند ہو جاتا ہے۔';

  @override
  String examFinished(String title) {
    return '$title گزر چکا';
  }

  @override
  String get examHowFeel => 'کیسا رہا؟';

  @override
  String get examWriteAboutIt => 'اِس پر لکھیں';

  @override
  String get examTellBuddy => 'بڈی کو بتائیں';

  @override
  String get examPlanTitle => 'آج کا منصوبہ';

  @override
  String get examPlanRest => 'کافی دیر ہو چکی۔ آرام بھی تیاری ہے۔';

  @override
  String examPlanStop(String time) {
    return '$time پر رُک جائیں۔ نیند سے پڑھا ہوا یاد رہتا ہے۔';
  }

  @override
  String examPlanFocus(int minutes) {
    return 'توجہ، $minutes منٹ';
  }

  @override
  String examPlanBreak(int minutes) {
    return 'وقفہ، $minutes منٹ';
  }

  @override
  String examPlanLongBreak(int minutes) {
    return 'لمبا وقفہ، $minutes منٹ';
  }

  @override
  String examInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن میں',
      one: 'کل',
      zero: 'آج',
    );
    return '$_temp0';
  }

  @override
  String get examEdit => 'تبدیل کریں';

  @override
  String get examName => 'نام';

  @override
  String get examNameHelp =>
      'مثلاً کیلکولس۔ امتحان کے نام اور تاریخیں اِنکرپٹ نہیں ہوتیں، اِس لیے سادہ رکھیں۔';

  @override
  String get examDate => 'تاریخ';

  @override
  String get examTime => 'وقت';

  @override
  String get examDelete => 'مٹائیں';

  @override
  String get examCardAdd =>
      'اپنے امتحان شامل کریں، دنوں کی گنتی اور وقفوں کا منصوبہ پائیں۔';

  @override
  String examCardNext(int days, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$title میں $days دن',
      one: '$title کل ہے',
      zero: '$title آج ہے',
    );
    return '$_temp0';
  }

  @override
  String get examCardFar =>
      'ابھی وقت ہے۔ امتحان موڈ ایک ہفتہ پہلے شروع ہوتا ہے۔';

  @override
  String get focusTitle => 'فوکس ٹائمر';

  @override
  String get focusCard =>
      'کچھ دیر کام کریں، پھر جان بوجھ کر رُکیں۔ دونوں وقت آپ چُنتے ہیں۔';

  @override
  String get focusNotifyFocusTitle => 'وقفہ ختم';

  @override
  String get focusNotifyFocusBody => 'جب آپ تیار ہوں، اگلا دور شروع کریں۔';

  @override
  String get focusNotifyRestTitle => 'وقفے کا وقت';

  @override
  String get focusNotifyRestBody =>
      'یہ دور پورا ہوا۔ ایک منٹ کے لیے کھڑے ہو جائیں۔';

  @override
  String get focusRestDone => 'وقفہ پورا ہوا';

  @override
  String get focusRoundDone => 'دور پورا ہوا';

  @override
  String get focusRest => 'وقفہ';

  @override
  String get focusFocus => 'توجہ';

  @override
  String focusMinutesLeft(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes منٹ باقی',
      one: 'ایک منٹ باقی',
    );
    return '$_temp0';
  }

  @override
  String focusRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دور پورے',
      one: 'ایک دور پورا',
    );
    return '$_temp0';
  }

  @override
  String get focusResume => 'جاری رکھیں';

  @override
  String get focusStartFocus => 'توجہ شروع کریں';

  @override
  String get focusStartRest => 'وقفہ شروع کریں';

  @override
  String get focusEnd => 'یہیں ختم کریں';

  @override
  String get focusLength => 'توجہ کا وقت';

  @override
  String get focusBreakLength => 'وقفے کا وقت';

  @override
  String get focusBackgroundNote =>
      'آپ فون لاک کر سکتے ہیں۔ اگر اطلاعات کی اجازت ہے تو وقت پورا ہونے پر بتا دیا جائے گا۔';

  @override
  String get focusLess => 'کم';

  @override
  String get focusMore => 'زیادہ';

  @override
  String get stretchTitle => 'ڈیسک پر کھنچاؤ';

  @override
  String get stretchCard =>
      'پڑھائی سے تھکے کندھوں کے لیے آٹھ ہلکی ورزشیں۔ کرسی سے اُٹھنا نہیں پڑتا۔';

  @override
  String get stretchSafety =>
      'آہستہ حرکت کریں اور درد ہو تو رُک جائیں۔ کوئی بھی قدم چھوڑ سکتے ہیں۔';

  @override
  String get stretchDone => 'آٹھوں مکمل۔ آپ کے کندھے شکریہ کہتے ہیں۔';

  @override
  String get stretch1 => 'گردن جھکائیں';

  @override
  String get stretch1Body =>
      'ایک کان کو کندھے کی طرف جھکنے دیں۔ آدھے وقت پر دوسری طرف کریں۔';

  @override
  String get stretch2 => 'کندھے گھمائیں';

  @override
  String get stretch2Body =>
      'کندھے اوپر اُٹھائیں، پیچھے گھمائیں اور چھوڑ دیں۔ آہستہ آہستہ کرتے رہیں۔';

  @override
  String get stretch3 => 'اوپر ہاتھ اُٹھائیں';

  @override
  String get stretch3Body => 'اُنگلیاں ملائیں اور ہاتھ چھت کی طرف کھینچیں۔';

  @override
  String get stretch4 => 'ایک طرف جھکیں';

  @override
  String get stretch4Body =>
      'ایک بازو سر کے اوپر لے جائیں اور دوسری طرف ہلکا سا جھکیں۔ آدھے وقت پر طرف بدلیں۔';

  @override
  String get stretch5 => 'بیٹھے بیٹھے مُڑیں';

  @override
  String get stretch5Body =>
      'کرسی کا کنارہ پکڑیں اور مُڑ کر پیچھے دیکھیں۔ آدھے وقت پر طرف بدلیں۔';

  @override
  String get stretch6 => 'سینہ کھولیں';

  @override
  String get stretch6Body => 'ہاتھ سر کے پیچھے، کہنیاں کھلی۔ سانس اندر لیں۔';

  @override
  String get stretch7 => 'کلائیاں';

  @override
  String get stretch7Body =>
      'ایک بازو سامنے پھیلائیں اور اُنگلیوں کو نرمی سے پیچھے کھینچیں۔ آدھے وقت پر ہاتھ بدلیں۔';

  @override
  String get stretch8 => 'آگے جھکیں';

  @override
  String get stretch8Body =>
      'سینہ اور سر گھٹنوں کی طرف ڈھیلا چھوڑ دیں۔ آہستہ سے اوپر آئیں۔';

  @override
  String get windDownTitle => 'دن کا اختتام';

  @override
  String get windDownCard => 'سونے سے پہلے تین خاموش منٹ۔ کچھ لکھنا نہیں۔';

  @override
  String get windDownDone => 'دن ختم ہوا۔ اب آپ فون رکھ سکتے ہیں۔';

  @override
  String get wind1 => 'روشنی کم کریں';

  @override
  String get wind1Body =>
      'جو بتی بند ہو سکتی ہے بند کریں۔ سکرین کی روشنی کم کریں۔';

  @override
  String get wind2 => 'جبڑا ڈھیلا چھوڑیں';

  @override
  String get wind2Body => 'دانت بھینچے ہوں تو کھول دیں۔ زبان کو آرام کرنے دیں۔';

  @override
  String get wind3 => 'کندھے نیچے چھوڑیں';

  @override
  String get wind3Body => 'اُنہیں بھاری ہونے دیں۔ پھر بازو، پھر ہاتھ۔';

  @override
  String get wind4 => 'آہستہ سانس چھوڑیں';

  @override
  String get wind4Body => 'ناک سے اندر، اور باہر ذرا لمبا۔ گننا نہیں۔';

  @override
  String get wind5 => 'ایک بات کل پر چھوڑیں';

  @override
  String get wind5Body =>
      'جو خیال سب سے زیادہ شور کر رہا ہے، اُسے چُنیں۔ وہ صبح تک رُک سکتا ہے۔';

  @override
  String get wind6 => 'ایک عام سی اچھی بات';

  @override
  String get wind6Body => 'آج کی کوئی چھوٹی سی بات۔ چائے بھی چلے گی۔';

  @override
  String get soundsTitle => 'پُرسکون آوازیں';

  @override
  String get soundsCard =>
      'بارش، لہریں، خاموش رات یا دھیمی گونج، پڑھنے یا سونے کے لیے۔';

  @override
  String get soundsSubtitle =>
      'یہ سکرین چھوڑنے یا فون لاک کرنے پر بھی چلتی رہتی ہیں۔';

  @override
  String get soundsFailed => 'یہ آواز نہیں چل سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get soundRain => 'بارش';

  @override
  String get soundWaves => 'لہریں';

  @override
  String get soundNight => 'خاموش رات';

  @override
  String get soundBrown => 'دھیمی گونج';

  @override
  String get soundsVolume => 'آواز کی سطح';

  @override
  String get soundsSleepTimer => 'خود بند ہو';

  @override
  String get soundsTimerOff => 'کبھی نہیں';

  @override
  String soundsStopsAt(String time) {
    return '$time پر بند ہو گی';
  }

  @override
  String get soundsPlaying => 'چل رہی ہے';

  @override
  String get soundsPlay => 'چلائیں';

  @override
  String get voiceStart => 'لکھنے کے بجائے بولیں';

  @override
  String get voiceStop => 'سننا بند کریں';

  @override
  String get voiceNotAllowed =>
      'مائیکروفون کی اجازت نہیں ہے۔ آپ اِسے فون کی سیٹنگز میں بدل سکتے ہیں۔';

  @override
  String get voiceUnsupported =>
      'یہ فون اِس وقت آواز کو تحریر میں نہیں بدل سکتا۔ لکھنا چلتا رہے گا۔';

  @override
  String get voiceTitle => 'بولنے سے پہلے';

  @override
  String get voiceBody =>
      'آپ کے فون کی اپنی سروس آواز کو تحریر میں بدلتی ہے۔ یہ ایپل یا گوگل ہے، اور ممکن ہے آواز اُن کے سرور پر جائے۔ MindBuddy آواز نہ ریکارڈ کرتا ہے نہ رکھتا ہے۔ بھیجنے سے پہلے آپ الفاظ پڑھ اور بدل سکتے ہیں۔';

  @override
  String get voiceAgree => 'ٹھیک ہے، آواز استعمال کریں';

  @override
  String get voiceKeepTyping => 'لکھتے رہیں';

  @override
  String get remindersTitle => 'یاد دہانیاں';

  @override
  String get remindersIntro =>
      'آپ کے چُنے ہوئے وقت پر ایک خاموش یاد دہانی۔ رہ جائے تو کچھ نہیں ہوتا۔';

  @override
  String get remindersAll => 'یاد دہانیوں کی اجازت دیں';

  @override
  String get remindersAllNote =>
      'اِسے بند کریں تو تمام یاد دہانیاں رُک جاتی ہیں۔';

  @override
  String get remindersDaily => 'روز کا چیک اِن';

  @override
  String get remindersDailyNote =>
      'جس دن آپ چیک اِن کر چکے ہوں، اُس دن نہیں آتی۔';

  @override
  String get remindersPickTime => 'وقت چُنیں';

  @override
  String get remindersQuietHours =>
      'MindBuddy رات ۱۱ سے صبح ۸ بجے تک خاموش رہتا ہے، اِس لیے یہ یاد دہانی نہیں آئے گی۔ دن کا کوئی وقت چُنیں۔';

  @override
  String get remindersBlocked => 'آپ کا فون MindBuddy کی اطلاعات روک رہا ہے۔';

  @override
  String get remindersOpenSettings => 'فون کی سیٹنگز کھولیں';

  @override
  String get remindersAlso => 'اِن کے بارے میں بھی بتایا جا سکتا ہے';

  @override
  String get remindersAlsoExams =>
      'آپ کا شامل کیا ہوا امتحان، ایک شام پہلے اور اُسی صبح';

  @override
  String get remindersAlsoLetters => 'وہ خط جس کی تاریخ آ گئی ہو';

  @override
  String get remindersAlsoMonthly => 'ماہانہ برن آؤٹ جانچ';

  @override
  String get remindersAlsoWrapped => 'مہینے کی نئی جھلک';

  @override
  String get remindersRules =>
      'دن میں دو سے زیادہ کبھی نہیں۔ رات ۱۱ سے صبح ۸ بجے تک کچھ نہیں، سوائے امتحان کی صبح کے۔ آپ کا لکھا ہوا لاک سکرین پر کبھی نہیں آتا۔';

  @override
  String get remindersAskTitle => 'کل ایک خاموش یاد دہانی چاہیے؟';

  @override
  String get remindersAskBody =>
      'دن میں ایک، رات ۸ بجے، یا جو وقت آپ چُنیں۔ جب چاہیں بند کر سکتے ہیں۔';

  @override
  String get remindersAskYes => 'جی، یاد دلائیں';

  @override
  String get remindersAskNo => 'نہیں، شکریہ';

  @override
  String get notificationCheckInBody => 'MindBuddy کھولنے کے لیے چھوئیں۔';

  @override
  String get notificationMonthlyTitle => 'آپ کی ماہانہ جانچ تیار ہے';

  @override
  String get notificationMonthlyBody =>
      'تقریباً تین منٹ لگتے ہیں، جب آپ کو سہولت ہو۔';

  @override
  String get notificationExamEveTitle => 'کل بڑا دن ہے';

  @override
  String get notificationExamEveBody => 'بیگ تیار کریں، پھر سو جائیں۔';

  @override
  String get notificationExamMorningTitle => 'آج کے لیے نیک تمنائیں';

  @override
  String get notificationExamMorningBody => 'کچھ کھا لیں، اور ذرا جلدی نکلیں۔';

  @override
  String get notificationLetterTitle => 'کچھ آپ کا انتظار کر رہا ہے';

  @override
  String get notificationLetterBody => 'آپ نے اِسے آج کے لیے رکھا تھا۔';

  @override
  String get notificationWrappedTitle => 'آپ کا مہینہ تیار ہے';

  @override
  String get notificationWrappedBody => 'ایک کارڈ، صرف آپ کے لیے۔';

  @override
  String get lateNightTitle => 'ابھی تک جاگ رہے ہیں؟';

  @override
  String get lateNightBody => 'تین خاموش منٹ مدد کر سکتے ہیں۔ کوئی جلدی نہیں۔';

  @override
  String get settingsLateNight => 'رات گئے کا موڈ';

  @override
  String get settingsLateNightNote =>
      'رات ۱۲ سے صبح ۵ بجے تک روشنی کم اور حرکت آہستہ۔';

  @override
  String get settingsRoutine => 'آپ کا معمول';

  @override
  String get settingsRemindersNote => 'MindBuddy کب یاد دلائے';

  @override
  String get settingsExamNote => 'امتحان، آخری تاریخیں اور وقفے';

  @override
  String get dataStepLetters => 'آپ کے خط';

  @override
  String get dataStepExams => 'آپ کے امتحان';

  @override
  String get insightsPatternExamWorse =>
      'امتحان سے پہلے کا ہفتہ عموماً آپ کے باقی دنوں سے بھاری رہتا ہے۔';

  @override
  String get insightsPatternExamBetter =>
      'امتحان سے پہلے کا ہفتہ عموماً آپ کے باقی دنوں سے ہلکا رہتا ہے۔';

  @override
  String get privacyRowVoiceWhat => 'آواز سے لکھنا، صرف اگر آپ استعمال کریں';

  @override
  String get privacyRowVoiceWhere =>
      'آپ کے فون کی سروس، جو ایپل یا گوگل چلاتا ہے، آواز کو تحریر میں بدلتی ہے اور ممکن ہے آواز اپنے سرور پر بھیجے۔ MindBuddy آواز نہ ریکارڈ کرتا ہے نہ رکھتا ہے۔';
}
