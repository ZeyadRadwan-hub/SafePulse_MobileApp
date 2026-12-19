import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'SafePulse'**
  String get appTitle;

  /// No description provided for @appArabicName.
  ///
  /// In ar, this message translates to:
  /// **'سيف بلس'**
  String get appArabicName;

  /// No description provided for @brandTagline.
  ///
  /// In ar, this message translates to:
  /// **'نبضك بأمان'**
  String get brandTagline;

  /// No description provided for @brandSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'صحتك بين يديك'**
  String get brandSubtitle;

  /// No description provided for @brandHeroPromise.
  ///
  /// In ar, this message translates to:
  /// **'اطمن على نفسك — صحتك بدري أحسن'**
  String get brandHeroPromise;

  /// No description provided for @versionLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار 1.0.0'**
  String get versionLabel;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر اللغة'**
  String get chooseLanguageTitle;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار لغتك المفضلة للمتابعة'**
  String get chooseLanguageSubtitle;

  /// No description provided for @arabicLabel.
  ///
  /// In ar, this message translates to:
  /// **'عربي'**
  String get arabicLabel;

  /// No description provided for @arabicSubLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللغة العربية'**
  String get arabicSubLabel;

  /// No description provided for @englishLabel.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get englishLabel;

  /// No description provided for @englishSubLabel.
  ///
  /// In ar, this message translates to:
  /// **'English Language'**
  String get englishSubLabel;

  /// No description provided for @termsAgreement.
  ///
  /// In ar, this message translates to:
  /// **'بالمتابعة أنت توافق على الشروط والأحكام • سياسة الخصوصية'**
  String get termsAgreement;

  /// No description provided for @continueBtn.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueBtn;

  /// No description provided for @welcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'سلامتك تبدأ من هنا'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل، تابع، واطمئن.\nتطبيقك الذكي لمتابعة نبضك وسلامتك اليومية'**
  String get welcomeSubtitle;

  /// No description provided for @badgePulseTracking.
  ///
  /// In ar, this message translates to:
  /// **'متابعة نبضك'**
  String get badgePulseTracking;

  /// No description provided for @badgeVoiceSafe.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل صوتي آمن'**
  String get badgeVoiceSafe;

  /// No description provided for @badgeAlertNeeded.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه عند الحاجة'**
  String get badgeAlertNeeded;

  /// No description provided for @badgePrivacyProtected.
  ///
  /// In ar, this message translates to:
  /// **'خصوصية محمية'**
  String get badgePrivacyProtected;

  /// No description provided for @trustAnytime.
  ///
  /// In ar, this message translates to:
  /// **'في أي وقت'**
  String get trustAnytime;

  /// No description provided for @trustSecure.
  ///
  /// In ar, this message translates to:
  /// **'آمن وموثوق'**
  String get trustSecure;

  /// No description provided for @trustAccurate.
  ///
  /// In ar, this message translates to:
  /// **'متابعة دقيقة'**
  String get trustAccurate;

  /// No description provided for @startRegistration.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التسجيل'**
  String get startRegistration;

  /// No description provided for @loginCta.
  ///
  /// In ar, this message translates to:
  /// **'لدي حساب بالفعل • تسجيل الدخول'**
  String get loginCta;

  /// No description provided for @skip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @startNow.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get startNow;

  /// No description provided for @done.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get done;

  /// No description provided for @onboarding1Title.
  ///
  /// In ar, this message translates to:
  /// **'أخبر طبيبك بأعراضك'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Desc.
  ///
  /// In ar, this message translates to:
  /// **'صف أعراضك بدقة ليتمكن الطبيب من فهم حالتك وتقديم الرعاية المناسبة لك'**
  String get onboarding1Desc;

  /// No description provided for @onboarding2Title.
  ///
  /// In ar, this message translates to:
  /// **'اعثر على أقرب مستشفى إليك'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Desc.
  ///
  /// In ar, this message translates to:
  /// **'فعّل موقعك على الخريطة ودعنا نرشدك إلى أقرب مستشفى مفتوح الآن في حالات الطوارئ.'**
  String get onboarding2Desc;

  /// No description provided for @onboarding3Title.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد وتنبيهات تلقائية'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Desc.
  ///
  /// In ar, this message translates to:
  /// **'تابع مواعيدك الطبية وجرعات الدواء، واستلم تنبيهات ذكية في الوقت المناسب دون تفويت أي موعد.'**
  String get onboarding3Desc;

  /// No description provided for @onboarding4Title.
  ///
  /// In ar, this message translates to:
  /// **'روتين صحي — طعام ورياضة'**
  String get onboarding4Title;

  /// No description provided for @onboarding4Desc.
  ///
  /// In ar, this message translates to:
  /// **'اجعل الأكل الصحي، شرب 8 أكواب ماء يومياً، والمشي 10,000 خطوة جزءاً من يومك.'**
  String get onboarding4Desc;

  /// No description provided for @onboarding5Title.
  ///
  /// In ar, this message translates to:
  /// **'ملفي الصحي — بياناتك وتحاليلك'**
  String get onboarding5Title;

  /// No description provided for @onboarding5Desc.
  ///
  /// In ar, this message translates to:
  /// **'كل بياناتك الصحية ونتائج تحاليلك (مثل HbA1c 5.6%) محفوظة بأمان في مكان واحد.'**
  String get onboarding5Desc;

  /// No description provided for @registerTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب جديد'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بياناتك الصحية لإكمال التسجيل'**
  String get registerSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل *'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: أحمد محمد علي'**
  String get fullNameHint;

  /// No description provided for @emailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني *'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In ar, this message translates to:
  /// **'example@email.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور *'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In ar, this message translates to:
  /// **'8 أحرف على الأقل'**
  String get passwordHint;

  /// No description provided for @ageLabel.
  ///
  /// In ar, this message translates to:
  /// **'العمر *'**
  String get ageLabel;

  /// No description provided for @ageHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عمرك بالسنوات'**
  String get ageHint;

  /// No description provided for @ageUnit.
  ///
  /// In ar, this message translates to:
  /// **'سنة'**
  String get ageUnit;

  /// No description provided for @chronicQuestion.
  ///
  /// In ar, this message translates to:
  /// **'هل تعاني من أمراض مزمنة؟ *'**
  String get chronicQuestion;

  /// No description provided for @chronicHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر جميع الإجابات المناسبة'**
  String get chronicHint;

  /// No description provided for @encryptedFooter.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك محمية ومشفرة بالكامل'**
  String get encryptedFooter;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بعودتك! تابع صحتك بأمان'**
  String get loginSubtitle;

  /// No description provided for @loginButton.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginButton;

  /// No description provided for @noAccountRegister.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟ إنشاء حساب جديد'**
  String get noAccountRegister;

  /// No description provided for @uploadLabTitle.
  ///
  /// In ar, this message translates to:
  /// **'ارفع التحليل'**
  String get uploadLabTitle;

  /// No description provided for @uploadLabSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر طريقة رفع تحليل المختبر الخاص بك بصيغة صورة أو ملف PDF'**
  String get uploadLabSubtitle;

  /// No description provided for @uploadFromCamera.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا'**
  String get uploadFromCamera;

  /// No description provided for @uploadFromCameraDesc.
  ///
  /// In ar, this message translates to:
  /// **'التقط صورة لتحليل المختبر'**
  String get uploadFromCameraDesc;

  /// No description provided for @uploadFromGallery.
  ///
  /// In ar, this message translates to:
  /// **'المعرض'**
  String get uploadFromGallery;

  /// No description provided for @uploadFromGalleryDesc.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة من جهازك'**
  String get uploadFromGalleryDesc;

  /// No description provided for @uploadFromPdf.
  ///
  /// In ar, this message translates to:
  /// **'ملف PDF'**
  String get uploadFromPdf;

  /// No description provided for @uploadFromPdfDesc.
  ///
  /// In ar, this message translates to:
  /// **'اختر ملف PDF من جهازك'**
  String get uploadFromPdfDesc;

  /// No description provided for @uploadLimitNote.
  ///
  /// In ar, this message translates to:
  /// **'يدعم الصور (JPG, PNG) وملفات PDF بحجم حتى 10MB'**
  String get uploadLimitNote;

  /// No description provided for @uploadSubmit.
  ///
  /// In ar, this message translates to:
  /// **'ارفع التحليل'**
  String get uploadSubmit;

  /// No description provided for @uploadSkipNow.
  ///
  /// In ar, this message translates to:
  /// **'تخطي الآن والمتابعة'**
  String get uploadSkipNow;

  /// No description provided for @uploadSuccessTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم رفع التحليل بنجاح'**
  String get uploadSuccessTitle;

  /// No description provided for @uploadSuccessSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام ملف التحاليل المخبرية وحفظه بأمان في ملفك الصحي'**
  String get uploadSuccessSubtitle;

  /// No description provided for @demoParsedBadge.
  ///
  /// In ar, this message translates to:
  /// **'DemoParsed • استخراج تجريبي'**
  String get demoParsedBadge;

  /// No description provided for @viewFile.
  ///
  /// In ar, this message translates to:
  /// **'عرض الملف'**
  String get viewFile;

  /// No description provided for @uploadAnother.
  ///
  /// In ar, this message translates to:
  /// **'+ رفع ملف آخر'**
  String get uploadAnother;

  /// No description provided for @tabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// No description provided for @tabSymptoms.
  ///
  /// In ar, this message translates to:
  /// **'الأعراض'**
  String get tabSymptoms;

  /// No description provided for @tabMap.
  ///
  /// In ar, this message translates to:
  /// **'الخريطة'**
  String get tabMap;

  /// No description provided for @tabSchedule.
  ///
  /// In ar, this message translates to:
  /// **'جدولي'**
  String get tabSchedule;

  /// No description provided for @tabProfile.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get tabProfile;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @switchLanguage.
  ///
  /// In ar, this message translates to:
  /// **'تبديل اللغة (AR / EN)'**
  String get switchLanguage;

  /// No description provided for @medicalDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'هذه الأداة للاسترشاد فقط ولا تغني عن استشارة الطبيب. إذا كانت حالتك طارئة اتصل بالإسعاف فوراً.'**
  String get medicalDisclaimer;

  /// No description provided for @alertDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق ده مش دكتور • ده بس تنبيه وهنت • تنبيه مبكر من بياناتك مش تشخيص طبي.'**
  String get alertDisclaimer;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
