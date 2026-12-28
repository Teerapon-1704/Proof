// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appName => 'Proof.';

  @override
  String get tagline => 'วางแผน พิสูจน์ ทำได้จริง';

  @override
  String get todayHeadline => 'พิสูจน์วันนี้\nแล้วอัปเลเวล ✌️';

  @override
  String get navToday => 'วันนี้';

  @override
  String get navGallery => 'แกลเลอรี';

  @override
  String get navGoals => 'เป้าหมาย';

  @override
  String get navStats => 'สถิติ';

  @override
  String get langEn => 'EN';

  @override
  String get langTh => 'ไทย';

  @override
  String get language => 'ภาษา';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageThai => 'ไทย';

  @override
  String get welcomeSubtitle =>
      'แพลนเนอร์ที่นับเฉพาะสิ่งที่คุณลงมือทำและพิสูจน์ได้จริง';

  @override
  String get emailLabel => 'อีเมล';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailInvalid => 'กรุณากรอกอีเมลให้ถูกต้อง';

  @override
  String get sendCode => 'ส่งรหัสยืนยัน';

  @override
  String get sendingCode => 'กำลังส่ง…';

  @override
  String get continueWithGoogle => 'ดำเนินการต่อด้วย Google';

  @override
  String get otpTitle => 'ตรวจสอบอีเมลของคุณ';

  @override
  String otpSubtitle(String email) {
    return 'เราส่งรหัสยืนยันไปที่ $email แล้ว';
  }

  @override
  String get otpLabel => 'รหัสยืนยัน';

  @override
  String get otpHint => 'กรอกรหัส 6–8 หลัก';

  @override
  String get otpInvalid => 'กรุณากรอกรหัสตัวเลขจากอีเมล';

  @override
  String get verifyCode => 'ยืนยันและเข้าใช้งาน';

  @override
  String get verifyingCode => 'กำลังตรวจสอบ…';

  @override
  String get resendCode => 'ส่งรหัสอีกครั้ง';

  @override
  String resendIn(int seconds) {
    return 'ส่งอีกครั้งใน $seconds วิ';
  }

  @override
  String get changeEmail => 'ใช้อีเมลอื่น';

  @override
  String get authErrorGeneric => 'เข้าสู่ระบบไม่สำเร็จ กรุณาลองใหม่';

  @override
  String get authErrorInvalidOtp => 'รหัสไม่ถูกต้องหรือหมดอายุ กรุณาลองใหม่';

  @override
  String get authErrorRateLimit => 'ลองบ่อยเกินไป กรุณารอสักครู่';

  @override
  String get legalAgreementPrefix => 'การดำเนินการต่อถือว่าคุณยอมรับ ';

  @override
  String get legalAnd => ' และ ';

  @override
  String get privacyPolicy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get termsOfService => 'ข้อกำหนดการใช้งาน';

  @override
  String get onboardingTitle => 'ตั้งค่าเบื้องต้น';

  @override
  String get onboardingSubtitle =>
      'ใช้เวลา 10 วินาที แล้วเริ่มพิสูจน์ภารกิจแรกกันเลย';

  @override
  String get displayNameLabel => 'ให้เราเรียกคุณว่าอะไรดี?';

  @override
  String get displayNameHint => 'ชื่อของคุณ';

  @override
  String get displayNameRequired => 'กรุณากรอกชื่อ';

  @override
  String get timezoneLabel => 'เขตเวลา';

  @override
  String get startProving => 'เริ่มใช้งาน';

  @override
  String get saving => 'กำลังบันทึก…';

  @override
  String streakDays(int count) {
    return 'ต่อเนื่อง $count วัน';
  }

  @override
  String get disciplineLabel => 'วินัย';

  @override
  String levelLabel(int level) {
    return 'เลเวล $level';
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
    return 'มี $count ภารกิจที่รอการพิสูจน์วันนี้';
  }

  @override
  String get allDoneBanner => 'พิสูจน์ครบทุกภารกิจวันนี้แล้ว เยี่ยมมาก!';

  @override
  String get todayTasks => 'ภารกิจวันนี้';

  @override
  String get allAreas => 'ทั้งหมด';

  @override
  String get areaHealth => 'สุขภาพ';

  @override
  String get areaMind => 'จิตใจ';

  @override
  String get areaCareer => 'การงาน';

  @override
  String get areaSocial => 'สังคม';

  @override
  String get areaFinance => 'การเงิน';

  @override
  String get proofSelf => 'ติ๊กเอง';

  @override
  String get proofPhoto => 'ถ่ายรูป';

  @override
  String get proofAiPhoto => 'รูป + AI';

  @override
  String get proofLocation => 'เช็กอินสถานที่';

  @override
  String get proofCombo => 'AI + สถานที่';

  @override
  String get proofTimer => 'จับเวลาโฟกัส';

  @override
  String get proofReflection => 'เขียนสรุป';

  @override
  String get tierSelf => 'ติ๊กเอง';

  @override
  String get tierVerified => 'ยืนยันแล้ว';

  @override
  String get tierAiVerified => 'AI ยืนยันแล้ว';

  @override
  String get tierGold => 'ระดับทอง';

  @override
  String get provenStamp => 'พิสูจน์แล้ว';

  @override
  String get proveIt => 'พิสูจน์เลย';

  @override
  String get emptyTodayTitle => 'ยังไม่มีภารกิจวันนี้';

  @override
  String get emptyTodaySubtitle => 'กดปุ่ม + เพื่อเพิ่มสิ่งที่อยากพิสูจน์';

  @override
  String get addFirstTask => 'เพิ่มภารกิจแรก';

  @override
  String get loadError => 'เกิดข้อผิดพลาด ดึงลงเพื่อลองใหม่';

  @override
  String get retry => 'ลองใหม่';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get save => 'บันทึก';

  @override
  String get delete => 'ลบ';

  @override
  String get archive => 'เก็บเข้ากรุ';

  @override
  String get edit => 'แก้ไข';

  @override
  String get done => 'เสร็จ';

  @override
  String get close => 'ปิด';

  @override
  String get confirm => 'ยืนยัน';

  @override
  String get ok => 'ตกลง';

  @override
  String get newTask => 'เพิ่มภารกิจ';

  @override
  String get editTask => 'แก้ไขภารกิจ';

  @override
  String get taskTitleLabel => 'จะทำอะไร?';

  @override
  String get taskTitleHint => 'เช่น ออกกำลังกาย, อ่านหนังสือ 20 หน้า';

  @override
  String get taskTitleRequired => 'กรุณากรอกชื่อภารกิจ';

  @override
  String get taskNotesLabel => 'หมายเหตุ (ไม่บังคับ)';

  @override
  String get taskNotesHint => 'ช่วยให้ AI ตรวจได้แม่นขึ้น';

  @override
  String get lifeAreaLabel => 'หมวดหมู่ชีวิต';

  @override
  String get proofTypeLabel => 'วิธีพิสูจน์';

  @override
  String proofMultiplier(int mult) {
    return '×$mult XP';
  }

  @override
  String get placeLabel => 'สถานที่ที่บันทึกไว้';

  @override
  String get placeRequired => 'กรุณาเลือกสถานที่สำหรับการเช็กอิน';

  @override
  String get addPlaceShortcut => 'เพิ่มสถานที่ใหม่';

  @override
  String get scheduleLabel => 'ตารางเวลา';

  @override
  String get scheduleOnce => 'ครั้งเดียว';

  @override
  String get scheduleRepeat => 'ทำซ้ำ';

  @override
  String get pickDate => 'เลือกวันที่';

  @override
  String get pickTime => 'เวลา (ไม่บังคับ)';

  @override
  String get clearTime => 'ล้างเวลา';

  @override
  String get scheduleRequired => 'กรุณาเลือกอย่างน้อย 1 วัน';

  @override
  String get focusMinutesLabel => 'เวลาโฟกัส (นาที)';

  @override
  String get minCharsLabel => 'จำนวนตัวอักษรขั้นต่ำ';

  @override
  String get goalLabel => 'เชื่อมกับเป้าหมาย (ไม่บังคับ)';

  @override
  String get noGoal => 'ไม่เชื่อมเป้าหมาย';

  @override
  String get archiveTaskConfirm =>
      'เก็บภารกิจนี้เข้ากรุ? หลักฐานเก่าจะยังอยู่ในประวัติ';

  @override
  String get dayMon => 'จ';

  @override
  String get dayTue => 'อ';

  @override
  String get dayWed => 'พ';

  @override
  String get dayThu => 'พฤ';

  @override
  String get dayFri => 'ศ';

  @override
  String get daySat => 'ส';

  @override
  String get daySun => 'อา';

  @override
  String showMe(String title) {
    return 'ถ่ายภาพ: $title';
  }

  @override
  String get capturePhoto => 'ถ่ายรูป';

  @override
  String get retakePhoto => 'ถ่ายใหม่';

  @override
  String get usePhoto => 'ส่งหลักฐาน';

  @override
  String get openCameraFallback => 'เปิดกล้อง';

  @override
  String get cameraUnavailable =>
      'ไม่สามารถเปิดตัวอย่างกล้องได้ กดปุ่มด้านล่างเพื่อถ่ายรูป';

  @override
  String get noGalleryNote => 'ใช้กล้องสดเท่านั้น ไม่สามารถเลือกรูปเก่าได้';

  @override
  String get verifyingTitle => 'กำลังตรวจสอบหลักฐาน…';

  @override
  String get verifyingStep1 => 'อัปโหลดอย่างปลอดภัย…';

  @override
  String get verifyingStep2 => 'ตรวจสอบรูปซ้ำ…';

  @override
  String get verifyingStep3 => 'เทียบกับภารกิจ…';

  @override
  String get verifyingStep4 => 'ตรวจสอบตำแหน่ง…';

  @override
  String get rejectedTitle => 'ภาพยังไม่ชัดเจนพอ';

  @override
  String get tryAgain => 'ถ่ายใหม่อีกครั้ง';

  @override
  String get markSelfChecked => 'ทำเครื่องหมายว่าติ๊กเอง (×1)';

  @override
  String get nextTakePhoto => 'เช็กอินสำเร็จ! ขั้นต่อไป: ถ่ายรูป';

  @override
  String get continueToGallery => 'กลับหน้าวันนี้';

  @override
  String get locChecking => 'กำลังหาตำแหน่งของคุณ…';

  @override
  String locAtPlace(String place) {
    return 'คุณอยู่ที่ $place';
  }

  @override
  String locDistance(int meters) {
    return 'ห่าง $meters เมตร';
  }

  @override
  String locAccuracy(int meters) {
    return 'ความแม่นยำ GPS: ±$meters ม.';
  }

  @override
  String locRadius(int meters) {
    return 'รัศมีที่กำหนด: $meters ม.';
  }

  @override
  String get locCheckIn => 'เช็กอิน';

  @override
  String get locRefresh => 'รีเฟรช GPS';

  @override
  String get locPermissionDenied =>
      'ไม่ได้รับอนุญาตให้เข้าถึงตำแหน่ง กรุณาเปิดในตั้งค่าเบราว์เซอร์';

  @override
  String get locServiceDisabled => 'บริการตำแหน่งถูกปิดอยู่';

  @override
  String locTooFar(int meters, int radius) {
    return 'คุณอยู่ห่าง $meters ม. (ต้องอยู่ในระยะ $radius ม.)';
  }

  @override
  String locLowAccuracy(int meters) {
    return 'สัญญาณ GPS อ่อนเกินไป (±$meters ม.) ลองขยับใกล้หน้าต่างหรือใช้มือถือ';
  }

  @override
  String get timerInstruction => 'อยู่ในหน้านี้จนกว่าเวลาจะหมด';

  @override
  String get timerStart => 'เริ่มจับเวลา';

  @override
  String get timerGiveUp => 'ยกเลิกเวลา';

  @override
  String get timerLeftApp =>
      'คุณออกจากแอปนานเกินไป รีเซ็ตเวลาแล้ว ลองใหม่อีกครั้ง!';

  @override
  String get timerComplete => 'โฟกัสครบแล้ว! กำลังส่งหลักฐาน…';

  @override
  String timerMinutes(int min) {
    return '$min นาที';
  }

  @override
  String get reflectionHint => 'เขียนสิ่งที่คุณทำ ได้เรียนรู้ หรือสังเกตเห็น…';

  @override
  String reflectionCount(int current, int min) {
    return '$current / $min ตัวอักษร';
  }

  @override
  String get submitReflection => 'ส่งสรุป';

  @override
  String get selfConfirmTitle => 'ยืนยันแบบติ๊กเอง?';

  @override
  String get selfConfirmBody =>
      'ภารกิจที่ติ๊กเองจะได้ ×1 XP และไม่นับเพิ่มสตรีคการพิสูจน์';

  @override
  String get selfConfirmButton => 'เสร็จแล้ว (+10 XP)';

  @override
  String get errDuplicatePhoto => 'รูปนี้เคยใช้พิสูจน์ไปแล้ว กรุณาถ่ายรูปใหม่';

  @override
  String get errNotAllowed => 'ไม่สามารถพิสูจน์ภารกิจนี้ได้ในตอนนี้';

  @override
  String get errAiLimit => 'ครบโควตาการตรวจด้วย AI ของวันนี้แล้ว';

  @override
  String get errNetwork => 'เครือข่ายขัดข้อง ยังไม่ได้ส่งหลักฐาน กดลองใหม่';

  @override
  String get errPhotoEncode => 'ประมวลผลรูปไม่ได้ กรุณาลองใหม่';

  @override
  String get errPlaceInUse =>
      'สถานที่นี้ยังมีภารกิจใช้งานอยู่ กรุณาแก้ไขหรือเก็บเข้ากรุก่อน';

  @override
  String get galleryTitle => 'แกลเลอรีหลักฐาน';

  @override
  String get emptyGalleryTitle => 'ยังไม่มีรูปหลักฐาน';

  @override
  String get emptyGallerySubtitle =>
      'ทุกรูปที่คุณพิสูจน์จะถูกเก็บเป็นไทม์ไลน์ที่นี่';

  @override
  String distanceTag(int meters) {
    return 'ห่างจากสถานที่ $meters ม.';
  }

  @override
  String get goalsTitle => 'เป้าหมาย';

  @override
  String get newGoal => 'เพิ่มเป้าหมาย';

  @override
  String get editGoal => 'แก้ไขเป้าหมาย';

  @override
  String get goalTitleLabel => 'ชื่อเป้าหมาย';

  @override
  String get goalTitleHint => 'เช่น ออกกำลังกาย 20 ครั้งเดือนนี้';

  @override
  String get goalTargetCountLabel => 'จำนวนภารกิจเป้าหมาย (ไม่บังคับ)';

  @override
  String get goalTargetDateLabel => 'วันที่เป้าหมาย (ไม่บังคับ)';

  @override
  String get emptyGoalsTitle => 'ยังไม่มีเป้าหมาย';

  @override
  String get emptyGoalsSubtitle =>
      'เชื่อมภารกิจรายวันเข้ากับเป้าหมายใหญ่ของคุณ';

  @override
  String goalProgress(int done, int target) {
    return 'พิสูจน์แล้ว $done / $target';
  }

  @override
  String goalProvenCount(int done) {
    return 'พิสูจน์แล้ว $done ครั้ง';
  }

  @override
  String get linkedTasks => 'ภารกิจที่เชื่อมอยู่';

  @override
  String get noLinkedTasks => 'ยังไม่มีภารกิจเชื่อมกับเป้าหมายนี้';

  @override
  String get archiveGoalConfirm => 'เก็บเป้าหมายนี้เข้ากรุ? ภารกิจจะยังคงอยู่';

  @override
  String get statsTitle => 'สถิติ';

  @override
  String get thisMonth => 'ปฏิทินการพิสูจน์';

  @override
  String get last7Days => '7 วันล่าสุด';

  @override
  String get xpByArea => 'XP ตามหมวดหมู่ (30 วัน)';

  @override
  String get bestStreak => 'สตรีคสูงสุด';

  @override
  String get currentStreak => 'สตรีคปัจจุบัน';

  @override
  String get freezesLeft => 'ตัวช่วยรักษาสตรีค';

  @override
  String get totalXp => 'XP รวม';

  @override
  String get legendProven => 'พิสูจน์ครบ';

  @override
  String get legendPartial => 'บางส่วน';

  @override
  String get legendMissed => 'ยังไม่พิสูจน์';

  @override
  String get legendToday => 'วันนี้';

  @override
  String get noStatsYet => 'พิสูจน์ภารกิจแรกเพื่อดูกราฟเติบโต';

  @override
  String get placesTitle => 'สถานที่ที่บันทึกไว้';

  @override
  String get newPlace => 'เพิ่มสถานที่';

  @override
  String get editPlace => 'แก้ไขสถานที่';

  @override
  String get placeNameLabel => 'ชื่อสถานที่';

  @override
  String get placeNameHint => 'เช่น ฟิตเนส, ห้องสมุด, ออฟฟิศ';

  @override
  String radiusLabel(int meters) {
    return 'รัศมี: $meters ม.';
  }

  @override
  String get tapMapHint => 'แตะบนแผนที่เพื่อปักหมุด';

  @override
  String get useMyLocation => 'ใช้ตำแหน่งปัจจุบัน';

  @override
  String get emptyPlacesTitle => 'ยังไม่มีสถานที่';

  @override
  String get emptyPlacesSubtitle =>
      'บันทึกฟิตเนส ห้องสมุด หรือออฟฟิศสำหรับเช็กอิน';

  @override
  String get deletePlaceConfirm => 'ลบสถานที่นี้หรือไม่?';

  @override
  String get profileTitle => 'โปรไฟล์';

  @override
  String get editName => 'ชื่อที่แสดง';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get signOut => 'ออกจากระบบ';

  @override
  String get signOutConfirm => 'ออกจากระบบ Proof. บนอุปกรณ์นี้?';

  @override
  String get deleteAccount => 'ลบบัญชีและข้อมูลทั้งหมด';

  @override
  String get deleteAccountWarning =>
      'การดำเนินการนี้จะลบโปรไฟล์ ภารกิจ หลักฐาน และรูปภาพทั้งหมดอย่างถาวร ไม่สามารถกู้คืนได้';

  @override
  String get deleteAccountConfirm2 => 'แน่ใจจริงๆ หรือไม่?';

  @override
  String get deleteForever => 'ลบถาวร';

  @override
  String get accountDeleted => 'ลบบัญชีของคุณเรียบร้อยแล้ว';

  @override
  String get versionLabel => 'Proof. v1.0';

  @override
  String privacyBody(String email) {
    return 'อัปเดตล่าสุด: ธันวาคม 2569\n\nProof. เคารพความเป็นส่วนตัวของคุณและปฏิบัติตาม พ.ร.บ. คุ้มครองข้อมูลส่วนบุคคล (PDPA)\n\n1. ข้อมูลที่เราเก็บ\n• บัญชีผู้ใช้: อีเมล (สำหรับส่งรหัสเข้าสู่ระบบ) และชื่อที่แสดง\n• ข้อมูลแพลนเนอร์: เป้าหมาย ภารกิจ ตารางเวลา บันทึกสรุป และสถิติ\n• รูปภาพหลักฐาน: เฉพาะรูปที่ถ่ายส่งยืนยัน โดยลบข้อมูล EXIF (เช่น GPS ที่ฝังในรูป) ก่อนอัปโหลด\n• ตำแหน่ง: ตรวจสอบเฉพาะตอนที่คุณกดเช็กอิน ไม่มีการติดตามเบื้องหลัง\n\n2. การจัดเก็บและประมวลผล\n• ฐานข้อมูลและพื้นที่เก็บรูปส่วนตัวจัดเก็บอยู่บน Supabase (ภูมิภาคสิงคโปร์)\n• สำหรับภารกิจตรวจด้วย AI รูปและชื่อภารกิจจะถูกส่งให้ Google Gemini เพื่อตรวจสอบเท่านั้น\n\n3. สิทธิของคุณ\n• คุณสามารถลบบัญชี ภารกิจ และรูปภาพทั้งหมดได้ถาวรจากเมนู โปรไฟล์ → ลบบัญชีและข้อมูลทั้งหมด\n\n4. ติดต่อเรา\nหากมีคำถามด้านข้อมูลส่วนบุคคล ติดต่อ: $email';
  }

  @override
  String termsBody(String email) {
    return 'อัปเดตล่าสุด: ธันวาคม 2569\n\n1. การใช้งาน Proof.\nProof. เป็นเครื่องมือวางแผนชีวิตส่วนตัว คุณตกลงใช้งานอย่างถูกกฎหมายและไม่อัปโหลดเนื้อหาที่ผิดกฎหมายหรือละเมิดสิทธิ์ผู้อื่น\n\n2. การตรวจสอบด้วย AI\nระบบ AI ใช้เกณฑ์ผ่อนปรนและอัตโนมัติ ผลลัพธ์อาจมีคลาดเคลื่อนได้บ้าง คุณสามารถถ่ายใหม่หรือเลือกติ๊กเองได้\n\n3. ความแม่นยำของตำแหน่ง\nการเช็กอินขึ้นอยู่กับ GPS และสิทธิ์ของเบราว์เซอร์ เพื่อช่วยสร้างวินัยส่วนตัวเท่านั้น\n\n4. บัญชีผู้ใช้\nคุณสามารถลบบัญชีได้ทุกเมื่อในหน้าโปรไฟล์ เราขอสงวนสิทธิ์ระงับบัญชีที่มีการใช้งานในทางที่ผิด\n\n5. ติดต่อเรา\nมีคำถาม? ติดต่อ: $email';
  }
}
