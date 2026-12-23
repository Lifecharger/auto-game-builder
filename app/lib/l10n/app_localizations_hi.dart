// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get about => 'परिचय';

  @override
  String get aboutApp => 'ऐप';

  @override
  String actionTriggered(Object action) {
    return '$action शुरू हुआ';
  }

  @override
  String get add => 'जोड़ें';

  @override
  String agentLabelWith(Object agent) {
    return 'एजेंट: $agent';
  }

  @override
  String get agentLocal => 'लोकल';

  @override
  String get agentNone => 'कोई नहीं';

  @override
  String get agentRunsOnServer =>
      'एजेंट सर्वर पर चलता है और प्रोजेक्ट तक पहुँच रखता है';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return '\"$title\" के लिए $agent शुरू हुआ';
  }

  @override
  String get aiAgent => 'AI एजेंट';

  @override
  String get aiAgentUpdated => 'AI एजेंट अपडेट हुआ';

  @override
  String get aiResponse => 'AI का जवाब';

  @override
  String get allApps => 'सभी ऐप';

  @override
  String get allAppsCompletedOrPostponed => 'सभी ऐप पूरे हैं या टाले गए हैं';

  @override
  String get allAppsHaveAutomations => 'सभी ऐप में पहले से ऑटोमेशन है';

  @override
  String get allAppsHint => 'सभी ऐप';

  @override
  String get allPendingBlocked => 'सभी बाकी आइटम निर्भरताओं के कारण रुके हैं';

  @override
  String get apiConnection => 'API कनेक्शन';

  @override
  String get apiUrlSaved => 'API URL सहेजा गया';

  @override
  String get appCreated => 'ऐप बन गया!';

  @override
  String get appDetail => 'ऐप विवरण';

  @override
  String get appFallback => 'ऐप';

  @override
  String get appNameHint => 'ऐप का नाम (जैसे My Game)';

  @override
  String get appStatusBuilding => 'बिल्ड हो रहा है';

  @override
  String get appStatusDeploying => 'जारी हो रहा है';

  @override
  String get appStatusError => 'त्रुटि';

  @override
  String get appStatusFixing => 'ठीक हो रहा है';

  @override
  String get appStatusIdle => 'खाली';

  @override
  String get appStatusPublished => 'प्रकाशित';

  @override
  String get appStatusQueued => 'कतार में';

  @override
  String get appStatusUploading => 'अपलोड हो रहा है';

  @override
  String get appStatusWorking => 'काम जारी है';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc =>
      'मोबाइल/डेस्कटॉप ऐप, Google Play पर जारी करने की सुविधा के साथ';

  @override
  String get appTypeGodotDesc =>
      'एक्सपोर्ट लक्ष्यों वाला गेम प्रोजेक्ट (Windows, Android, Web)';

  @override
  String get appTypePhaserDesc =>
      'Phaser 3 + TypeScript गेम, Capacitor से Android AAB में पैक किया हुआ';

  @override
  String get appTypePythonDesc =>
      'Python प्रोजेक्ट, स्क्रिप्ट चलाने और pip प्रबंधन के साथ';

  @override
  String get appTypeWebDesc =>
      'वेब ऐप, स्टैटिक होस्टिंग पर जारी करने की सुविधा के साथ';

  @override
  String get apps => 'ऐप';

  @override
  String get archivedLabel => 'संग्रहीत';

  @override
  String get artAndAssets => 'आर्ट और एसेट';

  @override
  String get artBible => 'आर्ट गाइड';

  @override
  String get artBibleCardSubtitle => 'दृश्य पहचान का मुख्य दस्तावेज़';

  @override
  String get artBibleHint => 'पहचान, रंग (hex), फ़ॉन्ट, मनाही, तकनीकी विवरण...';

  @override
  String get artBibleSaved => 'आर्ट गाइड सहेजी गई';

  @override
  String get artBibleShort => 'आर्ट गाइड';

  @override
  String get artBibleSubtitle =>
      'दृश्य पहचान का आधार: रंग, फ़ॉन्ट, वर्जित शैलियाँ। हर एसेट कार्य इसी को देखता है।';

  @override
  String get artBibleTaskCreated => 'आर्ट गाइड कार्य बनाया गया';

  @override
  String artBibleTitle(Object app) {
    return 'आर्ट गाइड - $app';
  }

  @override
  String get askAQuestionHint => 'सवाल पूछें...';

  @override
  String get askAgent => 'एजेंट से पूछें';

  @override
  String get askAnythingAboutYourApps => 'अपने ऐप के बारे में कुछ भी पूछें';

  @override
  String get assetAudit => 'एसेट जाँच';

  @override
  String get assetAuditSubtitle => 'टूटे संदर्भ, बेकार फ़ाइलें, अस्थायी एसेट';

  @override
  String get assetAuditTaskCreated => 'एसेट जाँच कार्य बनाया गया';

  @override
  String get assetSpecTaskCreated => 'एसेट विवरण कार्य बनाया गया';

  @override
  String get assetSpecs => 'एसेट विवरण';

  @override
  String get assetSpecsSubtitle => 'गाइड से हर एसेट के लिए प्रॉम्प्ट';

  @override
  String get attachments => 'अटैचमेंट';

  @override
  String attachmentsCount(Object count) {
    return 'अटैचमेंट ($count)';
  }

  @override
  String get automationCreated => 'ऑटोमेशन बनाया गया';

  @override
  String get automationStateStarted => 'शुरू हुआ';

  @override
  String get automationStateStopped => 'रुका';

  @override
  String automationToggled(Object app, Object state) {
    return '$app $state';
  }

  @override
  String get automationUpdated => 'ऑटोमेशन अपडेट हुआ';

  @override
  String get back => 'वापस';

  @override
  String get backend => 'बैकएंड';

  @override
  String get balanceCheck => 'संतुलन जाँच';

  @override
  String get balanceCheckSubtitle => 'अर्थव्यवस्था, प्रगति, इनाम';

  @override
  String get balanceCheckTaskCreated => 'संतुलन जाँच कार्य बनाया गया';

  @override
  String batchRunError(Object error) {
    return 'एक साथ चलाने में त्रुटि: $error';
  }

  @override
  String blockedByList(Object ids) {
    return '$ids के कारण रुका';
  }

  @override
  String blockedByTask(Object id) {
    return '#$id के कारण रुका';
  }

  @override
  String blockedCountLabel(Object count) {
    return '$count रुके';
  }

  @override
  String blockerNotInList(Object id) {
    return 'कार्य #$id मौजूदा सूची में नहीं है (संग्रहीत या हटाया गया)';
  }

  @override
  String get brainstormAndCreate => 'सोचें और बनाएँ';

  @override
  String get brainstormConceptHint =>
      'शुरुआती विचार (जैसे \"चींटियों का आइडल गेम\", \"गुरुत्वाकर्षण पहेली\")';

  @override
  String get brainstormCreated => 'विचार-मंथन कार्य के साथ प्रोजेक्ट बन गया!';

  @override
  String get brainstormDesc =>
      'विचार-मंथन कार्य वाला नया प्रोजेक्ट बनाता है। कार्य चलने पर AI पूरा GDD और शुरुआती कार्य लिखता है।';

  @override
  String get brainstormNameHint =>
      'प्रोजेक्ट का नाम (वैकल्पिक, AI सुझा सकता है)';

  @override
  String get brainstormNewGame => 'नया गेम सोचें';

  @override
  String get build => 'बिल्ड';

  @override
  String get buildAndDeploy => 'बिल्ड करें और जारी करें';

  @override
  String get buildCancelled => 'बिल्ड रद्द हुआ';

  @override
  String get buildFailedLabel => 'बिल्ड विफल';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => 'बिल्ड लक्ष्य';

  @override
  String get builds => 'बिल्ड';

  @override
  String builtCount(Object count) {
    return 'बिल्ड हो चुके ($count)';
  }

  @override
  String get buyMeACoffee => 'मुझे कॉफ़ी पिलाएँ';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return 'मुझे कॉफ़ी पिलाएँ  $price';
  }

  @override
  String get cancel => 'रद्द करें';

  @override
  String get cannotReachServer => 'सर्वर तक पहुँच नहीं';

  @override
  String cannotReachServerWith(Object error) {
    return 'सर्वर तक पहुँच नहीं: $error';
  }

  @override
  String get cannotSaveEmptyArtBible => 'खाली आर्ट गाइड सहेजी नहीं जा सकती';

  @override
  String get cannotSaveEmptyClaudeMd => 'खाली CLAUDE.md सहेजी नहीं जा सकती';

  @override
  String get cannotSaveEmptyDesignDoc =>
      'खाली डिज़ाइन दस्तावेज़ सहेजा नहीं जा सकता';

  @override
  String get catBugsCrashes => 'बग और क्रैश';

  @override
  String get catCodeStyle => 'कोड शैली';

  @override
  String get catDeadCode => 'बेकार कोड';

  @override
  String get catErrorHandling => 'त्रुटि प्रबंधन';

  @override
  String get catMemory => 'मेमोरी';

  @override
  String get categoryAccessibility => 'सुलभता';

  @override
  String get categoryBug => 'बग';

  @override
  String get categoryFeatures => 'सुविधाएँ';

  @override
  String get categoryMonetization => 'कमाई';

  @override
  String get categoryOther => 'अन्य';

  @override
  String get categoryGameRequest => 'गेम अनुरोध';

  @override
  String get filterGameRequests => 'गेम';

  @override
  String get gameRequestsEmpty => 'अभी कोई गेम अनुरोध नहीं';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अनुरोध',
      one: '1 अनुरोध',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => 'खिलाड़ियों ने क्या लिखा';

  @override
  String get categoryPerformance => 'परफ़ॉर्मेंस';

  @override
  String get categorySecurity => 'सुरक्षा';

  @override
  String get categorySuggestion => 'सुझाव';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return '$count अक्षर';
  }

  @override
  String get chatHistory => 'चैट इतिहास';

  @override
  String get chatLogs => 'रिपोर्ट';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return '$count संदेश • $date';
  }

  @override
  String get checkBugsCrashes => 'बग और क्रैश';

  @override
  String get checkCodeStyle => 'कोड शैली';

  @override
  String get checkDeadCode => 'बेकार कोड';

  @override
  String get checkErrorHandling => 'त्रुटि प्रबंधन';

  @override
  String get checkMemoryLeaks => 'मेमोरी लीक';

  @override
  String get checkPerformanceIssues => 'परफ़ॉर्मेंस समस्याएँ';

  @override
  String get checkSecurityVulnerabilities => 'सुरक्षा कमज़ोरियाँ';

  @override
  String get checksToRun => 'चलाई जाने वाली जाँचें:';

  @override
  String get claudeMdHint => 'प्रोजेक्ट के नियम, बिल्ड कमांड, निर्देश...';

  @override
  String get claudeMdSaved => 'CLAUDE.md सहेजी गई';

  @override
  String get claudeMdSubtitle =>
      'इस ऐप पर काम करने वाले AI एजेंटों के लिए प्रोजेक्ट निर्देश।';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => 'साफ़ करें';

  @override
  String get clearFilters => 'फ़िल्टर हटाएँ';

  @override
  String get clearMessages => 'संदेश साफ़ करें';

  @override
  String clearMessagesConfirm(Object count) {
    return 'इस चैट के सभी $count संदेश हटाएँ?';
  }

  @override
  String get close => 'बंद करें';

  @override
  String get codeCheck => 'कोड जाँच';

  @override
  String get codeCheckBody =>
      'इससे एक कार्य बनेगा, जिसमें AI एजेंट आपका कोड देखेगा और मिली बातों को समस्या के रूप में दर्ज करेगा।';

  @override
  String get codeCheckRequested => 'कोड जाँच का अनुरोध किया गया';

  @override
  String get codeCheckResults => 'कोड जाँच के नतीजे';

  @override
  String get codeReview => 'कोड समीक्षा';

  @override
  String get codeReviewSubtitle => 'बग, क्रैश, कोड की गुणवत्ता';

  @override
  String get complete => 'पूरा करें';

  @override
  String completedCount(Object count) {
    return 'पूरे हुए ($count)';
  }

  @override
  String get connectToYourServer => 'अपने सर्वर से जुड़ें';

  @override
  String get connectYourPhone => 'अपना फ़ोन जोड़ें';

  @override
  String get connectedSuccessfully => 'कनेक्ट हो गया';

  @override
  String connectedTo(Object server) {
    return '$server से जुड़ा है';
  }

  @override
  String get connecting => 'कनेक्ट हो रहा है...';

  @override
  String get connectionFailed => 'कनेक्शन विफल';

  @override
  String get connectionSuccessful => 'कनेक्शन सफल!';

  @override
  String get connectionTimedOut => 'कनेक्शन का समय समाप्त';

  @override
  String get consistencyCheck => 'एकरूपता जाँच';

  @override
  String get consistencyCheckSubtitle => 'GDD, कोड और डेटा में अंतर';

  @override
  String get consistencyCheckTaskCreated => 'एकरूपता जाँच कार्य बनाया गया';

  @override
  String get console => 'कंसोल';

  @override
  String get contentAudit => 'सामग्री जाँच';

  @override
  String get contentAuditSubtitle => 'लेवल, पात्र, आइटम, टेक्स्ट';

  @override
  String get contentAuditTaskCreated => 'सामग्री जाँच कार्य बनाया गया';

  @override
  String get continueLabel => 'जारी रखें';

  @override
  String get control => 'नियंत्रण';

  @override
  String get copiedToClipboard => 'कॉपी हो गया';

  @override
  String copiedToClipboardNamed(Object label) {
    return '$label कॉपी हुआ';
  }

  @override
  String get copy => 'कॉपी करें';

  @override
  String get copyAiResponse => 'AI का जवाब कॉपी करें';

  @override
  String get copyDescription => 'विवरण कॉपी करें';

  @override
  String get copyTitle => 'शीर्षक कॉपी करें';

  @override
  String get copyUrl => 'URL कॉपी करें';

  @override
  String get couldNotDownloadPdf => 'PDF डाउनलोड नहीं हो सका';

  @override
  String get couldNotLoadBuildTargets => 'बिल्ड लक्ष्य लोड नहीं हो सके';

  @override
  String get couldNotLoadDirectives => 'निर्देश लोड नहीं हो सके';

  @override
  String get couldNotOpenLink => 'लिंक नहीं खुल सका';

  @override
  String couldNotOpenPdf(Object error) {
    return 'PDF नहीं खुल सका: $error';
  }

  @override
  String get couldNotOpenPicker => 'चयनकर्ता नहीं खुल सका।';

  @override
  String get create => 'बनाएँ';

  @override
  String get createApp => 'ऐप बनाएँ';

  @override
  String get createFirstApp => 'शुरू करने के लिए अपना पहला ऐप बनाएँ';

  @override
  String get createIssue => 'समस्या बनाएँ';

  @override
  String createdAgo(Object time) {
    return '$time बनाया गया';
  }

  @override
  String get creating => 'बनाया जा रहा है...';

  @override
  String criticalCount(Object count) {
    return '$count गंभीर';
  }

  @override
  String get customAutomationPromptHint => 'कस्टम ऑटोमेशन प्रॉम्प्ट...';

  @override
  String get customPrompt => 'कस्टम प्रॉम्प्ट';

  @override
  String get dashboard => 'डैशबोर्ड';

  @override
  String get delete => 'हटाएँ';

  @override
  String get deleteAutomation => 'ऑटोमेशन हटाएँ';

  @override
  String deleteAutomationConfirm(Object app) {
    return '$app का ऑटोमेशन हटाएँ?';
  }

  @override
  String get deleteChat => 'चैट हटाएँ';

  @override
  String get deleteChatConfirm => 'यह बातचीत हटाएँ?';

  @override
  String deleteConfirmTitled(Object title) {
    return '\"$title\" हटाएँ?\nइसे वापस नहीं लाया जा सकता।';
  }

  @override
  String get deleteFailed => 'हटाना विफल';

  @override
  String get deleteReportBody =>
      'रिपोर्ट और उसके स्क्रीनशॉट हमेशा के लिए हट जाएँगे।';

  @override
  String get deleteReportTitle => 'रिपोर्ट हटाएँ?';

  @override
  String get deleted => 'हटाया गया';

  @override
  String get dependsOn => 'इस पर निर्भर';

  @override
  String get deploy => 'जारी करें';

  @override
  String get deployToProduction => 'प्रोडक्शन में जारी करें';

  @override
  String get deployToProductionBody =>
      'ऐप बिल्ड होकर Google Play पर सभी यूज़र के लिए प्रकाशित होगा।\n\nपहले internal/beta पर जाँच ज़रूर कर लें।';

  @override
  String get deployToProductionTitle => 'प्रोडक्शन में जारी करें?';

  @override
  String get descriptionHint => 'विवरण...';

  @override
  String get designDoc => 'डिज़ाइन दस्तावेज़';

  @override
  String get designDocHint => 'अपने ऐप की सोच, सुविधाएँ और लक्ष्य लिखें...';

  @override
  String get designDocSaved => 'डिज़ाइन दस्तावेज़ सहेजा गया';

  @override
  String get designDocShort => 'डिज़ाइन दस्तावेज़';

  @override
  String get designDocSubtitle =>
      'AI इस ऐप के हर काम में इसे संदर्भ की तरह इस्तेमाल करेगा।';

  @override
  String designDocTitle(Object app) {
    return 'डिज़ाइन दस्तावेज़ - $app';
  }

  @override
  String get designDocument => 'डिज़ाइन दस्तावेज़';

  @override
  String get designReview => 'डिज़ाइन समीक्षा';

  @override
  String get designReviewSubtitle => 'GDD, गेम के नियम और UX की जाँच';

  @override
  String get designReviewTaskCreated => 'डिज़ाइन समीक्षा कार्य बनाया गया';

  @override
  String get details => 'विवरण';

  @override
  String get detectingServer => 'सर्वर खोजा जा रहा है...';

  @override
  String get developer => 'डेवलपर';

  @override
  String get directServerUrlLan => 'सीधा सर्वर URL (LAN)';

  @override
  String get directiveHistory => 'निर्देशों का इतिहास';

  @override
  String get dismiss => 'हटाएँ';

  @override
  String get display => 'डिस्प्ले';

  @override
  String get doIt => 'करें';

  @override
  String get done => 'हो गया';

  @override
  String doneOfTotal(Object done, Object total) {
    return '$done / $total पूरे';
  }

  @override
  String durationLabelWith(Object seconds) {
    return 'अवधि: $seconds से.';
  }

  @override
  String get edit => 'बदलें';

  @override
  String editNamed(Object label) {
    return '$label बदलें';
  }

  @override
  String editTitleNamed(Object app) {
    return 'बदलें: $app';
  }

  @override
  String get editWorkerUrl => 'Worker URL बदलें';

  @override
  String get engine => 'इंजन';

  @override
  String engineChanged(Object previous, Object current) {
    return 'इंजन बदला: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return 'इंजन की पुष्टि हुई: $engine';
  }

  @override
  String get engineDetectionFailed => 'इंजन पहचाना नहीं जा सका';

  @override
  String get enhance => 'बेहतर बनाएँ';

  @override
  String get enhanceConfirmBody =>
      'AI दस्तावेज़ को फिर से लिखेगा। इसे वापस नहीं लाया जा सकता।';

  @override
  String enhanceConfirmTitle(Object label) {
    return '$label को बेहतर बनाएँ?';
  }

  @override
  String enhanceError(Object label, Object error) {
    return '$label बेहतर बनाने में त्रुटि: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return 'सर्वर पर $label को बेहतर बनाना शुरू हुआ...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return '$label बेहतर हो गया';
  }

  @override
  String get enhancementFailed => 'बेहतर बनाना विफल';

  @override
  String get enterConceptOrName => 'विचार या प्रोजेक्ट का नाम डालें';

  @override
  String get enterServerUrlDesc => 'अपने Auto Game Builder सर्वर का URL डालें';

  @override
  String get enterUrlInPhoneApp =>
      'दूर से जुड़ने के लिए फ़ोन ऐप में यह URL डालें';

  @override
  String get enterValidUrl => 'सही URL डालें (जैसे http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc => 'दूर से जुड़ने के लिए अपना Worker URL डालें';

  @override
  String errorWithMessage(Object error) {
    return 'त्रुटि: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return 'हर $minutes मि.';
  }

  @override
  String exitLabelWith(Object code) {
    return 'एग्ज़िट कोड: $code';
  }

  @override
  String get expandFoldersOrCreate => 'नीचे के फ़ोल्डर खोलें या नया ऐप बनाएँ';

  @override
  String get failed => 'विफल';

  @override
  String failedCountLabel(Object count) {
    return '$count विफल';
  }

  @override
  String get failedToBrainstorm => 'विचार-मंथन विफल';

  @override
  String get failedToCreateApp => 'ऐप नहीं बन सका';

  @override
  String get failedToCreateItem => 'आइटम नहीं बन सका';

  @override
  String get failedToCreateTestTask => 'टेस्ट कार्य नहीं बन सका';

  @override
  String get failedToDelete => 'हटाया नहीं जा सका';

  @override
  String get failedToLoadApp => 'ऐप लोड नहीं हो सका';

  @override
  String get failedToLoadAutomations => 'ऑटोमेशन लोड नहीं हो सके';

  @override
  String get failedToLoadLogs => 'लॉग लोड नहीं हो सके';

  @override
  String get failedToLoadTasks => 'कार्य लोड नहीं हो सके';

  @override
  String failedToLoadWithError(Object error) {
    return 'लोड नहीं हो सका: $error';
  }

  @override
  String get failedToRefreshApp => 'ऐप रीफ़्रेश नहीं हो सका';

  @override
  String get failedToRequestCodeCheck => 'कोड जाँच का अनुरोध विफल';

  @override
  String get failedToRequestIdeas => 'विचारों का अनुरोध विफल';

  @override
  String get failedToReset => 'रीस्टार्ट विफल';

  @override
  String get failedToRunTask => 'कार्य नहीं चल सका';

  @override
  String failedToSave(Object error) {
    return 'सहेजा नहीं जा सका: $error';
  }

  @override
  String get failedToStartReupload => 'दोबारा अपलोड शुरू नहीं हो सका';

  @override
  String failedToStartServer(Object error) {
    return 'सर्वर शुरू नहीं हो सका: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return 'शुरू नहीं हो सका: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return '$action शुरू नहीं हो सका';
  }

  @override
  String get failedToTriggerRun => 'रन शुरू नहीं हो सका';

  @override
  String get failedToUpdate => 'अपडेट नहीं हो सका';

  @override
  String get failedToUpdateAiAgent => 'AI एजेंट अपडेट नहीं हो सका';

  @override
  String get failedToUpdateMcp => 'MCP अपडेट नहीं हो सका';

  @override
  String get favoritesOnly => 'सिर्फ़ पसंदीदा';

  @override
  String get feedback => 'फ़ीडबैक';

  @override
  String fileTooLarge(Object max, Object files) {
    return 'बहुत बड़ा (अधिकतम $max MB): $files';
  }

  @override
  String get filterAll => 'सभी';

  @override
  String get filterClosed => 'बंद';

  @override
  String get filterOpen => 'खुली';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नतीजे',
      one: '1 नतीजा',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return '$time पूरा';
  }

  @override
  String finishedFailedAgo(Object time) {
    return '$time विफल';
  }

  @override
  String forceRefreshFailed(Object error) {
    return 'पूरा रीफ़्रेश विफल: $error';
  }

  @override
  String get forceRefreshTooltip =>
      'सर्वर से पूरा रीफ़्रेश करें (लोकल कैश साफ़ होगा)';

  @override
  String get fullAutoMode => 'पूरी तरह ऑटो मोड';

  @override
  String get fullAutoModeOn =>
      'AI कार्य पढ़ता है, ठीक करता है, नए विचार लाता है और दोहराता है';

  @override
  String get generate => 'बनाएँ';

  @override
  String get generateIdeas => 'विचार बनाएँ';

  @override
  String get generateIdeasHint => 'जैसे \"UI बेहतर करने के विचार\"';

  @override
  String get genre => 'शैली';

  @override
  String get genreAction => 'ऐक्शन';

  @override
  String get genreAny => 'कोई भी';

  @override
  String get genreArcade => 'आर्केड';

  @override
  String get genreCardGame => 'कार्ड गेम';

  @override
  String get genreIdleClicker => 'आइडल/क्लिकर';

  @override
  String get genrePuzzle => 'पहेली';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => 'सिमुलेशन';

  @override
  String get genreStrategy => 'रणनीति';

  @override
  String get genreTowerDefense => 'टावर डिफ़ेंस';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get googleAccount => 'Google खाता';

  @override
  String get hide => 'छिपाएँ';

  @override
  String highCount(Object count) {
    return '$count उच्च';
  }

  @override
  String get ideaGenerationRequested => 'विचार बनाने का अनुरोध किया गया';

  @override
  String get installed => 'इंस्टॉल है';

  @override
  String get intervalMinLabel => 'अंतराल (मि.): ';

  @override
  String get invalidQrData => 'QR कोड का डेटा गलत है';

  @override
  String get issueCreated => 'समस्या बनाई गई';

  @override
  String get issueTitleHint => 'समस्या का शीर्षक';

  @override
  String get issues => 'समस्याएँ';

  @override
  String get itemCreated => 'आइटम बनाया गया';

  @override
  String get justNow => 'अभी-अभी';

  @override
  String get language => 'भाषा';

  @override
  String get later => 'बाद में';

  @override
  String get links => 'लिंक';

  @override
  String get loginTagline => 'अपने गेम प्रोजेक्ट कहीं से भी संभालें';

  @override
  String get logs => 'लॉग';

  @override
  String get maintenanceOnly => 'सिर्फ़ रखरखाव';

  @override
  String get markAsCompleted => 'पूरा चिह्नित करें';

  @override
  String get markComplete => 'पूरा चिह्नित करें';

  @override
  String markCompleteConfirm(Object title) {
    return '\"$title\" को पूरा चिह्नित करें?';
  }

  @override
  String get markedAsCompleted => 'पूरा चिह्नित हुआ';

  @override
  String maxMinutes(Object minutes) {
    return 'अधिकतम $minutes मि.';
  }

  @override
  String get maxSessionMinLabel => 'अधिकतम सत्र (मि.): ';

  @override
  String get mcpConfiguredPerApp =>
      'MCP सर्वर हर ऐप के विवरण पेज पर सेट होते हैं।';

  @override
  String get mcpServers => 'MCP सर्वर';

  @override
  String mcpServersActive(Object count) {
    return 'MCP सर्वर ($count सक्रिय)';
  }

  @override
  String get mcpServersDesc => 'इस ऐप के सभी AI रन के लिए उपलब्ध टूल सर्वर';

  @override
  String mediumCount(Object count) {
    return '$count मध्यम';
  }

  @override
  String get moveBackToActive => 'वापस सक्रिय में लाएँ';

  @override
  String get moveToCompletedFolder => 'पूरे हुए फ़ोल्डर में ले जाएँ';

  @override
  String get nameIsRequired => 'नाम ज़रूरी है';

  @override
  String get needHelpSettingUp => 'सेटअप में मदद चाहिए?';

  @override
  String get newApp => 'नया ऐप';

  @override
  String get newAutomation => 'नया ऑटोमेशन';

  @override
  String get newChat => 'नई चैट';

  @override
  String get newItem => 'नया आइटम';

  @override
  String get newPrompt => 'नया प्रॉम्प्ट';

  @override
  String newReportsCount(Object count) {
    return '$count नई रिपोर्ट';
  }

  @override
  String get nextRunIn => 'अगला रन इतने समय में';

  @override
  String get noApiKeyFound =>
      'API कुंजी नहीं मिली: इसे बनाने के लिए सर्वर रीस्टार्ट करें';

  @override
  String get noAppsMatch => 'कोई ऐप मेल नहीं खाता';

  @override
  String get noAppsYet => 'अभी कोई ऐप नहीं';

  @override
  String get noArtBibleYet =>
      'अभी कोई आर्ट गाइड नहीं। रंग, फ़ॉन्ट और मनाही तय करने के लिए \"जोड़ें\" पर टैप करें।';

  @override
  String get noAutomationsMatchFilters =>
      'फ़िल्टर से कोई ऑटोमेशन मेल नहीं खाता';

  @override
  String get noAutomationsYet => 'अभी कोई ऑटोमेशन नहीं';

  @override
  String noBuildTargetsFor(Object type) {
    return '$type प्रोजेक्ट के लिए कोई बिल्ड लक्ष्य नहीं।';
  }

  @override
  String get noBuildsYet => 'अभी कोई बिल्ड नहीं';

  @override
  String get noChatsYet => 'अभी कोई चैट नहीं';

  @override
  String get noClaudeMdYet =>
      'अभी CLAUDE.md नहीं है। AI के लिए प्रोजेक्ट निर्देश लिखने के लिए \"जोड़ें\" पर टैप करें।';

  @override
  String get noDesignDocYet =>
      'अभी डिज़ाइन दस्तावेज़ नहीं है। ऐप की सोच लिखने के लिए \"जोड़ें\" पर टैप करें।';

  @override
  String get noDirectivesYet => 'अभी कोई निर्देश नहीं भेजा गया।';

  @override
  String get noFavoritePrompts => 'अभी कोई पसंदीदा प्रॉम्प्ट नहीं';

  @override
  String get noItemsFound => 'कोई आइटम नहीं मिला';

  @override
  String get noLogsFound => 'कोई लॉग नहीं मिला';

  @override
  String get noNewReports => 'कोई नई रिपोर्ट नहीं';

  @override
  String get noOpenReports => 'कोई खुली रिपोर्ट नहीं';

  @override
  String get noOpenTasksToDependOn => 'निर्भर होने के लिए कोई खुला कार्य नहीं';

  @override
  String get noPendingItems => 'काम करने के लिए कोई बाकी आइटम नहीं';

  @override
  String get noPromptHistory =>
      'अभी प्रॉम्प्ट का इतिहास नहीं है।\nइतिहास के लिए विचार बनाएँ।';

  @override
  String get noReportsHere => 'यहाँ कोई रिपोर्ट नहीं';

  @override
  String get noWorkerUrlDetected =>
      'settings.json में Worker URL नहीं मिला।\nदूर से पहुँच के लिए Cloudflare Worker सेट करें।';

  @override
  String get notAvailableShort => 'लागू नहीं';

  @override
  String get notConfigured => 'सेट नहीं है';

  @override
  String get notConnected => 'कनेक्ट नहीं है';

  @override
  String get notInstalled => 'इंस्टॉल नहीं है';

  @override
  String get notPaired => 'पेयर नहीं है';

  @override
  String get notSet => '(सेट नहीं)';

  @override
  String get notYetUploaded => 'अभी अपलोड नहीं हुआ';

  @override
  String get onHold => 'रोका हुआ';

  @override
  String get oneShotRunEndsIn => 'एक बार का रन इतने में खत्म';

  @override
  String oneTimeRunTriggered(Object app) {
    return '$app: एक बार का रन शुरू हुआ';
  }

  @override
  String openCountLabel(Object count) {
    return '$count खुली';
  }

  @override
  String get openPdf => 'PDF खोलें';

  @override
  String get openingPdf => 'PDF खुल रहा है…';

  @override
  String get orSeparator => 'या';

  @override
  String get output => 'आउटपुट';

  @override
  String get packageName => 'पैकेज का नाम';

  @override
  String get paired => 'पेयर है';

  @override
  String get pairedSuccessfully => 'पेयर हो गया!';

  @override
  String get perfProfileTaskCreated => 'परफ़ॉर्मेंस विश्लेषण कार्य बनाया गया';

  @override
  String get performanceProfile => 'परफ़ॉर्मेंस विश्लेषण';

  @override
  String get performanceProfileSubtitle => 'फ़्रेम गिरना, मेमोरी, लोड समय';

  @override
  String get photo => 'फ़ोटो';

  @override
  String get postpone => 'टालें';

  @override
  String postponedCount(Object count) {
    return 'टाले गए ($count)';
  }

  @override
  String get pressBackAgainToExit => 'बाहर जाने के लिए फिर से वापस दबाएँ';

  @override
  String get previousChat => 'पिछली चैट';

  @override
  String get priority => 'प्राथमिकता';

  @override
  String processingTasks(Object done, Object total) {
    return '$total में से $done कार्य चल रहा है...';
  }

  @override
  String get projectPath => 'प्रोजेक्ट का पथ';

  @override
  String get promptHistory => 'प्रॉम्प्ट इतिहास';

  @override
  String get promptHistoryTooltip => 'प्रॉम्प्ट इतिहास';

  @override
  String get publish => 'प्रकाशित करें';

  @override
  String get pullAndRebuild => 'कोड लाएँ और फिर बिल्ड करें';

  @override
  String get pullFailed => 'कोड लाना विफल';

  @override
  String get pullNow => 'अभी कोड लाएँ';

  @override
  String get pullOnly => 'सिर्फ़ कोड लाएँ';

  @override
  String purchaseFailed(Object error) {
    return 'खरीदारी विफल: $error';
  }

  @override
  String get putOnHoldForLater => 'बाद के लिए रोकें';

  @override
  String get pythonSectionDesc =>
      'सर्वर के ज़रिए स्क्रिप्ट चलाएँ और Python प्रोजेक्ट संभालें।';

  @override
  String get quickIssue => 'तुरंत समस्या';

  @override
  String get rePairWithQr => 'QR कोड से फिर पेयर करें';

  @override
  String get rebuild => 'फिर से बिल्ड करें';

  @override
  String get rebuildBody => 'शुरू से नया बिल्ड चलाएँ?';

  @override
  String get rebuildTitle => 'फिर से बिल्ड करें?';

  @override
  String get recentBuilds => 'हाल के बिल्ड';

  @override
  String get refresh => 'रीफ़्रेश करें';

  @override
  String refreshFailedShowingCached(Object message) {
    return 'रीफ़्रेश विफल: पिछला सिंक किया डेटा दिख रहा है। $message';
  }

  @override
  String get refreshedFromServer => 'सर्वर से रीफ़्रेश हुआ';

  @override
  String get reload => 'फिर लोड करें';

  @override
  String get reopen => 'फिर खोलें';

  @override
  String get reportBugOrSuggestion => 'बग बताएँ / सुझाव दें';

  @override
  String get reportBugSubtitle => 'बताएँ क्या ठीक करना या जोड़ना है';

  @override
  String get shareUsageStats => 'गुमनाम उपयोग आँकड़े साझा करें';

  @override
  String get shareUsageStatsDesc =>
      'सत्रों और खुली स्क्रीन की गुमनाम गिनती। प्रोजेक्ट का नाम, कार्य का टेक्स्ट या पथ नहीं।';

  @override
  String get reportConsent =>
      'मैं यह रिपोर्ट अपने डिवाइस की जानकारी (मॉडल, OS और ऐप वर्शन) के साथ डेवलपर को भेजने के लिए सहमत हूँ, ताकि समस्याएँ ठीक हो सकें।';

  @override
  String get reportHint => 'क्या हुआ, या आप क्या देखना चाहेंगे?';

  @override
  String get reportSentThanks => 'धन्यवाद! आपकी रिपोर्ट भेज दी गई।';

  @override
  String get reset => 'रीस्टार्ट करें';

  @override
  String get resetServer => 'सर्वर रीस्टार्ट करें';

  @override
  String get resetServerBody => 'बैकएंड सर्वर रीस्टार्ट होगा।';

  @override
  String resetServerRunningNote(Object count) {
    return 'चल रहे $count ऑटोमेशन पहले रोके जाएँगे, ताकि वे अपने आप फिर शुरू न हों।';
  }

  @override
  String get resumeActiveDevelopment => 'सक्रिय विकास फिर शुरू करें';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get retryUpload => 'अपलोड फिर आज़माएँ';

  @override
  String get reuploadStarted => 'दोबारा अपलोड शुरू हुआ';

  @override
  String get run => 'चलाएँ';

  @override
  String get runAgainBody =>
      'एक बार का रन पहले से चल रहा है, पर शायद AI जल्दी रुक गया हो। एक और रन शुरू करें?';

  @override
  String get runAgainTitle => 'फिर से चलाएँ?';

  @override
  String get runAnyway => 'फिर भी चलाएँ';

  @override
  String get runCheck => 'जाँच चलाएँ';

  @override
  String get runOnce => 'एक बार चलाएँ';

  @override
  String get runOnceInProgress => 'एक बार चलाएँ (जारी है)';

  @override
  String get running => 'चल रहा है';

  @override
  String get save => 'सहेजें';

  @override
  String get saveChanges => 'बदलाव सहेजें';

  @override
  String get saveEmptyGddBody => 'मौजूदा डिज़ाइन दस्तावेज़ मिट जाएगा।';

  @override
  String get saveEmptyGddTitle => 'खाली GDD सहेजें?';

  @override
  String get saving => 'सहेजा जा रहा है...';

  @override
  String scanError(Object error) {
    return 'स्कैन त्रुटि: $error';
  }

  @override
  String get scanForProjects => 'प्रोजेक्ट खोजें';

  @override
  String get scanPairingQrTitle => 'पेयरिंग QR कोड स्कैन करें';

  @override
  String get scanQrToPair => 'पेयर करने के लिए QR कोड स्कैन करें';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return '$found फ़ोल्डर देखे गए: $imported जोड़े, $skipped छोड़े';
  }

  @override
  String get scanThisQr => 'यह QR अपने फ़ोन से स्कैन करें';

  @override
  String get scanToInstall => 'फ़ोन पर इंस्टॉल करने के लिए स्कैन करें';

  @override
  String get scopeCheck => 'दायरा जाँच';

  @override
  String get scopeCheckSubtitle => 'कटौती सूची और व्यावहारिकता';

  @override
  String get scopeCheckTaskCreated => 'दायरा जाँच कार्य बनाया गया';

  @override
  String get screenshotsOptional => 'स्क्रीनशॉट (वैकल्पिक)';

  @override
  String get screenshotsTooLarge => 'स्क्रीनशॉट बड़े हैं: शायद एक हटाना पड़े।';

  @override
  String get searchAppsHint => 'ऐप खोजें...';

  @override
  String searchFilterChip(Object query) {
    return 'खोज: \"$query\"';
  }

  @override
  String get searchHint => 'खोजें...';

  @override
  String get sectionAiAgents => 'AI एजेंट';

  @override
  String get sectionGameEngines => 'गेम इंजन';

  @override
  String get sectionPaths => 'पथ';

  @override
  String get sectionServices => 'सेवाएँ';

  @override
  String get sectionSystemTools => 'सिस्टम टूल';

  @override
  String get selectAnApp => 'ऐप चुनें';

  @override
  String get selectAnAppFirst => 'पहले ऐप चुनें';

  @override
  String get selectApp => 'ऐप चुनें';

  @override
  String get selectAppForContext =>
      'संदर्भ के लिए ऐप चुनें, या सामान्य सवाल पूछें';

  @override
  String get selectAppToViewItems => 'आइटम देखने के लिए ऐप चुनें';

  @override
  String get selectCategoriesOrPrompt =>
      'श्रेणियाँ चुनें या अपना प्रॉम्प्ट लिखें।';

  @override
  String get sendReport => 'रिपोर्ट भेजें';

  @override
  String get sending => 'भेजा जा रहा है…';

  @override
  String get server => 'सर्वर';

  @override
  String get serverConfiguration => 'सर्वर कॉन्फ़िगरेशन';

  @override
  String get serverConnection => 'सर्वर कनेक्शन';

  @override
  String serverReturnedStatus(Object status) {
    return 'सर्वर ने स्थिति $status लौटाई';
  }

  @override
  String get serverStarted => 'सर्वर शुरू हो गया!';

  @override
  String get serverStartedHealthFailed =>
      'सर्वर शुरू हुआ, पर उसकी जाँच विफल रही';

  @override
  String get serverStopped => 'सर्वर रुक गया';

  @override
  String get serverUnreachable => 'सर्वर तक पहुँच नहीं';

  @override
  String get serverUrl => 'सर्वर URL';

  @override
  String get sessionEndsIn => 'सत्र इतने में खत्म';

  @override
  String get sessionRefreshed => 'सत्र नया हुआ: हाल का संदर्भ रखा गया';

  @override
  String get settings => 'सेटिंग';

  @override
  String get settingsJsonNotFound => 'settings.json नहीं मिली';

  @override
  String get settingsJsonRestartNote =>
      'settings.json: बदलाव के बाद सर्वर रीस्टार्ट करें';

  @override
  String get settingsSavedRestart =>
      'सेटिंग सहेजी गईं: लागू करने के लिए सर्वर रीस्टार्ट करें';

  @override
  String get setupInstructions => 'सेटअप निर्देश';

  @override
  String get setupServerFirst => 'पहले अपने PC पर सर्वर सेट करें';

  @override
  String get setupStepCloneRepo => 'रिपॉज़िटरी क्लोन करें:';

  @override
  String get setupStepEnterUrl =>
      'टर्मिनल में दिखा URL डालें (जैसे http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => 'ज़रूरी पैकेज इंस्टॉल करें:';

  @override
  String get setupStepInstallPython => 'अपने PC पर Python 3.10+ इंस्टॉल करें';

  @override
  String get setupStepRunWizard => 'सेटअप विज़ार्ड चलाएँ:';

  @override
  String get setupStepStartServer => 'सर्वर शुरू करें:';

  @override
  String get show => 'दिखाएँ';

  @override
  String get showAll => 'सभी दिखाएँ';

  @override
  String get showAppIcons => 'ऐप आइकन दिखाएँ';

  @override
  String get showAppIconsDesc =>
      'डैशबोर्ड पर सामान्य आइकन की जगह ऐप के असली आइकन दिखाएँ';

  @override
  String get showPairingQr => 'पेयरिंग QR कोड दिखाएँ';

  @override
  String get signInCancelled => 'साइन-इन रद्द हुआ';

  @override
  String signInFailed(Object error) {
    return 'साइन-इन विफल: $error';
  }

  @override
  String get signInWithGoogle => 'Google से साइन इन करें';

  @override
  String get signOut => 'साइन आउट करें';

  @override
  String get signingIn => 'साइन इन हो रहा है...';

  @override
  String get start => 'शुरू करें';

  @override
  String get startBuildFromCardAbove => 'ऊपर के कार्ड से बिल्ड शुरू करें';

  @override
  String get startServer => 'सर्वर शुरू करें';

  @override
  String get startServerNotFound => 'start_server.py नहीं मिली';

  @override
  String get status => 'स्थिति';

  @override
  String get statusActive => 'सक्रिय';

  @override
  String get statusBuilt => 'बिल्ड हुए';

  @override
  String get statusBuiltLower => 'बिल्ड हुआ';

  @override
  String get statusCompleted => 'पूरे हुए';

  @override
  String get statusDivided => 'बाँटा गया';

  @override
  String get statusDone => 'हो गया';

  @override
  String get statusFailedLower => 'विफल';

  @override
  String statusFilterChip(Object value) {
    return 'स्थिति: $value';
  }

  @override
  String get statusInProgress => 'जारी है';

  @override
  String get statusPending => 'बाकी';

  @override
  String get statusPendingLower => 'बाकी';

  @override
  String get statusPostponed => 'टाला गया';

  @override
  String get stop => 'रोकें';

  @override
  String get stopServer => 'सर्वर रोकें';

  @override
  String get stoppedLabel => 'रुका हुआ';

  @override
  String stuckSuffix(Object time) {
    return '$time अटका है';
  }

  @override
  String get studioReviews => 'स्टूडियो समीक्षाएँ';

  @override
  String get submit => 'भेजें';

  @override
  String get submitting => 'भेजा जा रहा है...';

  @override
  String get suggestApiBackend => 'API और बैकएंड';

  @override
  String get suggestFeatureIntegration => 'सुविधाएँ जोड़ना';

  @override
  String get suggestFixFailures => 'विफलताएँ ठीक करें';

  @override
  String get suggestGddAligned => 'GDD के अनुसार';

  @override
  String get suggestImproveCodebase => 'कोड सुधारें';

  @override
  String get suggestNextMilestone => 'अगला पड़ाव';

  @override
  String get suggestPerformanceBoost => 'परफ़ॉर्मेंस बढ़ाएँ';

  @override
  String get suggestRevenueIdeas => 'कमाई के विचार';

  @override
  String get suggestSecurityHardening => 'सुरक्षा मज़बूत करें';

  @override
  String get suggestTaskPrioritization => 'कार्यों की प्राथमिकता';

  @override
  String get suggestTestingQa => 'टेस्टिंग और QA';

  @override
  String get suggestUserEngagement => 'यूज़र जुड़ाव';

  @override
  String get suggestUxPolish => 'UX निखारें';

  @override
  String get suggestedForYou => 'आपके लिए सुझाव';

  @override
  String get summary => 'सारांश';

  @override
  String get supportDevelopment => 'विकास में सहयोग करें';

  @override
  String get supportDevelopmentDesc =>
      'ऐप पसंद आया? विकास में सहयोग करने पर विचार करें!';

  @override
  String get syncFailed => 'सिंक विफल';

  @override
  String syncedAgo(Object time) {
    return '$time सिंक हुआ';
  }

  @override
  String get tapPlusToCreateAutomation =>
      'पहला ऑटोमेशन बनाने के लिए + पर टैप करें';

  @override
  String get tapPlusToStartConversation =>
      'बातचीत शुरू करने के लिए + पर टैप करें';

  @override
  String get tapToAddLongPressToEdit =>
      'जोड़ने के लिए टैप करें, बदलने के लिए दबाए रखें';

  @override
  String get tapToOpenLongPressToEdit =>
      'खोलने के लिए टैप करें, बदलने के लिए दबाए रखें';

  @override
  String get tapToRedetectEngine => 'डिस्क से इंजन फिर पहचानने के लिए टैप करें';

  @override
  String taskLabelWith(Object task) {
    return 'कार्य: $task';
  }

  @override
  String get taskOverview => 'कार्यों की झलक';

  @override
  String get taskResetToPending => 'कार्य फिर से बाकी में आया';

  @override
  String get tasks => 'कार्य';

  @override
  String get techDebtScan => 'तकनीकी कर्ज़ जाँच';

  @override
  String get techDebtScanSubtitle => 'बहुत बड़ी स्क्रिप्ट, दोहराव, TODO';

  @override
  String get techDebtTaskCreated => 'तकनीकी कर्ज़ कार्य बनाया गया';

  @override
  String get tellUsMore => 'और बताएँ';

  @override
  String get test => 'जाँचें';

  @override
  String get testConnection => 'कनेक्शन जाँचें';

  @override
  String get testTaskCreated => 'टेस्ट कार्य बनाया गया';

  @override
  String get testing => 'जाँच हो रही है...';

  @override
  String get theme => 'थीम';

  @override
  String get thinking => 'सोच रहा है...';

  @override
  String timeDaysAgo(Object days) {
    return '$days दिन पहले';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours घंटे पहले';
  }

  @override
  String get timeJustNow => 'अभी-अभी';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes मि. पहले';
  }

  @override
  String timeMonthsAgo(Object months) {
    return '$months महीने पहले';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return '$seconds से. पहले';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return '$weeks हफ़्ते पहले';
  }

  @override
  String get titleHint => 'शीर्षक';

  @override
  String get titleIsRequired => 'शीर्षक ज़रूरी है';

  @override
  String get trackAlpha => 'अल्फ़ा';

  @override
  String get trackBeta => 'बीटा';

  @override
  String get trackInternal => 'आंतरिक';

  @override
  String get trackProd => 'प्रोडक्शन';

  @override
  String triggeredOfItems(Object done, Object total) {
    return '$total में से $done आइटम शुरू हुए';
  }

  @override
  String get tryChangingFilters => 'श्रेणी या स्थिति का फ़िल्टर बदलकर देखें';

  @override
  String get type => 'प्रकार';

  @override
  String get typeBug => 'बग';

  @override
  String get typeFeature => 'सुविधा';

  @override
  String typeFilterChip(Object value) {
    return 'प्रकार: $value';
  }

  @override
  String get typeFix => 'सुधार';

  @override
  String get typeIdea => 'विचार';

  @override
  String get typeIssue => 'समस्या';

  @override
  String get updateAvailable => 'अपडेट उपलब्ध है';

  @override
  String get updateAvailableBody =>
      'GitHub पर नया वर्शन उपलब्ध है।\nअपडेट के लिए नया कोड लाएँ और फिर बिल्ड करें।';

  @override
  String get updateFailed => 'अपडेट विफल';

  @override
  String updatedAgo(Object time) {
    return '$time अपडेट हुआ';
  }

  @override
  String updatedNamed(Object label) {
    return '$label अपडेट हुआ';
  }

  @override
  String get uploadToGooglePlay => 'Google Play पर अपलोड करें';

  @override
  String urgentCountLabel(Object count) {
    return '$count बहुत ज़रूरी';
  }

  @override
  String get urgentLabel => 'बहुत ज़रूरी';

  @override
  String get userFallback => 'यूज़र';

  @override
  String get version => 'वर्शन';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => 'विफल कार्य देखें';

  @override
  String get viewIssues => 'समस्याएँ देखें';

  @override
  String get viewOnGitHub => 'GitHub पर देखें';

  @override
  String get warningPublishesToAll =>
      'चेतावनी: यह सभी यूज़र के लिए प्रकाशित होगा!';

  @override
  String get webDeploy => 'वेब पर जारी करना';

  @override
  String get webDeploySectionDesc =>
      'सर्वर के ज़रिए वेब ऐप बिल्ड करें और जारी करें।';

  @override
  String get website => 'वेबसाइट';

  @override
  String get whatIsThis => 'यह क्या है?';

  @override
  String get workOnAll => 'सब पर काम करें';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n($count रुके आइटम छोड़ दिए जाएँगे।)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return 'सभी $count बाकी आइटम पर AI चलाएँ?\nवे एक के बाद एक चलेंगे।';
  }

  @override
  String get workOnAllPending => 'सभी बाकी आइटम पर काम करें';

  @override
  String get workOnThis => 'इस पर काम करें';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return '$agent चलाएँ:\n\"$title\"';
  }

  @override
  String get workerUrl => 'Worker URL';

  @override
  String get workerUrlAutoDetected =>
      'settings.json से अपने आप मिला (सिर्फ़ पढ़ने के लिए)';

  @override
  String get workerUrlCopied => 'Worker URL कॉपी हुआ';

  @override
  String get workerUrlHelp => 'यह URL डेस्कटॉप ऐप या सर्वर एडमिन से लें';

  @override
  String get workerUrlSaved => 'Worker URL सहेजा गया';

  @override
  String get workerUrlSetHint =>
      'server/config/settings.json में cloudflare.worker_url सेट करें';

  @override
  String get youreAllSet => 'सब तैयार है!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet =>
      'अभी AGENTS.md नहीं है। AI के लिए प्रोजेक्ट निर्देश लिखने के लिए \"जोड़ें\" पर टैप करें।';

  @override
  String get cannotSaveEmptyAgentsMd => 'खाली AGENTS.md सहेजी नहीं जा सकती';

  @override
  String get agentsMdSaved => 'AGENTS.md सहेजी गई';

  @override
  String get reportEmailLabel => 'ई-मेल (वैकल्पिक)';

  @override
  String get reportEmailHint => 'जवाब चाहिए तो अपना ई-मेल लिखें';

  @override
  String get reportEmailNote =>
      'सिर्फ़ इस रिपोर्ट का जवाब देने के लिए। गुमनाम रहने के लिए खाली छोड़ें।';

  @override
  String get reportEmailInvalid => 'यह ई-मेल पता नहीं लगता।';

  @override
  String get reportReply => 'जवाब दें';

  @override
  String reportReplySubject(String app) {
    return '$app पर आपकी रिपोर्ट के बारे में';
  }

  @override
  String get navDelivery => 'डिलीवरी';

  @override
  String get navBuckets => 'बकेट';

  @override
  String get deliveryModeTooltip => 'डिलीवरी मोड';

  @override
  String get apiKeyRefusedBanner =>
      'API कुंजी अस्वीकार हुई: सेटिंग में ठीक करने के लिए टैप करें';

  @override
  String get errOffline => 'सर्वर तक पहुँच नहीं: अपना कनेक्शन जाँचें';

  @override
  String get errTimeout =>
      'सर्वर ने जवाब देने में बहुत समय लिया: फिर कोशिश करें';

  @override
  String errGatewayTimeout(int status) {
    return 'सर्वर ने समय पर जवाब नहीं दिया (गेटवे टाइमआउट $status)';
  }

  @override
  String errGateway(int status) {
    return 'गेटवे के पीछे सर्वर तक पहुँच नहीं (त्रुटि $status): देखें कि वह चल रहा है';
  }

  @override
  String errServer(int status) {
    return 'सर्वर त्रुटि ($status): बाद में कोशिश करें';
  }

  @override
  String errUnauthorized(int status) {
    return 'अनुमति नहीं ($status): सेटिंग में API कुंजी जाँचें';
  }

  @override
  String errNotFound(int status) {
    return 'सर्वर पर नहीं मिला ($status)';
  }

  @override
  String errRateLimited(int status) {
    return 'बहुत ज़्यादा अनुरोध ($status): थोड़ा रुककर फिर कोशिश करें';
  }

  @override
  String errTooLarge(int status) {
    return 'सर्वर के लिए बहुत बड़ा ($status)';
  }

  @override
  String errRejected(int status) {
    return 'सर्वर ने अनुरोध अस्वीकार किया ($status)';
  }

  @override
  String get errBadResponse => 'सर्वर का जवाब ऐप पढ़ नहीं सका';

  @override
  String get errUnknown => 'अनुरोध विफल: फिर कोशिश करें';

  @override
  String bucketsCounting(String bucket) {
    return '$bucket की गिनती हो रही है...';
  }

  @override
  String get bucketsTakedownTitle => 'हटाना (नया + पुराना)';

  @override
  String get bucketsDeleteForeverTitle => 'हमेशा के लिए हटाएँ';

  @override
  String bucketsDeleteWarning(int count) {
    return '$count ऑब्जेक्ट हटाए जाएँगे। इसे वापस नहीं लाया जा सकता।';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return '$count कुंजियों का पुराने जुड़वाँ में कोई मेल नहीं: वे सिर्फ़ इस बकेट से हटेंगी।';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return 'पुष्टि के लिए बकेट का नाम लिखें: $bucket';
  }

  @override
  String get bucketsTakedown => 'हटाना';

  @override
  String bucketsDeleted(int count) {
    return '$count ऑब्जेक्ट हटाए गए';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return '$count ऑब्जेक्ट हटाए गए, जिनमें $twin पुराने जुड़वाँ से';
  }

  @override
  String bucketsCopySource(String path) {
    return 'स्रोत: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return 'स्रोत फ़ोल्डर: $path';
  }

  @override
  String get bucketsWholeBucket => '(पूरा बकेट)';

  @override
  String get bucketsCopyNote =>
      'कॉपी स्टोरेज सेवा के अंदर होती है: फ़ोन से कोई डेटा नहीं गुज़रता।';

  @override
  String get bucketsTargetKey => 'लक्ष्य कुंजी';

  @override
  String get bucketsTargetPrefix => 'लक्ष्य उपसर्ग';

  @override
  String bucketsCopyStarted(String op) {
    return 'कॉपी शुरू हुई ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => 'हेडर ठीक करें';

  @override
  String bucketsFixHeadersBody(String path) {
    return '$path के ऑब्जेक्ट का Cache-Control हेडर जाँचा जाता है; मानक से अलग ऑब्जेक्ट वहीं फिर से लिखा जाता है (Content-Type वही रहता है)। कुछ भी डाउनलोड नहीं होता।\n\nजानबूझकर बदलने योग्य रखे उपसर्ग छोड़ दिए जाते हैं।';
  }

  @override
  String bucketsFixStarted(String op) {
    return 'हेडर सुधार शुरू हुआ ($op)';
  }

  @override
  String get bucketsOperations => 'कार्रवाइयाँ';

  @override
  String get bucketsNoOperations => 'अभी कोई कार्रवाई नहीं';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  ठीक $ok  ·  विफल $failed';
  }

  @override
  String get bucketsTwinDiffRunning => 'जुड़वाँ से अंतर निकाला जा रहा है...';

  @override
  String get bucketsLocalDiffRunning => 'लोकल अंतर निकाला जा रहा है...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (पुराना जुड़वाँ)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return 'लोकल भेजा गया फ़ोल्डर <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => 'पुराने जुड़वाँ में नहीं';

  @override
  String get bucketsMissingInBucket => 'बकेट में नहीं';

  @override
  String get bucketsOnlyInLegacy => 'सिर्फ़ पुराने जुड़वाँ में';

  @override
  String get bucketsOnlyInBucket => 'सिर्फ़ बकेट में';

  @override
  String get bucketsSizeMismatch => 'आकार अलग है';

  @override
  String get bucketsUnmapped => 'मेल नहीं (कोई नियम नहीं)';

  @override
  String get bucketsDerived => 'बकेट में बने (थंबनेल)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => 'इस फ़ोल्डर के हेडर ठीक करें';

  @override
  String get bucketsDiffs => 'अंतर';

  @override
  String get bucketsTwinDiff => 'पुराने जुड़वाँ से अंतर';

  @override
  String get bucketsLocalDiff => 'लोकल फ़ोल्डर से अंतर';

  @override
  String get bucketsIntro =>
      'बकेट वह भंडार है जिसका नाम उसकी सामग्री पर है। गिनती माँगने पर होती है (सिर्फ़ सूची, कुछ डाउनलोड नहीं)।';

  @override
  String get bucketsBadgeLegacy => 'पुराना';

  @override
  String get bucketsBadgePrivate => 'निजी';

  @override
  String get bucketsBadgeContent => 'सामग्री';

  @override
  String get bucketsNotCounted => 'गिना नहीं गया';

  @override
  String bucketsObjectCount(int count) {
    return '$count ऑब्जेक्ट';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return 'जुड़वाँ: $twin';
  }

  @override
  String get bucketsCount => 'गिनें';

  @override
  String get bucketsEmptyFolder => 'यह फ़ोल्डर खाली है';

  @override
  String get bucketsTruncated => 'सूची अधूरी है: छोटा फ़ोल्डर खोलें';

  @override
  String bucketsSelectedCount(int count) {
    return '$count चुने गए';
  }

  @override
  String get bucketsClearSelection => 'चयन हटाएँ';

  @override
  String get bucketsTakedownTooltip => 'हटाना (पुराने जुड़वाँ से भी)';

  @override
  String get bucketsSize => 'आकार';

  @override
  String get bucketsContentType => 'प्रकार';

  @override
  String get bucketsModified => 'बदला गया';

  @override
  String get bucketsNone => '(कोई नहीं)';

  @override
  String get bucketsMutableOnPurpose =>
      'जानबूझकर बदलने योग्य: कोई मानक लागू नहीं';

  @override
  String bucketsHeaderOk(String kind) {
    return 'कैश मानक के अनुसार ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return 'मानक: $expected';
  }

  @override
  String get bucketsLegacyTwin => 'पुराना जुड़वाँ';

  @override
  String get bucketsAddressCopied => 'पता कॉपी हुआ';

  @override
  String get bucketsCopyAddress => 'पता कॉपी करें';

  @override
  String get bucketsOpen => 'खोलें';

  @override
  String get bucketsPrivateNoAddress =>
      'यह बकेट निजी है: इसका कोई सार्वजनिक पता नहीं';

  @override
  String get kindCard => 'कार्ड';

  @override
  String get assetCodeMode => 'कोड मोड';

  @override
  String get deliveryPoolNeverRan => 'कभी नहीं चला';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (परीक्षण)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · $total चित्र, $valid सही, $tagged टैग वाले, $failed विफल';
  }

  @override
  String get reportErrEmpty => 'पहले संदेश लिखें।';

  @override
  String get reportErrTooLarge =>
      'अटैचमेंट बहुत बड़े हैं। एक हटाकर फिर कोशिश करें।';

  @override
  String deliverySavedLive(Object time) {
    return 'सहेजा गया और लाइव है ($time): गिनती रीफ़्रेश हो रही है';
  }

  @override
  String get deliveryReindexTitle => 'मेटाडेटा फिर पढ़ें';

  @override
  String get deliveryReindexBody =>
      'उन चित्रों के लिए जिनका EXIF बकेट में बदला है। फ़ाइल नाम कॉमा से अलग करके लिखें (जैसे 12.jpg, 340.jpg); पूरा Generic फिर पढ़ने के लिए खाली छोड़ें (~1500 फ़ाइलें, कुछ मिनट)।';

  @override
  String get deliveryReindexNames => 'फ़ाइल नाम';

  @override
  String get deliveryReindexAction => 'पढ़ें';

  @override
  String deliveryReindexed(Object count) {
    return '$count चित्र फिर पढ़े गए: सूचियाँ रीफ़्रेश हुईं';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return '$count चित्र फिर पढ़े गए, $missing नहीं मिले: सूचियाँ रीफ़्रेश हुईं';
  }

  @override
  String get deliveryDryRunStarted =>
      'परीक्षण शुरू हुआ: इससे सिर्फ़ रिपोर्ट बनेगी';

  @override
  String get deliveryNormalizeStarted => 'सामान्यीकरण शुरू हुआ';

  @override
  String get deliveryCancelRequested => 'रद्द करने का अनुरोध किया गया';

  @override
  String get deliveryNeverSaved => 'कभी सहेजा नहीं गया';

  @override
  String get deliveryPoolJigsaw => 'Jigsaw संग्रह';

  @override
  String get deliveryPoolCards => 'कार्ड';

  @override
  String get deliveryPoolEvents => 'इवेंट';

  @override
  String get deliveryEvent => 'इवेंट';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return '$pool संग्रह: $total चित्र, $tagged टैग वाले, $untagged बिना टैग';
  }

  @override
  String get deliverySaveBeforeSwitch => 'संग्रह बदलने से पहले बदलाव सहेजें।';

  @override
  String get deliveryReindexTooltip => 'मेटाडेटा फिर पढ़ें (अगर EXIF बदला है)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return 'पिछला नियम: $time  ·  डिफ़ॉल्ट रूप से दिए गए: $served / $total';
  }

  @override
  String get deliveryIntro =>
      'स्विच बंद = उस मान वाले चित्र सूची से हट जाते हैं। सहेजते ही लागू होता है और अब हर कलेक्शन / डेक को फ़िल्टर करता है; नियमों से छूटा आइटम ब्लॉक सूची से बंद होता है।';

  @override
  String get deliveryNormalizeTitle => 'सामान्यीकरण: छूटे टैग बनाएँ';

  @override
  String get deliveryDryRun => 'परीक्षण';

  @override
  String get deliveryNormalizeNoStatus =>
      'स्थिति उपलब्ध नहीं: सर्वर ने /api/normalize/status का जवाब नहीं दिया';

  @override
  String deliveryIndex(Object index) {
    return 'इंडेक्स: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return 'पिछला रन: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => 'सभी ऐप (सबके लिए)';

  @override
  String deliveryBlockTitle(Object scope) {
    return 'ब्लॉक · $scope';
  }

  @override
  String get deliveryOpenList => 'सूची खोलें';

  @override
  String get deliveryBlockIntro =>
      'सबके लिए ब्लॉक हर ऐप में लागू होता है; सिर्फ़ एक ऐप में ब्लॉक करने के लिए उसे चुनें। नियमों के बाद लागू होता है।';

  @override
  String get deliveryBlockEmpty =>
      'इस संग्रह में ब्लॉक करने को कुछ नहीं (बकेट खाली है)।';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return '$count आइटम · $tagged/$count टैग वाले';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return '$count आइटम · $tagged/$count टैग वाले · सब ब्लॉक';
  }

  @override
  String get deliveryAppsHint => 'ऐप: उस ऐप का नियम बदलने के लिए टैप करें';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return 'डिफ़ॉल्ट  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      'डिफ़ॉल्ट नियम: ?app= न भेजने वाले पुराने वर्शन और बिना अपने नियम वाले ऐप';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return '$app के लिए अलग नियम';
  }

  @override
  String get deliveryCustomRuleOn => 'डिफ़ॉल्ट पर लौटने के लिए बंद करें';

  @override
  String get deliveryCustomRuleOff =>
      'बंद: डिफ़ॉल्ट नियम लागू है। चालू करने पर डिफ़ॉल्ट की कॉपी से शुरू होता है।';

  @override
  String get deliveryScopeTitle => 'सिर्फ़ चुने हुए कलेक्शन';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return '$selected/$total कलेक्शन: नए प्रकाशित कलेक्शन इस ऐप तक नहीं पहुँचते';
  }

  @override
  String get deliveryScopeOff =>
      'बंद: हर नया प्रकाशित कलेक्शन इस ऐप तक भी पहुँचता है';

  @override
  String get deliveryScopeNone =>
      'कुछ नहीं चुना: खाली सूची सहेजी नहीं जाती, नियम \"सभी\" पर लौट आता है।';

  @override
  String get deliveryRulesEnabled => 'नियम चालू';

  @override
  String get deliveryRulesEnabledHint =>
      'बंद = ये नियम कुछ भी फ़िल्टर नहीं करते';

  @override
  String get deliveryServeUntagged => 'बिना टैग वाले चित्र दें';

  @override
  String deliveryUntaggedCount(Object count) {
    return '$count चित्रों में मेटाडेटा नहीं है';
  }

  @override
  String get deliveryQuick => 'तुरंत:';

  @override
  String deliveryOffCount(Object count) {
    return '$count बंद';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · $count मान';
  }

  @override
  String get deliveryUnsaved => 'कुछ बदलाव सहेजे नहीं गए हैं';

  @override
  String get deliveryInSync => 'सर्वर जैसा ही';

  @override
  String get deliverySavePublish => 'सहेजें और प्रकाशित करें';

  @override
  String get notesTab => 'नोट';

  @override
  String get filterUnread => 'नहीं पढ़े';

  @override
  String get noNotices => 'अभी कोई नोट नहीं';

  @override
  String get noUnreadNotices => 'कोई नहीं पढ़ा नोट नहीं';

  @override
  String get markUnread => 'नहीं पढ़ा चिह्नित करें';

  @override
  String get deleteNoticeTitle => 'नोट हटाएँ?';

  @override
  String get deleteNoticeBody => 'यह नोट हमेशा के लिए हट जाएगा।';

  @override
  String get usersTitle => 'यूज़र';

  @override
  String get usersManage => 'यूज़र संभालें';

  @override
  String get usersManageSubtitle =>
      'सदस्य जोड़ें, नई कुंजी दें, कुंजी बंद करें';

  @override
  String get agbAccountTitle => 'सर्वर खाता';

  @override
  String signedInAs(Object name) {
    return '$name के रूप में साइन इन';
  }

  @override
  String get roleAdmin => 'एडमिन';

  @override
  String get roleMember => 'सदस्य';

  @override
  String get usersAddMember => 'सदस्य जोड़ें';

  @override
  String get usersName => 'नाम';

  @override
  String get usersProjectsRoot => 'सर्वर पर प्रोजेक्ट फ़ोल्डर';

  @override
  String get usersProjectsRootHint =>
      'इस सदस्य के नए ऐप इसी फ़ोल्डर में बनते हैं';

  @override
  String get usersCreate => 'बनाएँ';

  @override
  String get usersNameRequired => 'नाम डालें';

  @override
  String usersKeyTitle(Object name) {
    return '$name की कुंजी';
  }

  @override
  String get usersKeyOnce =>
      'यह कुंजी सिर्फ़ एक बार दिखती है। अभी कॉपी करें और निजी तौर पर भेजें।';

  @override
  String get usersCopyKey => 'कुंजी कॉपी करें';

  @override
  String get usersKeyCopied => 'कॉपी हुई';

  @override
  String get usersScanToPair =>
      'सदस्य के फ़ोन पर: सेटिंग > पेयर करने के लिए QR स्कैन करें।';

  @override
  String usersAppCount(int count) {
    return 'ऐप: $count';
  }

  @override
  String get usersInactive => 'निष्क्रिय';

  @override
  String get usersDeactivate => 'निष्क्रिय करें';

  @override
  String usersDeactivateTitle(Object name) {
    return '$name को निष्क्रिय करें?';
  }

  @override
  String get usersDeactivateBody =>
      'उनकी कुंजी तुरंत काम करना बंद कर देगी। उनके ऐप सर्वर पर रहेंगे।';

  @override
  String get usersRotateKey => 'नई कुंजी';

  @override
  String usersRotateTitle(Object name) {
    return '$name को नई कुंजी दें?';
  }

  @override
  String get usersRotateBody => 'मौजूदा कुंजी तुरंत काम करना बंद कर देगी।';

  @override
  String get usersEmpty => 'अभी कोई यूज़र नहीं';

  @override
  String buildStartedBy(Object name) {
    return '$name ने शुरू किया';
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
  String get storeNotOnStore => 'अभी स्टोर पर नहीं है';

  @override
  String get storeNotChecked => 'अभी जाँचा नहीं गया';

  @override
  String get trackProduction => 'प्रोडक्शन';

  @override
  String get trackLive => 'लाइव';

  @override
  String get trackApproved => 'मंज़ूर, रिलीज़ के लिए तैयार';

  @override
  String get storeNotReleasedYet => 'अभी रिलीज़ नहीं हुआ';

  @override
  String get trackReview => 'समीक्षा में';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => 'तैयार हो रहा है';

  @override
  String get storeRefreshStatus => 'स्टोर की स्थिति रीफ़्रेश करें';

  @override
  String storeLastChecked(Object time) {
    return 'पिछली जाँच $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return 'पिछली जाँच विफल: $error';
  }

  @override
  String get storeShowDetails => 'स्टोर विवरण दिखाएँ';

  @override
  String get storeHideDetails => 'स्टोर विवरण छिपाएँ';

  @override
  String get storeNoBuildAttached => 'कोई बिल्ड नहीं जुड़ा';

  @override
  String storeActionFailed(Object error) {
    return 'विफल: $error';
  }

  @override
  String get promoteToProduction => 'प्रोडक्शन में ले जाएँ';

  @override
  String get promoteChooseSource => 'कौन सा ट्रैक प्रोडक्शन में जाए?';

  @override
  String promoteBody(Object version, Object track) {
    return '$track का वर्शन $version सभी यूज़र के लिए प्रोडक्शन में जाएगा। कुछ भी दोबारा बिल्ड नहीं होगा।';
  }

  @override
  String get promoteNoSource =>
      'किसी ट्रैक में आगे बढ़ाने लायक लाइव रिलीज़ नहीं है।';

  @override
  String get promoteConfirm => 'आगे बढ़ाएँ';

  @override
  String promoteDone(Object version, Object track) {
    return 'वर्शन $version अब $track पर है।';
  }

  @override
  String get submitForReview => 'समीक्षा के लिए भेजें';

  @override
  String get submitReviewTitle => 'App Review को भेजें?';

  @override
  String submitReviewBody(Object version) {
    return 'वर्शन $version समीक्षा के लिए Apple को भेजा जाएगा। मंज़ूरी के बाद यह App Store के हर यूज़र के लिए लाइव हो सकता है। इस ऐप से इसे वापस नहीं लिया जा सकता।';
  }

  @override
  String get submitReviewConfirm => 'हाँ, भेजें';

  @override
  String submitReviewDone(Object version) {
    return 'वर्शन $version समीक्षा के लिए भेजा गया।';
  }

  @override
  String get tryDemo => 'डेमो आज़माएँ';

  @override
  String get tryDemoSubtitle =>
      'नमूना डेटा के साथ हर स्क्रीन देखें। सर्वर की ज़रूरत नहीं।';

  @override
  String get demoBanner => 'डेमो: नमूना डेटा, कार्रवाइयाँ नकली हैं';

  @override
  String get exitDemo => 'डेमो से बाहर जाएँ';

  @override
  String get signInWithApple => 'Apple से साइन इन करें';

  @override
  String get continueWithoutAccount => 'बिना खाते के जारी रखें';

  @override
  String get continueWithoutAccountHint =>
      'सब कुछ काम करता है। आपकी सर्वर सूची इसी डिवाइस पर रहती है; आप बाद में सेटिंग से साइन इन कर सकते हैं।';

  @override
  String get appleAccount => 'Apple खाता';

  @override
  String get appleAccountHint =>
      'आपकी सर्वर सूची Apple ID में रखता है, ताकि नया डिवाइस आपके सर्वर ढूँढ सके।';

  @override
  String get deleteAccount => 'खाता हटाएँ';

  @override
  String get deleteAccountTitle => 'अपना खाता हटाएँ?';

  @override
  String get deleteAccountBody =>
      'आपकी सहेजी सर्वर सूची हमारे सर्वर से हटेगी और AGB के लिए Apple से साइन इन रद्द होगा। आपका AGB सर्वर और प्रोजेक्ट नहीं छुए जाएँगे।';

  @override
  String get accountDeleted => 'खाता हटाया गया';

  @override
  String get storeNotAvailable => 'स्टोर उपलब्ध नहीं';

  @override
  String get storesTitle => 'स्टोर';

  @override
  String get storesHint =>
      'AGB सिर्फ़ चालू स्टोर के लिए बिल्ड और अपलोड करता है। बंद = मना, चाहे कोई भी कहे।';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => 'ऐप सूची लोड नहीं हो सकी';

  @override
  String get savedServersUnavailable =>
      'सहेजे गए सर्वर नहीं पढ़े जा सके। पता खुद डालें या बाद में कोशिश करें।';

  @override
  String get uploadToBothStores => 'Google Play और App Store पर अपलोड करें';

  @override
  String get uploadToAppStore => 'TestFlight / App Store पर अपलोड करें';

  @override
  String get deployToBothStoresBody =>
      'ऐप सीधे Google Play और App Store दोनों के प्रोडक्शन में रिलीज़ होगा।';

  @override
  String get deployStatusUnreachable =>
      'सर्वर जवाब नहीं दे रहा। कोशिश जारी है...';

  @override
  String get buildStarted => 'बिल्ड शुरू हुआ';

  @override
  String get serverResetDone => 'सर्वर रीस्टार्ट हुआ';

  @override
  String get phaseQueued => 'कतार में';

  @override
  String get phaseWaiting => 'इंतज़ार में';

  @override
  String get phasePreparing => 'तैयारी जारी';

  @override
  String get phaseBuilding => 'बिल्ड जारी';

  @override
  String get phaseUploading => 'अपलोड जारी';

  @override
  String get phaseFixing => 'सुधार जारी';

  @override
  String get appleAppId => 'Apple ऐप ID';

  @override
  String get agentDefault => 'डिफ़ॉल्ट एजेंट';

  @override
  String get priorityUrgent => 'बहुत ज़रूरी';

  @override
  String get priorityHigh => 'उच्च';

  @override
  String get priorityNormal => 'सामान्य';

  @override
  String get priorityLow => 'कम';

  @override
  String get levelError => 'त्रुटि';

  @override
  String get levelWarning => 'चेतावनी';

  @override
  String get levelSuccess => 'सफल';

  @override
  String get levelInfo => 'जानकारी';

  @override
  String get unknownApp => 'अनजान ऐप';

  @override
  String get updateRepoNotFound => 'प्रोजेक्ट फ़ोल्डर नहीं मिला';

  @override
  String get updateAlreadyCurrent => 'पहले से नया वर्शन है';

  @override
  String get openAppStoreConnect => 'App Store Connect खोलें';

  @override
  String get openGooglePlay => 'Google Play खोलें';

  @override
  String get themeNavy => 'नेवी';

  @override
  String get themeLight => 'हल्की';

  @override
  String get themePink => 'गुलाबी';
}
