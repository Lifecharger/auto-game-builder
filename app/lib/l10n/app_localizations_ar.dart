// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get about => 'حول';

  @override
  String get aboutApp => 'التطبيق';

  @override
  String actionTriggered(Object action) {
    return 'تم تشغيل $action';
  }

  @override
  String get add => 'إضافة';

  @override
  String agentLabelWith(Object agent) {
    return 'الوكيل: $agent';
  }

  @override
  String get agentLocal => 'محلي';

  @override
  String get agentNone => 'لا شيء';

  @override
  String get agentRunsOnServer =>
      'يعمل الوكيل على الخادم مع إمكانية الوصول إلى المشروع';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return 'تم تشغيل $agent على \"$title\"';
  }

  @override
  String get aiAgent => 'وكيل الذكاء الاصطناعي';

  @override
  String get aiAgentUpdated => 'تم تحديث وكيل الذكاء الاصطناعي';

  @override
  String get aiResponse => 'رد الذكاء الاصطناعي';

  @override
  String get allApps => 'كل التطبيقات';

  @override
  String get allAppsCompletedOrPostponed => 'كل التطبيقات مكتملة أو مؤجلة';

  @override
  String get allAppsHaveAutomations => 'لكل التطبيقات أتمتة بالفعل';

  @override
  String get allAppsHint => 'كل التطبيقات';

  @override
  String get allPendingBlocked => 'كل العناصر المعلقة محظورة بسبب تبعيات';

  @override
  String get apiConnection => 'اتصال API';

  @override
  String get apiUrlSaved => 'تم حفظ عنوان API';

  @override
  String get appCreated => 'تم إنشاء التطبيق!';

  @override
  String get appDetail => 'تفاصيل التطبيق';

  @override
  String get appFallback => 'التطبيق';

  @override
  String get appNameHint => 'اسم التطبيق (مثل My Game)';

  @override
  String get appStatusBuilding => 'قيد البناء';

  @override
  String get appStatusDeploying => 'قيد النشر';

  @override
  String get appStatusError => 'خطأ';

  @override
  String get appStatusFixing => 'قيد الإصلاح';

  @override
  String get appStatusIdle => 'خامل';

  @override
  String get appStatusPublished => 'منشور';

  @override
  String get appStatusQueued => 'في قائمة الانتظار';

  @override
  String get appStatusUploading => 'قيد الرفع';

  @override
  String get appStatusWorking => 'يعمل';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc =>
      'تطبيق للجوال أو سطح المكتب مع النشر على Google Play';

  @override
  String get appTypeGodotDesc =>
      'مشروع لعبة مع منصات تصدير (Windows وAndroid والويب)';

  @override
  String get appTypePhaserDesc =>
      'لعبة Phaser 3 + TypeScript مغلفة كملف AAB لنظام Android عبر Capacitor';

  @override
  String get appTypePythonDesc =>
      'مشروع Python مع تشغيل النصوص البرمجية وإدارة pip';

  @override
  String get appTypeWebDesc => 'تطبيق ويب مع النشر على استضافة ثابتة';

  @override
  String get apps => 'التطبيقات';

  @override
  String get archivedLabel => 'مؤرشف';

  @override
  String get artAndAssets => 'الرسوم والموارد';

  @override
  String get artBible => 'دليل الرسوم';

  @override
  String get artBibleCardSubtitle => 'وثيقة الهوية البصرية الأساسية';

  @override
  String get artBibleHint =>
      'بيان الهوية، لوحة الألوان (hex)، الخطوط، الممنوعات، المواصفات التقنية...';

  @override
  String get artBibleSaved => 'تم حفظ دليل الرسوم';

  @override
  String get artBibleShort => 'دليل الرسوم';

  @override
  String get artBibleSubtitle =>
      'أساس الهوية البصرية: الألوان والخطوط والأنماط الممنوعة. ترجع إليه كل مهمة موارد.';

  @override
  String get artBibleTaskCreated => 'تم إنشاء مهمة دليل الرسوم';

  @override
  String artBibleTitle(Object app) {
    return 'دليل الرسوم - $app';
  }

  @override
  String get askAQuestionHint => 'اطرح سؤالاً...';

  @override
  String get askAgent => 'اسأل الوكيل';

  @override
  String get askAnythingAboutYourApps => 'اسأل أي شيء عن تطبيقاتك';

  @override
  String get assetAudit => 'فحص الموارد';

  @override
  String get assetAuditSubtitle => 'مراجع مكسورة، ملفات يتيمة، بدائل مؤقتة';

  @override
  String get assetAuditTaskCreated => 'تم إنشاء مهمة فحص الموارد';

  @override
  String get assetSpecTaskCreated => 'تم إنشاء مهمة مواصفات الموارد';

  @override
  String get assetSpecs => 'مواصفات الموارد';

  @override
  String get assetSpecsSubtitle => 'أوامر لكل مورد من الدليل';

  @override
  String get attachments => 'المرفقات';

  @override
  String attachmentsCount(Object count) {
    return 'المرفقات ($count)';
  }

  @override
  String get automationCreated => 'تم إنشاء الأتمتة';

  @override
  String get automationStateStarted => 'بدأ';

  @override
  String get automationStateStopped => 'توقف';

  @override
  String automationToggled(Object app, Object state) {
    return '$app: $state';
  }

  @override
  String get automationUpdated => 'تم تحديث الأتمتة';

  @override
  String get back => 'رجوع';

  @override
  String get backend => 'الخلفية';

  @override
  String get balanceCheck => 'فحص التوازن';

  @override
  String get balanceCheckSubtitle => 'الاقتصاد والتقدم والمكافآت';

  @override
  String get balanceCheckTaskCreated => 'تم إنشاء مهمة فحص التوازن';

  @override
  String batchRunError(Object error) {
    return 'خطأ أثناء التشغيل المجمّع: $error';
  }

  @override
  String blockedByList(Object ids) {
    return 'محظور بسبب $ids';
  }

  @override
  String blockedByTask(Object id) {
    return 'محظور بسبب #$id';
  }

  @override
  String blockedCountLabel(Object count) {
    return 'محظور: $count';
  }

  @override
  String blockerNotInList(Object id) {
    return 'المهمة #$id ليست في القائمة الحالية (مؤرشفة أو محذوفة)';
  }

  @override
  String get brainstormAndCreate => 'ابتكار وإنشاء';

  @override
  String get brainstormConceptHint =>
      'فكرة أولية (مثل \"لعبة خمول عن مستعمرة نمل\" أو \"أحجية بالجاذبية\")';

  @override
  String get brainstormCreated => 'تم إنشاء المشروع مع مهمة عصف ذهني!';

  @override
  String get brainstormDesc =>
      'ينشئ مشروعًا جديدًا مع مهمة عصف ذهني. عند تشغيلها يكتب الذكاء الاصطناعي وثيقة GDD كاملة والمهام الأولى.';

  @override
  String get brainstormNameHint =>
      'اسم المشروع (اختياري، ويمكن للذكاء الاصطناعي اقتراحه)';

  @override
  String get brainstormNewGame => 'ابتكار لعبة جديدة';

  @override
  String get build => 'بناء';

  @override
  String get buildAndDeploy => 'بناء ونشر';

  @override
  String get buildCancelled => 'تم إلغاء البناء';

  @override
  String get buildFailedLabel => 'فشل البناء';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => 'نوع البناء';

  @override
  String get builds => 'عمليات البناء';

  @override
  String builtCount(Object count) {
    return 'تم بناؤها ($count)';
  }

  @override
  String get buyMeACoffee => 'ادعمني بقهوة';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return 'ادعمني بقهوة  $price';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get cannotReachServer => 'تعذر الوصول إلى الخادم';

  @override
  String cannotReachServerWith(Object error) {
    return 'تعذر الوصول إلى الخادم: $error';
  }

  @override
  String get cannotSaveEmptyArtBible => 'لا يمكن حفظ دليل رسوم فارغ';

  @override
  String get cannotSaveEmptyClaudeMd => 'لا يمكن حفظ ملف CLAUDE.md فارغ';

  @override
  String get cannotSaveEmptyDesignDoc => 'لا يمكن حفظ وثيقة تصميم فارغة';

  @override
  String get catBugsCrashes => 'الأخطاء والأعطال';

  @override
  String get catCodeStyle => 'أسلوب الكود';

  @override
  String get catDeadCode => 'كود غير مستخدم';

  @override
  String get catErrorHandling => 'معالجة الأخطاء';

  @override
  String get catMemory => 'الذاكرة';

  @override
  String get categoryAccessibility => 'سهولة الوصول';

  @override
  String get categoryBug => 'خطأ';

  @override
  String get categoryFeatures => 'الميزات';

  @override
  String get categoryMonetization => 'تحقيق الدخل';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get categoryGameRequest => 'طلب لعبة';

  @override
  String get filterGameRequests => 'الألعاب';

  @override
  String get gameRequestsEmpty => 'لا توجد طلبات ألعاب بعد';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب',
      many: '$count طلبًا',
      few: '$count طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => 'ما كتبه اللاعبون';

  @override
  String get categoryPerformance => 'الأداء';

  @override
  String get categorySecurity => 'الأمان';

  @override
  String get categorySuggestion => 'اقتراح';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return 'عدد الأحرف: $count';
  }

  @override
  String get chatHistory => 'سجل المحادثات';

  @override
  String get chatLogs => 'البلاغات';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return 'الرسائل: $count • $date';
  }

  @override
  String get checkBugsCrashes => 'الأخطاء والأعطال';

  @override
  String get checkCodeStyle => 'أسلوب الكود';

  @override
  String get checkDeadCode => 'كود غير مستخدم';

  @override
  String get checkErrorHandling => 'معالجة الأخطاء';

  @override
  String get checkMemoryLeaks => 'تسربات الذاكرة';

  @override
  String get checkPerformanceIssues => 'مشكلات الأداء';

  @override
  String get checkSecurityVulnerabilities => 'ثغرات أمنية';

  @override
  String get checksToRun => 'الفحوص المطلوبة:';

  @override
  String get claudeMdHint => 'أعراف المشروع، أوامر البناء، القواعد...';

  @override
  String get claudeMdSaved => 'تم حفظ CLAUDE.md';

  @override
  String get claudeMdSubtitle =>
      'تعليمات المشروع لوكلاء الذكاء الاصطناعي العاملين على هذا التطبيق.';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => 'مسح';

  @override
  String get clearFilters => 'مسح عوامل التصفية';

  @override
  String get clearMessages => 'مسح الرسائل';

  @override
  String clearMessagesConfirm(Object count) {
    return 'هل تريد حذف كل رسائل هذه المحادثة ($count)؟';
  }

  @override
  String get close => 'إغلاق';

  @override
  String get codeCheck => 'فحص الكود';

  @override
  String get codeCheckBody =>
      'سيتم إنشاء مهمة ليراجع وكيل الذكاء الاصطناعي الكود ويسجل ما يجده كمشكلات.';

  @override
  String get codeCheckRequested => 'تم طلب فحص الكود';

  @override
  String get codeCheckResults => 'نتائج فحص الكود';

  @override
  String get codeReview => 'مراجعة الكود';

  @override
  String get codeReviewSubtitle => 'الأخطاء والأعطال وجودة الكود';

  @override
  String get complete => 'إكمال';

  @override
  String completedCount(Object count) {
    return 'مكتملة ($count)';
  }

  @override
  String get connectToYourServer => 'اتصل بخادمك';

  @override
  String get connectYourPhone => 'اربط هاتفك';

  @override
  String get connectedSuccessfully => 'تم الاتصال بنجاح';

  @override
  String connectedTo(Object server) {
    return 'متصل بـ $server';
  }

  @override
  String get connecting => 'جارٍ الاتصال...';

  @override
  String get connectionFailed => 'فشل الاتصال';

  @override
  String get connectionSuccessful => 'نجح الاتصال!';

  @override
  String get connectionTimedOut => 'انتهت مهلة الاتصال';

  @override
  String get consistencyCheck => 'فحص الاتساق';

  @override
  String get consistencyCheckSubtitle => 'اختلاف بين GDD والكود والبيانات';

  @override
  String get consistencyCheckTaskCreated => 'تم إنشاء مهمة فحص الاتساق';

  @override
  String get console => 'وحدة التحكم';

  @override
  String get contentAudit => 'فحص المحتوى';

  @override
  String get contentAuditSubtitle => 'المراحل والشخصيات والعناصر والنصوص';

  @override
  String get contentAuditTaskCreated => 'تم إنشاء مهمة فحص المحتوى';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get control => 'التحكم';

  @override
  String get copiedToClipboard => 'تم النسخ إلى الحافظة';

  @override
  String copiedToClipboardNamed(Object label) {
    return 'تم نسخ $label إلى الحافظة';
  }

  @override
  String get copy => 'نسخ';

  @override
  String get copyAiResponse => 'نسخ رد الذكاء الاصطناعي';

  @override
  String get copyDescription => 'نسخ الوصف';

  @override
  String get copyTitle => 'نسخ العنوان';

  @override
  String get copyUrl => 'نسخ الرابط';

  @override
  String get couldNotDownloadPdf => 'تعذر تنزيل ملف PDF';

  @override
  String get couldNotLoadBuildTargets => 'تعذر تحميل أنواع البناء';

  @override
  String get couldNotLoadDirectives => 'تعذر تحميل التوجيهات';

  @override
  String get couldNotOpenLink => 'تعذر فتح الرابط';

  @override
  String couldNotOpenPdf(Object error) {
    return 'تعذر فتح ملف PDF: $error';
  }

  @override
  String get couldNotOpenPicker => 'تعذر فتح نافذة الاختيار.';

  @override
  String get create => 'إنشاء';

  @override
  String get createApp => 'إنشاء تطبيق';

  @override
  String get createFirstApp => 'أنشئ أول تطبيق لك للبدء';

  @override
  String get createIssue => 'إنشاء مشكلة';

  @override
  String createdAgo(Object time) {
    return 'أُنشئ $time';
  }

  @override
  String get creating => 'جارٍ الإنشاء...';

  @override
  String criticalCount(Object count) {
    return 'حرجة: $count';
  }

  @override
  String get customAutomationPromptHint => 'أمر أتمتة مخصص...';

  @override
  String get customPrompt => 'أمر مخصص';

  @override
  String get dashboard => 'لوحة المعلومات';

  @override
  String get delete => 'حذف';

  @override
  String get deleteAutomation => 'حذف الأتمتة';

  @override
  String deleteAutomationConfirm(Object app) {
    return 'هل تريد إزالة أتمتة $app؟';
  }

  @override
  String get deleteChat => 'حذف المحادثة';

  @override
  String get deleteChatConfirm => 'هل تريد حذف هذه المحادثة؟';

  @override
  String deleteConfirmTitled(Object title) {
    return 'هل تريد حذف \"$title\"؟\nلا يمكن التراجع عن ذلك.';
  }

  @override
  String get deleteFailed => 'فشل الحذف';

  @override
  String get deleteReportBody => 'سيُحذف البلاغ ولقطات الشاشة نهائيًا.';

  @override
  String get deleteReportTitle => 'هل تريد حذف البلاغ؟';

  @override
  String get deleted => 'تم الحذف';

  @override
  String get dependsOn => 'يعتمد على';

  @override
  String get deploy => 'نشر';

  @override
  String get deployToProduction => 'النشر في الإنتاج';

  @override
  String get deployToProductionBody =>
      'سيتم بناء التطبيق ونشره لجميع المستخدمين على Google Play.\n\nتأكد من تجربته أولاً على internal/beta.';

  @override
  String get deployToProductionTitle => 'هل تريد النشر في الإنتاج؟';

  @override
  String get descriptionHint => 'الوصف...';

  @override
  String get designDoc => 'وثيقة التصميم';

  @override
  String get designDocHint => 'صف رؤية التطبيق وميزاته وأهدافه...';

  @override
  String get designDocSaved => 'تم حفظ وثيقة التصميم';

  @override
  String get designDocShort => 'وثيقة التصميم';

  @override
  String get designDocSubtitle =>
      'سيستخدمها الذكاء الاصطناعي كسياق لكل العمل على هذا التطبيق.';

  @override
  String designDocTitle(Object app) {
    return 'وثيقة التصميم - $app';
  }

  @override
  String get designDocument => 'وثيقة التصميم';

  @override
  String get designReview => 'مراجعة التصميم';

  @override
  String get designReviewSubtitle => 'فحص GDD وآليات اللعب وتجربة المستخدم';

  @override
  String get designReviewTaskCreated => 'تم إنشاء مهمة مراجعة التصميم';

  @override
  String get details => 'التفاصيل';

  @override
  String get detectingServer => 'جارٍ البحث عن الخادم...';

  @override
  String get developer => 'المطور';

  @override
  String get directServerUrlLan => 'عنوان الخادم المباشر (LAN)';

  @override
  String get directiveHistory => 'سجل التوجيهات';

  @override
  String get dismiss => 'تجاهل';

  @override
  String get display => 'العرض';

  @override
  String get doIt => 'نفّذ';

  @override
  String get done => 'تم';

  @override
  String doneOfTotal(Object done, Object total) {
    return 'تم $done / $total';
  }

  @override
  String durationLabelWith(Object seconds) {
    return 'المدة: $seconds ث';
  }

  @override
  String get edit => 'تعديل';

  @override
  String editNamed(Object label) {
    return 'تعديل $label';
  }

  @override
  String editTitleNamed(Object app) {
    return 'تعديل: $app';
  }

  @override
  String get editWorkerUrl => 'تعديل عنوان Worker';

  @override
  String get engine => 'المحرك';

  @override
  String engineChanged(Object previous, Object current) {
    return 'تغيّر المحرك: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return 'تم تأكيد المحرك: $engine';
  }

  @override
  String get engineDetectionFailed => 'فشل اكتشاف المحرك';

  @override
  String get enhance => 'تحسين';

  @override
  String get enhanceConfirmBody =>
      'سيعيد الذكاء الاصطناعي كتابة الوثيقة. لا يمكن التراجع عن ذلك.';

  @override
  String enhanceConfirmTitle(Object label) {
    return 'هل تريد تحسين $label؟';
  }

  @override
  String enhanceError(Object label, Object error) {
    return 'خطأ في تحسين $label: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return 'بدأ تحسين $label على الخادم...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return 'تم تحسين $label بنجاح';
  }

  @override
  String get enhancementFailed => 'فشل التحسين';

  @override
  String get enterConceptOrName => 'أدخل فكرة أو اسم مشروع';

  @override
  String get enterServerUrlDesc => 'أدخل عنوان خادم Auto Game Builder الخاص بك';

  @override
  String get enterUrlInPhoneApp =>
      'أدخل هذا العنوان في تطبيق الهاتف للاتصال عن بُعد';

  @override
  String get enterValidUrl =>
      'أدخل عنوانًا صالحًا (مثل http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc => 'أدخل عنوان Worker للاتصال عن بُعد';

  @override
  String errorWithMessage(Object error) {
    return 'خطأ: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return 'كل $minutes د';
  }

  @override
  String exitLabelWith(Object code) {
    return 'رمز الخروج: $code';
  }

  @override
  String get expandFoldersOrCreate =>
      'افتح المجلدات أدناه أو أنشئ تطبيقًا جديدًا';

  @override
  String get failed => 'فشل';

  @override
  String failedCountLabel(Object count) {
    return 'فاشلة: $count';
  }

  @override
  String get failedToBrainstorm => 'فشل العصف الذهني';

  @override
  String get failedToCreateApp => 'فشل إنشاء التطبيق';

  @override
  String get failedToCreateItem => 'فشل إنشاء العنصر';

  @override
  String get failedToCreateTestTask => 'فشل إنشاء مهمة الاختبار';

  @override
  String get failedToDelete => 'فشل الحذف';

  @override
  String get failedToLoadApp => 'فشل تحميل التطبيق';

  @override
  String get failedToLoadAutomations => 'فشل تحميل الأتمتة';

  @override
  String get failedToLoadLogs => 'فشل تحميل السجلات';

  @override
  String get failedToLoadTasks => 'فشل تحميل المهام';

  @override
  String failedToLoadWithError(Object error) {
    return 'فشل التحميل: $error';
  }

  @override
  String get failedToRefreshApp => 'فشل تحديث التطبيق';

  @override
  String get failedToRequestCodeCheck => 'فشل طلب فحص الكود';

  @override
  String get failedToRequestIdeas => 'فشل طلب الأفكار';

  @override
  String get failedToReset => 'فشلت إعادة التشغيل';

  @override
  String get failedToRunTask => 'فشل تشغيل المهمة';

  @override
  String failedToSave(Object error) {
    return 'فشل الحفظ: $error';
  }

  @override
  String get failedToStartReupload => 'فشل بدء إعادة الرفع';

  @override
  String failedToStartServer(Object error) {
    return 'فشل تشغيل الخادم: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return 'فشل البدء: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return 'فشل تشغيل $action';
  }

  @override
  String get failedToTriggerRun => 'فشل بدء التشغيل';

  @override
  String get failedToUpdate => 'فشل التحديث';

  @override
  String get failedToUpdateAiAgent => 'فشل تحديث وكيل الذكاء الاصطناعي';

  @override
  String get failedToUpdateMcp => 'فشل تحديث MCP';

  @override
  String get favoritesOnly => 'المفضلة فقط';

  @override
  String get feedback => 'الملاحظات';

  @override
  String fileTooLarge(Object max, Object files) {
    return 'كبير جدًا (الحد $max ميغابايت): $files';
  }

  @override
  String get filterAll => 'الكل';

  @override
  String get filterClosed => 'مغلقة';

  @override
  String get filterOpen => 'مفتوحة';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return 'تم $time';
  }

  @override
  String finishedFailedAgo(Object time) {
    return 'فشل $time';
  }

  @override
  String forceRefreshFailed(Object error) {
    return 'فشل التحديث الكامل: $error';
  }

  @override
  String get forceRefreshTooltip =>
      'تحديث كامل من الخادم (يمسح الذاكرة المحلية)';

  @override
  String get fullAutoMode => 'الوضع التلقائي الكامل';

  @override
  String get fullAutoModeOn =>
      'يقرأ الذكاء الاصطناعي المهام ويصلح ويبتكر أفكارًا جديدة ويكرر';

  @override
  String get generate => 'توليد';

  @override
  String get generateIdeas => 'توليد أفكار';

  @override
  String get generateIdeasHint => 'مثل \"أفكار لتحسين الواجهة\"';

  @override
  String get genre => 'النوع';

  @override
  String get genreAction => 'أكشن';

  @override
  String get genreAny => 'أي نوع';

  @override
  String get genreArcade => 'أركيد';

  @override
  String get genreCardGame => 'لعبة ورق';

  @override
  String get genreIdleClicker => 'Idle/Clicker';

  @override
  String get genrePuzzle => 'ألغاز';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => 'محاكاة';

  @override
  String get genreStrategy => 'استراتيجية';

  @override
  String get genreTowerDefense => 'دفاع الأبراج';

  @override
  String get getStarted => 'ابدأ';

  @override
  String get googleAccount => 'حساب Google';

  @override
  String get hide => 'إخفاء';

  @override
  String highCount(Object count) {
    return 'عالية: $count';
  }

  @override
  String get ideaGenerationRequested => 'تم طلب توليد الأفكار';

  @override
  String get installed => 'مثبّت';

  @override
  String get intervalMinLabel => 'الفاصل (د): ';

  @override
  String get invalidQrData => 'بيانات رمز QR غير صالحة';

  @override
  String get issueCreated => 'تم إنشاء المشكلة';

  @override
  String get issueTitleHint => 'عنوان المشكلة';

  @override
  String get issues => 'المشكلات';

  @override
  String get itemCreated => 'تم إنشاء العنصر';

  @override
  String get justNow => 'الآن';

  @override
  String get language => 'اللغة';

  @override
  String get later => 'لاحقًا';

  @override
  String get links => 'الروابط';

  @override
  String get loginTagline => 'أدر مشاريع ألعابك من أي مكان';

  @override
  String get logs => 'السجلات';

  @override
  String get maintenanceOnly => 'صيانة فقط';

  @override
  String get markAsCompleted => 'وضع علامة مكتمل';

  @override
  String get markComplete => 'وضع علامة مكتملة';

  @override
  String markCompleteConfirm(Object title) {
    return 'هل تريد وضع علامة مكتملة على \"$title\"؟';
  }

  @override
  String get markedAsCompleted => 'تم وضع علامة مكتملة';

  @override
  String maxMinutes(Object minutes) {
    return 'الحد $minutes د';
  }

  @override
  String get maxSessionMinLabel => 'أقصى جلسة (د): ';

  @override
  String get mcpConfiguredPerApp =>
      'يتم ضبط خوادم MCP لكل تطبيق في صفحة تفاصيله.';

  @override
  String get mcpServers => 'خوادم MCP';

  @override
  String mcpServersActive(Object count) {
    return 'خوادم MCP (النشطة: $count)';
  }

  @override
  String get mcpServersDesc =>
      'خوادم أدوات متاحة لكل تشغيلات الذكاء الاصطناعي في هذا التطبيق';

  @override
  String mediumCount(Object count) {
    return 'متوسطة: $count';
  }

  @override
  String get moveBackToActive => 'إعادة إلى النشطة';

  @override
  String get moveToCompletedFolder => 'نقل إلى مجلد المكتملة';

  @override
  String get nameIsRequired => 'الاسم مطلوب';

  @override
  String get needHelpSettingUp => 'هل تحتاج مساعدة في الإعداد؟';

  @override
  String get newApp => 'تطبيق جديد';

  @override
  String get newAutomation => 'أتمتة جديدة';

  @override
  String get newChat => 'محادثة جديدة';

  @override
  String get newItem => 'عنصر جديد';

  @override
  String get newPrompt => 'أمر جديد';

  @override
  String newReportsCount(Object count) {
    return 'بلاغات جديدة: $count';
  }

  @override
  String get nextRunIn => 'التشغيل التالي خلال';

  @override
  String get noApiKeyFound => 'لا يوجد مفتاح API: أعد تشغيل الخادم لإنشاء واحد';

  @override
  String get noAppsMatch => 'لا توجد تطبيقات مطابقة';

  @override
  String get noAppsYet => 'لا توجد تطبيقات بعد';

  @override
  String get noArtBibleYet =>
      'لا يوجد دليل رسوم بعد. اضغط على إضافة لتحديد الهوية البصرية: الألوان والخطوط والممنوعات.';

  @override
  String get noAutomationsMatchFilters => 'لا توجد أتمتة تطابق عوامل التصفية';

  @override
  String get noAutomationsYet => 'لا توجد أتمتة بعد';

  @override
  String noBuildTargetsFor(Object type) {
    return 'لا توجد أنواع بناء لمشاريع $type.';
  }

  @override
  String get noBuildsYet => 'لا توجد عمليات بناء بعد';

  @override
  String get noChatsYet => 'لا توجد محادثات بعد';

  @override
  String get noClaudeMdYet =>
      'لا يوجد CLAUDE.md بعد. اضغط على إضافة لكتابة تعليمات المشروع للذكاء الاصطناعي.';

  @override
  String get noDesignDocYet =>
      'لا توجد وثيقة تصميم بعد. اضغط على إضافة لوصف رؤية التطبيق.';

  @override
  String get noDirectivesYet => 'لم تُرسل أي توجيهات بعد.';

  @override
  String get noFavoritePrompts => 'لا توجد أوامر مفضلة بعد';

  @override
  String get noItemsFound => 'لم يتم العثور على عناصر';

  @override
  String get noLogsFound => 'لم يتم العثور على سجلات';

  @override
  String get noNewReports => 'لا توجد بلاغات جديدة';

  @override
  String get noOpenReports => 'لا توجد بلاغات مفتوحة';

  @override
  String get noOpenTasksToDependOn => 'لا توجد مهام مفتوحة للاعتماد عليها';

  @override
  String get noPendingItems => 'لا توجد عناصر معلقة للعمل عليها';

  @override
  String get noPromptHistory =>
      'لا يوجد سجل أوامر بعد.\nولّد أفكارًا لبناء السجل.';

  @override
  String get noReportsHere => 'لا توجد بلاغات هنا';

  @override
  String get noWorkerUrlDetected =>
      'لا يوجد عنوان Worker في settings.json.\nأعدّ Cloudflare Worker لتفعيل الوصول عن بُعد.';

  @override
  String get notAvailableShort => 'غير متاح';

  @override
  String get notConfigured => 'غير مضبوط';

  @override
  String get notConnected => 'غير متصل';

  @override
  String get notInstalled => 'غير مثبّت';

  @override
  String get notPaired => 'غير مقترن';

  @override
  String get notSet => '(غير محدد)';

  @override
  String get notYetUploaded => 'لم يُرفع بعد';

  @override
  String get onHold => 'قيد الانتظار';

  @override
  String get oneShotRunEndsIn => 'ينتهي التشغيل الواحد خلال';

  @override
  String oneTimeRunTriggered(Object app) {
    return '$app: بدأ تشغيل لمرة واحدة';
  }

  @override
  String openCountLabel(Object count) {
    return 'مفتوحة: $count';
  }

  @override
  String get openPdf => 'فتح PDF';

  @override
  String get openingPdf => 'جارٍ فتح PDF…';

  @override
  String get orSeparator => 'أو';

  @override
  String get output => 'المخرجات';

  @override
  String get packageName => 'اسم الحزمة';

  @override
  String get paired => 'مقترن';

  @override
  String get pairedSuccessfully => 'تم الاقتران بنجاح!';

  @override
  String get perfProfileTaskCreated => 'تم إنشاء مهمة تحليل الأداء';

  @override
  String get performanceProfile => 'تحليل الأداء';

  @override
  String get performanceProfileSubtitle =>
      'هبوط الإطارات والذاكرة ووقت التحميل';

  @override
  String get photo => 'صورة';

  @override
  String get postpone => 'تأجيل';

  @override
  String postponedCount(Object count) {
    return 'مؤجلة ($count)';
  }

  @override
  String get pressBackAgainToExit => 'اضغط رجوع مرة أخرى للخروج';

  @override
  String get previousChat => 'محادثة سابقة';

  @override
  String get priority => 'الأولوية';

  @override
  String processingTasks(Object done, Object total) {
    return 'معالجة $done من $total مهمة...';
  }

  @override
  String get projectPath => 'مسار المشروع';

  @override
  String get promptHistory => 'سجل الأوامر';

  @override
  String get promptHistoryTooltip => 'سجل الأوامر';

  @override
  String get publish => 'نشر';

  @override
  String get pullAndRebuild => 'سحب وإعادة البناء';

  @override
  String get pullFailed => 'فشل السحب';

  @override
  String get pullNow => 'اسحب الآن';

  @override
  String get pullOnly => 'سحب فقط';

  @override
  String purchaseFailed(Object error) {
    return 'فشل الشراء: $error';
  }

  @override
  String get putOnHoldForLater => 'إبقاء لوقت لاحق';

  @override
  String get pythonSectionDesc =>
      'شغّل النصوص البرمجية وأدر مشروع Python عبر الخادم.';

  @override
  String get quickIssue => 'مشكلة سريعة';

  @override
  String get rePairWithQr => 'إعادة الاقتران برمز QR';

  @override
  String get rebuild => 'إعادة البناء';

  @override
  String get rebuildBody => 'هل تريد بدء بناء جديد من الصفر؟';

  @override
  String get rebuildTitle => 'هل تريد إعادة البناء؟';

  @override
  String get recentBuilds => 'عمليات البناء الأخيرة';

  @override
  String get refresh => 'تحديث';

  @override
  String refreshFailedShowingCached(Object message) {
    return 'فشل التحديث: تُعرض آخر بيانات متزامنة. $message';
  }

  @override
  String get refreshedFromServer => 'تم التحديث من الخادم';

  @override
  String get reload => 'إعادة التحميل';

  @override
  String get reopen => 'إعادة الفتح';

  @override
  String get reportBugOrSuggestion => 'الإبلاغ عن خطأ / اقتراح';

  @override
  String get reportBugSubtitle => 'أخبرنا بما نصلحه أو نضيفه';

  @override
  String get shareUsageStats => 'مشاركة إحصاءات استخدام مجهولة';

  @override
  String get shareUsageStatsDesc =>
      'أعداد مجهولة للجلسات والشاشات المفتوحة. بلا أسماء مشاريع أو نصوص مهام أو مسارات.';

  @override
  String get reportConsent =>
      'أوافق على إرسال هذا البلاغ مع معلومات جهازي (الطراز ونظام التشغيل وإصدار التطبيق) إلى المطور للمساعدة في إصلاح المشكلات.';

  @override
  String get reportHint => 'ماذا حدث، أو ماذا تود أن ترى؟';

  @override
  String get reportSentThanks => 'شكرًا! تم إرسال بلاغك.';

  @override
  String get reset => 'إعادة تشغيل';

  @override
  String get resetServer => 'إعادة تشغيل الخادم';

  @override
  String get resetServerBody => 'سيُعاد تشغيل خادم الخلفية.';

  @override
  String resetServerRunningNote(Object count) {
    return 'ستُوقف الأتمتة العاملة أولاً ($count) حتى لا تبدأ من تلقاء نفسها.';
  }

  @override
  String get resumeActiveDevelopment => 'استئناف التطوير النشط';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get retryUpload => 'إعادة محاولة الرفع';

  @override
  String get reuploadStarted => 'بدأت إعادة الرفع';

  @override
  String get run => 'تشغيل';

  @override
  String get runAgainBody =>
      'يوجد تشغيل لمرة واحدة قيد التنفيذ، وقد يكون الذكاء الاصطناعي توقف مبكرًا. هل تريد بدء تشغيل آخر؟';

  @override
  String get runAgainTitle => 'هل تريد التشغيل مجددًا؟';

  @override
  String get runAnyway => 'شغّل على أي حال';

  @override
  String get runCheck => 'بدء الفحص';

  @override
  String get runOnce => 'تشغيل مرة واحدة';

  @override
  String get runOnceInProgress => 'تشغيل مرة واحدة (قيد التنفيذ)';

  @override
  String get running => 'يعمل';

  @override
  String get save => 'حفظ';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get saveEmptyGddBody => 'سيؤدي هذا إلى مسح وثيقة التصميم الحالية.';

  @override
  String get saveEmptyGddTitle => 'هل تريد حفظ GDD فارغ؟';

  @override
  String get saving => 'جارٍ الحفظ...';

  @override
  String scanError(Object error) {
    return 'خطأ في الفحص: $error';
  }

  @override
  String get scanForProjects => 'البحث عن مشاريع';

  @override
  String get scanPairingQrTitle => 'مسح رمز QR للاقتران';

  @override
  String get scanQrToPair => 'امسح رمز QR للاقتران';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return 'تم فحص $found مجلد: استيراد $imported، تخطي $skipped';
  }

  @override
  String get scanThisQr => 'امسح هذا الرمز بهاتفك';

  @override
  String get scanToInstall => 'امسح الرمز للتثبيت على هاتفك';

  @override
  String get scopeCheck => 'فحص النطاق';

  @override
  String get scopeCheckSubtitle => 'قائمة الحذف وفحص الواقعية';

  @override
  String get scopeCheckTaskCreated => 'تم إنشاء مهمة فحص النطاق';

  @override
  String get screenshotsOptional => 'لقطات الشاشة (اختياري)';

  @override
  String get screenshotsTooLarge =>
      'لقطات الشاشة كبيرة: قد تحتاج إلى إزالة واحدة.';

  @override
  String get searchAppsHint => 'ابحث عن التطبيقات...';

  @override
  String searchFilterChip(Object query) {
    return 'بحث: \"$query\"';
  }

  @override
  String get searchHint => 'بحث...';

  @override
  String get sectionAiAgents => 'وكلاء الذكاء الاصطناعي';

  @override
  String get sectionGameEngines => 'محركات الألعاب';

  @override
  String get sectionPaths => 'المسارات';

  @override
  String get sectionServices => 'الخدمات';

  @override
  String get sectionSystemTools => 'أدوات النظام';

  @override
  String get selectAnApp => 'اختر تطبيقًا';

  @override
  String get selectAnAppFirst => 'اختر تطبيقًا أولاً';

  @override
  String get selectApp => 'اختيار تطبيق';

  @override
  String get selectAppForContext => 'اختر تطبيقًا كسياق أو اطرح أسئلة عامة';

  @override
  String get selectAppToViewItems => 'اختر تطبيقًا لعرض العناصر';

  @override
  String get selectCategoriesOrPrompt => 'اختر الفئات أو اكتب أمرك الخاص.';

  @override
  String get sendReport => 'إرسال البلاغ';

  @override
  String get sending => 'جارٍ الإرسال…';

  @override
  String get server => 'الخادم';

  @override
  String get serverConfiguration => 'إعدادات الخادم';

  @override
  String get serverConnection => 'اتصال الخادم';

  @override
  String serverReturnedStatus(Object status) {
    return 'أعاد الخادم الحالة $status';
  }

  @override
  String get serverStarted => 'بدأ الخادم!';

  @override
  String get serverStartedHealthFailed => 'بدأ الخادم لكن فحص عمله فشل';

  @override
  String get serverStopped => 'توقف الخادم';

  @override
  String get serverUnreachable => 'تعذر الوصول إلى الخادم';

  @override
  String get serverUrl => 'عنوان الخادم';

  @override
  String get sessionEndsIn => 'تنتهي الجلسة خلال';

  @override
  String get sessionRefreshed => 'تم تجديد الجلسة مع الاحتفاظ بالسياق الأخير';

  @override
  String get settings => 'الإعدادات';

  @override
  String get settingsJsonNotFound => 'لم يتم العثور على settings.json';

  @override
  String get settingsJsonRestartNote =>
      'settings.json: أعد تشغيل الخادم بعد التغييرات';

  @override
  String get settingsSavedRestart =>
      'تم حفظ الإعدادات: أعد تشغيل الخادم لتطبيقها';

  @override
  String get setupInstructions => 'تعليمات الإعداد';

  @override
  String get setupServerFirst => 'أعدّ الخادم على حاسوبك أولاً';

  @override
  String get setupStepCloneRepo => 'انسخ المستودع:';

  @override
  String get setupStepEnterUrl =>
      'أدخل العنوان الظاهر في الطرفية (مثل http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => 'ثبّت التبعيات:';

  @override
  String get setupStepInstallPython => 'ثبّت Python 3.10+ على حاسوبك';

  @override
  String get setupStepRunWizard => 'شغّل معالج الإعداد:';

  @override
  String get setupStepStartServer => 'شغّل الخادم:';

  @override
  String get show => 'إظهار';

  @override
  String get showAll => 'إظهار الكل';

  @override
  String get showAppIcons => 'إظهار أيقونات التطبيقات';

  @override
  String get showAppIconsDesc =>
      'عرض أيقونات التطبيقات الحقيقية في لوحة المعلومات بدل الأيقونات العامة';

  @override
  String get showPairingQr => 'إظهار رمز QR للاقتران';

  @override
  String get signInCancelled => 'تم إلغاء تسجيل الدخول';

  @override
  String signInFailed(Object error) {
    return 'فشل تسجيل الدخول: $error';
  }

  @override
  String get signInWithGoogle => 'تسجيل الدخول باستخدام Google';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signingIn => 'جارٍ تسجيل الدخول...';

  @override
  String get start => 'بدء';

  @override
  String get startBuildFromCardAbove => 'ابدأ عملية بناء من البطاقة أعلاه';

  @override
  String get startServer => 'تشغيل الخادم';

  @override
  String get startServerNotFound => 'لم يتم العثور على start_server.py';

  @override
  String get status => 'الحالة';

  @override
  String get statusActive => 'نشطة';

  @override
  String get statusBuilt => 'تم بناؤها';

  @override
  String get statusBuiltLower => 'تم البناء';

  @override
  String get statusCompleted => 'مكتملة';

  @override
  String get statusDivided => 'مقسّمة';

  @override
  String get statusDone => 'تم';

  @override
  String get statusFailedLower => 'فشلت';

  @override
  String statusFilterChip(Object value) {
    return 'الحالة: $value';
  }

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusPending => 'معلقة';

  @override
  String get statusPendingLower => 'معلقة';

  @override
  String get statusPostponed => 'مؤجلة';

  @override
  String get stop => 'إيقاف';

  @override
  String get stopServer => 'إيقاف الخادم';

  @override
  String get stoppedLabel => 'متوقف';

  @override
  String stuckSuffix(Object time) {
    return '$time عالقة';
  }

  @override
  String get studioReviews => 'مراجعات الاستوديو';

  @override
  String get submit => 'إرسال';

  @override
  String get submitting => 'جارٍ الإرسال...';

  @override
  String get suggestApiBackend => 'API والخلفية';

  @override
  String get suggestFeatureIntegration => 'دمج الميزات';

  @override
  String get suggestFixFailures => 'إصلاح الأعطال';

  @override
  String get suggestGddAligned => 'متوافق مع GDD';

  @override
  String get suggestImproveCodebase => 'تحسين الكود';

  @override
  String get suggestNextMilestone => 'المرحلة التالية';

  @override
  String get suggestPerformanceBoost => 'تعزيز الأداء';

  @override
  String get suggestRevenueIdeas => 'أفكار للإيرادات';

  @override
  String get suggestSecurityHardening => 'تعزيز الأمان';

  @override
  String get suggestTaskPrioritization => 'ترتيب أولويات المهام';

  @override
  String get suggestTestingQa => 'الاختبار والجودة';

  @override
  String get suggestUserEngagement => 'تفاعل المستخدمين';

  @override
  String get suggestUxPolish => 'صقل تجربة المستخدم';

  @override
  String get suggestedForYou => 'مقترحة لك';

  @override
  String get summary => 'الملخص';

  @override
  String get supportDevelopment => 'ادعم التطوير';

  @override
  String get supportDevelopmentDesc => 'هل يعجبك التطبيق؟ فكّر في دعم التطوير!';

  @override
  String get syncFailed => 'فشلت المزامنة';

  @override
  String syncedAgo(Object time) {
    return 'تمت المزامنة $time';
  }

  @override
  String get tapPlusToCreateAutomation => 'اضغط على + لإنشاء أول أتمتة';

  @override
  String get tapPlusToStartConversation => 'اضغط على + لبدء محادثة';

  @override
  String get tapToAddLongPressToEdit => 'اضغط للإضافة، واضغط مطولاً للتعديل';

  @override
  String get tapToOpenLongPressToEdit => 'اضغط للفتح، واضغط مطولاً للتعديل';

  @override
  String get tapToRedetectEngine => 'اضغط لاكتشاف المحرك من القرص مجددًا';

  @override
  String taskLabelWith(Object task) {
    return 'المهمة: $task';
  }

  @override
  String get taskOverview => 'نظرة عامة على المهام';

  @override
  String get taskResetToPending => 'أُعيدت المهمة إلى المعلقة';

  @override
  String get tasks => 'المهام';

  @override
  String get techDebtScan => 'فحص الديون التقنية';

  @override
  String get techDebtScanSubtitle => 'نصوص ضخمة وتكرارات وTODO';

  @override
  String get techDebtTaskCreated => 'تم إنشاء مهمة الديون التقنية';

  @override
  String get tellUsMore => 'أخبرنا المزيد';

  @override
  String get test => 'اختبار';

  @override
  String get testConnection => 'اختبار الاتصال';

  @override
  String get testTaskCreated => 'تم إنشاء مهمة الاختبار';

  @override
  String get testing => 'جارٍ الاختبار...';

  @override
  String get theme => 'المظهر';

  @override
  String get thinking => 'جارٍ التفكير...';

  @override
  String timeDaysAgo(Object days) {
    return 'قبل $days ي';
  }

  @override
  String timeHoursAgo(Object hours) {
    return 'قبل $hours س';
  }

  @override
  String get timeJustNow => 'الآن';

  @override
  String timeMinutesAgo(Object minutes) {
    return 'قبل $minutes د';
  }

  @override
  String timeMonthsAgo(Object months) {
    return 'قبل $months شهر';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return 'قبل $seconds ث';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return 'قبل $weeks أسبوع';
  }

  @override
  String get titleHint => 'العنوان';

  @override
  String get titleIsRequired => 'العنوان مطلوب';

  @override
  String get trackAlpha => 'Alpha';

  @override
  String get trackBeta => 'Beta';

  @override
  String get trackInternal => 'داخلي';

  @override
  String get trackProd => 'إنتاج';

  @override
  String triggeredOfItems(Object done, Object total) {
    return 'تم تشغيل $done من $total عنصر';
  }

  @override
  String get tryChangingFilters => 'جرّب تغيير تصفية الفئة أو الحالة';

  @override
  String get type => 'النوع';

  @override
  String get typeBug => 'خطأ';

  @override
  String get typeFeature => 'ميزة';

  @override
  String typeFilterChip(Object value) {
    return 'النوع: $value';
  }

  @override
  String get typeFix => 'إصلاح';

  @override
  String get typeIdea => 'فكرة';

  @override
  String get typeIssue => 'مشكلة';

  @override
  String get updateAvailable => 'يتوفر تحديث';

  @override
  String get updateAvailableBody =>
      'يتوفر إصدار جديد على GitHub.\nاسحب أحدث كود وأعد البناء للتحديث.';

  @override
  String get updateFailed => 'فشل التحديث';

  @override
  String updatedAgo(Object time) {
    return 'حُدّث $time';
  }

  @override
  String updatedNamed(Object label) {
    return 'تم تحديث $label';
  }

  @override
  String get uploadToGooglePlay => 'رفع إلى Google Play';

  @override
  String urgentCountLabel(Object count) {
    return 'عاجلة: $count';
  }

  @override
  String get urgentLabel => 'عاجل';

  @override
  String get userFallback => 'المستخدم';

  @override
  String get version => 'الإصدار';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => 'عرض المهام الفاشلة';

  @override
  String get viewIssues => 'عرض المشكلات';

  @override
  String get viewOnGitHub => 'عرض على GitHub';

  @override
  String get warningPublishesToAll => 'تحذير: سيُنشر هذا لجميع المستخدمين!';

  @override
  String get webDeploy => 'نشر الويب';

  @override
  String get webDeploySectionDesc => 'ابنِ تطبيق الويب وانشره عبر الخادم.';

  @override
  String get website => 'الموقع الإلكتروني';

  @override
  String get whatIsThis => 'ما هذا؟';

  @override
  String get workOnAll => 'العمل على الكل';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n(سيتم تخطي العناصر المحظورة: $count.)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return 'هل تريد تشغيل الذكاء الاصطناعي على كل العناصر المعلقة ($count)؟\nستُعالج واحدًا تلو الآخر.';
  }

  @override
  String get workOnAllPending => 'العمل على كل المعلق';

  @override
  String get workOnThis => 'العمل على هذا';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return 'تشغيل $agent على:\n\"$title\"';
  }

  @override
  String get workerUrl => 'عنوان Worker';

  @override
  String get workerUrlAutoDetected => 'مأخوذ من settings.json (للقراءة فقط)';

  @override
  String get workerUrlCopied => 'تم نسخ عنوان Worker';

  @override
  String get workerUrlHelp =>
      'احصل على هذا العنوان من تطبيق سطح المكتب أو من مدير الخادم';

  @override
  String get workerUrlSaved => 'تم حفظ عنوان Worker';

  @override
  String get workerUrlSetHint =>
      'اضبط cloudflare.worker_url في server/config/settings.json';

  @override
  String get youreAllSet => 'كل شيء جاهز!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet =>
      'لا يوجد AGENTS.md بعد. اضغط على إضافة لكتابة تعليمات المشروع للذكاء الاصطناعي.';

  @override
  String get cannotSaveEmptyAgentsMd => 'لا يمكن حفظ ملف AGENTS.md فارغ';

  @override
  String get agentsMdSaved => 'تم حفظ AGENTS.md';

  @override
  String get reportEmailLabel => 'البريد الإلكتروني (اختياري)';

  @override
  String get reportEmailHint => 'بريدك الإلكتروني إذا أردت ردًا';

  @override
  String get reportEmailNote =>
      'يُستخدم للرد على هذا البلاغ فقط. اتركه فارغًا لتبقى مجهولاً.';

  @override
  String get reportEmailInvalid => 'لا يبدو هذا عنوان بريد إلكتروني.';

  @override
  String get reportReply => 'رد';

  @override
  String reportReplySubject(String app) {
    return 'بخصوص بلاغك عن $app';
  }

  @override
  String get navDelivery => 'التوزيع';

  @override
  String get navBuckets => 'الحاويات';

  @override
  String get deliveryModeTooltip => 'وضع التوزيع';

  @override
  String get apiKeyRefusedBanner => 'رُفض مفتاح API: اضغط لإصلاحه في الإعدادات';

  @override
  String get errOffline => 'تعذر الوصول إلى الخادم: تحقق من اتصالك';

  @override
  String get errTimeout => 'استغرق الخادم وقتًا طويلاً: حاول مجددًا';

  @override
  String errGatewayTimeout(int status) {
    return 'لم يرد الخادم في الوقت المناسب (مهلة البوابة $status)';
  }

  @override
  String errGateway(int status) {
    return 'تعذر الوصول إلى الخادم خلف البوابة (خطأ $status): تأكد من أنه يعمل';
  }

  @override
  String errServer(int status) {
    return 'خطأ في الخادم ($status): حاول لاحقًا';
  }

  @override
  String errUnauthorized(int status) {
    return 'غير مصرح ($status): تحقق من مفتاح API في الإعدادات';
  }

  @override
  String errNotFound(int status) {
    return 'غير موجود على الخادم ($status)';
  }

  @override
  String errRateLimited(int status) {
    return 'طلبات كثيرة جدًا ($status): انتظر قليلاً ثم حاول مجددًا';
  }

  @override
  String errTooLarge(int status) {
    return 'كبير جدًا على الخادم ($status)';
  }

  @override
  String errRejected(int status) {
    return 'رفض الخادم الطلب ($status)';
  }

  @override
  String get errBadResponse => 'أرسل الخادم ردًا لم يستطع التطبيق قراءته';

  @override
  String get errUnknown => 'فشل الطلب: حاول مجددًا';

  @override
  String bucketsCounting(String bucket) {
    return 'جارٍ عدّ $bucket...';
  }

  @override
  String get bucketsTakedownTitle => 'سحب من النشر (الجديد + القديم)';

  @override
  String get bucketsDeleteForeverTitle => 'حذف نهائي';

  @override
  String bucketsDeleteWarning(int count) {
    return 'سيُحذف $count كائن. لا يمكن التراجع عن ذلك.';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return 'لا مقابل لـ $count مفتاح في النسخة القديمة: ستُحذف من هذه الحاوية فقط.';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return 'اكتب اسم الحاوية للتأكيد: $bucket';
  }

  @override
  String get bucketsTakedown => 'سحب من النشر';

  @override
  String bucketsDeleted(int count) {
    return 'تم حذف $count كائن';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return 'تم حذف $count كائن، منها $twin من النسخة القديمة';
  }

  @override
  String bucketsCopySource(String path) {
    return 'المصدر: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return 'مجلد المصدر: $path';
  }

  @override
  String get bucketsWholeBucket => '(الحاوية بالكامل)';

  @override
  String get bucketsCopyNote =>
      'يجري النسخ داخل خدمة التخزين: لا تمر أي بيانات عبر الهاتف.';

  @override
  String get bucketsTargetKey => 'مفتاح الوجهة';

  @override
  String get bucketsTargetPrefix => 'بادئة الوجهة';

  @override
  String bucketsCopyStarted(String op) {
    return 'بدأ النسخ ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => 'إصلاح الترويسات';

  @override
  String bucketsFixHeadersBody(String path) {
    return 'تُفحص ترويسة Cache-Control للكائنات ضمن $path، ويُعاد كتابة الكائن المخالف للمعيار في مكانه (مع الاحتفاظ بـ Content-Type). لا يتم تنزيل أي بيانات.\n\nتُتخطى البادئات المتروكة قابلة للتغيير عمدًا.';
  }

  @override
  String bucketsFixStarted(String op) {
    return 'بدأ إصلاح الترويسات ($op)';
  }

  @override
  String get bucketsOperations => 'العمليات';

  @override
  String get bucketsNoOperations => 'لا توجد عمليات بعد';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  ناجحة $ok  ·  فاشلة $failed';
  }

  @override
  String get bucketsTwinDiffRunning => 'جارٍ حساب الفرق مع النسخة...';

  @override
  String get bucketsLocalDiffRunning => 'جارٍ حساب الفرق المحلي...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (النسخة القديمة)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return 'المجلد المحلي المنشور <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => 'مفقود في النسخة القديمة';

  @override
  String get bucketsMissingInBucket => 'مفقود في الحاوية';

  @override
  String get bucketsOnlyInLegacy => 'في النسخة القديمة فقط';

  @override
  String get bucketsOnlyInBucket => 'في الحاوية فقط';

  @override
  String get bucketsSizeMismatch => 'الحجم مختلف';

  @override
  String get bucketsUnmapped => 'بلا تطابق (لا توجد قاعدة)';

  @override
  String get bucketsDerived => 'أُنشئ في الحاوية (مصغرات)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => 'إصلاح ترويسات هذا المجلد';

  @override
  String get bucketsDiffs => 'الفروق';

  @override
  String get bucketsTwinDiff => 'الفرق مع النسخة القديمة';

  @override
  String get bucketsLocalDiff => 'الفرق مع المجلد المحلي';

  @override
  String get bucketsIntro =>
      'الحاوية هي المخزن المسمى باسم محتواه. تُحسب الأعداد عند الطلب (سرد فقط، دون أي تنزيل).';

  @override
  String get bucketsBadgeLegacy => 'قديمة';

  @override
  String get bucketsBadgePrivate => 'خاصة';

  @override
  String get bucketsBadgeContent => 'محتوى';

  @override
  String get bucketsNotCounted => 'لم تُعد';

  @override
  String bucketsObjectCount(int count) {
    return '$count كائن';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return 'النسخة: $twin';
  }

  @override
  String get bucketsCount => 'عدّ';

  @override
  String get bucketsEmptyFolder => 'هذا المجلد فارغ';

  @override
  String get bucketsTruncated => 'القائمة مقتطعة: افتح مجلدًا أصغر';

  @override
  String bucketsSelectedCount(int count) {
    return 'المحدد: $count';
  }

  @override
  String get bucketsClearSelection => 'إلغاء التحديد';

  @override
  String get bucketsTakedownTooltip =>
      'سحب من النشر (مع الحذف من النسخة القديمة)';

  @override
  String get bucketsSize => 'الحجم';

  @override
  String get bucketsContentType => 'النوع';

  @override
  String get bucketsModified => 'تاريخ التعديل';

  @override
  String get bucketsNone => '(لا شيء)';

  @override
  String get bucketsMutableOnPurpose => 'قابل للتغيير عمدًا: لا ينطبق أي معيار';

  @override
  String bucketsHeaderOk(String kind) {
    return 'يطابق معيار التخزين المؤقت ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return 'المعيار: $expected';
  }

  @override
  String get bucketsLegacyTwin => 'النسخة القديمة';

  @override
  String get bucketsAddressCopied => 'تم نسخ العنوان';

  @override
  String get bucketsCopyAddress => 'نسخ العنوان';

  @override
  String get bucketsOpen => 'فتح';

  @override
  String get bucketsPrivateNoAddress => 'هذه الحاوية خاصة: ليس لها عنوان عام';

  @override
  String get kindCard => 'بطاقة';

  @override
  String get assetCodeMode => 'وضع الكود';

  @override
  String get deliveryPoolNeverRan => 'لم يُشغّل قط';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (تجربة)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · $total صورة، $valid صالحة، $tagged موسومة، $failed فاشلة';
  }

  @override
  String get reportErrEmpty => 'اكتب رسالة أولاً.';

  @override
  String get reportErrTooLarge =>
      'المرفقات كبيرة جدًا. أزل واحدًا وحاول مجددًا.';

  @override
  String deliverySavedLive(Object time) {
    return 'تم الحفظ وهو مباشر الآن ($time): جارٍ تحديث الأعداد';
  }

  @override
  String get deliveryReindexTitle => 'إعادة قراءة البيانات الوصفية';

  @override
  String get deliveryReindexBody =>
      'للصور التي تغيرت بيانات EXIF لها في الحاوية. اكتب أسماء الملفات مفصولة بفواصل (مثل 12.jpg, 340.jpg)، أو اتركه فارغًا لإعادة قراءة كل Generic (نحو 1500 ملف، بضع دقائق).';

  @override
  String get deliveryReindexNames => 'أسماء الملفات';

  @override
  String get deliveryReindexAction => 'قراءة';

  @override
  String deliveryReindexed(Object count) {
    return 'أُعيدت قراءة $count صورة وحُدّثت القوائم';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return 'أُعيدت قراءة $count صورة، ولم يُعثر على $missing، وحُدّثت القوائم';
  }

  @override
  String get deliveryDryRunStarted => 'بدأت التجربة: تنتج تقريرًا فقط';

  @override
  String get deliveryNormalizeStarted => 'بدأ التوحيد';

  @override
  String get deliveryCancelRequested => 'تم طلب الإلغاء';

  @override
  String get deliveryNeverSaved => 'لم يُحفظ قط';

  @override
  String get deliveryPoolJigsaw => 'مجموعة Jigsaw';

  @override
  String get deliveryPoolCards => 'بطاقات';

  @override
  String get deliveryPoolEvents => 'الفعاليات';

  @override
  String get deliveryEvent => 'فعالية';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return 'مجموعة $pool: $total صورة، $tagged موسومة، $untagged بلا وسوم';
  }

  @override
  String get deliverySaveBeforeSwitch => 'احفظ تغييراتك قبل تبديل المجموعة.';

  @override
  String get deliveryReindexTooltip =>
      'إعادة قراءة البيانات الوصفية (إذا تغيرت EXIF)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return 'آخر قاعدة: $time  ·  المقدم افتراضيًا: $served / $total';
  }

  @override
  String get deliveryIntro =>
      'المفتاح مغلق = تخرج الصور ذات هذه القيمة من القائمة. يصبح الحفظ مباشرًا فورًا ويصفي الآن كل مجموعة / رزمة، وما تفوته القواعد يُغلق بقائمة الحظر.';

  @override
  String get deliveryNormalizeTitle => 'توحيد: إنشاء الوسوم الناقصة';

  @override
  String get deliveryDryRun => 'تجربة';

  @override
  String get deliveryNormalizeNoStatus =>
      'الحالة غير متاحة: لم يرد الخادم على /api/normalize/status';

  @override
  String deliveryIndex(Object index) {
    return 'الفهرس: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return 'آخر تشغيل: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => 'كل التطبيقات (عام)';

  @override
  String deliveryBlockTitle(Object scope) {
    return 'حظر · $scope';
  }

  @override
  String get deliveryOpenList => 'فتح القائمة';

  @override
  String get deliveryBlockIntro =>
      'الحظر العام يسري في كل التطبيقات، واختر تطبيقًا للحظر فيه وحده. يُطبق بعد القواعد.';

  @override
  String get deliveryBlockEmpty =>
      'لا يوجد ما يُحظر في هذه المجموعة (الحاوية فارغة).';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return '$count عنصر · موسوم $tagged/$count';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return '$count عنصر · موسوم $tagged/$count · الكل محظور';
  }

  @override
  String get deliveryAppsHint => 'التطبيقات: اضغط لتعديل قاعدة التطبيق';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return 'افتراضي  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      'القاعدة الافتراضية: للإصدارات القديمة التي لا ترسل ?app= والتطبيقات بلا قاعدة خاصة';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return 'قاعدة مخصصة لـ $app';
  }

  @override
  String get deliveryCustomRuleOn => 'أوقفها للعودة إلى الافتراضي';

  @override
  String get deliveryCustomRuleOff =>
      'متوقفة: تسري القاعدة الافتراضية. عند تفعيلها تبدأ بنسخة منها.';

  @override
  String get deliveryScopeTitle => 'المجموعات المحددة فقط';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return '$selected/$total مجموعة: المنشورة حديثًا لا تصل إلى هذا التطبيق';
  }

  @override
  String get deliveryScopeOff =>
      'متوقف: كل مجموعة تُنشر حديثًا تصل إلى هذا التطبيق أيضًا';

  @override
  String get deliveryScopeNone =>
      'لا شيء محدد: لا تُحفظ القائمة الفارغة وتعود القاعدة إلى \"الكل\".';

  @override
  String get deliveryRulesEnabled => 'القواعد مفعلة';

  @override
  String get deliveryRulesEnabledHint => 'متوقف = لا تصفي هذه القواعد شيئًا';

  @override
  String get deliveryServeUntagged => 'تقديم الصور بلا وسوم';

  @override
  String deliveryUntaggedCount(Object count) {
    return '$count صورة بلا بيانات وصفية';
  }

  @override
  String get deliveryQuick => 'سريع:';

  @override
  String deliveryOffCount(Object count) {
    return 'متوقف: $count';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · القيم: $count';
  }

  @override
  String get deliveryUnsaved => 'توجد تغييرات غير محفوظة';

  @override
  String get deliveryInSync => 'مطابق للخادم';

  @override
  String get deliverySavePublish => 'حفظ ونشر';

  @override
  String get notesTab => 'الملاحظات';

  @override
  String get filterUnread => 'غير مقروءة';

  @override
  String get noNotices => 'لا توجد ملاحظات بعد';

  @override
  String get noUnreadNotices => 'لا توجد ملاحظات غير مقروءة';

  @override
  String get markUnread => 'وضع علامة غير مقروءة';

  @override
  String get deleteNoticeTitle => 'هل تريد حذف الملاحظة؟';

  @override
  String get deleteNoticeBody => 'ستُحذف هذه الملاحظة نهائيًا.';

  @override
  String get usersTitle => 'المستخدمون';

  @override
  String get usersManage => 'إدارة المستخدمين';

  @override
  String get usersManageSubtitle =>
      'أضف عضوًا أو أعطِ مفتاحًا جديدًا أو أوقف مفتاحًا';

  @override
  String get agbAccountTitle => 'حساب الخادم';

  @override
  String signedInAs(Object name) {
    return 'تم تسجيل الدخول باسم $name';
  }

  @override
  String get roleAdmin => 'مدير';

  @override
  String get roleMember => 'عضو';

  @override
  String get usersAddMember => 'إضافة عضو';

  @override
  String get usersName => 'الاسم';

  @override
  String get usersProjectsRoot => 'مجلد المشاريع على الخادم';

  @override
  String get usersProjectsRootHint =>
      'تُنشأ تطبيقات هذا العضو الجديدة داخل هذا المجلد';

  @override
  String get usersCreate => 'إنشاء';

  @override
  String get usersNameRequired => 'أدخل اسمًا';

  @override
  String usersKeyTitle(Object name) {
    return 'مفتاح $name';
  }

  @override
  String get usersKeyOnce =>
      'يظهر هذا المفتاح مرة واحدة فقط. انسخه الآن وأرسله بشكل خاص.';

  @override
  String get usersCopyKey => 'نسخ المفتاح';

  @override
  String get usersKeyCopied => 'تم النسخ';

  @override
  String get usersScanToPair =>
      'على هاتف العضو: الإعدادات > مسح رمز QR للاقتران.';

  @override
  String usersAppCount(int count) {
    return 'التطبيقات: $count';
  }

  @override
  String get usersInactive => 'غير نشط';

  @override
  String get usersDeactivate => 'إيقاف';

  @override
  String usersDeactivateTitle(Object name) {
    return 'هل تريد إيقاف $name؟';
  }

  @override
  String get usersDeactivateBody =>
      'يتوقف المفتاح عن العمل فورًا. تبقى التطبيقات على الخادم.';

  @override
  String get usersRotateKey => 'مفتاح جديد';

  @override
  String usersRotateTitle(Object name) {
    return 'هل تريد إعطاء $name مفتاحًا جديدًا؟';
  }

  @override
  String get usersRotateBody => 'يتوقف المفتاح الحالي عن العمل فورًا.';

  @override
  String get usersEmpty => 'لا يوجد مستخدمون بعد';

  @override
  String buildStartedBy(Object name) {
    return 'بدأها $name';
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
  String get storeNotOnStore => 'ليس على المتجر بعد';

  @override
  String get storeNotChecked => 'لم يُفحص بعد';

  @override
  String get trackProduction => 'الإنتاج';

  @override
  String get trackLive => 'مباشر';

  @override
  String get trackApproved => 'معتمد وجاهز للإصدار';

  @override
  String get storeNotReleasedYet => 'لم يصدر بعد';

  @override
  String get trackReview => 'قيد المراجعة';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => 'قيد التحضير';

  @override
  String get storeRefreshStatus => 'تحديث حالة المتجر';

  @override
  String storeLastChecked(Object time) {
    return 'آخر فحص $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return 'فشل آخر فحص: $error';
  }

  @override
  String get storeShowDetails => 'إظهار تفاصيل المتجر';

  @override
  String get storeHideDetails => 'إخفاء تفاصيل المتجر';

  @override
  String get storeNoBuildAttached => 'لا توجد نسخة مرفقة';

  @override
  String storeActionFailed(Object error) {
    return 'فشل: $error';
  }

  @override
  String get promoteToProduction => 'ترقية إلى الإنتاج';

  @override
  String get promoteChooseSource => 'أي مسار ينتقل إلى الإنتاج؟';

  @override
  String promoteBody(Object version, Object track) {
    return 'ينتقل الإصدار $version من $track إلى الإنتاج لجميع المستخدمين. لا يُعاد بناء أي شيء.';
  }

  @override
  String get promoteNoSource => 'لا يوجد في أي مسار إصدار نشط لترقيته.';

  @override
  String get promoteConfirm => 'ترقية';

  @override
  String promoteDone(Object version, Object track) {
    return 'الإصدار $version الآن على $track.';
  }

  @override
  String get submitForReview => 'إرسال للمراجعة';

  @override
  String get submitReviewTitle => 'هل تريد الإرسال إلى App Review؟';

  @override
  String submitReviewBody(Object version) {
    return 'يُرسل الإصدار $version إلى Apple للمراجعة. بعد الموافقة يمكن أن يصل إلى كل مستخدمي App Store. لا يمكن التراجع عن ذلك من هذا التطبيق.';
  }

  @override
  String get submitReviewConfirm => 'نعم، أرسل';

  @override
  String submitReviewDone(Object version) {
    return 'تم إرسال الإصدار $version للمراجعة.';
  }

  @override
  String get tryDemo => 'تجربة العرض';

  @override
  String get tryDemoSubtitle =>
      'استكشف كل الشاشات ببيانات نموذجية. لا حاجة إلى خادم.';

  @override
  String get demoBanner => 'عرض تجريبي: بيانات نموذجية وإجراءات محاكاة';

  @override
  String get exitDemo => 'إنهاء العرض';

  @override
  String get signInWithApple => 'تسجيل الدخول باستخدام Apple';

  @override
  String get continueWithoutAccount => 'المتابعة دون حساب';

  @override
  String get continueWithoutAccountHint =>
      'كل شيء يعمل. تبقى قائمة خوادمك على هذا الجهاز، ويمكنك تسجيل الدخول لاحقًا من الإعدادات.';

  @override
  String get appleAccount => 'حساب Apple';

  @override
  String get appleAccountHint =>
      'يحفظ قائمة خوادمك في معرّف Apple الخاص بك ليجدها أي جهاز جديد.';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountTitle => 'هل تريد حذف حسابك؟';

  @override
  String get deleteAccountBody =>
      'تُزال قائمة خوادمك المحفوظة من خادمنا ويُلغى تسجيل الدخول باستخدام Apple لتطبيق AGB. لا يتأثر خادم AGB الخاص بك ولا مشاريعك.';

  @override
  String get accountDeleted => 'تم حذف الحساب';

  @override
  String get storeNotAvailable => 'المتجر غير متاح';

  @override
  String get storesTitle => 'المتاجر';

  @override
  String get storesHint =>
      'يبني AGB ويرفع للمتاجر المفعلة فقط. متوقف = مرفوض مهما كان الطالب.';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => 'فشل تحميل التطبيقات';

  @override
  String get savedServersUnavailable =>
      'تعذرت قراءة خوادمك المحفوظة. أدخل العنوان بنفسك أو حاول لاحقًا.';

  @override
  String get uploadToBothStores => 'رفع إلى Google Play وApp Store';

  @override
  String get uploadToAppStore => 'رفع إلى TestFlight / App Store';

  @override
  String get deployToBothStoresBody =>
      'يصدر التطبيق مباشرة في الإنتاج على Google Play وApp Store.';

  @override
  String get deployStatusUnreachable => 'الخادم لا يرد. جارٍ إعادة المحاولة...';

  @override
  String get buildStarted => 'بدأ البناء';

  @override
  String get serverResetDone => 'أُعيد تشغيل الخادم';

  @override
  String get phaseQueued => 'في قائمة الانتظار';

  @override
  String get phaseWaiting => 'في الانتظار';

  @override
  String get phasePreparing => 'قيد التحضير';

  @override
  String get phaseBuilding => 'قيد البناء';

  @override
  String get phaseUploading => 'قيد الرفع';

  @override
  String get phaseFixing => 'قيد الإصلاح';

  @override
  String get appleAppId => 'معرّف تطبيق Apple';

  @override
  String get agentDefault => 'الوكيل الافتراضي';

  @override
  String get priorityUrgent => 'عاجلة';

  @override
  String get priorityHigh => 'عالية';

  @override
  String get priorityNormal => 'عادية';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String get levelError => 'خطأ';

  @override
  String get levelWarning => 'تحذير';

  @override
  String get levelSuccess => 'نجاح';

  @override
  String get levelInfo => 'معلومات';

  @override
  String get unknownApp => 'تطبيق غير معروف';

  @override
  String get updateRepoNotFound => 'لم يتم العثور على مجلد المشروع';

  @override
  String get updateAlreadyCurrent => 'محدّث بالفعل';

  @override
  String get openAppStoreConnect => 'فتح App Store Connect';

  @override
  String get openGooglePlay => 'فتح Google Play';

  @override
  String get themeNavy => 'كحلي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themePink => 'وردي';
}
