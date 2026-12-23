// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get about => '關於';

  @override
  String get aboutApp => '應用程式';

  @override
  String actionTriggered(Object action) {
    return '已觸發 $action';
  }

  @override
  String get add => '新增';

  @override
  String agentLabelWith(Object agent) {
    return '代理：$agent';
  }

  @override
  String get agentLocal => '本機';

  @override
  String get agentNone => '無';

  @override
  String get agentRunsOnServer => '代理在伺服器上執行，可存取專案';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return '已對「$title」啟動 $agent';
  }

  @override
  String get aiAgent => 'AI 代理';

  @override
  String get aiAgentUpdated => '已更新 AI 代理';

  @override
  String get aiResponse => 'AI 回覆';

  @override
  String get allApps => '所有應用程式';

  @override
  String get allAppsCompletedOrPostponed => '所有應用程式皆已完成或延後';

  @override
  String get allAppsHaveAutomations => '所有應用程式都已有自動化';

  @override
  String get allAppsHint => '所有應用程式';

  @override
  String get allPendingBlocked => '所有待處理項目都被相依項目擋住';

  @override
  String get apiConnection => 'API 連線';

  @override
  String get apiUrlSaved => '已儲存 API 網址';

  @override
  String get appCreated => '已建立應用程式！';

  @override
  String get appDetail => '應用程式詳細資料';

  @override
  String get appFallback => '應用程式';

  @override
  String get appNameHint => '應用程式名稱（例如 My Game）';

  @override
  String get appStatusBuilding => '建置中';

  @override
  String get appStatusDeploying => '部署中';

  @override
  String get appStatusError => '錯誤';

  @override
  String get appStatusFixing => '修正中';

  @override
  String get appStatusIdle => '閒置';

  @override
  String get appStatusPublished => '已發布';

  @override
  String get appStatusQueued => '排隊中';

  @override
  String get appStatusUploading => '上傳中';

  @override
  String get appStatusWorking => '工作中';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc => '支援部署到 Google Play 的行動/桌面應用程式';

  @override
  String get appTypeGodotDesc => '有匯出目標的遊戲專案（Windows、Android、Web）';

  @override
  String get appTypePhaserDesc =>
      'Phaser 3 + TypeScript 遊戲，以 Capacitor 包裝成 Android AAB';

  @override
  String get appTypePythonDesc => '可執行指令碼並管理 pip 的 Python 專案';

  @override
  String get appTypeWebDesc => '支援靜態主機部署的網頁應用程式';

  @override
  String get apps => '應用程式';

  @override
  String get archivedLabel => '已封存';

  @override
  String get artAndAssets => '美術與素材';

  @override
  String get artBible => '美術聖經';

  @override
  String get artBibleCardSubtitle => '視覺識別的基準文件';

  @override
  String get artBibleHint => '識別說明、色盤（hex）、字型、禁忌、技術規格...';

  @override
  String get artBibleSaved => '已儲存美術聖經';

  @override
  String get artBibleShort => '美術聖經';

  @override
  String get artBibleSubtitle => '視覺識別的基準：色盤、字型、禁用風格。每項素材任務都會參考。';

  @override
  String get artBibleTaskCreated => '已建立美術聖經任務';

  @override
  String artBibleTitle(Object app) {
    return '美術聖經 - $app';
  }

  @override
  String get askAQuestionHint => '提出問題...';

  @override
  String get askAgent => '詢問代理';

  @override
  String get askAnythingAboutYourApps => '詢問任何關於應用程式的事';

  @override
  String get assetAudit => '素材稽核';

  @override
  String get assetAuditSubtitle => '失效參照、孤立檔案、暫代素材';

  @override
  String get assetAuditTaskCreated => '已建立素材稽核任務';

  @override
  String get assetSpecTaskCreated => '已建立素材規格任務';

  @override
  String get assetSpecs => '素材規格';

  @override
  String get assetSpecsSubtitle => '依美術聖經產生各素材提示詞';

  @override
  String get attachments => '附件';

  @override
  String attachmentsCount(Object count) {
    return '附件（$count）';
  }

  @override
  String get automationCreated => '已建立自動化';

  @override
  String get automationStateStarted => '已啟動';

  @override
  String get automationStateStopped => '已停止';

  @override
  String automationToggled(Object app, Object state) {
    return '$app $state';
  }

  @override
  String get automationUpdated => '已更新自動化';

  @override
  String get back => '返回';

  @override
  String get backend => '後端';

  @override
  String get balanceCheck => '平衡檢查';

  @override
  String get balanceCheckSubtitle => '經濟、進程、獎勵';

  @override
  String get balanceCheckTaskCreated => '已建立平衡檢查任務';

  @override
  String batchRunError(Object error) {
    return '批次執行時發生錯誤：$error';
  }

  @override
  String blockedByList(Object ids) {
    return '被 $ids 擋住';
  }

  @override
  String blockedByTask(Object id) {
    return '被 #$id 擋住';
  }

  @override
  String blockedCountLabel(Object count) {
    return '$count 個受阻';
  }

  @override
  String blockerNotInList(Object id) {
    return '任務 #$id 不在目前清單中（已封存或刪除）';
  }

  @override
  String get brainstormAndCreate => '發想並建立';

  @override
  String get brainstormConceptHint => '概念種子（例如「螞蟻放置遊戲」、「重力解謎」）';

  @override
  String get brainstormCreated => '已建立含發想任務的專案！';

  @override
  String get brainstormDesc => '建立含發想任務的新專案。任務執行時，AI 會產生完整的 GDD 和最初的任務。';

  @override
  String get brainstormNameHint => '專案名稱（選填，AI 可建議）';

  @override
  String get brainstormNewGame => '發想新遊戲';

  @override
  String get build => '建置';

  @override
  String get buildAndDeploy => '建置並部署';

  @override
  String get buildCancelled => '已取消建置';

  @override
  String get buildFailedLabel => '建置失敗';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => '建置目標';

  @override
  String get builds => '建置';

  @override
  String builtCount(Object count) {
    return '已建置（$count）';
  }

  @override
  String get buyMeACoffee => '請我喝咖啡';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return '請我喝咖啡  $price';
  }

  @override
  String get cancel => '取消';

  @override
  String get cannotReachServer => '無法連線到伺服器';

  @override
  String cannotReachServerWith(Object error) {
    return '無法連線到伺服器：$error';
  }

  @override
  String get cannotSaveEmptyArtBible => '無法儲存空白的美術聖經';

  @override
  String get cannotSaveEmptyClaudeMd => '無法儲存空白的 CLAUDE.md';

  @override
  String get cannotSaveEmptyDesignDoc => '無法儲存空白的設計文件';

  @override
  String get catBugsCrashes => '錯誤與當機';

  @override
  String get catCodeStyle => '程式碼風格';

  @override
  String get catDeadCode => '無用程式碼';

  @override
  String get catErrorHandling => '錯誤處理';

  @override
  String get catMemory => '記憶體';

  @override
  String get categoryAccessibility => '無障礙';

  @override
  String get categoryBug => '錯誤';

  @override
  String get categoryFeatures => '功能';

  @override
  String get categoryMonetization => '營利';

  @override
  String get categoryOther => '其他';

  @override
  String get categoryGameRequest => '遊戲許願';

  @override
  String get filterGameRequests => '遊戲';

  @override
  String get gameRequestsEmpty => '還沒有遊戲許願';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 則許願',
      one: '1 則許願',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => '玩家寫了什麼';

  @override
  String get categoryPerformance => '效能';

  @override
  String get categorySecurity => '安全性';

  @override
  String get categorySuggestion => '建議';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return '$count 個字元';
  }

  @override
  String get chatHistory => '聊天紀錄';

  @override
  String get chatLogs => '回報';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return '$count 則訊息 • $date';
  }

  @override
  String get checkBugsCrashes => '錯誤與當機';

  @override
  String get checkCodeStyle => '程式碼風格';

  @override
  String get checkDeadCode => '無用程式碼';

  @override
  String get checkErrorHandling => '錯誤處理';

  @override
  String get checkMemoryLeaks => '記憶體洩漏';

  @override
  String get checkPerformanceIssues => '效能問題';

  @override
  String get checkSecurityVulnerabilities => '安全漏洞';

  @override
  String get checksToRun => '要執行的檢查：';

  @override
  String get claudeMdHint => '專案慣例、建置指令、規則...';

  @override
  String get claudeMdSaved => '已儲存 CLAUDE.md';

  @override
  String get claudeMdSubtitle => '給處理此應用程式之 AI 代理的專案指示。';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => '清除';

  @override
  String get clearFilters => '清除篩選';

  @override
  String get clearMessages => '清除訊息';

  @override
  String clearMessagesConfirm(Object count) {
    return '要刪除此聊天中的全部 $count 則訊息嗎？';
  }

  @override
  String get close => '關閉';

  @override
  String get codeCheck => '程式碼檢查';

  @override
  String get codeCheckBody => '這會建立一項任務，讓 AI 代理檢視程式碼並將發現回報為問題。';

  @override
  String get codeCheckRequested => '已要求程式碼檢查';

  @override
  String get codeCheckResults => '程式碼檢查結果';

  @override
  String get codeReview => '程式碼審查';

  @override
  String get codeReviewSubtitle => '錯誤、當機、程式碼品質';

  @override
  String get complete => '完成';

  @override
  String completedCount(Object count) {
    return '已完成（$count）';
  }

  @override
  String get connectToYourServer => '連線到你的伺服器';

  @override
  String get connectYourPhone => '連接你的手機';

  @override
  String get connectedSuccessfully => '連線成功';

  @override
  String connectedTo(Object server) {
    return '已連線到 $server';
  }

  @override
  String get connecting => '連線中...';

  @override
  String get connectionFailed => '連線失敗';

  @override
  String get connectionSuccessful => '連線成功！';

  @override
  String get connectionTimedOut => '連線逾時';

  @override
  String get consistencyCheck => '一致性檢查';

  @override
  String get consistencyCheckSubtitle => 'GDD、程式碼與資料的落差';

  @override
  String get consistencyCheckTaskCreated => '已建立一致性檢查任務';

  @override
  String get console => '主控台';

  @override
  String get contentAudit => '內容稽核';

  @override
  String get contentAuditSubtitle => '關卡、角色、道具、文字';

  @override
  String get contentAuditTaskCreated => '已建立內容稽核任務';

  @override
  String get continueLabel => '繼續';

  @override
  String get control => '控制';

  @override
  String get copiedToClipboard => '已複製到剪貼簿';

  @override
  String copiedToClipboardNamed(Object label) {
    return '已複製$label';
  }

  @override
  String get copy => '複製';

  @override
  String get copyAiResponse => '複製 AI 回覆';

  @override
  String get copyDescription => '複製說明';

  @override
  String get copyTitle => '複製標題';

  @override
  String get copyUrl => '複製網址';

  @override
  String get couldNotDownloadPdf => '無法下載 PDF';

  @override
  String get couldNotLoadBuildTargets => '無法載入建置目標';

  @override
  String get couldNotLoadDirectives => '無法載入指令';

  @override
  String get couldNotOpenLink => '無法開啟連結';

  @override
  String couldNotOpenPdf(Object error) {
    return '無法開啟 PDF：$error';
  }

  @override
  String get couldNotOpenPicker => '無法開啟選擇器。';

  @override
  String get create => '建立';

  @override
  String get createApp => '建立應用程式';

  @override
  String get createFirstApp => '建立第一個應用程式即可開始';

  @override
  String get createIssue => '建立問題';

  @override
  String createdAgo(Object time) {
    return '建立於 $time';
  }

  @override
  String get creating => '建立中...';

  @override
  String criticalCount(Object count) {
    return '$count 個嚴重';
  }

  @override
  String get customAutomationPromptHint => '自訂自動化提示詞...';

  @override
  String get customPrompt => '自訂提示詞';

  @override
  String get dashboard => '總覽';

  @override
  String get delete => '刪除';

  @override
  String get deleteAutomation => '刪除自動化';

  @override
  String deleteAutomationConfirm(Object app) {
    return '要移除 $app 的自動化嗎？';
  }

  @override
  String get deleteChat => '刪除聊天';

  @override
  String get deleteChatConfirm => '要刪除這段對話嗎？';

  @override
  String deleteConfirmTitled(Object title) {
    return '要刪除「$title」嗎？\n此動作無法復原。';
  }

  @override
  String get deleteFailed => '刪除失敗';

  @override
  String get deleteReportBody => '這會永久移除回報及其螢幕截圖。';

  @override
  String get deleteReportTitle => '要刪除回報嗎？';

  @override
  String get deleted => '已刪除';

  @override
  String get dependsOn => '相依於';

  @override
  String get deploy => '部署';

  @override
  String get deployToProduction => '部署到正式版';

  @override
  String get deployToProductionBody =>
      '這會建置並發布給 Google Play 上的所有使用者。\n\n請先確認已在 internal/beta 測試過。';

  @override
  String get deployToProductionTitle => '要部署到正式版嗎？';

  @override
  String get descriptionHint => '說明...';

  @override
  String get designDoc => '設計文件';

  @override
  String get designDocHint => '描述應用程式的願景、功能、目標...';

  @override
  String get designDocSaved => '已儲存設計文件';

  @override
  String get designDocShort => '設計文件';

  @override
  String get designDocSubtitle => 'AI 會將它作為此應用程式所有工作的背景。';

  @override
  String designDocTitle(Object app) {
    return '設計文件 - $app';
  }

  @override
  String get designDocument => '設計文件';

  @override
  String get designReview => '設計審查';

  @override
  String get designReviewSubtitle => 'GDD、機制、UX 稽核';

  @override
  String get designReviewTaskCreated => '已建立設計審查任務';

  @override
  String get details => '詳細資料';

  @override
  String get detectingServer => '正在偵測伺服器...';

  @override
  String get developer => '開發者';

  @override
  String get directServerUrlLan => '伺服器直連網址（LAN）';

  @override
  String get directiveHistory => '指令紀錄';

  @override
  String get dismiss => '關閉';

  @override
  String get display => '顯示';

  @override
  String get doIt => '執行';

  @override
  String get done => '完成';

  @override
  String doneOfTotal(Object done, Object total) {
    return '已完成 $done / $total';
  }

  @override
  String durationLabelWith(Object seconds) {
    return '時間：$seconds 秒';
  }

  @override
  String get edit => '編輯';

  @override
  String editNamed(Object label) {
    return '編輯$label';
  }

  @override
  String editTitleNamed(Object app) {
    return '編輯：$app';
  }

  @override
  String get editWorkerUrl => '編輯 Worker 網址';

  @override
  String get engine => '引擎';

  @override
  String engineChanged(Object previous, Object current) {
    return '引擎已變更：$previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return '已確認引擎：$engine';
  }

  @override
  String get engineDetectionFailed => '引擎偵測失敗';

  @override
  String get enhance => '強化';

  @override
  String get enhanceConfirmBody => 'AI 會重寫文件。此動作無法復原。';

  @override
  String enhanceConfirmTitle(Object label) {
    return '要強化$label嗎？';
  }

  @override
  String enhanceError(Object label, Object error) {
    return '$label強化錯誤：$error';
  }

  @override
  String enhanceStarted(Object label) {
    return '已在伺服器開始強化$label...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return '$label強化完成';
  }

  @override
  String get enhancementFailed => '強化失敗';

  @override
  String get enterConceptOrName => '請輸入概念或專案名稱';

  @override
  String get enterServerUrlDesc => '輸入你的 Auto Game Builder 伺服器網址';

  @override
  String get enterUrlInPhoneApp => '在手機應用程式輸入此網址即可遠端連線';

  @override
  String get enterValidUrl => '請輸入有效的網址（例如 http://192.168.1.100:8000）';

  @override
  String get enterWorkerUrlDesc => '輸入你的 Worker 網址即可遠端連線';

  @override
  String errorWithMessage(Object error) {
    return '錯誤：$error';
  }

  @override
  String everyMinutes(Object minutes) {
    return '每 $minutes 分鐘';
  }

  @override
  String exitLabelWith(Object code) {
    return '結束代碼：$code';
  }

  @override
  String get expandFoldersOrCreate => '展開下方資料夾或建立新的應用程式';

  @override
  String get failed => '失敗';

  @override
  String failedCountLabel(Object count) {
    return '$count 個失敗';
  }

  @override
  String get failedToBrainstorm => '發想失敗';

  @override
  String get failedToCreateApp => '建立應用程式失敗';

  @override
  String get failedToCreateItem => '建立項目失敗';

  @override
  String get failedToCreateTestTask => '建立測試任務失敗';

  @override
  String get failedToDelete => '刪除失敗';

  @override
  String get failedToLoadApp => '載入應用程式失敗';

  @override
  String get failedToLoadAutomations => '載入自動化失敗';

  @override
  String get failedToLoadLogs => '載入記錄失敗';

  @override
  String get failedToLoadTasks => '載入任務失敗';

  @override
  String failedToLoadWithError(Object error) {
    return '載入失敗：$error';
  }

  @override
  String get failedToRefreshApp => '重新整理應用程式失敗';

  @override
  String get failedToRequestCodeCheck => '要求程式碼檢查失敗';

  @override
  String get failedToRequestIdeas => '要求點子失敗';

  @override
  String get failedToReset => '重新啟動失敗';

  @override
  String get failedToRunTask => '執行任務失敗';

  @override
  String failedToSave(Object error) {
    return '儲存失敗：$error';
  }

  @override
  String get failedToStartReupload => '無法開始重新上傳';

  @override
  String failedToStartServer(Object error) {
    return '啟動伺服器失敗：$error';
  }

  @override
  String failedToStartWithError(Object error) {
    return '啟動失敗：$error';
  }

  @override
  String failedToTrigger(Object action) {
    return '觸發 $action 失敗';
  }

  @override
  String get failedToTriggerRun => '觸發執行失敗';

  @override
  String get failedToUpdate => '更新失敗';

  @override
  String get failedToUpdateAiAgent => '更新 AI 代理失敗';

  @override
  String get failedToUpdateMcp => '更新 MCP 失敗';

  @override
  String get favoritesOnly => '僅限最愛';

  @override
  String get feedback => '意見回饋';

  @override
  String fileTooLarge(Object max, Object files) {
    return '太大（上限 $max MB）：$files';
  }

  @override
  String get filterAll => '全部';

  @override
  String get filterClosed => '已關閉';

  @override
  String get filterOpen => '未處理';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項發現',
      one: '1 項發現',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return '完成於 $time';
  }

  @override
  String finishedFailedAgo(Object time) {
    return '失敗於 $time';
  }

  @override
  String forceRefreshFailed(Object error) {
    return '完整重新整理失敗：$error';
  }

  @override
  String get forceRefreshTooltip => '從伺服器完整重新整理（清除本機快取）';

  @override
  String get fullAutoMode => '全自動模式';

  @override
  String get fullAutoModeOn => 'AI 讀取任務、修正、產生新點子，然後重複';

  @override
  String get generate => '產生';

  @override
  String get generateIdeas => '產生點子';

  @override
  String get generateIdeasHint => '例如「改善介面的點子」';

  @override
  String get genre => '類型';

  @override
  String get genreAction => '動作';

  @override
  String get genreAny => '不限';

  @override
  String get genreArcade => '街機';

  @override
  String get genreCardGame => '卡牌遊戲';

  @override
  String get genreIdleClicker => '放置/點擊';

  @override
  String get genrePuzzle => '解謎';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => '模擬';

  @override
  String get genreStrategy => '策略';

  @override
  String get genreTowerDefense => '塔防';

  @override
  String get getStarted => '開始使用';

  @override
  String get googleAccount => 'Google 帳戶';

  @override
  String get hide => '隱藏';

  @override
  String highCount(Object count) {
    return '$count 個高';
  }

  @override
  String get ideaGenerationRequested => '已要求產生點子';

  @override
  String get installed => '已安裝';

  @override
  String get intervalMinLabel => '間隔（分鐘）： ';

  @override
  String get invalidQrData => 'QR 碼資料無效';

  @override
  String get issueCreated => '已建立問題';

  @override
  String get issueTitleHint => '問題標題';

  @override
  String get issues => '問題';

  @override
  String get itemCreated => '已建立項目';

  @override
  String get justNow => '剛剛';

  @override
  String get language => '語言';

  @override
  String get later => '稍後';

  @override
  String get links => '連結';

  @override
  String get loginTagline => '隨時隨地管理你的遊戲專案';

  @override
  String get logs => '記錄';

  @override
  String get maintenanceOnly => '僅維護';

  @override
  String get markAsCompleted => '標示為已完成';

  @override
  String get markComplete => '標示完成';

  @override
  String markCompleteConfirm(Object title) {
    return '要將「$title」標示為已完成嗎？';
  }

  @override
  String get markedAsCompleted => '已標示為完成';

  @override
  String maxMinutes(Object minutes) {
    return '最長 $minutes 分鐘';
  }

  @override
  String get maxSessionMinLabel => '最長工作階段（分鐘）： ';

  @override
  String get mcpConfiguredPerApp => 'MCP 伺服器可在各應用程式的詳細頁面設定。';

  @override
  String get mcpServers => 'MCP 伺服器';

  @override
  String mcpServersActive(Object count) {
    return 'MCP 伺服器（$count 個啟用）';
  }

  @override
  String get mcpServersDesc => '此應用程式所有 AI 執行可用的工具伺服器';

  @override
  String mediumCount(Object count) {
    return '$count 個中等';
  }

  @override
  String get moveBackToActive => '移回進行中';

  @override
  String get moveToCompletedFolder => '移到已完成資料夾';

  @override
  String get nameIsRequired => '必須填寫名稱';

  @override
  String get needHelpSettingUp => '需要設定協助嗎？';

  @override
  String get newApp => '新應用程式';

  @override
  String get newAutomation => '新自動化';

  @override
  String get newChat => '新聊天';

  @override
  String get newItem => '新項目';

  @override
  String get newPrompt => '新提示詞';

  @override
  String newReportsCount(Object count) {
    return '$count 則新回報';
  }

  @override
  String get nextRunIn => '下次執行倒數';

  @override
  String get noApiKeyFound => '找不到 API 金鑰，請重新啟動伺服器以產生';

  @override
  String get noAppsMatch => '沒有符合的應用程式';

  @override
  String get noAppsYet => '還沒有應用程式';

  @override
  String get noArtBibleYet => '還沒有美術聖經。點按「新增」定義視覺識別：色盤、字型、禁忌。';

  @override
  String get noAutomationsMatchFilters => '沒有符合篩選的自動化';

  @override
  String get noAutomationsYet => '還沒有自動化';

  @override
  String noBuildTargetsFor(Object type) {
    return '$type 專案沒有建置目標。';
  }

  @override
  String get noBuildsYet => '還沒有建置';

  @override
  String get noChatsYet => '還沒有聊天';

  @override
  String get noClaudeMdYet => '還沒有 CLAUDE.md。點按「新增」為 AI 撰寫專案指示。';

  @override
  String get noDesignDocYet => '還沒有設計文件。點按「新增」描述應用程式的願景。';

  @override
  String get noDirectivesYet => '還沒有送出任何指令。';

  @override
  String get noFavoritePrompts => '還沒有最愛的提示詞';

  @override
  String get noItemsFound => '找不到項目';

  @override
  String get noLogsFound => '找不到記錄';

  @override
  String get noNewReports => '沒有新回報';

  @override
  String get noOpenReports => '沒有未處理的回報';

  @override
  String get noOpenTasksToDependOn => '沒有可相依的未完成任務';

  @override
  String get noPendingItems => '沒有待處理的項目';

  @override
  String get noPromptHistory => '還沒有提示詞紀錄。\n產生點子即可累積紀錄。';

  @override
  String get noReportsHere => '這裡沒有回報';

  @override
  String get noWorkerUrlDetected =>
      '在 settings.json 中找不到 Worker 網址。\n請設定 Cloudflare Worker 以啟用遠端存取。';

  @override
  String get notAvailableShort => '無';

  @override
  String get notConfigured => '未設定';

  @override
  String get notConnected => '未連線';

  @override
  String get notInstalled => '未安裝';

  @override
  String get notPaired => '未配對';

  @override
  String get notSet => '（未設定）';

  @override
  String get notYetUploaded => '尚未上傳';

  @override
  String get onHold => '暫緩';

  @override
  String get oneShotRunEndsIn => '單次執行結束倒數';

  @override
  String oneTimeRunTriggered(Object app) {
    return '已觸發 $app 單次執行';
  }

  @override
  String openCountLabel(Object count) {
    return '$count 個未處理';
  }

  @override
  String get openPdf => '開啟 PDF';

  @override
  String get openingPdf => '正在開啟 PDF…';

  @override
  String get orSeparator => '或';

  @override
  String get output => '輸出';

  @override
  String get packageName => '套件名稱';

  @override
  String get paired => '已配對';

  @override
  String get pairedSuccessfully => '配對成功！';

  @override
  String get perfProfileTaskCreated => '已建立效能分析任務';

  @override
  String get performanceProfile => '效能分析';

  @override
  String get performanceProfileSubtitle => '掉幀、記憶體、載入時間';

  @override
  String get photo => '相片';

  @override
  String get postpone => '延後';

  @override
  String postponedCount(Object count) {
    return '已延後（$count）';
  }

  @override
  String get pressBackAgainToExit => '再按一次返回即可離開';

  @override
  String get previousChat => '先前的聊天';

  @override
  String get priority => '優先順序';

  @override
  String processingTasks(Object done, Object total) {
    return '正在處理 $total 項任務中的第 $done 項...';
  }

  @override
  String get projectPath => '專案路徑';

  @override
  String get promptHistory => '提示詞紀錄';

  @override
  String get promptHistoryTooltip => '提示詞紀錄';

  @override
  String get publish => '發布';

  @override
  String get pullAndRebuild => '拉取並重新建置';

  @override
  String get pullFailed => '拉取失敗';

  @override
  String get pullNow => '立即拉取';

  @override
  String get pullOnly => '僅拉取';

  @override
  String purchaseFailed(Object error) {
    return '購買失敗：$error';
  }

  @override
  String get putOnHoldForLater => '先擱置稍後再說';

  @override
  String get pythonSectionDesc => '透過伺服器執行指令碼並管理 Python 專案。';

  @override
  String get quickIssue => '快速問題';

  @override
  String get rePairWithQr => '以 QR 碼重新配對';

  @override
  String get rebuild => '重新建置';

  @override
  String get rebuildBody => '要從頭開始新的建置嗎？';

  @override
  String get rebuildTitle => '要重新建置嗎？';

  @override
  String get recentBuilds => '最近的建置';

  @override
  String get refresh => '重新整理';

  @override
  String refreshFailedShowingCached(Object message) {
    return '重新整理失敗，顯示上次同步的資料。$message';
  }

  @override
  String get refreshedFromServer => '已從伺服器重新整理';

  @override
  String get reload => '重新載入';

  @override
  String get reopen => '重新開啟';

  @override
  String get reportBugOrSuggestion => '回報錯誤 / 建議';

  @override
  String get reportBugSubtitle => '告訴我們要修正或新增什麼';

  @override
  String get shareUsageStats => '分享匿名使用統計';

  @override
  String get shareUsageStatsDesc => '匿名計算工作階段與開啟的畫面。不含專案名稱、任務文字或路徑。';

  @override
  String get reportConsent => '我同意將此回報連同裝置資訊（型號、作業系統與應用程式版本）傳送給開發者，以協助修正問題。';

  @override
  String get reportHint => '發生了什麼事，或你希望看到什麼？';

  @override
  String get reportSentThanks => '謝謝！你的回報已送出。';

  @override
  String get reset => '重新啟動';

  @override
  String get resetServer => '重新啟動伺服器';

  @override
  String get resetServerBody => '這會重新啟動後端伺服器。';

  @override
  String resetServerRunningNote(Object count) {
    return '會先停止 $count 個執行中的自動化，以免自動重新開始。';
  }

  @override
  String get resumeActiveDevelopment => '恢復積極開發';

  @override
  String get retry => '重試';

  @override
  String get retryUpload => '重試上傳';

  @override
  String get reuploadStarted => '已開始重新上傳';

  @override
  String get run => '執行';

  @override
  String get runAgainBody => '單次執行已在進行中，但 AI 可能提早停止。要再觸發一次嗎？';

  @override
  String get runAgainTitle => '要再次執行嗎？';

  @override
  String get runAnyway => '仍要執行';

  @override
  String get runCheck => '執行檢查';

  @override
  String get runOnce => '執行一次';

  @override
  String get runOnceInProgress => '執行一次（進行中）';

  @override
  String get running => '執行中';

  @override
  String get save => '儲存';

  @override
  String get saveChanges => '儲存變更';

  @override
  String get saveEmptyGddBody => '這會清除目前的設計文件。';

  @override
  String get saveEmptyGddTitle => '要儲存空白的 GDD 嗎？';

  @override
  String get saving => '儲存中...';

  @override
  String scanError(Object error) {
    return '掃描錯誤：$error';
  }

  @override
  String get scanForProjects => '掃描專案';

  @override
  String get scanPairingQrTitle => '掃描配對 QR 碼';

  @override
  String get scanQrToPair => '掃描 QR 碼以配對';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return '已掃描 $found 個資料夾：匯入 $imported 個，略過 $skipped 個';
  }

  @override
  String get scanThisQr => '用手機掃描此 QR 碼';

  @override
  String get scanToInstall => '掃描即可安裝到手機';

  @override
  String get scopeCheck => '範圍檢查';

  @override
  String get scopeCheckSubtitle => '刪減清單與可行性評估';

  @override
  String get scopeCheckTaskCreated => '已建立範圍檢查任務';

  @override
  String get screenshotsOptional => '螢幕截圖（選填）';

  @override
  String get screenshotsTooLarge => '螢幕截圖很大，可能需要移除一張。';

  @override
  String get searchAppsHint => '搜尋應用程式...';

  @override
  String searchFilterChip(Object query) {
    return '搜尋：「$query」';
  }

  @override
  String get searchHint => '搜尋...';

  @override
  String get sectionAiAgents => 'AI 代理';

  @override
  String get sectionGameEngines => '遊戲引擎';

  @override
  String get sectionPaths => '路徑';

  @override
  String get sectionServices => '服務';

  @override
  String get sectionSystemTools => '系統工具';

  @override
  String get selectAnApp => '選擇應用程式';

  @override
  String get selectAnAppFirst => '請先選擇應用程式';

  @override
  String get selectApp => '選擇應用程式';

  @override
  String get selectAppForContext => '選擇應用程式作為背景，或詢問一般問題';

  @override
  String get selectAppToViewItems => '選擇應用程式以檢視項目';

  @override
  String get selectCategoriesOrPrompt => '選擇類別或輸入自己的提示詞。';

  @override
  String get sendReport => '送出回報';

  @override
  String get sending => '傳送中…';

  @override
  String get server => '伺服器';

  @override
  String get serverConfiguration => '伺服器設定';

  @override
  String get serverConnection => '伺服器連線';

  @override
  String serverReturnedStatus(Object status) {
    return '伺服器回傳狀態 $status';
  }

  @override
  String get serverStarted => '伺服器已啟動！';

  @override
  String get serverStartedHealthFailed => '伺服器已啟動，但狀態檢查失敗';

  @override
  String get serverStopped => '伺服器已停止';

  @override
  String get serverUnreachable => '無法連線到伺服器';

  @override
  String get serverUrl => '伺服器網址';

  @override
  String get sessionEndsIn => '工作階段結束倒數';

  @override
  String get sessionRefreshed => '已更新工作階段，保留最近的內容';

  @override
  String get settings => '設定';

  @override
  String get settingsJsonNotFound => '找不到 settings.json';

  @override
  String get settingsJsonRestartNote => 'settings.json：變更後請重新啟動伺服器';

  @override
  String get settingsSavedRestart => '已儲存設定，重新啟動伺服器以套用';

  @override
  String get setupInstructions => '設定說明';

  @override
  String get setupServerFirst => '請先在電腦上設定伺服器';

  @override
  String get setupStepCloneRepo => '複製儲存庫：';

  @override
  String get setupStepEnterUrl => '輸入終端機顯示的網址（例如 http://192.168.1.100:8000）：';

  @override
  String get setupStepInstallDeps => '安裝相依套件：';

  @override
  String get setupStepInstallPython => '在電腦上安裝 Python 3.10+';

  @override
  String get setupStepRunWizard => '執行設定精靈：';

  @override
  String get setupStepStartServer => '啟動伺服器：';

  @override
  String get show => '顯示';

  @override
  String get showAll => '全部顯示';

  @override
  String get showAppIcons => '顯示應用程式圖示';

  @override
  String get showAppIconsDesc => '在總覽顯示真正的應用程式圖示，而非通用圖示';

  @override
  String get showPairingQr => '顯示配對 QR 碼';

  @override
  String get signInCancelled => '已取消登入';

  @override
  String signInFailed(Object error) {
    return '登入失敗：$error';
  }

  @override
  String get signInWithGoogle => '使用 Google 帳戶登入';

  @override
  String get signOut => '登出';

  @override
  String get signingIn => '登入中...';

  @override
  String get start => '啟動';

  @override
  String get startBuildFromCardAbove => '從上方卡片開始建置';

  @override
  String get startServer => '啟動伺服器';

  @override
  String get startServerNotFound => '找不到 start_server.py';

  @override
  String get status => '狀態';

  @override
  String get statusActive => '進行中';

  @override
  String get statusBuilt => '已建置';

  @override
  String get statusBuiltLower => '已建置';

  @override
  String get statusCompleted => '已完成';

  @override
  String get statusDivided => '已拆分';

  @override
  String get statusDone => '完成';

  @override
  String get statusFailedLower => '失敗';

  @override
  String statusFilterChip(Object value) {
    return '狀態：$value';
  }

  @override
  String get statusInProgress => '進行中';

  @override
  String get statusPending => '待處理';

  @override
  String get statusPendingLower => '待處理';

  @override
  String get statusPostponed => '已延後';

  @override
  String get stop => '停止';

  @override
  String get stopServer => '停止伺服器';

  @override
  String get stoppedLabel => '已停止';

  @override
  String stuckSuffix(Object time) {
    return '$time 卡住';
  }

  @override
  String get studioReviews => '工作室審查';

  @override
  String get submit => '送出';

  @override
  String get submitting => '送出中...';

  @override
  String get suggestApiBackend => 'API 與後端';

  @override
  String get suggestFeatureIntegration => '功能整合';

  @override
  String get suggestFixFailures => '修正失敗';

  @override
  String get suggestGddAligned => '符合 GDD';

  @override
  String get suggestImproveCodebase => '改善程式碼';

  @override
  String get suggestNextMilestone => '下一個里程碑';

  @override
  String get suggestPerformanceBoost => '提升效能';

  @override
  String get suggestRevenueIdeas => '營收點子';

  @override
  String get suggestSecurityHardening => '強化安全';

  @override
  String get suggestTaskPrioritization => '任務排序';

  @override
  String get suggestTestingQa => '測試與品管';

  @override
  String get suggestUserEngagement => '使用者參與';

  @override
  String get suggestUxPolish => 'UX 潤飾';

  @override
  String get suggestedForYou => '為你推薦';

  @override
  String get summary => '摘要';

  @override
  String get supportDevelopment => '支持開發';

  @override
  String get supportDevelopmentDesc => '喜歡這個應用程式嗎？歡迎支持開發！';

  @override
  String get syncFailed => '同步失敗';

  @override
  String syncedAgo(Object time) {
    return '同步於 $time';
  }

  @override
  String get tapPlusToCreateAutomation => '點按 + 建立第一個自動化';

  @override
  String get tapPlusToStartConversation => '點按 + 開始對話';

  @override
  String get tapToAddLongPressToEdit => '點按以新增，長按以編輯';

  @override
  String get tapToOpenLongPressToEdit => '點按以開啟，長按以編輯';

  @override
  String get tapToRedetectEngine => '點按以從磁碟重新偵測引擎';

  @override
  String taskLabelWith(Object task) {
    return '任務：$task';
  }

  @override
  String get taskOverview => '任務總覽';

  @override
  String get taskResetToPending => '任務已重設為待處理';

  @override
  String get tasks => '任務';

  @override
  String get techDebtScan => '技術債掃描';

  @override
  String get techDebtScanSubtitle => '過大的指令碼、重複、TODO';

  @override
  String get techDebtTaskCreated => '已建立技術債掃描任務';

  @override
  String get tellUsMore => '告訴我們更多';

  @override
  String get test => '測試';

  @override
  String get testConnection => '測試連線';

  @override
  String get testTaskCreated => '已建立測試任務';

  @override
  String get testing => '測試中...';

  @override
  String get theme => '主題';

  @override
  String get thinking => '思考中...';

  @override
  String timeDaysAgo(Object days) {
    return '$days 天前';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours 小時前';
  }

  @override
  String get timeJustNow => '剛剛';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes 分鐘前';
  }

  @override
  String timeMonthsAgo(Object months) {
    return '$months 個月前';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return '$seconds 秒前';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return '$weeks 週前';
  }

  @override
  String get titleHint => '標題';

  @override
  String get titleIsRequired => '必須填寫標題';

  @override
  String get trackAlpha => 'Alpha';

  @override
  String get trackBeta => 'Beta';

  @override
  String get trackInternal => '內部';

  @override
  String get trackProd => '正式版';

  @override
  String triggeredOfItems(Object done, Object total) {
    return '已觸發 $done / $total 個項目';
  }

  @override
  String get tryChangingFilters => '試著變更類別或狀態篩選';

  @override
  String get type => '類型';

  @override
  String get typeBug => '錯誤';

  @override
  String get typeFeature => '功能';

  @override
  String typeFilterChip(Object value) {
    return '類型：$value';
  }

  @override
  String get typeFix => '修正';

  @override
  String get typeIdea => '點子';

  @override
  String get typeIssue => '問題';

  @override
  String get updateAvailable => '有可用更新';

  @override
  String get updateAvailableBody => 'GitHub 上有新版本。\n拉取最新程式碼並重新建置即可更新。';

  @override
  String get updateFailed => '更新失敗';

  @override
  String updatedAgo(Object time) {
    return '更新於 $time';
  }

  @override
  String updatedNamed(Object label) {
    return '已更新$label';
  }

  @override
  String get uploadToGooglePlay => '上傳到 Google Play';

  @override
  String urgentCountLabel(Object count) {
    return '$count 個緊急';
  }

  @override
  String get urgentLabel => '緊急';

  @override
  String get userFallback => '使用者';

  @override
  String get version => '版本';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => '檢視失敗的任務';

  @override
  String get viewIssues => '檢視問題';

  @override
  String get viewOnGitHub => '在 GitHub 上檢視';

  @override
  String get warningPublishesToAll => '警告：這會發布給所有使用者！';

  @override
  String get webDeploy => '網頁部署';

  @override
  String get webDeploySectionDesc => '透過伺服器建置並部署網頁應用程式。';

  @override
  String get website => '網站';

  @override
  String get whatIsThis => '這是什麼？';

  @override
  String get workOnAll => '處理全部';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n（將略過 $count 個受阻項目。）';
  }

  @override
  String workOnAllConfirm(Object count) {
    return '要對全部 $count 個待處理項目執行 AI 嗎？\n會依序處理。';
  }

  @override
  String get workOnAllPending => '處理所有待處理項目';

  @override
  String get workOnThis => '處理這項';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return '執行 $agent：\n「$title」';
  }

  @override
  String get workerUrl => 'Worker 網址';

  @override
  String get workerUrlAutoDetected => '自動從 settings.json 偵測（唯讀）';

  @override
  String get workerUrlCopied => '已複製 Worker 網址';

  @override
  String get workerUrlHelp => '可從桌面版應用程式或伺服器管理員取得此網址';

  @override
  String get workerUrlSaved => '已儲存 Worker 網址';

  @override
  String get workerUrlSetHint =>
      '請在 server/config/settings.json 設定 cloudflare.worker_url';

  @override
  String get youreAllSet => '一切就緒！';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet => '還沒有 AGENTS.md。點按「新增」為 AI 撰寫專案指示。';

  @override
  String get cannotSaveEmptyAgentsMd => '無法儲存空白的 AGENTS.md';

  @override
  String get agentsMdSaved => '已儲存 AGENTS.md';

  @override
  String get reportEmailLabel => '電子郵件（選填）';

  @override
  String get reportEmailHint => '若想收到回覆，請填寫電子郵件';

  @override
  String get reportEmailNote => '僅用於回覆此回報。留空即可保持匿名。';

  @override
  String get reportEmailInvalid => '這看起來不像電子郵件地址。';

  @override
  String get reportReply => '回覆';

  @override
  String reportReplySubject(String app) {
    return '關於你的 $app 回報';
  }

  @override
  String get navDelivery => '派送';

  @override
  String get navBuckets => '儲存桶';

  @override
  String get deliveryModeTooltip => '派送模式';

  @override
  String get apiKeyRefusedBanner => 'API 金鑰遭拒，點按以到設定中修正';

  @override
  String get errOffline => '無法連線到伺服器，請檢查網路';

  @override
  String get errTimeout => '伺服器回應過久，請再試一次';

  @override
  String errGatewayTimeout(int status) {
    return '伺服器未及時回應（閘道逾時 $status）';
  }

  @override
  String errGateway(int status) {
    return '閘道後方的伺服器無法連線（錯誤 $status），請確認它正在執行';
  }

  @override
  String errServer(int status) {
    return '伺服器錯誤（$status），請稍後再試';
  }

  @override
  String errUnauthorized(int status) {
    return '未獲授權（$status），請檢查設定中的 API 金鑰';
  }

  @override
  String errNotFound(int status) {
    return '伺服器上找不到（$status）';
  }

  @override
  String errRateLimited(int status) {
    return '要求過多（$status），請稍候再試';
  }

  @override
  String errTooLarge(int status) {
    return '對伺服器而言太大（$status）';
  }

  @override
  String errRejected(int status) {
    return '伺服器拒絕了要求（$status）';
  }

  @override
  String get errBadResponse => '伺服器傳回應用程式無法讀取的內容';

  @override
  String get errUnknown => '要求失敗，請再試一次';

  @override
  String bucketsCounting(String bucket) {
    return '正在計算 $bucket...';
  }

  @override
  String get bucketsTakedownTitle => '下架（新 + 舊）';

  @override
  String get bucketsDeleteForeverTitle => '永久刪除';

  @override
  String bucketsDeleteWarning(int count) {
    return '將刪除 $count 個物件。此動作無法復原。';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return '$count 個鍵在舊對應桶中沒有相符項目，只會從此儲存桶刪除。';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return '輸入儲存桶名稱以確認：$bucket';
  }

  @override
  String get bucketsTakedown => '下架';

  @override
  String bucketsDeleted(int count) {
    return '已刪除 $count 個物件';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return '已刪除 $count 個物件，其中 $twin 個來自舊對應桶';
  }

  @override
  String bucketsCopySource(String path) {
    return '來源：$path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return '來源資料夾：$path';
  }

  @override
  String get bucketsWholeBucket => '（整個儲存桶）';

  @override
  String get bucketsCopyNote => '複製在儲存服務內進行，資料不會經過手機。';

  @override
  String get bucketsTargetKey => '目標鍵';

  @override
  String get bucketsTargetPrefix => '目標前綴';

  @override
  String bucketsCopyStarted(String op) {
    return '已開始複製（$op）';
  }

  @override
  String get bucketsFixHeadersTitle => '修正標頭';

  @override
  String bucketsFixHeadersBody(String path) {
    return '會檢查 $path 下物件的 Cache-Control 標頭；不符標準的物件會原地重寫（保留 Content-Type）。不會下載任何資料。\n\n刻意保留為可變的前綴會略過。';
  }

  @override
  String bucketsFixStarted(String op) {
    return '已開始修復標頭（$op）';
  }

  @override
  String get bucketsOperations => '作業';

  @override
  String get bucketsNoOperations => '還沒有作業';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  成功 $ok  ·  失敗 $failed';
  }

  @override
  String get bucketsTwinDiffRunning => '正在計算與對應桶的差異...';

  @override
  String get bucketsLocalDiffRunning => '正在計算本機差異...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin（舊對應桶）';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return '本機已推送資料夾 <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => '舊對應桶缺少';

  @override
  String get bucketsMissingInBucket => '儲存桶缺少';

  @override
  String get bucketsOnlyInLegacy => '僅在舊對應桶';

  @override
  String get bucketsOnlyInBucket => '僅在儲存桶';

  @override
  String get bucketsSizeMismatch => '大小不同';

  @override
  String get bucketsUnmapped => '無相符（無規則）';

  @override
  String get bucketsDerived => '在儲存桶中產生（縮圖）';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => '修正此資料夾的標頭';

  @override
  String get bucketsDiffs => '差異';

  @override
  String get bucketsTwinDiff => '與舊對應桶的差異';

  @override
  String get bucketsLocalDiff => '與本機資料夾的差異';

  @override
  String get bucketsIntro => '儲存桶是以內容命名的儲存空間。數量會在要求時計算（僅列出，不下載資料）。';

  @override
  String get bucketsBadgeLegacy => '舊版';

  @override
  String get bucketsBadgePrivate => '私人';

  @override
  String get bucketsBadgeContent => '內容';

  @override
  String get bucketsNotCounted => '未計算';

  @override
  String bucketsObjectCount(int count) {
    return '$count 個物件';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return '對應桶：$twin';
  }

  @override
  String get bucketsCount => '計算';

  @override
  String get bucketsEmptyFolder => '此資料夾是空的';

  @override
  String get bucketsTruncated => '清單已截斷，請開啟較小的資料夾';

  @override
  String bucketsSelectedCount(int count) {
    return '已選取 $count 個';
  }

  @override
  String get bucketsClearSelection => '清除選取';

  @override
  String get bucketsTakedownTooltip => '下架（同時從舊對應桶刪除）';

  @override
  String get bucketsSize => '大小';

  @override
  String get bucketsContentType => '類型';

  @override
  String get bucketsModified => '修改時間';

  @override
  String get bucketsNone => '（無）';

  @override
  String get bucketsMutableOnPurpose => '刻意設為可變，不適用任何標準';

  @override
  String bucketsHeaderOk(String kind) {
    return '符合快取標準（$kind）';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return '標準：$expected';
  }

  @override
  String get bucketsLegacyTwin => '舊對應桶';

  @override
  String get bucketsAddressCopied => '已複製位址';

  @override
  String get bucketsCopyAddress => '複製位址';

  @override
  String get bucketsOpen => '開啟';

  @override
  String get bucketsPrivateNoAddress => '此儲存桶為私人，沒有公開位址';

  @override
  String get kindCard => '卡片';

  @override
  String get assetCodeMode => '程式碼模式';

  @override
  String get deliveryPoolNeverRan => '從未執行';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status（試執行）';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · 圖片 $total，有效 $valid，已加標籤 $tagged，失敗 $failed';
  }

  @override
  String get reportErrEmpty => '請先撰寫訊息。';

  @override
  String get reportErrTooLarge => '附件太大。請移除一個再試一次。';

  @override
  String deliverySavedLive(Object time) {
    return '已儲存並上線（$time），正在重新整理數量';
  }

  @override
  String get deliveryReindexTitle => '重新讀取中繼資料';

  @override
  String get deliveryReindexBody =>
      '適用於儲存桶中 EXIF 已變更的圖片。輸入以逗號分隔的檔名（例如 12.jpg, 340.jpg）；留空則重新讀取整個 Generic（約 1500 個檔案，需幾分鐘）。';

  @override
  String get deliveryReindexNames => '檔名';

  @override
  String get deliveryReindexAction => '讀取';

  @override
  String deliveryReindexed(Object count) {
    return '已重新讀取 $count 張圖片並更新清單';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return '已重新讀取 $count 張圖片，$missing 張找不到，清單已更新';
  }

  @override
  String get deliveryDryRunStarted => '已開始試執行，只會產生報告';

  @override
  String get deliveryNormalizeStarted => '已開始正規化';

  @override
  String get deliveryCancelRequested => '已要求取消';

  @override
  String get deliveryNeverSaved => '從未儲存';

  @override
  String get deliveryPoolJigsaw => 'Jigsaw 集合';

  @override
  String get deliveryPoolCards => '卡片';

  @override
  String get deliveryPoolEvents => '活動';

  @override
  String get deliveryEvent => '活動';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return '$pool 集合：$total 張圖片，$tagged 張已加標籤，$untagged 張未加標籤';
  }

  @override
  String get deliverySaveBeforeSwitch => '切換集合前請先儲存變更。';

  @override
  String get deliveryReindexTooltip => '重新讀取中繼資料（若 EXIF 已變更）';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return '上次規則：$time  ·  預設提供：$served / $total';
  }

  @override
  String get deliveryIntro =>
      '開關關閉 = 具有該值的圖片會離開清單。儲存後立即上線，且現在會篩選每個收藏 / 牌組；規則漏掉的單一項目可用封鎖清單關閉。';

  @override
  String get deliveryNormalizeTitle => '正規化：產生缺少的標籤';

  @override
  String get deliveryDryRun => '試執行';

  @override
  String get deliveryNormalizeNoStatus => '無法取得狀態，伺服器未回應 /api/normalize/status';

  @override
  String deliveryIndex(Object index) {
    return '索引：$index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return '上次執行：$summary';
  }

  @override
  String get deliveryBlockScopeGlobal => '所有應用程式（全域）';

  @override
  String deliveryBlockTitle(Object scope) {
    return '封鎖 · $scope';
  }

  @override
  String get deliveryOpenList => '開啟清單';

  @override
  String get deliveryBlockIntro => '全域封鎖適用於每個應用程式；選擇應用程式則只在該處封鎖。會在規則之後套用。';

  @override
  String get deliveryBlockEmpty => '此集合沒有可封鎖的項目（儲存桶是空的）。';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return '$count 個項目 · 已加標籤 $tagged/$count';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return '$count 個項目 · 已加標籤 $tagged/$count · 全部封鎖';
  }

  @override
  String get deliveryAppsHint => '應用程式：點按以編輯該應用程式的規則';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return '預設  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle => '預設規則：不傳送 ?app= 的舊版本，以及沒有自訂規則的應用程式';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return '$app 的自訂規則';
  }

  @override
  String get deliveryCustomRuleOn => '關閉即可回到預設';

  @override
  String get deliveryCustomRuleOff => '關閉：套用預設規則。開啟時會從預設的副本開始。';

  @override
  String get deliveryScopeTitle => '僅限選取的收藏';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return '$selected/$total 個收藏：新發布的不會送到此應用程式';
  }

  @override
  String get deliveryScopeOff => '關閉：每個新發布的收藏也會送到此應用程式';

  @override
  String get deliveryScopeNone => '未選取任何項目：空白清單不會儲存，規則會回到「全部」。';

  @override
  String get deliveryRulesEnabled => '啟用規則';

  @override
  String get deliveryRulesEnabledHint => '關閉 = 這組規則不篩選任何內容';

  @override
  String get deliveryServeUntagged => '提供未加標籤的圖片';

  @override
  String deliveryUntaggedCount(Object count) {
    return '$count 張圖片沒有中繼資料';
  }

  @override
  String get deliveryQuick => '快速：';

  @override
  String deliveryOffCount(Object count) {
    return '$count 個關閉';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · $count 個值';
  }

  @override
  String get deliveryUnsaved => '有未儲存的變更';

  @override
  String get deliveryInSync => '與伺服器相同';

  @override
  String get deliverySavePublish => '儲存並發布';

  @override
  String get notesTab => '備註';

  @override
  String get filterUnread => '未讀';

  @override
  String get noNotices => '還沒有備註';

  @override
  String get noUnreadNotices => '沒有未讀備註';

  @override
  String get markUnread => '標示為未讀';

  @override
  String get deleteNoticeTitle => '要刪除備註嗎？';

  @override
  String get deleteNoticeBody => '此備註將永久移除。';

  @override
  String get usersTitle => '使用者';

  @override
  String get usersManage => '管理使用者';

  @override
  String get usersManageSubtitle => '新增成員、發放新金鑰、停用金鑰';

  @override
  String get agbAccountTitle => '伺服器帳戶';

  @override
  String signedInAs(Object name) {
    return '已登入為 $name';
  }

  @override
  String get roleAdmin => '管理員';

  @override
  String get roleMember => '成員';

  @override
  String get usersAddMember => '新增成員';

  @override
  String get usersName => '名稱';

  @override
  String get usersProjectsRoot => '伺服器上的專案資料夾';

  @override
  String get usersProjectsRootHint => '此成員的新應用程式會建立在此資料夾中';

  @override
  String get usersCreate => '建立';

  @override
  String get usersNameRequired => '請輸入名稱';

  @override
  String usersKeyTitle(Object name) {
    return '$name 的金鑰';
  }

  @override
  String get usersKeyOnce => '此金鑰只會顯示一次。請立即複製並私下傳送。';

  @override
  String get usersCopyKey => '複製金鑰';

  @override
  String get usersKeyCopied => '已複製';

  @override
  String get usersScanToPair => '在成員的手機上：設定 > 掃描 QR 碼以配對。';

  @override
  String usersAppCount(int count) {
    return '應用程式：$count';
  }

  @override
  String get usersInactive => '未啟用';

  @override
  String get usersDeactivate => '停用';

  @override
  String usersDeactivateTitle(Object name) {
    return '要停用 $name 嗎？';
  }

  @override
  String get usersDeactivateBody => '對方的金鑰會立即失效。其應用程式會保留在伺服器上。';

  @override
  String get usersRotateKey => '新金鑰';

  @override
  String usersRotateTitle(Object name) {
    return '要給 $name 新的金鑰嗎？';
  }

  @override
  String get usersRotateBody => '目前的金鑰會立即失效。';

  @override
  String get usersEmpty => '還沒有使用者';

  @override
  String buildStartedBy(Object name) {
    return '由 $name 啟動';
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
  String get storeNotOnStore => '尚未上架';

  @override
  String get storeNotChecked => '尚未檢查';

  @override
  String get trackProduction => '正式版';

  @override
  String get trackLive => '已上架';

  @override
  String get trackApproved => '已核准，可發布';

  @override
  String get storeNotReleasedYet => '尚未發布';

  @override
  String get trackReview => '審查中';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => '準備中';

  @override
  String get storeRefreshStatus => '重新整理商店狀態';

  @override
  String storeLastChecked(Object time) {
    return '上次檢查 $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return '上次檢查失敗：$error';
  }

  @override
  String get storeShowDetails => '顯示商店詳細資料';

  @override
  String get storeHideDetails => '隱藏商店詳細資料';

  @override
  String get storeNoBuildAttached => '未附加建置';

  @override
  String storeActionFailed(Object error) {
    return '失敗：$error';
  }

  @override
  String get promoteToProduction => '升級到正式版';

  @override
  String get promoteChooseSource => '要將哪個測試群組升級到正式版？';

  @override
  String promoteBody(Object version, Object track) {
    return '$track 的版本 $version 會進入正式版，提供給所有使用者。不會重新建置。';
  }

  @override
  String get promoteNoSource => '沒有任何測試群組有可升級的發布版本。';

  @override
  String get promoteConfirm => '升級';

  @override
  String promoteDone(Object version, Object track) {
    return '版本 $version 現已在 $track。';
  }

  @override
  String get submitForReview => '提交審查';

  @override
  String get submitReviewTitle => '要提交給 App Review 嗎？';

  @override
  String submitReviewBody(Object version) {
    return '版本 $version 會送交 Apple 審查。核准後可對所有 App Store 使用者上架。無法從此應用程式撤回。';
  }

  @override
  String get submitReviewConfirm => '是，提交';

  @override
  String submitReviewDone(Object version) {
    return '版本 $version 已提交審查。';
  }

  @override
  String get tryDemo => '試用示範';

  @override
  String get tryDemoSubtitle => '以範例資料瀏覽每個畫面。不需要伺服器。';

  @override
  String get demoBanner => '示範：範例資料，動作皆為模擬';

  @override
  String get exitDemo => '離開示範';

  @override
  String get signInWithApple => '使用 Apple 登入';

  @override
  String get continueWithoutAccount => '不使用帳戶繼續';

  @override
  String get continueWithoutAccountHint => '一切正常。你的伺服器清單會留在此裝置；之後可在設定中登入。';

  @override
  String get appleAccount => 'Apple 帳戶';

  @override
  String get appleAccountHint => '將伺服器清單保存在你的 Apple ID，讓新裝置能找回伺服器。';

  @override
  String get deleteAccount => '刪除帳戶';

  @override
  String get deleteAccountTitle => '要刪除你的帳戶嗎？';

  @override
  String get deleteAccountBody =>
      '你儲存的伺服器清單會從我們的伺服器移除，並撤銷 AGB 的「使用 Apple 登入」。你的 AGB 伺服器和專案不受影響。';

  @override
  String get accountDeleted => '已刪除帳戶';

  @override
  String get storeNotAvailable => '商店無法使用';

  @override
  String get storesTitle => '商店';

  @override
  String get storesHint => 'AGB 只會為已開啟的商店建置和上傳。關閉 = 無論誰要求都會拒絕。';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => '載入應用程式清單失敗';

  @override
  String get savedServersUnavailable => '無法讀取你儲存的伺服器。請自行輸入位址或稍後再試。';

  @override
  String get uploadToBothStores => '上傳到 Google Play 和 App Store';

  @override
  String get uploadToAppStore => '上傳到 TestFlight / App Store';

  @override
  String get deployToBothStoresBody =>
      '這會將應用程式直接發布到 Google Play 和 App Store 的正式版。';

  @override
  String get deployStatusUnreachable => '伺服器沒有回應，正在重試...';

  @override
  String get buildStarted => '已開始建置';

  @override
  String get serverResetDone => '伺服器已重新啟動';

  @override
  String get phaseQueued => '排隊中';

  @override
  String get phaseWaiting => '等待中';

  @override
  String get phasePreparing => '準備中';

  @override
  String get phaseBuilding => '建置中';

  @override
  String get phaseUploading => '上傳中';

  @override
  String get phaseFixing => '修正中';

  @override
  String get appleAppId => 'Apple 應用程式 ID';

  @override
  String get agentDefault => '預設代理';

  @override
  String get priorityUrgent => '緊急';

  @override
  String get priorityHigh => '高';

  @override
  String get priorityNormal => '一般';

  @override
  String get priorityLow => '低';

  @override
  String get levelError => '錯誤';

  @override
  String get levelWarning => '警告';

  @override
  String get levelSuccess => '成功';

  @override
  String get levelInfo => '資訊';

  @override
  String get unknownApp => '未知的應用程式';

  @override
  String get updateRepoNotFound => '找不到專案資料夾';

  @override
  String get updateAlreadyCurrent => '已是最新版本';

  @override
  String get openAppStoreConnect => '開啟 App Store Connect';

  @override
  String get openGooglePlay => '開啟 Google Play';

  @override
  String get themeNavy => '海軍藍';

  @override
  String get themeLight => '淺色';

  @override
  String get themePink => '粉紅';
}
