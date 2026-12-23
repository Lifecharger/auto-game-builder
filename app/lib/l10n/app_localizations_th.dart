// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get about => 'เกี่ยวกับ';

  @override
  String get aboutApp => 'แอป';

  @override
  String actionTriggered(Object action) {
    return 'เริ่ม $action แล้ว';
  }

  @override
  String get add => 'เพิ่ม';

  @override
  String agentLabelWith(Object agent) {
    return 'เอเจนต์: $agent';
  }

  @override
  String get agentLocal => 'ในเครื่อง';

  @override
  String get agentNone => 'ไม่มี';

  @override
  String get agentRunsOnServer =>
      'เอเจนต์ทำงานบนเซิร์ฟเวอร์และเข้าถึงโปรเจกต์ได้';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return 'เริ่ม $agent กับ \"$title\" แล้ว';
  }

  @override
  String get aiAgent => 'เอเจนต์ AI';

  @override
  String get aiAgentUpdated => 'อัปเดตเอเจนต์ AI แล้ว';

  @override
  String get aiResponse => 'คำตอบของ AI';

  @override
  String get allApps => 'แอปทั้งหมด';

  @override
  String get allAppsCompletedOrPostponed => 'แอปทั้งหมดเสร็จแล้วหรือพักไว้';

  @override
  String get allAppsHaveAutomations => 'แอปทั้งหมดมีระบบอัตโนมัติแล้ว';

  @override
  String get allAppsHint => 'แอปทั้งหมด';

  @override
  String get allPendingBlocked => 'รายการที่รออยู่ทั้งหมดติดงานที่ต้องทำก่อน';

  @override
  String get apiConnection => 'การเชื่อมต่อ API';

  @override
  String get apiUrlSaved => 'บันทึก URL ของ API แล้ว';

  @override
  String get appCreated => 'สร้างแอปแล้ว!';

  @override
  String get appDetail => 'รายละเอียดแอป';

  @override
  String get appFallback => 'แอป';

  @override
  String get appNameHint => 'ชื่อแอป (เช่น My Game)';

  @override
  String get appStatusBuilding => 'กำลังบิลด์';

  @override
  String get appStatusDeploying => 'กำลังเผยแพร่';

  @override
  String get appStatusError => 'ข้อผิดพลาด';

  @override
  String get appStatusFixing => 'กำลังแก้ไข';

  @override
  String get appStatusIdle => 'ว่าง';

  @override
  String get appStatusPublished => 'เผยแพร่แล้ว';

  @override
  String get appStatusQueued => 'อยู่ในคิว';

  @override
  String get appStatusUploading => 'กำลังอัปโหลด';

  @override
  String get appStatusWorking => 'กำลังทำงาน';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc =>
      'แอปมือถือ/เดสก์ท็อปที่เผยแพร่ไปยัง Google Play ได้';

  @override
  String get appTypeGodotDesc =>
      'โปรเจกต์เกมที่มีปลายทางส่งออก (Windows, Android, Web)';

  @override
  String get appTypePhaserDesc =>
      'เกม Phaser 3 + TypeScript แพ็กเป็น Android AAB ด้วย Capacitor';

  @override
  String get appTypePythonDesc =>
      'โปรเจกต์ Python ที่รันสคริปต์และจัดการ pip ได้';

  @override
  String get appTypeWebDesc => 'เว็บแอปที่เผยแพร่ไปยังโฮสติ้งแบบสแตติกได้';

  @override
  String get apps => 'แอป';

  @override
  String get archivedLabel => 'เก็บถาวร';

  @override
  String get artAndAssets => 'ภาพและแอสเซต';

  @override
  String get artBible => 'คู่มืองานภาพ';

  @override
  String get artBibleCardSubtitle => 'เอกสารหลักของเอกลักษณ์ภาพ';

  @override
  String get artBibleHint =>
      'เอกลักษณ์, ชุดสี (hex), ตัวอักษร, ข้อห้าม, สเปกทางเทคนิค...';

  @override
  String get artBibleSaved => 'บันทึกคู่มืองานภาพแล้ว';

  @override
  String get artBibleShort => 'คู่มืองานภาพ';

  @override
  String get artBibleSubtitle =>
      'หลักของเอกลักษณ์ภาพ: ชุดสี ตัวอักษร สไตล์ที่ห้ามใช้ งานแอสเซตทุกงานอ้างอิงจากที่นี่';

  @override
  String get artBibleTaskCreated => 'สร้างงานคู่มืองานภาพแล้ว';

  @override
  String artBibleTitle(Object app) {
    return 'คู่มืองานภาพ - $app';
  }

  @override
  String get askAQuestionHint => 'ถามคำถาม...';

  @override
  String get askAgent => 'ถามเอเจนต์';

  @override
  String get askAnythingAboutYourApps => 'ถามอะไรก็ได้เกี่ยวกับแอปของคุณ';

  @override
  String get assetAudit => 'ตรวจแอสเซต';

  @override
  String get assetAuditSubtitle =>
      'การอ้างอิงเสีย ไฟล์ที่ไม่ได้ใช้ แอสเซตชั่วคราว';

  @override
  String get assetAuditTaskCreated => 'สร้างงานตรวจแอสเซตแล้ว';

  @override
  String get assetSpecTaskCreated => 'สร้างงานสเปกแอสเซตแล้ว';

  @override
  String get assetSpecs => 'สเปกแอสเซต';

  @override
  String get assetSpecsSubtitle => 'พรอมต์ของแต่ละแอสเซตจากคู่มือ';

  @override
  String get attachments => 'ไฟล์แนบ';

  @override
  String attachmentsCount(Object count) {
    return 'ไฟล์แนบ ($count)';
  }

  @override
  String get automationCreated => 'สร้างระบบอัตโนมัติแล้ว';

  @override
  String get automationStateStarted => 'เริ่มแล้ว';

  @override
  String get automationStateStopped => 'หยุดแล้ว';

  @override
  String automationToggled(Object app, Object state) {
    return '$app $state';
  }

  @override
  String get automationUpdated => 'อัปเดตระบบอัตโนมัติแล้ว';

  @override
  String get back => 'กลับ';

  @override
  String get backend => 'แบ็กเอนด์';

  @override
  String get balanceCheck => 'ตรวจสมดุล';

  @override
  String get balanceCheckSubtitle => 'เศรษฐกิจ ความคืบหน้า รางวัล';

  @override
  String get balanceCheckTaskCreated => 'สร้างงานตรวจสมดุลแล้ว';

  @override
  String batchRunError(Object error) {
    return 'เกิดข้อผิดพลาดระหว่างรันเป็นชุด: $error';
  }

  @override
  String blockedByList(Object ids) {
    return 'ติด $ids';
  }

  @override
  String blockedByTask(Object id) {
    return 'ติด #$id';
  }

  @override
  String blockedCountLabel(Object count) {
    return 'ติดขัด $count';
  }

  @override
  String blockerNotInList(Object id) {
    return 'งาน #$id ไม่อยู่ในรายการปัจจุบัน (เก็บถาวรหรือลบแล้ว)';
  }

  @override
  String get brainstormAndCreate => 'คิดไอเดียแล้วสร้าง';

  @override
  String get brainstormConceptHint =>
      'ไอเดียเริ่มต้น (เช่น \"เกมไอเดิลอาณาจักรมด\" \"ปริศนาแรงโน้มถ่วง\")';

  @override
  String get brainstormCreated => 'สร้างโปรเจกต์พร้อมงานระดมความคิดแล้ว!';

  @override
  String get brainstormDesc =>
      'สร้างโปรเจกต์ใหม่พร้อมงานระดมความคิด เมื่องานทำงาน AI จะเขียน GDD ฉบับเต็มและงานชุดแรก';

  @override
  String get brainstormNameHint => 'ชื่อโปรเจกต์ (ไม่บังคับ AI เสนอให้ได้)';

  @override
  String get brainstormNewGame => 'คิดเกมใหม่';

  @override
  String get build => 'บิลด์';

  @override
  String get buildAndDeploy => 'บิลด์และเผยแพร่';

  @override
  String get buildCancelled => 'ยกเลิกบิลด์แล้ว';

  @override
  String get buildFailedLabel => 'บิลด์ไม่สำเร็จ';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => 'ปลายทางบิลด์';

  @override
  String get builds => 'บิลด์';

  @override
  String builtCount(Object count) {
    return 'บิลด์แล้ว ($count)';
  }

  @override
  String get buyMeACoffee => 'เลี้ยงกาแฟเรา';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return 'เลี้ยงกาแฟเรา  $price';
  }

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get cannotReachServer => 'เข้าถึงเซิร์ฟเวอร์ไม่ได้';

  @override
  String cannotReachServerWith(Object error) {
    return 'เข้าถึงเซิร์ฟเวอร์ไม่ได้: $error';
  }

  @override
  String get cannotSaveEmptyArtBible => 'บันทึกคู่มืองานภาพที่ว่างเปล่าไม่ได้';

  @override
  String get cannotSaveEmptyClaudeMd => 'บันทึก CLAUDE.md ที่ว่างเปล่าไม่ได้';

  @override
  String get cannotSaveEmptyDesignDoc => 'บันทึกเอกสารออกแบบที่ว่างเปล่าไม่ได้';

  @override
  String get catBugsCrashes => 'บั๊กและแครช';

  @override
  String get catCodeStyle => 'สไตล์โค้ด';

  @override
  String get catDeadCode => 'โค้ดที่ไม่ใช้';

  @override
  String get catErrorHandling => 'การจัดการข้อผิดพลาด';

  @override
  String get catMemory => 'หน่วยความจำ';

  @override
  String get categoryAccessibility => 'การช่วยการเข้าถึง';

  @override
  String get categoryBug => 'บั๊ก';

  @override
  String get categoryFeatures => 'ฟีเจอร์';

  @override
  String get categoryMonetization => 'การสร้างรายได้';

  @override
  String get categoryOther => 'อื่นๆ';

  @override
  String get categoryGameRequest => 'ขอเกม';

  @override
  String get filterGameRequests => 'เกม';

  @override
  String get gameRequestsEmpty => 'ยังไม่มีคำขอเกม';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count คำขอ',
      one: '1 คำขอ',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => 'สิ่งที่ผู้เล่นเขียน';

  @override
  String get categoryPerformance => 'ประสิทธิภาพ';

  @override
  String get categorySecurity => 'ความปลอดภัย';

  @override
  String get categorySuggestion => 'ข้อเสนอแนะ';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return '$count ตัวอักษร';
  }

  @override
  String get chatHistory => 'ประวัติแชต';

  @override
  String get chatLogs => 'รายงาน';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return '$count ข้อความ • $date';
  }

  @override
  String get checkBugsCrashes => 'บั๊กและแครช';

  @override
  String get checkCodeStyle => 'สไตล์โค้ด';

  @override
  String get checkDeadCode => 'โค้ดที่ไม่ใช้';

  @override
  String get checkErrorHandling => 'การจัดการข้อผิดพลาด';

  @override
  String get checkMemoryLeaks => 'หน่วยความจำรั่ว';

  @override
  String get checkPerformanceIssues => 'ปัญหาประสิทธิภาพ';

  @override
  String get checkSecurityVulnerabilities => 'ช่องโหว่ความปลอดภัย';

  @override
  String get checksToRun => 'รายการที่จะตรวจ:';

  @override
  String get claudeMdHint => 'ข้อตกลงของโปรเจกต์ คำสั่งบิลด์ กฎ...';

  @override
  String get claudeMdSaved => 'บันทึก CLAUDE.md แล้ว';

  @override
  String get claudeMdSubtitle =>
      'คำแนะนำโปรเจกต์สำหรับเอเจนต์ AI ที่ทำงานกับแอปนี้';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => 'ล้าง';

  @override
  String get clearFilters => 'ล้างตัวกรอง';

  @override
  String get clearMessages => 'ล้างข้อความ';

  @override
  String clearMessagesConfirm(Object count) {
    return 'ลบข้อความทั้ง $count ข้อความในแชตนี้ไหม';
  }

  @override
  String get close => 'ปิด';

  @override
  String get codeCheck => 'ตรวจโค้ด';

  @override
  String get codeCheckBody =>
      'ระบบจะสร้างงานให้เอเจนต์ AI ตรวจโค้ดและรายงานสิ่งที่พบเป็นปัญหา';

  @override
  String get codeCheckRequested => 'ขอตรวจโค้ดแล้ว';

  @override
  String get codeCheckResults => 'ผลการตรวจโค้ด';

  @override
  String get codeReview => 'รีวิวโค้ด';

  @override
  String get codeReviewSubtitle => 'บั๊ก แครช คุณภาพโค้ด';

  @override
  String get complete => 'เสร็จสิ้น';

  @override
  String completedCount(Object count) {
    return 'เสร็จแล้ว ($count)';
  }

  @override
  String get connectToYourServer => 'เชื่อมต่อกับเซิร์ฟเวอร์ของคุณ';

  @override
  String get connectYourPhone => 'เชื่อมต่อโทรศัพท์ของคุณ';

  @override
  String get connectedSuccessfully => 'เชื่อมต่อแล้ว';

  @override
  String connectedTo(Object server) {
    return 'เชื่อมต่อกับ $server แล้ว';
  }

  @override
  String get connecting => 'กำลังเชื่อมต่อ...';

  @override
  String get connectionFailed => 'เชื่อมต่อไม่สำเร็จ';

  @override
  String get connectionSuccessful => 'เชื่อมต่อสำเร็จ!';

  @override
  String get connectionTimedOut => 'หมดเวลาเชื่อมต่อ';

  @override
  String get consistencyCheck => 'ตรวจความสอดคล้อง';

  @override
  String get consistencyCheckSubtitle => 'ความต่างระหว่าง GDD โค้ด และข้อมูล';

  @override
  String get consistencyCheckTaskCreated => 'สร้างงานตรวจความสอดคล้องแล้ว';

  @override
  String get console => 'คอนโซล';

  @override
  String get contentAudit => 'ตรวจเนื้อหา';

  @override
  String get contentAuditSubtitle => 'ด่าน ตัวละคร ไอเทม ข้อความ';

  @override
  String get contentAuditTaskCreated => 'สร้างงานตรวจเนื้อหาแล้ว';

  @override
  String get continueLabel => 'ดำเนินการต่อ';

  @override
  String get control => 'ควบคุม';

  @override
  String get copiedToClipboard => 'คัดลอกแล้ว';

  @override
  String copiedToClipboardNamed(Object label) {
    return 'คัดลอก $label แล้ว';
  }

  @override
  String get copy => 'คัดลอก';

  @override
  String get copyAiResponse => 'คัดลอกคำตอบของ AI';

  @override
  String get copyDescription => 'คัดลอกคำอธิบาย';

  @override
  String get copyTitle => 'คัดลอกชื่อ';

  @override
  String get copyUrl => 'คัดลอก URL';

  @override
  String get couldNotDownloadPdf => 'ดาวน์โหลด PDF ไม่ได้';

  @override
  String get couldNotLoadBuildTargets => 'โหลดปลายทางบิลด์ไม่ได้';

  @override
  String get couldNotLoadDirectives => 'โหลดคำสั่งไม่ได้';

  @override
  String get couldNotOpenLink => 'เปิดลิงก์ไม่ได้';

  @override
  String couldNotOpenPdf(Object error) {
    return 'เปิด PDF ไม่ได้: $error';
  }

  @override
  String get couldNotOpenPicker => 'เปิดหน้าต่างเลือกไม่ได้';

  @override
  String get create => 'สร้าง';

  @override
  String get createApp => 'สร้างแอป';

  @override
  String get createFirstApp => 'สร้างแอปแรกของคุณเพื่อเริ่มต้น';

  @override
  String get createIssue => 'สร้างปัญหา';

  @override
  String createdAgo(Object time) {
    return 'สร้างเมื่อ $time';
  }

  @override
  String get creating => 'กำลังสร้าง...';

  @override
  String criticalCount(Object count) {
    return 'วิกฤต $count';
  }

  @override
  String get customAutomationPromptHint => 'พรอมต์อัตโนมัติแบบกำหนดเอง...';

  @override
  String get customPrompt => 'พรอมต์กำหนดเอง';

  @override
  String get dashboard => 'แดชบอร์ด';

  @override
  String get delete => 'ลบ';

  @override
  String get deleteAutomation => 'ลบระบบอัตโนมัติ';

  @override
  String deleteAutomationConfirm(Object app) {
    return 'ลบระบบอัตโนมัติของ $app ไหม';
  }

  @override
  String get deleteChat => 'ลบแชต';

  @override
  String get deleteChatConfirm => 'ลบการสนทนานี้ไหม';

  @override
  String deleteConfirmTitled(Object title) {
    return 'ลบ \"$title\" ไหม\nย้อนกลับไม่ได้';
  }

  @override
  String get deleteFailed => 'ลบไม่สำเร็จ';

  @override
  String get deleteReportBody => 'รายงานและภาพหน้าจอจะถูกลบถาวร';

  @override
  String get deleteReportTitle => 'ลบรายงานไหม';

  @override
  String get deleted => 'ลบแล้ว';

  @override
  String get dependsOn => 'ต้องทำหลังจาก';

  @override
  String get deploy => 'เผยแพร่';

  @override
  String get deployToProduction => 'เผยแพร่เวอร์ชันจริง';

  @override
  String get deployToProductionBody =>
      'แอปจะถูกบิลด์และเผยแพร่ให้ผู้ใช้ทุกคนบน Google Play\n\nโปรดทดสอบบน internal/beta ก่อน';

  @override
  String get deployToProductionTitle => 'เผยแพร่เวอร์ชันจริงไหม';

  @override
  String get descriptionHint => 'คำอธิบาย...';

  @override
  String get designDoc => 'เอกสารออกแบบ';

  @override
  String get designDocHint => 'อธิบายวิสัยทัศน์ ฟีเจอร์ และเป้าหมายของแอป...';

  @override
  String get designDocSaved => 'บันทึกเอกสารออกแบบแล้ว';

  @override
  String get designDocShort => 'เอกสารออกแบบ';

  @override
  String get designDocSubtitle => 'AI จะใช้เป็นบริบทสำหรับงานทั้งหมดของแอปนี้';

  @override
  String designDocTitle(Object app) {
    return 'เอกสารออกแบบ - $app';
  }

  @override
  String get designDocument => 'เอกสารออกแบบ';

  @override
  String get designReview => 'รีวิวการออกแบบ';

  @override
  String get designReviewSubtitle => 'ตรวจ GDD กลไก และ UX';

  @override
  String get designReviewTaskCreated => 'สร้างงานรีวิวการออกแบบแล้ว';

  @override
  String get details => 'รายละเอียด';

  @override
  String get detectingServer => 'กำลังค้นหาเซิร์ฟเวอร์...';

  @override
  String get developer => 'ผู้พัฒนา';

  @override
  String get directServerUrlLan => 'URL เซิร์ฟเวอร์โดยตรง (LAN)';

  @override
  String get directiveHistory => 'ประวัติคำสั่ง';

  @override
  String get dismiss => 'ปิด';

  @override
  String get display => 'การแสดงผล';

  @override
  String get doIt => 'ทำเลย';

  @override
  String get done => 'เสร็จ';

  @override
  String doneOfTotal(Object done, Object total) {
    return 'เสร็จ $done / $total';
  }

  @override
  String durationLabelWith(Object seconds) {
    return 'ใช้เวลา: $seconds วินาที';
  }

  @override
  String get edit => 'แก้ไข';

  @override
  String editNamed(Object label) {
    return 'แก้ไข $label';
  }

  @override
  String editTitleNamed(Object app) {
    return 'แก้ไข: $app';
  }

  @override
  String get editWorkerUrl => 'แก้ไข URL ของ Worker';

  @override
  String get engine => 'เอนจิน';

  @override
  String engineChanged(Object previous, Object current) {
    return 'เปลี่ยนเอนจินแล้ว: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return 'ยืนยันเอนจินแล้ว: $engine';
  }

  @override
  String get engineDetectionFailed => 'ตรวจหาเอนจินไม่สำเร็จ';

  @override
  String get enhance => 'ปรับปรุง';

  @override
  String get enhanceConfirmBody => 'AI จะเขียนเอกสารใหม่ ย้อนกลับไม่ได้';

  @override
  String enhanceConfirmTitle(Object label) {
    return 'ปรับปรุง $label ไหม';
  }

  @override
  String enhanceError(Object label, Object error) {
    return 'ปรับปรุง $label ผิดพลาด: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return 'เริ่มปรับปรุง $label บนเซิร์ฟเวอร์แล้ว...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return 'ปรับปรุง $label สำเร็จ';
  }

  @override
  String get enhancementFailed => 'ปรับปรุงไม่สำเร็จ';

  @override
  String get enterConceptOrName => 'ใส่ไอเดียหรือชื่อโปรเจกต์';

  @override
  String get enterServerUrlDesc =>
      'ใส่ URL ของเซิร์ฟเวอร์ Auto Game Builder ของคุณ';

  @override
  String get enterUrlInPhoneApp =>
      'ใส่ URL นี้ในแอปโทรศัพท์เพื่อเชื่อมต่อจากระยะไกล';

  @override
  String get enterValidUrl =>
      'ใส่ URL ที่ถูกต้อง (เช่น http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc =>
      'ใส่ URL ของ Worker เพื่อเชื่อมต่อจากระยะไกล';

  @override
  String errorWithMessage(Object error) {
    return 'ข้อผิดพลาด: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return 'ทุก $minutes นาที';
  }

  @override
  String exitLabelWith(Object code) {
    return 'รหัสออก: $code';
  }

  @override
  String get expandFoldersOrCreate => 'เปิดโฟลเดอร์ด้านล่างหรือสร้างแอปใหม่';

  @override
  String get failed => 'ไม่สำเร็จ';

  @override
  String failedCountLabel(Object count) {
    return 'ไม่สำเร็จ $count';
  }

  @override
  String get failedToBrainstorm => 'ระดมความคิดไม่สำเร็จ';

  @override
  String get failedToCreateApp => 'สร้างแอปไม่สำเร็จ';

  @override
  String get failedToCreateItem => 'สร้างรายการไม่สำเร็จ';

  @override
  String get failedToCreateTestTask => 'สร้างงานทดสอบไม่สำเร็จ';

  @override
  String get failedToDelete => 'ลบไม่สำเร็จ';

  @override
  String get failedToLoadApp => 'โหลดแอปไม่สำเร็จ';

  @override
  String get failedToLoadAutomations => 'โหลดระบบอัตโนมัติไม่สำเร็จ';

  @override
  String get failedToLoadLogs => 'โหลดบันทึกไม่สำเร็จ';

  @override
  String get failedToLoadTasks => 'โหลดงานไม่สำเร็จ';

  @override
  String failedToLoadWithError(Object error) {
    return 'โหลดไม่สำเร็จ: $error';
  }

  @override
  String get failedToRefreshApp => 'รีเฟรชแอปไม่สำเร็จ';

  @override
  String get failedToRequestCodeCheck => 'ขอตรวจโค้ดไม่สำเร็จ';

  @override
  String get failedToRequestIdeas => 'ขอไอเดียไม่สำเร็จ';

  @override
  String get failedToReset => 'รีสตาร์ตไม่สำเร็จ';

  @override
  String get failedToRunTask => 'รันงานไม่สำเร็จ';

  @override
  String failedToSave(Object error) {
    return 'บันทึกไม่สำเร็จ: $error';
  }

  @override
  String get failedToStartReupload => 'เริ่มอัปโหลดใหม่ไม่สำเร็จ';

  @override
  String failedToStartServer(Object error) {
    return 'เริ่มเซิร์ฟเวอร์ไม่สำเร็จ: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return 'เริ่มไม่สำเร็จ: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return 'เริ่ม $action ไม่สำเร็จ';
  }

  @override
  String get failedToTriggerRun => 'เริ่มการรันไม่สำเร็จ';

  @override
  String get failedToUpdate => 'อัปเดตไม่สำเร็จ';

  @override
  String get failedToUpdateAiAgent => 'อัปเดตเอเจนต์ AI ไม่สำเร็จ';

  @override
  String get failedToUpdateMcp => 'อัปเดต MCP ไม่สำเร็จ';

  @override
  String get favoritesOnly => 'เฉพาะรายการโปรด';

  @override
  String get feedback => 'ความคิดเห็น';

  @override
  String fileTooLarge(Object max, Object files) {
    return 'ใหญ่เกินไป (สูงสุด $max MB): $files';
  }

  @override
  String get filterAll => 'ทั้งหมด';

  @override
  String get filterClosed => 'ปิดแล้ว';

  @override
  String get filterOpen => 'เปิดอยู่';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'พบ $count รายการ',
      one: 'พบ 1 รายการ',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return 'เสร็จ $time';
  }

  @override
  String finishedFailedAgo(Object time) {
    return 'ไม่สำเร็จ $time';
  }

  @override
  String forceRefreshFailed(Object error) {
    return 'รีเฟรชทั้งหมดไม่สำเร็จ: $error';
  }

  @override
  String get forceRefreshTooltip =>
      'รีเฟรชทั้งหมดจากเซิร์ฟเวอร์ (ล้างแคชในเครื่อง)';

  @override
  String get fullAutoMode => 'โหมดอัตโนมัติเต็มรูปแบบ';

  @override
  String get fullAutoModeOn => 'AI อ่านงาน แก้ไข คิดไอเดียใหม่ แล้วทำซ้ำ';

  @override
  String get generate => 'สร้าง';

  @override
  String get generateIdeas => 'สร้างไอเดีย';

  @override
  String get generateIdeasHint => 'เช่น \"ไอเดียปรับปรุงหน้าจอ\"';

  @override
  String get genre => 'แนวเกม';

  @override
  String get genreAction => 'แอ็กชัน';

  @override
  String get genreAny => 'อะไรก็ได้';

  @override
  String get genreArcade => 'อาร์เคด';

  @override
  String get genreCardGame => 'เกมการ์ด';

  @override
  String get genreIdleClicker => 'ไอเดิล/คลิกเกอร์';

  @override
  String get genrePuzzle => 'ปริศนา';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => 'จำลอง';

  @override
  String get genreStrategy => 'วางแผน';

  @override
  String get genreTowerDefense => 'ป้องกันฐาน';

  @override
  String get getStarted => 'เริ่มต้นใช้งาน';

  @override
  String get googleAccount => 'บัญชี Google';

  @override
  String get hide => 'ซ่อน';

  @override
  String highCount(Object count) {
    return 'สูง $count';
  }

  @override
  String get ideaGenerationRequested => 'ขอสร้างไอเดียแล้ว';

  @override
  String get installed => 'ติดตั้งแล้ว';

  @override
  String get intervalMinLabel => 'ช่วงเวลา (นาที): ';

  @override
  String get invalidQrData => 'ข้อมูลคิวอาร์โค้ดไม่ถูกต้อง';

  @override
  String get issueCreated => 'สร้างปัญหาแล้ว';

  @override
  String get issueTitleHint => 'ชื่อปัญหา';

  @override
  String get issues => 'ปัญหา';

  @override
  String get itemCreated => 'สร้างรายการแล้ว';

  @override
  String get justNow => 'เมื่อสักครู่';

  @override
  String get language => 'ภาษา';

  @override
  String get later => 'ไว้ทีหลัง';

  @override
  String get links => 'ลิงก์';

  @override
  String get loginTagline => 'จัดการโปรเจกต์เกมของคุณได้จากทุกที่';

  @override
  String get logs => 'บันทึก';

  @override
  String get maintenanceOnly => 'ดูแลรักษาเท่านั้น';

  @override
  String get markAsCompleted => 'ทำเครื่องหมายว่าเสร็จ';

  @override
  String get markComplete => 'ทำเครื่องหมายว่าเสร็จ';

  @override
  String markCompleteConfirm(Object title) {
    return 'ทำเครื่องหมาย \"$title\" ว่าเสร็จไหม';
  }

  @override
  String get markedAsCompleted => 'ทำเครื่องหมายว่าเสร็จแล้ว';

  @override
  String maxMinutes(Object minutes) {
    return 'สูงสุด $minutes นาที';
  }

  @override
  String get maxSessionMinLabel => 'เซสชันสูงสุด (นาที): ';

  @override
  String get mcpConfiguredPerApp =>
      'ตั้งค่าเซิร์ฟเวอร์ MCP ของแต่ละแอปได้ที่หน้ารายละเอียดแอป';

  @override
  String get mcpServers => 'เซิร์ฟเวอร์ MCP';

  @override
  String mcpServersActive(Object count) {
    return 'เซิร์ฟเวอร์ MCP (ใช้งาน $count)';
  }

  @override
  String get mcpServersDesc =>
      'เซิร์ฟเวอร์เครื่องมือสำหรับการรัน AI ทุกครั้งในแอปนี้';

  @override
  String mediumCount(Object count) {
    return 'ปานกลาง $count';
  }

  @override
  String get moveBackToActive => 'ย้ายกลับไปที่ใช้งาน';

  @override
  String get moveToCompletedFolder => 'ย้ายไปโฟลเดอร์ที่เสร็จแล้ว';

  @override
  String get nameIsRequired => 'ต้องใส่ชื่อ';

  @override
  String get needHelpSettingUp => 'ต้องการความช่วยเหลือในการตั้งค่าไหม';

  @override
  String get newApp => 'แอปใหม่';

  @override
  String get newAutomation => 'ระบบอัตโนมัติใหม่';

  @override
  String get newChat => 'แชตใหม่';

  @override
  String get newItem => 'รายการใหม่';

  @override
  String get newPrompt => 'พรอมต์ใหม่';

  @override
  String newReportsCount(Object count) {
    return 'รายงานใหม่ $count รายการ';
  }

  @override
  String get nextRunIn => 'รันครั้งต่อไปใน';

  @override
  String get noApiKeyFound =>
      'ไม่พบคีย์ API: รีสตาร์ตเซิร์ฟเวอร์เพื่อสร้างคีย์';

  @override
  String get noAppsMatch => 'ไม่มีแอปที่ตรงกัน';

  @override
  String get noAppsYet => 'ยังไม่มีแอป';

  @override
  String get noArtBibleYet =>
      'ยังไม่มีคู่มืองานภาพ แตะ \"เพิ่ม\" เพื่อกำหนดชุดสี ตัวอักษร และข้อห้าม';

  @override
  String get noAutomationsMatchFilters => 'ไม่มีระบบอัตโนมัติที่ตรงกับตัวกรอง';

  @override
  String get noAutomationsYet => 'ยังไม่มีระบบอัตโนมัติ';

  @override
  String noBuildTargetsFor(Object type) {
    return 'ไม่มีปลายทางบิลด์สำหรับโปรเจกต์ $type';
  }

  @override
  String get noBuildsYet => 'ยังไม่มีบิลด์';

  @override
  String get noChatsYet => 'ยังไม่มีแชต';

  @override
  String get noClaudeMdYet =>
      'ยังไม่มี CLAUDE.md แตะ \"เพิ่ม\" เพื่อเขียนคำแนะนำโปรเจกต์ให้ AI';

  @override
  String get noDesignDocYet =>
      'ยังไม่มีเอกสารออกแบบ แตะ \"เพิ่ม\" เพื่ออธิบายวิสัยทัศน์ของแอป';

  @override
  String get noDirectivesYet => 'ยังไม่ได้ส่งคำสั่ง';

  @override
  String get noFavoritePrompts => 'ยังไม่มีพรอมต์โปรด';

  @override
  String get noItemsFound => 'ไม่พบรายการ';

  @override
  String get noLogsFound => 'ไม่พบบันทึก';

  @override
  String get noNewReports => 'ไม่มีรายงานใหม่';

  @override
  String get noOpenReports => 'ไม่มีรายงานที่เปิดอยู่';

  @override
  String get noOpenTasksToDependOn => 'ไม่มีงานที่เปิดอยู่ให้อ้างอิง';

  @override
  String get noPendingItems => 'ไม่มีรายการที่รออยู่ให้ทำ';

  @override
  String get noPromptHistory =>
      'ยังไม่มีประวัติพรอมต์\nสร้างไอเดียเพื่อเริ่มเก็บประวัติ';

  @override
  String get noReportsHere => 'ไม่มีรายงานที่นี่';

  @override
  String get noWorkerUrlDetected =>
      'ไม่พบ URL ของ Worker ใน settings.json\nตั้งค่า Cloudflare Worker เพื่อเข้าถึงจากระยะไกล';

  @override
  String get notAvailableShort => 'ไม่มีข้อมูล';

  @override
  String get notConfigured => 'ยังไม่ได้ตั้งค่า';

  @override
  String get notConnected => 'ยังไม่ได้เชื่อมต่อ';

  @override
  String get notInstalled => 'ยังไม่ได้ติดตั้ง';

  @override
  String get notPaired => 'ยังไม่ได้จับคู่';

  @override
  String get notSet => '(ไม่ได้ตั้งค่า)';

  @override
  String get notYetUploaded => 'ยังไม่ได้อัปโหลด';

  @override
  String get onHold => 'พักไว้';

  @override
  String get oneShotRunEndsIn => 'การรันครั้งเดียวจะจบใน';

  @override
  String oneTimeRunTriggered(Object app) {
    return '$app: เริ่มรันครั้งเดียวแล้ว';
  }

  @override
  String openCountLabel(Object count) {
    return 'เปิดอยู่ $count';
  }

  @override
  String get openPdf => 'เปิด PDF';

  @override
  String get openingPdf => 'กำลังเปิด PDF…';

  @override
  String get orSeparator => 'หรือ';

  @override
  String get output => 'ผลลัพธ์';

  @override
  String get packageName => 'ชื่อแพ็กเกจ';

  @override
  String get paired => 'จับคู่แล้ว';

  @override
  String get pairedSuccessfully => 'จับคู่สำเร็จ!';

  @override
  String get perfProfileTaskCreated => 'สร้างงานวิเคราะห์ประสิทธิภาพแล้ว';

  @override
  String get performanceProfile => 'วิเคราะห์ประสิทธิภาพ';

  @override
  String get performanceProfileSubtitle => 'เฟรมตก หน่วยความจำ เวลาโหลด';

  @override
  String get photo => 'รูปภาพ';

  @override
  String get postpone => 'เลื่อนออกไป';

  @override
  String postponedCount(Object count) {
    return 'เลื่อนไว้ ($count)';
  }

  @override
  String get pressBackAgainToExit => 'กดกลับอีกครั้งเพื่อออก';

  @override
  String get previousChat => 'แชตก่อนหน้า';

  @override
  String get priority => 'ความสำคัญ';

  @override
  String processingTasks(Object done, Object total) {
    return 'กำลังทำงานที่ $done จาก $total...';
  }

  @override
  String get projectPath => 'ที่อยู่โปรเจกต์';

  @override
  String get promptHistory => 'ประวัติพรอมต์';

  @override
  String get promptHistoryTooltip => 'ประวัติพรอมต์';

  @override
  String get publish => 'เผยแพร่';

  @override
  String get pullAndRebuild => 'ดึงโค้ดและบิลด์ใหม่';

  @override
  String get pullFailed => 'ดึงโค้ดไม่สำเร็จ';

  @override
  String get pullNow => 'ดึงโค้ดตอนนี้';

  @override
  String get pullOnly => 'ดึงโค้ดเท่านั้น';

  @override
  String purchaseFailed(Object error) {
    return 'ซื้อไม่สำเร็จ: $error';
  }

  @override
  String get putOnHoldForLater => 'พักไว้ก่อน';

  @override
  String get pythonSectionDesc =>
      'รันสคริปต์และจัดการโปรเจกต์ Python ผ่านเซิร์ฟเวอร์';

  @override
  String get quickIssue => 'ปัญหาด่วน';

  @override
  String get rePairWithQr => 'จับคู่ใหม่ด้วยคิวอาร์โค้ด';

  @override
  String get rebuild => 'บิลด์ใหม่';

  @override
  String get rebuildBody => 'เริ่มบิลด์ใหม่ตั้งแต่ต้นไหม';

  @override
  String get rebuildTitle => 'บิลด์ใหม่ไหม';

  @override
  String get recentBuilds => 'บิลด์ล่าสุด';

  @override
  String get refresh => 'รีเฟรช';

  @override
  String refreshFailedShowingCached(Object message) {
    return 'รีเฟรชไม่สำเร็จ: แสดงข้อมูลที่ซิงค์ล่าสุด $message';
  }

  @override
  String get refreshedFromServer => 'รีเฟรชจากเซิร์ฟเวอร์แล้ว';

  @override
  String get reload => 'โหลดใหม่';

  @override
  String get reopen => 'เปิดอีกครั้ง';

  @override
  String get reportBugOrSuggestion => 'รายงานบั๊ก / ข้อเสนอแนะ';

  @override
  String get reportBugSubtitle => 'บอกเราว่าควรแก้หรือเพิ่มอะไร';

  @override
  String get shareUsageStats => 'แชร์สถิติการใช้งานแบบไม่ระบุตัวตน';

  @override
  String get shareUsageStatsDesc =>
      'นับจำนวนเซสชันและหน้าจอที่เปิดแบบไม่ระบุตัวตน ไม่มีชื่อโปรเจกต์ ข้อความงาน หรือที่อยู่ไฟล์';

  @override
  String get reportConsent =>
      'ฉันยินยอมให้ส่งรายงานนี้พร้อมข้อมูลอุปกรณ์ (รุ่น ระบบปฏิบัติการ และเวอร์ชันแอป) ให้ผู้พัฒนาเพื่อช่วยแก้ปัญหา';

  @override
  String get reportHint => 'เกิดอะไรขึ้น หรือคุณอยากเห็นอะไร';

  @override
  String get reportSentThanks => 'ขอบคุณ! ส่งรายงานของคุณแล้ว';

  @override
  String get reset => 'รีสตาร์ต';

  @override
  String get resetServer => 'รีสตาร์ตเซิร์ฟเวอร์';

  @override
  String get resetServerBody => 'เซิร์ฟเวอร์แบ็กเอนด์จะรีสตาร์ต';

  @override
  String resetServerRunningNote(Object count) {
    return 'ระบบอัตโนมัติที่ทำงานอยู่ $count รายการจะถูกหยุดก่อน เพื่อไม่ให้เริ่มเอง';
  }

  @override
  String get resumeActiveDevelopment => 'กลับมาพัฒนาต่อ';

  @override
  String get retry => 'ลองใหม่';

  @override
  String get retryUpload => 'ลองอัปโหลดใหม่';

  @override
  String get reuploadStarted => 'เริ่มอัปโหลดใหม่แล้ว';

  @override
  String get run => 'รัน';

  @override
  String get runAgainBody =>
      'มีการรันครั้งเดียวอยู่แล้ว แต่ AI อาจหยุดก่อนเวลา จะรันอีกครั้งไหม';

  @override
  String get runAgainTitle => 'รันอีกครั้งไหม';

  @override
  String get runAnyway => 'รันต่อไป';

  @override
  String get runCheck => 'เริ่มตรวจ';

  @override
  String get runOnce => 'รันครั้งเดียว';

  @override
  String get runOnceInProgress => 'รันครั้งเดียว (กำลังทำงาน)';

  @override
  String get running => 'กำลังทำงาน';

  @override
  String get save => 'บันทึก';

  @override
  String get saveChanges => 'บันทึกการเปลี่ยนแปลง';

  @override
  String get saveEmptyGddBody => 'เอกสารออกแบบปัจจุบันจะถูกลบ';

  @override
  String get saveEmptyGddTitle => 'บันทึก GDD ว่างไหม';

  @override
  String get saving => 'กำลังบันทึก...';

  @override
  String scanError(Object error) {
    return 'สแกนผิดพลาด: $error';
  }

  @override
  String get scanForProjects => 'ค้นหาโปรเจกต์';

  @override
  String get scanPairingQrTitle => 'สแกนคิวอาร์โค้ดจับคู่';

  @override
  String get scanQrToPair => 'สแกนคิวอาร์โค้ดเพื่อจับคู่';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return 'สแกน $found โฟลเดอร์: นำเข้า $imported ข้าม $skipped';
  }

  @override
  String get scanThisQr => 'สแกนคิวอาร์นี้ด้วยโทรศัพท์';

  @override
  String get scanToInstall => 'สแกนเพื่อติดตั้งบนโทรศัพท์';

  @override
  String get scopeCheck => 'ตรวจขอบเขต';

  @override
  String get scopeCheckSubtitle => 'รายการที่ควรตัดและความเป็นไปได้';

  @override
  String get scopeCheckTaskCreated => 'สร้างงานตรวจขอบเขตแล้ว';

  @override
  String get screenshotsOptional => 'ภาพหน้าจอ (ไม่บังคับ)';

  @override
  String get screenshotsTooLarge => 'ภาพหน้าจอมีขนาดใหญ่ อาจต้องเอาออกหนึ่งภาพ';

  @override
  String get searchAppsHint => 'ค้นหาแอป...';

  @override
  String searchFilterChip(Object query) {
    return 'ค้นหา: \"$query\"';
  }

  @override
  String get searchHint => 'ค้นหา...';

  @override
  String get sectionAiAgents => 'เอเจนต์ AI';

  @override
  String get sectionGameEngines => 'เอนจินเกม';

  @override
  String get sectionPaths => 'ที่อยู่ไฟล์';

  @override
  String get sectionServices => 'บริการ';

  @override
  String get sectionSystemTools => 'เครื่องมือระบบ';

  @override
  String get selectAnApp => 'เลือกแอป';

  @override
  String get selectAnAppFirst => 'เลือกแอปก่อน';

  @override
  String get selectApp => 'เลือกแอป';

  @override
  String get selectAppForContext => 'เลือกแอปเป็นบริบท หรือถามคำถามทั่วไป';

  @override
  String get selectAppToViewItems => 'เลือกแอปเพื่อดูรายการ';

  @override
  String get selectCategoriesOrPrompt => 'เลือกหมวดหมู่หรือพิมพ์พรอมต์เอง';

  @override
  String get sendReport => 'ส่งรายงาน';

  @override
  String get sending => 'กำลังส่ง…';

  @override
  String get server => 'เซิร์ฟเวอร์';

  @override
  String get serverConfiguration => 'การตั้งค่าเซิร์ฟเวอร์';

  @override
  String get serverConnection => 'การเชื่อมต่อเซิร์ฟเวอร์';

  @override
  String serverReturnedStatus(Object status) {
    return 'เซิร์ฟเวอร์ตอบกลับสถานะ $status';
  }

  @override
  String get serverStarted => 'เริ่มเซิร์ฟเวอร์แล้ว!';

  @override
  String get serverStartedHealthFailed =>
      'เริ่มเซิร์ฟเวอร์แล้วแต่ตรวจการทำงานไม่ผ่าน';

  @override
  String get serverStopped => 'หยุดเซิร์ฟเวอร์แล้ว';

  @override
  String get serverUnreachable => 'เข้าถึงเซิร์ฟเวอร์ไม่ได้';

  @override
  String get serverUrl => 'URL เซิร์ฟเวอร์';

  @override
  String get sessionEndsIn => 'เซสชันจะจบใน';

  @override
  String get sessionRefreshed => 'เริ่มเซสชันใหม่แล้ว โดยเก็บบริบทล่าสุดไว้';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get settingsJsonNotFound => 'ไม่พบ settings.json';

  @override
  String get settingsJsonRestartNote =>
      'settings.json: รีสตาร์ตเซิร์ฟเวอร์หลังเปลี่ยนแปลง';

  @override
  String get settingsSavedRestart =>
      'บันทึกการตั้งค่าแล้ว: รีสตาร์ตเซิร์ฟเวอร์เพื่อใช้งาน';

  @override
  String get setupInstructions => 'วิธีตั้งค่า';

  @override
  String get setupServerFirst => 'ตั้งค่าเซิร์ฟเวอร์บนพีซีของคุณก่อน';

  @override
  String get setupStepCloneRepo => 'โคลนคลังโค้ด:';

  @override
  String get setupStepEnterUrl =>
      'ใส่ URL ที่แสดงในเทอร์มินัล (เช่น http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => 'ติดตั้งแพ็กเกจที่จำเป็น:';

  @override
  String get setupStepInstallPython => 'ติดตั้ง Python 3.10+ บนพีซี';

  @override
  String get setupStepRunWizard => 'รันตัวช่วยตั้งค่า:';

  @override
  String get setupStepStartServer => 'เริ่มเซิร์ฟเวอร์:';

  @override
  String get show => 'แสดง';

  @override
  String get showAll => 'แสดงทั้งหมด';

  @override
  String get showAppIcons => 'แสดงไอคอนแอป';

  @override
  String get showAppIconsDesc => 'แสดงไอคอนจริงของแอปบนแดชบอร์ดแทนไอคอนทั่วไป';

  @override
  String get showPairingQr => 'แสดงคิวอาร์โค้ดจับคู่';

  @override
  String get signInCancelled => 'ยกเลิกการลงชื่อเข้าใช้แล้ว';

  @override
  String signInFailed(Object error) {
    return 'ลงชื่อเข้าใช้ไม่สำเร็จ: $error';
  }

  @override
  String get signInWithGoogle => 'ลงชื่อเข้าใช้ด้วย Google';

  @override
  String get signOut => 'ออกจากระบบ';

  @override
  String get signingIn => 'กำลังลงชื่อเข้าใช้...';

  @override
  String get start => 'เริ่ม';

  @override
  String get startBuildFromCardAbove => 'เริ่มบิลด์จากการ์ดด้านบน';

  @override
  String get startServer => 'เริ่มเซิร์ฟเวอร์';

  @override
  String get startServerNotFound => 'ไม่พบ start_server.py';

  @override
  String get status => 'สถานะ';

  @override
  String get statusActive => 'กำลังดำเนินการ';

  @override
  String get statusBuilt => 'บิลด์แล้ว';

  @override
  String get statusBuiltLower => 'บิลด์แล้ว';

  @override
  String get statusCompleted => 'เสร็จแล้ว';

  @override
  String get statusDivided => 'แบ่งงานแล้ว';

  @override
  String get statusDone => 'เสร็จ';

  @override
  String get statusFailedLower => 'ไม่สำเร็จ';

  @override
  String statusFilterChip(Object value) {
    return 'สถานะ: $value';
  }

  @override
  String get statusInProgress => 'กำลังทำ';

  @override
  String get statusPending => 'รออยู่';

  @override
  String get statusPendingLower => 'รออยู่';

  @override
  String get statusPostponed => 'เลื่อนไว้';

  @override
  String get stop => 'หยุด';

  @override
  String get stopServer => 'หยุดเซิร์ฟเวอร์';

  @override
  String get stoppedLabel => 'หยุดแล้ว';

  @override
  String stuckSuffix(Object time) {
    return '$time ค้าง';
  }

  @override
  String get studioReviews => 'รีวิวของสตูดิโอ';

  @override
  String get submit => 'ส่ง';

  @override
  String get submitting => 'กำลังส่ง...';

  @override
  String get suggestApiBackend => 'API และแบ็กเอนด์';

  @override
  String get suggestFeatureIntegration => 'รวมฟีเจอร์';

  @override
  String get suggestFixFailures => 'แก้สิ่งที่ล้มเหลว';

  @override
  String get suggestGddAligned => 'ตาม GDD';

  @override
  String get suggestImproveCodebase => 'ปรับปรุงโค้ด';

  @override
  String get suggestNextMilestone => 'เป้าหมายถัดไป';

  @override
  String get suggestPerformanceBoost => 'เพิ่มประสิทธิภาพ';

  @override
  String get suggestRevenueIdeas => 'ไอเดียสร้างรายได้';

  @override
  String get suggestSecurityHardening => 'เสริมความปลอดภัย';

  @override
  String get suggestTaskPrioritization => 'จัดลำดับงาน';

  @override
  String get suggestTestingQa => 'การทดสอบและ QA';

  @override
  String get suggestUserEngagement => 'การมีส่วนร่วมของผู้ใช้';

  @override
  String get suggestUxPolish => 'ขัดเกลา UX';

  @override
  String get suggestedForYou => 'แนะนำสำหรับคุณ';

  @override
  String get summary => 'สรุป';

  @override
  String get supportDevelopment => 'สนับสนุนการพัฒนา';

  @override
  String get supportDevelopmentDesc =>
      'ชอบแอปนี้ไหม ช่วยสนับสนุนการพัฒนาได้นะ!';

  @override
  String get syncFailed => 'ซิงค์ไม่สำเร็จ';

  @override
  String syncedAgo(Object time) {
    return 'ซิงค์ $time';
  }

  @override
  String get tapPlusToCreateAutomation => 'แตะ + เพื่อสร้างระบบอัตโนมัติแรก';

  @override
  String get tapPlusToStartConversation => 'แตะ + เพื่อเริ่มสนทนา';

  @override
  String get tapToAddLongPressToEdit => 'แตะเพื่อเพิ่ม กดค้างเพื่อแก้ไข';

  @override
  String get tapToOpenLongPressToEdit => 'แตะเพื่อเปิด กดค้างเพื่อแก้ไข';

  @override
  String get tapToRedetectEngine => 'แตะเพื่อตรวจหาเอนจินจากดิสก์อีกครั้ง';

  @override
  String taskLabelWith(Object task) {
    return 'งาน: $task';
  }

  @override
  String get taskOverview => 'ภาพรวมงาน';

  @override
  String get taskResetToPending => 'ตั้งงานกลับเป็นรออยู่แล้ว';

  @override
  String get tasks => 'งาน';

  @override
  String get techDebtScan => 'สแกนหนี้ทางเทคนิค';

  @override
  String get techDebtScanSubtitle => 'สคริปต์ใหญ่เกินไป ซ้ำซ้อน TODO';

  @override
  String get techDebtTaskCreated => 'สร้างงานหนี้ทางเทคนิคแล้ว';

  @override
  String get tellUsMore => 'บอกเราเพิ่มเติม';

  @override
  String get test => 'ทดสอบ';

  @override
  String get testConnection => 'ทดสอบการเชื่อมต่อ';

  @override
  String get testTaskCreated => 'สร้างงานทดสอบแล้ว';

  @override
  String get testing => 'กำลังทดสอบ...';

  @override
  String get theme => 'ธีม';

  @override
  String get thinking => 'กำลังคิด...';

  @override
  String timeDaysAgo(Object days) {
    return '$days วันก่อน';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours ชม. ก่อน';
  }

  @override
  String get timeJustNow => 'เมื่อสักครู่';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes นาทีก่อน';
  }

  @override
  String timeMonthsAgo(Object months) {
    return '$months เดือนก่อน';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return '$seconds วินาทีก่อน';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return '$weeks สัปดาห์ก่อน';
  }

  @override
  String get titleHint => 'ชื่อ';

  @override
  String get titleIsRequired => 'ต้องใส่ชื่อ';

  @override
  String get trackAlpha => 'อัลฟา';

  @override
  String get trackBeta => 'เบต้า';

  @override
  String get trackInternal => 'ภายใน';

  @override
  String get trackProd => 'จริง';

  @override
  String triggeredOfItems(Object done, Object total) {
    return 'เริ่มแล้ว $done จาก $total รายการ';
  }

  @override
  String get tryChangingFilters => 'ลองเปลี่ยนตัวกรองหมวดหมู่หรือสถานะ';

  @override
  String get type => 'ประเภท';

  @override
  String get typeBug => 'บั๊ก';

  @override
  String get typeFeature => 'ฟีเจอร์';

  @override
  String typeFilterChip(Object value) {
    return 'ประเภท: $value';
  }

  @override
  String get typeFix => 'แก้ไข';

  @override
  String get typeIdea => 'ไอเดีย';

  @override
  String get typeIssue => 'ปัญหา';

  @override
  String get updateAvailable => 'มีอัปเดตใหม่';

  @override
  String get updateAvailableBody =>
      'มีเวอร์ชันใหม่บน GitHub\nดึงโค้ดล่าสุดแล้วบิลด์ใหม่เพื่ออัปเดต';

  @override
  String get updateFailed => 'อัปเดตไม่สำเร็จ';

  @override
  String updatedAgo(Object time) {
    return 'อัปเดต $time';
  }

  @override
  String updatedNamed(Object label) {
    return 'อัปเดต $label แล้ว';
  }

  @override
  String get uploadToGooglePlay => 'อัปโหลดไปยัง Google Play';

  @override
  String urgentCountLabel(Object count) {
    return 'ด่วน $count';
  }

  @override
  String get urgentLabel => 'ด่วน';

  @override
  String get userFallback => 'ผู้ใช้';

  @override
  String get version => 'เวอร์ชัน';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => 'ดูงานที่ไม่สำเร็จ';

  @override
  String get viewIssues => 'ดูปัญหา';

  @override
  String get viewOnGitHub => 'ดูบน GitHub';

  @override
  String get warningPublishesToAll => 'คำเตือน: จะเผยแพร่ให้ผู้ใช้ทุกคน!';

  @override
  String get webDeploy => 'เผยแพร่เว็บ';

  @override
  String get webDeploySectionDesc => 'บิลด์และเผยแพร่เว็บแอปผ่านเซิร์ฟเวอร์';

  @override
  String get website => 'เว็บไซต์';

  @override
  String get whatIsThis => 'นี่คืออะไร';

  @override
  String get workOnAll => 'ทำทั้งหมด';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n(จะข้ามรายการที่ติดขัด $count รายการ)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return 'รัน AI กับรายการที่รออยู่ทั้ง $count รายการไหม\nจะทำทีละรายการ';
  }

  @override
  String get workOnAllPending => 'ทำรายการที่รออยู่ทั้งหมด';

  @override
  String get workOnThis => 'ทำรายการนี้';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return 'รัน $agent กับ:\n\"$title\"';
  }

  @override
  String get workerUrl => 'URL ของ Worker';

  @override
  String get workerUrlAutoDetected =>
      'ตรวจพบจาก settings.json (อ่านอย่างเดียว)';

  @override
  String get workerUrlCopied => 'คัดลอก URL ของ Worker แล้ว';

  @override
  String get workerUrlHelp =>
      'ดู URL นี้ได้จากแอปเดสก์ท็อปหรือผู้ดูแลเซิร์ฟเวอร์';

  @override
  String get workerUrlSaved => 'บันทึก URL ของ Worker แล้ว';

  @override
  String get workerUrlSetHint =>
      'ตั้งค่า cloudflare.worker_url ใน server/config/settings.json';

  @override
  String get youreAllSet => 'พร้อมใช้งานแล้ว!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet =>
      'ยังไม่มี AGENTS.md แตะ \"เพิ่ม\" เพื่อเขียนคำแนะนำโปรเจกต์ให้ AI';

  @override
  String get cannotSaveEmptyAgentsMd => 'บันทึก AGENTS.md ที่ว่างเปล่าไม่ได้';

  @override
  String get agentsMdSaved => 'บันทึก AGENTS.md แล้ว';

  @override
  String get reportEmailLabel => 'อีเมล (ไม่บังคับ)';

  @override
  String get reportEmailHint => 'อีเมลของคุณ หากต้องการคำตอบ';

  @override
  String get reportEmailNote =>
      'ใช้เพื่อตอบรายงานนี้เท่านั้น เว้นว่างไว้หากไม่ต้องการระบุตัวตน';

  @override
  String get reportEmailInvalid => 'ดูเหมือนจะไม่ใช่ที่อยู่อีเมล';

  @override
  String get reportReply => 'ตอบกลับ';

  @override
  String reportReplySubject(String app) {
    return 'เกี่ยวกับรายงานของคุณเรื่อง $app';
  }

  @override
  String get navDelivery => 'การส่งมอบ';

  @override
  String get navBuckets => 'บักเก็ต';

  @override
  String get deliveryModeTooltip => 'โหมดการส่งมอบ';

  @override
  String get apiKeyRefusedBanner =>
      'คีย์ API ถูกปฏิเสธ: แตะเพื่อแก้ในการตั้งค่า';

  @override
  String get errOffline => 'เข้าถึงเซิร์ฟเวอร์ไม่ได้: ตรวจการเชื่อมต่อของคุณ';

  @override
  String get errTimeout => 'เซิร์ฟเวอร์ตอบช้าเกินไป: ลองอีกครั้ง';

  @override
  String errGatewayTimeout(int status) {
    return 'เซิร์ฟเวอร์ไม่ตอบทันเวลา (เกตเวย์หมดเวลา $status)';
  }

  @override
  String errGateway(int status) {
    return 'เข้าถึงเซิร์ฟเวอร์หลังเกตเวย์ไม่ได้ (ข้อผิดพลาด $status): ตรวจว่าเซิร์ฟเวอร์ทำงานอยู่';
  }

  @override
  String errServer(int status) {
    return 'เซิร์ฟเวอร์ผิดพลาด ($status): ลองใหม่ภายหลัง';
  }

  @override
  String errUnauthorized(int status) {
    return 'ไม่ได้รับอนุญาต ($status): ตรวจคีย์ API ในการตั้งค่า';
  }

  @override
  String errNotFound(int status) {
    return 'ไม่พบบนเซิร์ฟเวอร์ ($status)';
  }

  @override
  String errRateLimited(int status) {
    return 'คำขอมากเกินไป ($status): รอสักครู่แล้วลองใหม่';
  }

  @override
  String errTooLarge(int status) {
    return 'ใหญ่เกินไปสำหรับเซิร์ฟเวอร์ ($status)';
  }

  @override
  String errRejected(int status) {
    return 'เซิร์ฟเวอร์ปฏิเสธคำขอ ($status)';
  }

  @override
  String get errBadResponse => 'เซิร์ฟเวอร์ส่งคำตอบที่แอปอ่านไม่ได้';

  @override
  String get errUnknown => 'คำขอไม่สำเร็จ: ลองอีกครั้ง';

  @override
  String bucketsCounting(String bucket) {
    return 'กำลังนับ $bucket...';
  }

  @override
  String get bucketsTakedownTitle => 'ถอนออก (ใหม่ + เก่า)';

  @override
  String get bucketsDeleteForeverTitle => 'ลบถาวร';

  @override
  String bucketsDeleteWarning(int count) {
    return 'จะลบ $count ออบเจ็กต์ ย้อนกลับไม่ได้';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return '$count คีย์ไม่มีคู่ในบักเก็ตคู่เก่า จะลบเฉพาะจากบักเก็ตนี้';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return 'พิมพ์ชื่อบักเก็ตเพื่อยืนยัน: $bucket';
  }

  @override
  String get bucketsTakedown => 'ถอนออก';

  @override
  String bucketsDeleted(int count) {
    return 'ลบแล้ว $count ออบเจ็กต์';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return 'ลบแล้ว $count ออบเจ็กต์ โดย $twin มาจากคู่เก่า';
  }

  @override
  String bucketsCopySource(String path) {
    return 'ต้นทาง: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return 'โฟลเดอร์ต้นทาง: $path';
  }

  @override
  String get bucketsWholeBucket => '(ทั้งบักเก็ต)';

  @override
  String get bucketsCopyNote =>
      'การคัดลอกทำภายในบริการจัดเก็บ ไม่มีข้อมูลผ่านโทรศัพท์';

  @override
  String get bucketsTargetKey => 'คีย์ปลายทาง';

  @override
  String get bucketsTargetPrefix => 'คำนำหน้าปลายทาง';

  @override
  String bucketsCopyStarted(String op) {
    return 'เริ่มคัดลอกแล้ว ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => 'แก้ไขเฮดเดอร์';

  @override
  String bucketsFixHeadersBody(String path) {
    return 'ระบบจะตรวจเฮดเดอร์ Cache-Control ของออบเจ็กต์ใน $path และเขียนทับออบเจ็กต์ที่ไม่ตรงมาตรฐานในที่เดิม (คง Content-Type ไว้) โดยไม่ดาวน์โหลดข้อมูล\n\nคำนำหน้าที่ตั้งใจให้เปลี่ยนแปลงได้จะถูกข้าม';
  }

  @override
  String bucketsFixStarted(String op) {
    return 'เริ่มซ่อมเฮดเดอร์แล้ว ($op)';
  }

  @override
  String get bucketsOperations => 'การดำเนินการ';

  @override
  String get bucketsNoOperations => 'ยังไม่มีการดำเนินการ';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  สำเร็จ $ok  ·  ไม่สำเร็จ $failed';
  }

  @override
  String get bucketsTwinDiffRunning => 'กำลังเทียบกับบักเก็ตคู่...';

  @override
  String get bucketsLocalDiffRunning => 'กำลังเทียบกับในเครื่อง...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (คู่เก่า)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return 'โฟลเดอร์ในเครื่องที่ส่งแล้ว <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => 'ไม่มีในคู่เก่า';

  @override
  String get bucketsMissingInBucket => 'ไม่มีในบักเก็ต';

  @override
  String get bucketsOnlyInLegacy => 'มีเฉพาะในคู่เก่า';

  @override
  String get bucketsOnlyInBucket => 'มีเฉพาะในบักเก็ต';

  @override
  String get bucketsSizeMismatch => 'ขนาดต่างกัน';

  @override
  String get bucketsUnmapped => 'ไม่มีคู่ (ไม่มีกฎ)';

  @override
  String get bucketsDerived => 'สร้างในบักเก็ต (ภาพย่อ)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => 'แก้ไขเฮดเดอร์ของโฟลเดอร์นี้';

  @override
  String get bucketsDiffs => 'ความแตกต่าง';

  @override
  String get bucketsTwinDiff => 'เทียบกับคู่เก่า';

  @override
  String get bucketsLocalDiff => 'เทียบกับโฟลเดอร์ในเครื่อง';

  @override
  String get bucketsIntro =>
      'บักเก็ตคือที่เก็บซึ่งตั้งชื่อตามเนื้อหา จะนับจำนวนเมื่อขอเท่านั้น (แค่แสดงรายการ ไม่ดาวน์โหลด)';

  @override
  String get bucketsBadgeLegacy => 'เก่า';

  @override
  String get bucketsBadgePrivate => 'ส่วนตัว';

  @override
  String get bucketsBadgeContent => 'เนื้อหา';

  @override
  String get bucketsNotCounted => 'ยังไม่ได้นับ';

  @override
  String bucketsObjectCount(int count) {
    return '$count ออบเจ็กต์';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return 'คู่: $twin';
  }

  @override
  String get bucketsCount => 'นับ';

  @override
  String get bucketsEmptyFolder => 'โฟลเดอร์นี้ว่าง';

  @override
  String get bucketsTruncated => 'รายการถูกตัด: เปิดโฟลเดอร์ที่เล็กลง';

  @override
  String bucketsSelectedCount(int count) {
    return 'เลือกแล้ว $count';
  }

  @override
  String get bucketsClearSelection => 'ล้างการเลือก';

  @override
  String get bucketsTakedownTooltip => 'ถอนออก (ลบจากคู่เก่าด้วย)';

  @override
  String get bucketsSize => 'ขนาด';

  @override
  String get bucketsContentType => 'ประเภท';

  @override
  String get bucketsModified => 'แก้ไขเมื่อ';

  @override
  String get bucketsNone => '(ไม่มี)';

  @override
  String get bucketsMutableOnPurpose =>
      'ตั้งใจให้เปลี่ยนแปลงได้: ไม่มีมาตรฐานที่ใช้';

  @override
  String bucketsHeaderOk(String kind) {
    return 'ตรงตามมาตรฐานแคช ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return 'มาตรฐาน: $expected';
  }

  @override
  String get bucketsLegacyTwin => 'คู่เก่า';

  @override
  String get bucketsAddressCopied => 'คัดลอกที่อยู่แล้ว';

  @override
  String get bucketsCopyAddress => 'คัดลอกที่อยู่';

  @override
  String get bucketsOpen => 'เปิด';

  @override
  String get bucketsPrivateNoAddress =>
      'บักเก็ตนี้เป็นส่วนตัว: ไม่มีที่อยู่สาธารณะ';

  @override
  String get kindCard => 'การ์ด';

  @override
  String get assetCodeMode => 'โหมดโค้ด';

  @override
  String get deliveryPoolNeverRan => 'ไม่เคยรัน';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (ทดลองรัน)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · $total ภาพ ใช้ได้ $valid มีแท็ก $tagged ไม่สำเร็จ $failed';
  }

  @override
  String get reportErrEmpty => 'โปรดเขียนข้อความก่อน';

  @override
  String get reportErrTooLarge =>
      'ไฟล์แนบใหญ่เกินไป เอาออกหนึ่งไฟล์แล้วลองใหม่';

  @override
  String deliverySavedLive(Object time) {
    return 'บันทึกและใช้งานแล้ว ($time): กำลังรีเฟรชจำนวน';
  }

  @override
  String get deliveryReindexTitle => 'อ่านข้อมูลเมตาอีกครั้ง';

  @override
  String get deliveryReindexBody =>
      'สำหรับภาพที่ EXIF เปลี่ยนในบักเก็ต พิมพ์ชื่อไฟล์คั่นด้วยจุลภาค (เช่น 12.jpg, 340.jpg) หรือเว้นว่างเพื่ออ่าน Generic ทั้งหมด (~1500 ไฟล์ ใช้เวลาสองสามนาที)';

  @override
  String get deliveryReindexNames => 'ชื่อไฟล์';

  @override
  String get deliveryReindexAction => 'อ่าน';

  @override
  String deliveryReindexed(Object count) {
    return 'อ่านใหม่ $count ภาพ และรีเฟรชรายการแล้ว';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return 'อ่านใหม่ $count ภาพ ไม่พบ $missing และรีเฟรชรายการแล้ว';
  }

  @override
  String get deliveryDryRunStarted => 'เริ่มทดลองรันแล้ว: สร้างเฉพาะรายงาน';

  @override
  String get deliveryNormalizeStarted => 'เริ่มปรับให้เป็นมาตรฐานแล้ว';

  @override
  String get deliveryCancelRequested => 'ขอยกเลิกแล้ว';

  @override
  String get deliveryNeverSaved => 'ไม่เคยบันทึก';

  @override
  String get deliveryPoolJigsaw => 'คลัง Jigsaw';

  @override
  String get deliveryPoolCards => 'การ์ด';

  @override
  String get deliveryPoolEvents => 'กิจกรรม';

  @override
  String get deliveryEvent => 'กิจกรรม';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return 'คลัง $pool: $total ภาพ มีแท็ก $tagged ไม่มีแท็ก $untagged';
  }

  @override
  String get deliverySaveBeforeSwitch => 'บันทึกการเปลี่ยนแปลงก่อนสลับคลัง';

  @override
  String get deliveryReindexTooltip =>
      'อ่านข้อมูลเมตาอีกครั้ง (ถ้า EXIF เปลี่ยน)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return 'กฎล่าสุด: $time  ·  ให้บริการตามค่าเริ่มต้น: $served / $total';
  }

  @override
  String get deliveryIntro =>
      'สวิตช์ปิด = ภาพที่มีค่านั้นจะออกจากรายการ การบันทึกมีผลทันทีและตอนนี้กรองทุกคอลเลกชัน / สำรับ รายการที่กฎพลาดปิดได้ด้วยรายการบล็อก';

  @override
  String get deliveryNormalizeTitle => 'ปรับมาตรฐาน: สร้างแท็กที่ขาด';

  @override
  String get deliveryDryRun => 'ทดลองรัน';

  @override
  String get deliveryNormalizeNoStatus =>
      'ดูสถานะไม่ได้: เซิร์ฟเวอร์ไม่ตอบ /api/normalize/status';

  @override
  String deliveryIndex(Object index) {
    return 'ดัชนี: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return 'รันล่าสุด: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => 'ทุกแอป (ส่วนกลาง)';

  @override
  String deliveryBlockTitle(Object scope) {
    return 'บล็อก · $scope';
  }

  @override
  String get deliveryOpenList => 'เปิดรายการ';

  @override
  String get deliveryBlockIntro =>
      'การบล็อกส่วนกลางมีผลกับทุกแอป เลือกแอปเพื่อบล็อกเฉพาะแอปนั้น ใช้หลังจากกฎ';

  @override
  String get deliveryBlockEmpty => 'ไม่มีอะไรให้บล็อกในคลังนี้ (บักเก็ตว่าง)';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return '$count รายการ · มีแท็ก $tagged/$count';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return '$count รายการ · มีแท็ก $tagged/$count · บล็อกทั้งหมด';
  }

  @override
  String get deliveryAppsHint => 'แอป: แตะเพื่อแก้ไขกฎของแอปนั้น';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return 'ค่าเริ่มต้น  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      'กฎเริ่มต้น: เวอร์ชันเก่าที่ไม่ส่ง ?app= และแอปที่ไม่มีกฎของตัวเอง';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return 'กฎเฉพาะของ $app';
  }

  @override
  String get deliveryCustomRuleOn => 'ปิดเพื่อกลับไปใช้ค่าเริ่มต้น';

  @override
  String get deliveryCustomRuleOff =>
      'ปิด: ใช้กฎเริ่มต้น เมื่อเปิดจะเริ่มจากสำเนาของกฎเริ่มต้น';

  @override
  String get deliveryScopeTitle => 'เฉพาะคอลเลกชันที่เลือก';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return '$selected/$total คอลเลกชัน: ที่เผยแพร่ใหม่จะไม่มาถึงแอปนี้';
  }

  @override
  String get deliveryScopeOff =>
      'ปิด: ทุกคอลเลกชันที่เผยแพร่ใหม่จะมาถึงแอปนี้ด้วย';

  @override
  String get deliveryScopeNone =>
      'ไม่ได้เลือก: รายการว่างจะไม่ถูกบันทึก กฎจะกลับเป็น \"ทั้งหมด\"';

  @override
  String get deliveryRulesEnabled => 'เปิดใช้กฎ';

  @override
  String get deliveryRulesEnabledHint => 'ปิด = ชุดกฎนี้ไม่กรองอะไรเลย';

  @override
  String get deliveryServeUntagged => 'ให้บริการภาพที่ไม่มีแท็ก';

  @override
  String deliveryUntaggedCount(Object count) {
    return '$count ภาพไม่มีข้อมูลเมตา';
  }

  @override
  String get deliveryQuick => 'ด่วน:';

  @override
  String deliveryOffCount(Object count) {
    return 'ปิด $count';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · $count ค่า';
  }

  @override
  String get deliveryUnsaved => 'มีการเปลี่ยนแปลงที่ยังไม่ได้บันทึก';

  @override
  String get deliveryInSync => 'เหมือนกับเซิร์ฟเวอร์';

  @override
  String get deliverySavePublish => 'บันทึกและเผยแพร่';

  @override
  String get notesTab => 'โน้ต';

  @override
  String get filterUnread => 'ยังไม่อ่าน';

  @override
  String get noNotices => 'ยังไม่มีโน้ต';

  @override
  String get noUnreadNotices => 'ไม่มีโน้ตที่ยังไม่อ่าน';

  @override
  String get markUnread => 'ทำเครื่องหมายว่ายังไม่อ่าน';

  @override
  String get deleteNoticeTitle => 'ลบโน้ตไหม';

  @override
  String get deleteNoticeBody => 'โน้ตนี้จะถูกลบถาวร';

  @override
  String get usersTitle => 'ผู้ใช้';

  @override
  String get usersManage => 'จัดการผู้ใช้';

  @override
  String get usersManageSubtitle => 'เพิ่มสมาชิก ให้คีย์ใหม่ ปิดคีย์';

  @override
  String get agbAccountTitle => 'บัญชีเซิร์ฟเวอร์';

  @override
  String signedInAs(Object name) {
    return 'ลงชื่อเข้าใช้เป็น $name';
  }

  @override
  String get roleAdmin => 'ผู้ดูแล';

  @override
  String get roleMember => 'สมาชิก';

  @override
  String get usersAddMember => 'เพิ่มสมาชิก';

  @override
  String get usersName => 'ชื่อ';

  @override
  String get usersProjectsRoot => 'โฟลเดอร์โปรเจกต์บนเซิร์ฟเวอร์';

  @override
  String get usersProjectsRootHint => 'แอปใหม่ของสมาชิกนี้จะสร้างในโฟลเดอร์นี้';

  @override
  String get usersCreate => 'สร้าง';

  @override
  String get usersNameRequired => 'ใส่ชื่อ';

  @override
  String usersKeyTitle(Object name) {
    return 'คีย์ของ $name';
  }

  @override
  String get usersKeyOnce =>
      'คีย์นี้จะแสดงเพียงครั้งเดียว คัดลอกตอนนี้แล้วส่งแบบส่วนตัว';

  @override
  String get usersCopyKey => 'คัดลอกคีย์';

  @override
  String get usersKeyCopied => 'คัดลอกแล้ว';

  @override
  String get usersScanToPair =>
      'บนโทรศัพท์ของสมาชิก: การตั้งค่า > สแกนคิวอาร์เพื่อจับคู่';

  @override
  String usersAppCount(int count) {
    return 'แอป: $count';
  }

  @override
  String get usersInactive => 'ไม่ใช้งาน';

  @override
  String get usersDeactivate => 'ปิดใช้งาน';

  @override
  String usersDeactivateTitle(Object name) {
    return 'ปิดใช้งาน $name ไหม';
  }

  @override
  String get usersDeactivateBody =>
      'คีย์จะใช้ไม่ได้ทันที แอปของสมาชิกยังอยู่บนเซิร์ฟเวอร์';

  @override
  String get usersRotateKey => 'คีย์ใหม่';

  @override
  String usersRotateTitle(Object name) {
    return 'ให้คีย์ใหม่กับ $name ไหม';
  }

  @override
  String get usersRotateBody => 'คีย์ปัจจุบันจะใช้ไม่ได้ทันที';

  @override
  String get usersEmpty => 'ยังไม่มีผู้ใช้';

  @override
  String buildStartedBy(Object name) {
    return 'เริ่มโดย $name';
  }

  @override
  String get storePlay => 'Play';

  @override
  String get storeAppStore => 'App Store';

  @override
  String storeLineVersion(Object version, Object track) {
    return '$version ($track)';
  }

  @override
  String get storeNotOnStore => 'ยังไม่อยู่บนสโตร์';

  @override
  String get storeNotChecked => 'ยังไม่ได้ตรวจ';

  @override
  String get trackProduction => 'เวอร์ชันจริง';

  @override
  String get trackLive => 'เผยแพร่อยู่';

  @override
  String get trackApproved => 'อนุมัติแล้ว พร้อมเผยแพร่';

  @override
  String get storeNotReleasedYet => 'ยังไม่เผยแพร่';

  @override
  String get trackReview => 'อยู่ระหว่างตรวจสอบ';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => 'กำลังเตรียม';

  @override
  String get storeRefreshStatus => 'รีเฟรชสถานะสโตร์';

  @override
  String storeLastChecked(Object time) {
    return 'ตรวจล่าสุด $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return 'การตรวจล่าสุดไม่สำเร็จ: $error';
  }

  @override
  String get storeShowDetails => 'แสดงรายละเอียดสโตร์';

  @override
  String get storeHideDetails => 'ซ่อนรายละเอียดสโตร์';

  @override
  String get storeNoBuildAttached => 'ไม่มีบิลด์แนบอยู่';

  @override
  String storeActionFailed(Object error) {
    return 'ไม่สำเร็จ: $error';
  }

  @override
  String get promoteToProduction => 'เลื่อนเป็นเวอร์ชันจริง';

  @override
  String get promoteChooseSource => 'จะเลื่อนแทร็กไหนเป็นเวอร์ชันจริง';

  @override
  String promoteBody(Object version, Object track) {
    return 'เวอร์ชัน $version จาก $track จะเป็นเวอร์ชันจริงสำหรับผู้ใช้ทุกคน โดยไม่บิลด์ใหม่';
  }

  @override
  String get promoteNoSource => 'ไม่มีแทร็กไหนที่มีรุ่นใช้งานอยู่ให้เลื่อน';

  @override
  String get promoteConfirm => 'เลื่อน';

  @override
  String promoteDone(Object version, Object track) {
    return 'เวอร์ชัน $version อยู่ที่ $track แล้ว';
  }

  @override
  String get submitForReview => 'ส่งตรวจสอบ';

  @override
  String get submitReviewTitle => 'ส่งให้ App Review ไหม';

  @override
  String submitReviewBody(Object version) {
    return 'เวอร์ชัน $version จะถูกส่งให้ Apple ตรวจสอบ เมื่ออนุมัติแล้วอาจเผยแพร่ให้ผู้ใช้ App Store ทุกคน เรียกคืนจากแอปนี้ไม่ได้';
  }

  @override
  String get submitReviewConfirm => 'ใช่ ส่งเลย';

  @override
  String submitReviewDone(Object version) {
    return 'ส่งเวอร์ชัน $version ให้ตรวจสอบแล้ว';
  }

  @override
  String get tryDemo => 'ลองเดโม';

  @override
  String get tryDemoSubtitle =>
      'สำรวจทุกหน้าจอด้วยข้อมูลตัวอย่าง ไม่ต้องมีเซิร์ฟเวอร์';

  @override
  String get demoBanner => 'เดโม: ข้อมูลตัวอย่าง การทำงานเป็นการจำลอง';

  @override
  String get exitDemo => 'ออกจากเดโม';

  @override
  String get signInWithApple => 'ลงชื่อเข้าใช้ด้วย Apple';

  @override
  String get continueWithoutAccount => 'ดำเนินการต่อโดยไม่ใช้บัญชี';

  @override
  String get continueWithoutAccountHint =>
      'ทุกอย่างใช้งานได้ รายการเซิร์ฟเวอร์จะอยู่บนอุปกรณ์นี้ และลงชื่อเข้าใช้ภายหลังได้ในการตั้งค่า';

  @override
  String get appleAccount => 'บัญชี Apple';

  @override
  String get appleAccountHint =>
      'เก็บรายการเซิร์ฟเวอร์ไว้ใน Apple ID ของคุณ เพื่อให้อุปกรณ์ใหม่พบเซิร์ฟเวอร์อีกครั้ง';

  @override
  String get deleteAccount => 'ลบบัญชี';

  @override
  String get deleteAccountTitle => 'ลบบัญชีของคุณไหม';

  @override
  String get deleteAccountBody =>
      'รายการเซิร์ฟเวอร์ที่บันทึกไว้จะถูกลบจากเซิร์ฟเวอร์ของเรา และยกเลิกการลงชื่อเข้าใช้ด้วย Apple สำหรับ AGB เซิร์ฟเวอร์ AGB และโปรเจกต์ของคุณจะไม่ถูกแตะต้อง';

  @override
  String get accountDeleted => 'ลบบัญชีแล้ว';

  @override
  String get storeNotAvailable => 'สโตร์ไม่พร้อมใช้งาน';

  @override
  String get storesTitle => 'สโตร์';

  @override
  String get storesHint =>
      'AGB จะบิลด์และอัปโหลดเฉพาะสโตร์ที่เปิดไว้ ปิด = ปฏิเสธ ไม่ว่าใครจะขอ';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => 'โหลดรายการแอปไม่สำเร็จ';

  @override
  String get savedServersUnavailable =>
      'อ่านเซิร์ฟเวอร์ที่บันทึกไว้ไม่ได้ ใส่ที่อยู่เองหรือลองใหม่ภายหลัง';

  @override
  String get uploadToBothStores => 'อัปโหลดไปยัง Google Play และ App Store';

  @override
  String get uploadToAppStore => 'อัปโหลดไปยัง TestFlight / App Store';

  @override
  String get deployToBothStoresBody =>
      'แอปจะเผยแพร่เป็นเวอร์ชันจริงทันทีทั้งบน Google Play และ App Store';

  @override
  String get deployStatusUnreachable => 'เซิร์ฟเวอร์ไม่ตอบ กำลังลองต่อ...';

  @override
  String get buildStarted => 'เริ่มบิลด์แล้ว';

  @override
  String get serverResetDone => 'รีสตาร์ตเซิร์ฟเวอร์แล้ว';

  @override
  String get phaseQueued => 'อยู่ในคิว';

  @override
  String get phaseWaiting => 'กำลังรอ';

  @override
  String get phasePreparing => 'กำลังเตรียม';

  @override
  String get phaseBuilding => 'กำลังบิลด์';

  @override
  String get phaseUploading => 'กำลังอัปโหลด';

  @override
  String get phaseFixing => 'กำลังแก้ไข';

  @override
  String get appleAppId => 'รหัสแอปของ Apple';

  @override
  String get agentDefault => 'เอเจนต์เริ่มต้น';

  @override
  String get priorityUrgent => 'ด่วน';

  @override
  String get priorityHigh => 'สูง';

  @override
  String get priorityNormal => 'ปกติ';

  @override
  String get priorityLow => 'ต่ำ';

  @override
  String get levelError => 'ข้อผิดพลาด';

  @override
  String get levelWarning => 'คำเตือน';

  @override
  String get levelSuccess => 'สำเร็จ';

  @override
  String get levelInfo => 'ข้อมูล';

  @override
  String get unknownApp => 'แอปที่ไม่รู้จัก';

  @override
  String get updateRepoNotFound => 'ไม่พบโฟลเดอร์โปรเจกต์';

  @override
  String get updateAlreadyCurrent => 'เป็นเวอร์ชันล่าสุดแล้ว';

  @override
  String get openAppStoreConnect => 'เปิด App Store Connect';

  @override
  String get openGooglePlay => 'เปิด Google Play';

  @override
  String get themeNavy => 'กรมท่า';

  @override
  String get themeLight => 'สว่าง';

  @override
  String get themePink => 'ชมพู';
}
