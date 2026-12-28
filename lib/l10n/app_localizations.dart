import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_th.dart';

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
    Locale('en'),
    Locale('th'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Proof.'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Plan it. Prove it.'**
  String get tagline;

  /// No description provided for @todayHeadline.
  ///
  /// In en, this message translates to:
  /// **'Prove Your Day\n& Level Up ✌️'**
  String get todayHeadline;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get navGallery;

  /// No description provided for @navGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get navGoals;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @langEn.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get langEn;

  /// No description provided for @langTh.
  ///
  /// In en, this message translates to:
  /// **'ไทย'**
  String get langTh;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageThai.
  ///
  /// In en, this message translates to:
  /// **'ไทย (Thai)'**
  String get languageThai;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A planner that only counts what you actually prove.'**
  String get welcomeSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @sendingCode.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sendingCode;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification code to {email}.'**
  String otpSubtitle(String email);

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpLabel;

  /// No description provided for @otpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 6–8 digit code'**
  String get otpHint;

  /// No description provided for @otpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the numeric code from your email.'**
  String get otpInvalid;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify & enter'**
  String get verifyCode;

  /// No description provided for @verifyingCode.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get verifyingCode;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String resendIn(int seconds);

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Use another email'**
  String get changeEmail;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Please try again.'**
  String get authErrorGeneric;

  /// No description provided for @authErrorInvalidOtp.
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired code. Please try again.'**
  String get authErrorInvalidOtp;

  /// No description provided for @authErrorRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment.'**
  String get authErrorRateLimit;

  /// No description provided for @legalAgreementPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to our '**
  String get legalAgreementPrefix;

  /// No description provided for @legalAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get legalAnd;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set you up'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Takes 10 seconds. Then prove your first win.'**
  String get onboardingSubtitle;

  /// No description provided for @displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get displayNameLabel;

  /// No description provided for @displayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get displayNameHint;

  /// No description provided for @displayNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get displayNameRequired;

  /// No description provided for @timezoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timezoneLabel;

  /// No description provided for @startProving.
  ///
  /// In en, this message translates to:
  /// **'Start proving'**
  String get startProving;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count}d streak'**
  String streakDays(int count);

  /// No description provided for @disciplineLabel.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get disciplineLabel;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Lv. {level}'**
  String levelLabel(int level);

  /// No description provided for @xpLabel.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String xpLabel(int xp);

  /// No description provided for @xpGain.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String xpGain(int xp);

  /// No description provided for @pendingBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have 1 task waiting for proof.} other{You have {count} tasks waiting for proof.}}'**
  String pendingBanner(int count);

  /// No description provided for @allDoneBanner.
  ///
  /// In en, this message translates to:
  /// **'All tasks proven today! Nice work.'**
  String get allDoneBanner;

  /// No description provided for @todayTasks.
  ///
  /// In en, this message translates to:
  /// **'Today Tasks'**
  String get todayTasks;

  /// No description provided for @allAreas.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allAreas;

  /// No description provided for @areaHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get areaHealth;

  /// No description provided for @areaMind.
  ///
  /// In en, this message translates to:
  /// **'Mind'**
  String get areaMind;

  /// No description provided for @areaCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get areaCareer;

  /// No description provided for @areaSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get areaSocial;

  /// No description provided for @areaFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get areaFinance;

  /// No description provided for @proofSelf.
  ///
  /// In en, this message translates to:
  /// **'Self-check'**
  String get proofSelf;

  /// No description provided for @proofPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get proofPhoto;

  /// No description provided for @proofAiPhoto.
  ///
  /// In en, this message translates to:
  /// **'AI Photo'**
  String get proofAiPhoto;

  /// No description provided for @proofLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get proofLocation;

  /// No description provided for @proofCombo.
  ///
  /// In en, this message translates to:
  /// **'AI + Location'**
  String get proofCombo;

  /// No description provided for @proofTimer.
  ///
  /// In en, this message translates to:
  /// **'Focus Timer'**
  String get proofTimer;

  /// No description provided for @proofReflection.
  ///
  /// In en, this message translates to:
  /// **'Reflection'**
  String get proofReflection;

  /// No description provided for @tierSelf.
  ///
  /// In en, this message translates to:
  /// **'SELF'**
  String get tierSelf;

  /// No description provided for @tierVerified.
  ///
  /// In en, this message translates to:
  /// **'VERIFIED'**
  String get tierVerified;

  /// No description provided for @tierAiVerified.
  ///
  /// In en, this message translates to:
  /// **'AI VERIFIED'**
  String get tierAiVerified;

  /// No description provided for @tierGold.
  ///
  /// In en, this message translates to:
  /// **'GOLD PROOF'**
  String get tierGold;

  /// No description provided for @provenStamp.
  ///
  /// In en, this message translates to:
  /// **'PROVEN'**
  String get provenStamp;

  /// No description provided for @proveIt.
  ///
  /// In en, this message translates to:
  /// **'Prove it'**
  String get proveIt;

  /// No description provided for @emptyTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks for today'**
  String get emptyTodayTitle;

  /// No description provided for @emptyTodaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add something worth proving.'**
  String get emptyTodaySubtitle;

  /// No description provided for @addFirstTask.
  ///
  /// In en, this message translates to:
  /// **'Add first task'**
  String get addFirstTask;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Pull to retry.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTask;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get editTask;

  /// No description provided for @taskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'What will you do?'**
  String get taskTitleLabel;

  /// No description provided for @taskTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gym session, Read 20 pages'**
  String get taskTitleHint;

  /// No description provided for @taskTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a task title.'**
  String get taskTitleRequired;

  /// No description provided for @taskNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get taskNotesLabel;

  /// No description provided for @taskNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Helps AI verify what counts as done'**
  String get taskNotesHint;

  /// No description provided for @lifeAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Life area'**
  String get lifeAreaLabel;

  /// No description provided for @proofTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'How will you prove it?'**
  String get proofTypeLabel;

  /// No description provided for @proofMultiplier.
  ///
  /// In en, this message translates to:
  /// **'×{mult} XP'**
  String proofMultiplier(int mult);

  /// No description provided for @placeLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved place'**
  String get placeLabel;

  /// No description provided for @placeRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick a saved place for location proofs.'**
  String get placeRequired;

  /// No description provided for @addPlaceShortcut.
  ///
  /// In en, this message translates to:
  /// **'Add a place'**
  String get addPlaceShortcut;

  /// No description provided for @scheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleLabel;

  /// No description provided for @scheduleOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get scheduleOnce;

  /// No description provided for @scheduleRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get scheduleRepeat;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get pickDate;

  /// No description provided for @pickTime.
  ///
  /// In en, this message translates to:
  /// **'Time (optional)'**
  String get pickTime;

  /// No description provided for @clearTime.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearTime;

  /// No description provided for @scheduleRequired.
  ///
  /// In en, this message translates to:
  /// **'Select at least one day.'**
  String get scheduleRequired;

  /// No description provided for @focusMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Focus minutes'**
  String get focusMinutesLabel;

  /// No description provided for @minCharsLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum characters'**
  String get minCharsLabel;

  /// No description provided for @goalLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal (optional)'**
  String get goalLabel;

  /// No description provided for @noGoal.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get noGoal;

  /// No description provided for @archiveTaskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive this task? Past proofs stay in your history.'**
  String get archiveTaskConfirm;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get daySun;

  /// No description provided for @showMe.
  ///
  /// In en, this message translates to:
  /// **'Show me: {title}'**
  String showMe(String title);

  /// No description provided for @capturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get capturePhoto;

  /// No description provided for @retakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retakePhoto;

  /// No description provided for @usePhoto.
  ///
  /// In en, this message translates to:
  /// **'Submit proof'**
  String get usePhoto;

  /// No description provided for @openCameraFallback.
  ///
  /// In en, this message translates to:
  /// **'Open camera'**
  String get openCameraFallback;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera preview unavailable. Use the button below to take a photo.'**
  String get cameraUnavailable;

  /// No description provided for @noGalleryNote.
  ///
  /// In en, this message translates to:
  /// **'Live camera only — no old gallery photos.'**
  String get noGalleryNote;

  /// No description provided for @verifyingTitle.
  ///
  /// In en, this message translates to:
  /// **'Verifying your proof…'**
  String get verifyingTitle;

  /// No description provided for @verifyingStep1.
  ///
  /// In en, this message translates to:
  /// **'Uploading securely…'**
  String get verifyingStep1;

  /// No description provided for @verifyingStep2.
  ///
  /// In en, this message translates to:
  /// **'Checking uniqueness…'**
  String get verifyingStep2;

  /// No description provided for @verifyingStep3.
  ///
  /// In en, this message translates to:
  /// **'Matching with task…'**
  String get verifyingStep3;

  /// No description provided for @verifyingStep4.
  ///
  /// In en, this message translates to:
  /// **'Checking location…'**
  String get verifyingStep4;

  /// No description provided for @rejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not quite convincing yet'**
  String get rejectedTitle;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @markSelfChecked.
  ///
  /// In en, this message translates to:
  /// **'Mark as self-checked (×1)'**
  String get markSelfChecked;

  /// No description provided for @nextTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Location confirmed! Next: take a photo'**
  String get nextTakePhoto;

  /// No description provided for @continueToGallery.
  ///
  /// In en, this message translates to:
  /// **'Back to Today'**
  String get continueToGallery;

  /// No description provided for @locChecking.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get locChecking;

  /// No description provided for @locAtPlace.
  ///
  /// In en, this message translates to:
  /// **'You\'re at {place}'**
  String locAtPlace(String place);

  /// No description provided for @locDistance.
  ///
  /// In en, this message translates to:
  /// **'{meters} m away'**
  String locDistance(int meters);

  /// No description provided for @locAccuracy.
  ///
  /// In en, this message translates to:
  /// **'GPS accuracy: ±{meters} m'**
  String locAccuracy(int meters);

  /// No description provided for @locRadius.
  ///
  /// In en, this message translates to:
  /// **'Target radius: {meters} m'**
  String locRadius(int meters);

  /// No description provided for @locCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get locCheckIn;

  /// No description provided for @locRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh GPS'**
  String get locRefresh;

  /// No description provided for @locPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied. Enable it in browser settings.'**
  String get locPermissionDenied;

  /// No description provided for @locServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off.'**
  String get locServiceDisabled;

  /// No description provided for @locTooFar.
  ///
  /// In en, this message translates to:
  /// **'You\'re {meters} m away (must be within {radius} m).'**
  String locTooFar(int meters, int radius);

  /// No description provided for @locLowAccuracy.
  ///
  /// In en, this message translates to:
  /// **'GPS signal too weak (±{meters} m). Move near a window or use your phone.'**
  String locLowAccuracy(int meters);

  /// No description provided for @timerInstruction.
  ///
  /// In en, this message translates to:
  /// **'Stay in this app until the timer finishes.'**
  String get timerInstruction;

  /// No description provided for @timerStart.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get timerStart;

  /// No description provided for @timerGiveUp.
  ///
  /// In en, this message translates to:
  /// **'Cancel timer'**
  String get timerGiveUp;

  /// No description provided for @timerLeftApp.
  ///
  /// In en, this message translates to:
  /// **'You left the app for too long. Timer reset — try again!'**
  String get timerLeftApp;

  /// No description provided for @timerComplete.
  ///
  /// In en, this message translates to:
  /// **'Session complete! Submitting proof…'**
  String get timerComplete;

  /// No description provided for @timerMinutes.
  ///
  /// In en, this message translates to:
  /// **'{min} min'**
  String timerMinutes(int min);

  /// No description provided for @reflectionHint.
  ///
  /// In en, this message translates to:
  /// **'Write what you did, learned, or noticed…'**
  String get reflectionHint;

  /// No description provided for @reflectionCount.
  ///
  /// In en, this message translates to:
  /// **'{current} / {min} chars'**
  String reflectionCount(int current, int min);

  /// No description provided for @submitReflection.
  ///
  /// In en, this message translates to:
  /// **'Submit reflection'**
  String get submitReflection;

  /// No description provided for @selfConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as self-checked?'**
  String get selfConfirmTitle;

  /// No description provided for @selfConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Self-checked tasks earn ×1 XP and don\'t grow your proven streak.'**
  String get selfConfirmBody;

  /// No description provided for @selfConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Mark done (+10 XP)'**
  String get selfConfirmButton;

  /// No description provided for @errDuplicatePhoto.
  ///
  /// In en, this message translates to:
  /// **'This photo was already used as proof. Take a new live photo.'**
  String get errDuplicatePhoto;

  /// No description provided for @errNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This task can\'t be proved right now.'**
  String get errNotAllowed;

  /// No description provided for @errAiLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily AI verification limit reached.'**
  String get errAiLimit;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Your proof wasn\'t sent — tap retry.'**
  String get errNetwork;

  /// No description provided for @errPhotoEncode.
  ///
  /// In en, this message translates to:
  /// **'Could not process this photo. Please try again.'**
  String get errPhotoEncode;

  /// No description provided for @errPlaceInUse.
  ///
  /// In en, this message translates to:
  /// **'This place is still used by a task. Edit or archive that task first.'**
  String get errPlaceInUse;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Proof Gallery'**
  String get galleryTitle;

  /// No description provided for @emptyGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'No proof photos yet'**
  String get emptyGalleryTitle;

  /// No description provided for @emptyGallerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every photo proof you submit becomes part of your timeline.'**
  String get emptyGallerySubtitle;

  /// No description provided for @distanceTag.
  ///
  /// In en, this message translates to:
  /// **'{meters} m from place'**
  String distanceTag(int meters);

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsTitle;

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get editGoal;

  /// No description provided for @goalTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal title'**
  String get goalTitleLabel;

  /// No description provided for @goalTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Workout 20 times this month'**
  String get goalTitleHint;

  /// No description provided for @goalTargetCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Target proven tasks (optional)'**
  String get goalTargetCountLabel;

  /// No description provided for @goalTargetDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Target date (optional)'**
  String get goalTargetDateLabel;

  /// No description provided for @emptyGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get emptyGoalsTitle;

  /// No description provided for @emptyGoalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Link your daily tasks to a bigger goal.'**
  String get emptyGoalsSubtitle;

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {target} proven'**
  String goalProgress(int done, int target);

  /// No description provided for @goalProvenCount.
  ///
  /// In en, this message translates to:
  /// **'{done} proven tasks'**
  String goalProvenCount(int done);

  /// No description provided for @linkedTasks.
  ///
  /// In en, this message translates to:
  /// **'Linked tasks'**
  String get linkedTasks;

  /// No description provided for @noLinkedTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks linked to this goal yet.'**
  String get noLinkedTasks;

  /// No description provided for @archiveGoalConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive this goal? Tasks will remain active.'**
  String get archiveGoalConfirm;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsTitle;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'Proof Calendar'**
  String get thisMonth;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get last7Days;

  /// No description provided for @xpByArea.
  ///
  /// In en, this message translates to:
  /// **'XP by Life Area (30d)'**
  String get xpByArea;

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best Streak'**
  String get bestStreak;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current Streak'**
  String get currentStreak;

  /// No description provided for @freezesLeft.
  ///
  /// In en, this message translates to:
  /// **'Streak Freezes'**
  String get freezesLeft;

  /// No description provided for @totalXp.
  ///
  /// In en, this message translates to:
  /// **'Total XP'**
  String get totalXp;

  /// No description provided for @legendProven.
  ///
  /// In en, this message translates to:
  /// **'All proven'**
  String get legendProven;

  /// No description provided for @legendPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get legendPartial;

  /// No description provided for @legendMissed.
  ///
  /// In en, this message translates to:
  /// **'No proof'**
  String get legendMissed;

  /// No description provided for @legendToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get legendToday;

  /// No description provided for @noStatsYet.
  ///
  /// In en, this message translates to:
  /// **'Complete a task to see your chart grow.'**
  String get noStatsYet;

  /// No description provided for @placesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Places'**
  String get placesTitle;

  /// No description provided for @newPlace.
  ///
  /// In en, this message translates to:
  /// **'Add place'**
  String get newPlace;

  /// No description provided for @editPlace.
  ///
  /// In en, this message translates to:
  /// **'Edit place'**
  String get editPlace;

  /// No description provided for @placeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Place name'**
  String get placeNameLabel;

  /// No description provided for @placeNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gym, Library, Office'**
  String get placeNameHint;

  /// No description provided for @radiusLabel.
  ///
  /// In en, this message translates to:
  /// **'Radius: {meters} m'**
  String radiusLabel(int meters);

  /// No description provided for @tapMapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to pin the location'**
  String get tapMapHint;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @emptyPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved places'**
  String get emptyPlacesTitle;

  /// No description provided for @emptyPlacesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your gym, library, or office for location proofs.'**
  String get emptyPlacesSubtitle;

  /// No description provided for @deletePlaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this saved place?'**
  String get deletePlaceConfirm;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get editName;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out of Proof. on this device?'**
  String get signOutConfirm;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account & data'**
  String get deleteAccount;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your profile, tasks, proofs, and all photos. This cannot be undone.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountConfirm2.
  ///
  /// In en, this message translates to:
  /// **'Are you absolutely sure?'**
  String get deleteAccountConfirm2;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get deleteForever;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeleted;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Proof. v1.0'**
  String get versionLabel;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'Last updated: December 2026\n\nProof. respects your privacy and follows Thailand\'s Personal Data Protection Act (PDPA).\n\n1. Data we collect\n• Account: your email address (for login codes) and display name.\n• Planner data: goals, tasks, schedules, reflections, and progress stats.\n• Proof photos: only the live photos you submit. EXIF metadata (like embedded GPS) is stripped before upload.\n• Location: only checked at the moment you tap Check in. We never track your location in the background.\n\n2. How your data is processed & stored\n• Database and private photo storage are hosted on Supabase (Singapore region).\n• For AI-verified tasks, your photo and task title are sent to Google Gemini solely to check completion. Photos are protected with private links.\n\n3. Your rights\n• You can export view your data in the app anytime.\n• You can permanently delete your account, tasks, and all photos directly in Profile → Delete account & data.\n\n4. Contact\nFor privacy requests, contact: {email}'**
  String privacyBody(String email);

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'Last updated: December 2026\n\n1. Using Proof.\nProof. is a personal life-planning tool. You agree to use it lawfully and not to upload harmful, illegal, or third-party private content.\n\n2. AI Verification\nAI verification is lenient and automated. Verdicts are best-effort and may occasionally be inaccurate; you can retry or fall back to self-check.\n\n3. Location Accuracy\nLocation check-ins depend on your device GPS and browser permissions. They are for personal accountability only.\n\n4. Account & Termination\nYou may delete your account at any time in Profile settings. We may suspend accounts that abuse the service.\n\n5. Contact\nQuestions? Contact: {email}'**
  String termsBody(String email);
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
      <String>['en', 'th'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'th':
      return AppLocalizationsTh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
