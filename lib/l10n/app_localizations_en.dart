// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Proof.';

  @override
  String get tagline => 'Plan it. Prove it.';

  @override
  String get todayHeadline => 'Prove Your Day\n& Level Up ✌️';

  @override
  String get navToday => 'Today';

  @override
  String get navGallery => 'Gallery';

  @override
  String get navGoals => 'Goals';

  @override
  String get navStats => 'Stats';

  @override
  String get langEn => 'EN';

  @override
  String get langTh => 'ไทย';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageThai => 'ไทย (Thai)';

  @override
  String get welcomeSubtitle =>
      'A planner that only counts what you actually prove.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get sendCode => 'Send code';

  @override
  String get sendingCode => 'Sending…';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get otpTitle => 'Check your email';

  @override
  String otpSubtitle(String email) {
    return 'We sent a verification code to $email.';
  }

  @override
  String get otpLabel => 'Verification code';

  @override
  String get otpHint => 'Enter 6–8 digit code';

  @override
  String get otpInvalid => 'Enter the numeric code from your email.';

  @override
  String get verifyCode => 'Verify & enter';

  @override
  String get verifyingCode => 'Verifying…';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get changeEmail => 'Use another email';

  @override
  String get authErrorGeneric => 'Could not sign in. Please try again.';

  @override
  String get authErrorInvalidOtp =>
      'Invalid or expired code. Please try again.';

  @override
  String get authErrorRateLimit => 'Too many attempts. Please wait a moment.';

  @override
  String get legalAgreementPrefix => 'By continuing you agree to our ';

  @override
  String get legalAnd => ' and ';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get onboardingTitle => 'Let\'s set you up';

  @override
  String get onboardingSubtitle =>
      'Takes 10 seconds. Then prove your first win.';

  @override
  String get displayNameLabel => 'What should we call you?';

  @override
  String get displayNameHint => 'Your name';

  @override
  String get displayNameRequired => 'Please enter your name.';

  @override
  String get timezoneLabel => 'Time zone';

  @override
  String get startProving => 'Start proving';

  @override
  String get saving => 'Saving…';

  @override
  String streakDays(int count) {
    return '${count}d streak';
  }

  @override
  String get disciplineLabel => 'Discipline';

  @override
  String levelLabel(int level) {
    return 'Lv. $level';
  }

  @override
  String xpLabel(int xp) {
    return '$xp XP';
  }

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String pendingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count tasks waiting for proof.',
      one: 'You have 1 task waiting for proof.',
    );
    return '$_temp0';
  }

  @override
  String get allDoneBanner => 'All tasks proven today! Nice work.';

  @override
  String get todayTasks => 'Today Tasks';

  @override
  String get allAreas => 'All';

  @override
  String get areaHealth => 'Health';

  @override
  String get areaMind => 'Mind';

  @override
  String get areaCareer => 'Career';

  @override
  String get areaSocial => 'Social';

  @override
  String get areaFinance => 'Finance';

  @override
  String get proofSelf => 'Self-check';

  @override
  String get proofPhoto => 'Photo';

  @override
  String get proofAiPhoto => 'AI Photo';

  @override
  String get proofLocation => 'Location';

  @override
  String get proofCombo => 'AI + Location';

  @override
  String get proofTimer => 'Focus Timer';

  @override
  String get proofReflection => 'Reflection';

  @override
  String get tierSelf => 'SELF';

  @override
  String get tierVerified => 'VERIFIED';

  @override
  String get tierAiVerified => 'AI VERIFIED';

  @override
  String get tierGold => 'GOLD PROOF';

  @override
  String get provenStamp => 'PROVEN';

  @override
  String get proveIt => 'Prove it';

  @override
  String get emptyTodayTitle => 'No tasks for today';

  @override
  String get emptyTodaySubtitle => 'Tap + to add something worth proving.';

  @override
  String get addFirstTask => 'Add first task';

  @override
  String get loadError => 'Something went wrong. Pull to retry.';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get archive => 'Archive';

  @override
  String get edit => 'Edit';

  @override
  String get done => 'Done';

  @override
  String get close => 'Close';

  @override
  String get confirm => 'Confirm';

  @override
  String get ok => 'OK';

  @override
  String get newTask => 'New task';

  @override
  String get editTask => 'Edit task';

  @override
  String get taskTitleLabel => 'What will you do?';

  @override
  String get taskTitleHint => 'e.g. Gym session, Read 20 pages';

  @override
  String get taskTitleRequired => 'Enter a task title.';

  @override
  String get taskNotesLabel => 'Notes (optional)';

  @override
  String get taskNotesHint => 'Helps AI verify what counts as done';

  @override
  String get lifeAreaLabel => 'Life area';

  @override
  String get proofTypeLabel => 'How will you prove it?';

  @override
  String proofMultiplier(int mult) {
    return '×$mult XP';
  }

  @override
  String get placeLabel => 'Saved place';

  @override
  String get placeRequired => 'Pick a saved place for location proofs.';

  @override
  String get addPlaceShortcut => 'Add a place';

  @override
  String get scheduleLabel => 'Schedule';

  @override
  String get scheduleOnce => 'Once';

  @override
  String get scheduleRepeat => 'Repeat';

  @override
  String get pickDate => 'Pick date';

  @override
  String get pickTime => 'Time (optional)';

  @override
  String get clearTime => 'Clear';

  @override
  String get scheduleRequired => 'Select at least one day.';

  @override
  String get focusMinutesLabel => 'Focus minutes';

  @override
  String get minCharsLabel => 'Minimum characters';

  @override
  String get goalLabel => 'Goal (optional)';

  @override
  String get noGoal => 'No goal';

  @override
  String get archiveTaskConfirm =>
      'Archive this task? Past proofs stay in your history.';

  @override
  String get dayMon => 'M';

  @override
  String get dayTue => 'T';

  @override
  String get dayWed => 'W';

  @override
  String get dayThu => 'T';

  @override
  String get dayFri => 'F';

  @override
  String get daySat => 'S';

  @override
  String get daySun => 'S';

  @override
  String showMe(String title) {
    return 'Show me: $title';
  }

  @override
  String get capturePhoto => 'Take photo';

  @override
  String get retakePhoto => 'Retake';

  @override
  String get usePhoto => 'Submit proof';

  @override
  String get openCameraFallback => 'Open camera';

  @override
  String get cameraUnavailable =>
      'Camera preview unavailable. Use the button below to take a photo.';

  @override
  String get noGalleryNote => 'Live camera only — no old gallery photos.';

  @override
  String get verifyingTitle => 'Verifying your proof…';

  @override
  String get verifyingStep1 => 'Uploading securely…';

  @override
  String get verifyingStep2 => 'Checking uniqueness…';

  @override
  String get verifyingStep3 => 'Matching with task…';

  @override
  String get verifyingStep4 => 'Checking location…';

  @override
  String get rejectedTitle => 'Not quite convincing yet';

  @override
  String get tryAgain => 'Try again';

  @override
  String get markSelfChecked => 'Mark as self-checked (×1)';

  @override
  String get nextTakePhoto => 'Location confirmed! Next: take a photo';

  @override
  String get continueToGallery => 'Back to Today';

  @override
  String get locChecking => 'Finding your location…';

  @override
  String locAtPlace(String place) {
    return 'You\'re at $place';
  }

  @override
  String locDistance(int meters) {
    return '$meters m away';
  }

  @override
  String locAccuracy(int meters) {
    return 'GPS accuracy: ±$meters m';
  }

  @override
  String locRadius(int meters) {
    return 'Target radius: $meters m';
  }

  @override
  String get locCheckIn => 'Check in';

  @override
  String get locRefresh => 'Refresh GPS';

  @override
  String get locPermissionDenied =>
      'Location permission denied. Enable it in browser settings.';

  @override
  String get locServiceDisabled => 'Location services are turned off.';

  @override
  String locTooFar(int meters, int radius) {
    return 'You\'re $meters m away (must be within $radius m).';
  }

  @override
  String locLowAccuracy(int meters) {
    return 'GPS signal too weak (±$meters m). Move near a window or use your phone.';
  }

  @override
  String get timerInstruction => 'Stay in this app until the timer finishes.';

  @override
  String get timerStart => 'Start focus';

  @override
  String get timerGiveUp => 'Cancel timer';

  @override
  String get timerLeftApp =>
      'You left the app for too long. Timer reset — try again!';

  @override
  String get timerComplete => 'Session complete! Submitting proof…';

  @override
  String timerMinutes(int min) {
    return '$min min';
  }

  @override
  String get reflectionHint => 'Write what you did, learned, or noticed…';

  @override
  String reflectionCount(int current, int min) {
    return '$current / $min chars';
  }

  @override
  String get submitReflection => 'Submit reflection';

  @override
  String get selfConfirmTitle => 'Mark as self-checked?';

  @override
  String get selfConfirmBody =>
      'Self-checked tasks earn ×1 XP and don\'t grow your proven streak.';

  @override
  String get selfConfirmButton => 'Mark done (+10 XP)';

  @override
  String get errDuplicatePhoto =>
      'This photo was already used as proof. Take a new live photo.';

  @override
  String get errNotAllowed => 'This task can\'t be proved right now.';

  @override
  String get errAiLimit => 'Daily AI verification limit reached.';

  @override
  String get errNetwork =>
      'Network error. Your proof wasn\'t sent — tap retry.';

  @override
  String get errPhotoEncode =>
      'Could not process this photo. Please try again.';

  @override
  String get errPlaceInUse =>
      'This place is still used by a task. Edit or archive that task first.';

  @override
  String get galleryTitle => 'Proof Gallery';

  @override
  String get emptyGalleryTitle => 'No proof photos yet';

  @override
  String get emptyGallerySubtitle =>
      'Every photo proof you submit becomes part of your timeline.';

  @override
  String distanceTag(int meters) {
    return '$meters m from place';
  }

  @override
  String get goalsTitle => 'Goals';

  @override
  String get newGoal => 'New goal';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get goalTitleLabel => 'Goal title';

  @override
  String get goalTitleHint => 'e.g. Workout 20 times this month';

  @override
  String get goalTargetCountLabel => 'Target proven tasks (optional)';

  @override
  String get goalTargetDateLabel => 'Target date (optional)';

  @override
  String get emptyGoalsTitle => 'No goals yet';

  @override
  String get emptyGoalsSubtitle => 'Link your daily tasks to a bigger goal.';

  @override
  String goalProgress(int done, int target) {
    return '$done / $target proven';
  }

  @override
  String goalProvenCount(int done) {
    return '$done proven tasks';
  }

  @override
  String get linkedTasks => 'Linked tasks';

  @override
  String get noLinkedTasks => 'No tasks linked to this goal yet.';

  @override
  String get archiveGoalConfirm =>
      'Archive this goal? Tasks will remain active.';

  @override
  String get statsTitle => 'Stats';

  @override
  String get thisMonth => 'Proof Calendar';

  @override
  String get last7Days => 'Last 7 Days';

  @override
  String get xpByArea => 'XP by Life Area (30d)';

  @override
  String get bestStreak => 'Best Streak';

  @override
  String get currentStreak => 'Current Streak';

  @override
  String get freezesLeft => 'Streak Freezes';

  @override
  String get totalXp => 'Total XP';

  @override
  String get legendProven => 'All proven';

  @override
  String get legendPartial => 'Partial';

  @override
  String get legendMissed => 'No proof';

  @override
  String get legendToday => 'Today';

  @override
  String get noStatsYet => 'Complete a task to see your chart grow.';

  @override
  String get placesTitle => 'Saved Places';

  @override
  String get newPlace => 'Add place';

  @override
  String get editPlace => 'Edit place';

  @override
  String get placeNameLabel => 'Place name';

  @override
  String get placeNameHint => 'e.g. Gym, Library, Office';

  @override
  String radiusLabel(int meters) {
    return 'Radius: $meters m';
  }

  @override
  String get tapMapHint => 'Tap the map to pin the location';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get emptyPlacesTitle => 'No saved places';

  @override
  String get emptyPlacesSubtitle =>
      'Add your gym, library, or office for location proofs.';

  @override
  String get deletePlaceConfirm => 'Delete this saved place?';

  @override
  String get profileTitle => 'Profile';

  @override
  String get editName => 'Display name';

  @override
  String get settings => 'Settings';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirm => 'Sign out of Proof. on this device?';

  @override
  String get deleteAccount => 'Delete account & data';

  @override
  String get deleteAccountWarning =>
      'This permanently deletes your profile, tasks, proofs, and all photos. This cannot be undone.';

  @override
  String get deleteAccountConfirm2 => 'Are you absolutely sure?';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get versionLabel => 'Proof. v1.0';

  @override
  String privacyBody(String email) {
    return 'Last updated: December 2026\n\nProof. respects your privacy and follows Thailand\'s Personal Data Protection Act (PDPA).\n\n1. Data we collect\n• Account: your email address (for login codes) and display name.\n• Planner data: goals, tasks, schedules, reflections, and progress stats.\n• Proof photos: only the live photos you submit. EXIF metadata (like embedded GPS) is stripped before upload.\n• Location: only checked at the moment you tap Check in. We never track your location in the background.\n\n2. How your data is processed & stored\n• Database and private photo storage are hosted on Supabase (Singapore region).\n• For AI-verified tasks, your photo and task title are sent to Google Gemini solely to check completion. Photos are protected with private links.\n\n3. Your rights\n• You can export view your data in the app anytime.\n• You can permanently delete your account, tasks, and all photos directly in Profile → Delete account & data.\n\n4. Contact\nFor privacy requests, contact: $email';
  }

  @override
  String termsBody(String email) {
    return 'Last updated: December 2026\n\n1. Using Proof.\nProof. is a personal life-planning tool. You agree to use it lawfully and not to upload harmful, illegal, or third-party private content.\n\n2. AI Verification\nAI verification is lenient and automated. Verdicts are best-effort and may occasionally be inaccurate; you can retry or fall back to self-check.\n\n3. Location Accuracy\nLocation check-ins depend on your device GPS and browser permissions. They are for personal accountability only.\n\n4. Account & Termination\nYou may delete your account at any time in Profile settings. We may suspend accounts that abuse the service.\n\n5. Contact\nQuestions? Contact: $email';
  }
}
