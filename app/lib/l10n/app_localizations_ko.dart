// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get about => '정보';

  @override
  String get aboutApp => '앱';

  @override
  String actionTriggered(Object action) {
    return '$action 실행됨';
  }

  @override
  String get add => '추가';

  @override
  String agentLabelWith(Object agent) {
    return '에이전트: $agent';
  }

  @override
  String get agentLocal => '로컬';

  @override
  String get agentNone => '없음';

  @override
  String get agentRunsOnServer => '에이전트는 프로젝트 접근 권한으로 서버에서 실행됩니다';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return '\"$title\"에 $agent 실행됨';
  }

  @override
  String get aiAgent => 'AI 에이전트';

  @override
  String get aiAgentUpdated => 'AI 에이전트를 변경했습니다';

  @override
  String get aiResponse => 'AI 응답';

  @override
  String get allApps => '모든 앱';

  @override
  String get allAppsCompletedOrPostponed => '모든 앱이 완료되었거나 보류 중입니다';

  @override
  String get allAppsHaveAutomations => '모든 앱에 이미 자동화가 있습니다';

  @override
  String get allAppsHint => '모든 앱';

  @override
  String get allPendingBlocked => '대기 중인 항목이 모두 종속성으로 막혀 있습니다';

  @override
  String get apiConnection => 'API 연결';

  @override
  String get apiUrlSaved => 'API URL을 저장했습니다';

  @override
  String get appCreated => '앱을 만들었습니다!';

  @override
  String get appDetail => '앱 상세';

  @override
  String get appFallback => '앱';

  @override
  String get appNameHint => '앱 이름 (예: My Game)';

  @override
  String get appStatusBuilding => '빌드 중';

  @override
  String get appStatusDeploying => '배포 중';

  @override
  String get appStatusError => '오류';

  @override
  String get appStatusFixing => '수정 중';

  @override
  String get appStatusIdle => '대기';

  @override
  String get appStatusPublished => '게시됨';

  @override
  String get appStatusQueued => '대기열';

  @override
  String get appStatusUploading => '업로드 중';

  @override
  String get appStatusWorking => '작업 중';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc => 'Google Play 배포를 지원하는 모바일/데스크톱 앱';

  @override
  String get appTypeGodotDesc => '내보내기 플랫폼이 있는 게임 프로젝트 (Windows, Android, Web)';

  @override
  String get appTypePhaserDesc =>
      'Phaser 3 + TypeScript 게임, Capacitor로 Android AAB 패키징';

  @override
  String get appTypePythonDesc => '스크립트 실행과 pip 관리가 있는 Python 프로젝트';

  @override
  String get appTypeWebDesc => '정적 호스팅 배포를 지원하는 웹 앱';

  @override
  String get apps => '앱';

  @override
  String get archivedLabel => '보관됨';

  @override
  String get artAndAssets => '아트 및 에셋';

  @override
  String get artBible => '아트 바이블';

  @override
  String get artBibleCardSubtitle => '비주얼 정체성 기준 문서';

  @override
  String get artBibleHint => '정체성, 팔레트(hex), 서체, 금지 사항, 기술 사양...';

  @override
  String get artBibleSaved => '아트 바이블을 저장했습니다';

  @override
  String get artBibleShort => '아트 바이블';

  @override
  String get artBibleSubtitle =>
      '비주얼 정체성의 기준: 팔레트, 서체, 금지 스타일. 모든 에셋 작업이 이 문서를 참고합니다.';

  @override
  String get artBibleTaskCreated => '아트 바이블 작업을 만들었습니다';

  @override
  String artBibleTitle(Object app) {
    return '아트 바이블 - $app';
  }

  @override
  String get askAQuestionHint => '질문하기...';

  @override
  String get askAgent => '에이전트에게 묻기';

  @override
  String get askAnythingAboutYourApps => '앱에 대해 무엇이든 물어보세요';

  @override
  String get assetAudit => '에셋 점검';

  @override
  String get assetAuditSubtitle => '깨진 참조, 미사용 파일, 임시 에셋';

  @override
  String get assetAuditTaskCreated => '에셋 점검 작업을 만들었습니다';

  @override
  String get assetSpecTaskCreated => '에셋 사양 작업을 만들었습니다';

  @override
  String get assetSpecs => '에셋 사양';

  @override
  String get assetSpecsSubtitle => '바이블 기반 에셋별 프롬프트';

  @override
  String get attachments => '첨부 파일';

  @override
  String attachmentsCount(Object count) {
    return '첨부 파일 ($count)';
  }

  @override
  String get automationCreated => '자동화를 만들었습니다';

  @override
  String get automationStateStarted => '시작됨';

  @override
  String get automationStateStopped => '중지됨';

  @override
  String automationToggled(Object app, Object state) {
    return '$app $state';
  }

  @override
  String get automationUpdated => '자동화를 업데이트했습니다';

  @override
  String get back => '뒤로';

  @override
  String get backend => '백엔드';

  @override
  String get balanceCheck => '밸런스 점검';

  @override
  String get balanceCheckSubtitle => '경제, 성장, 보상';

  @override
  String get balanceCheckTaskCreated => '밸런스 점검 작업을 만들었습니다';

  @override
  String batchRunError(Object error) {
    return '일괄 실행 중 오류: $error';
  }

  @override
  String blockedByList(Object ids) {
    return '$ids에 막힘';
  }

  @override
  String blockedByTask(Object id) {
    return '#$id에 막힘';
  }

  @override
  String blockedCountLabel(Object count) {
    return '막힘 $count';
  }

  @override
  String blockerNotInList(Object id) {
    return '작업 #$id이(가) 현재 목록에 없습니다 (보관 또는 삭제됨)';
  }

  @override
  String get brainstormAndCreate => '아이디어 내고 만들기';

  @override
  String get brainstormConceptHint =>
      '시작 아이디어 (예: \"개미 군락 방치형 게임\", \"중력 퍼즐\")';

  @override
  String get brainstormCreated => '브레인스토밍 작업과 함께 프로젝트를 만들었습니다!';

  @override
  String get brainstormDesc =>
      '브레인스토밍 작업이 있는 새 프로젝트를 만듭니다. 작업이 실행되면 AI가 전체 GDD와 첫 작업들을 작성합니다.';

  @override
  String get brainstormNameHint => '프로젝트 이름 (선택 사항, AI가 제안할 수 있음)';

  @override
  String get brainstormNewGame => '새 게임 구상';

  @override
  String get build => '빌드';

  @override
  String get buildAndDeploy => '빌드 및 배포';

  @override
  String get buildCancelled => '빌드를 취소했습니다';

  @override
  String get buildFailedLabel => '빌드 실패';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => '빌드 대상';

  @override
  String get builds => '빌드';

  @override
  String builtCount(Object count) {
    return '빌드됨 ($count)';
  }

  @override
  String get buyMeACoffee => '커피 한 잔 사주기';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return '커피 한 잔 사주기  $price';
  }

  @override
  String get cancel => '취소';

  @override
  String get cannotReachServer => '서버에 연결할 수 없습니다';

  @override
  String cannotReachServerWith(Object error) {
    return '서버에 연결할 수 없습니다: $error';
  }

  @override
  String get cannotSaveEmptyArtBible => '빈 아트 바이블은 저장할 수 없습니다';

  @override
  String get cannotSaveEmptyClaudeMd => '빈 CLAUDE.md는 저장할 수 없습니다';

  @override
  String get cannotSaveEmptyDesignDoc => '빈 디자인 문서는 저장할 수 없습니다';

  @override
  String get catBugsCrashes => '버그 및 충돌';

  @override
  String get catCodeStyle => '코드 스타일';

  @override
  String get catDeadCode => '불필요한 코드';

  @override
  String get catErrorHandling => '오류 처리';

  @override
  String get catMemory => '메모리';

  @override
  String get categoryAccessibility => '접근성';

  @override
  String get categoryBug => '버그';

  @override
  String get categoryFeatures => '기능';

  @override
  String get categoryMonetization => '수익화';

  @override
  String get categoryOther => '기타';

  @override
  String get categoryGameRequest => '게임 요청';

  @override
  String get filterGameRequests => '게임';

  @override
  String get gameRequestsEmpty => '아직 게임 요청이 없습니다';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '요청 $count건',
      one: '요청 1건',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => '플레이어가 쓴 내용';

  @override
  String get categoryPerformance => '성능';

  @override
  String get categorySecurity => '보안';

  @override
  String get categorySuggestion => '제안';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return '$count자';
  }

  @override
  String get chatHistory => '채팅 기록';

  @override
  String get chatLogs => '신고';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return '메시지 $count개 • $date';
  }

  @override
  String get checkBugsCrashes => '버그 및 충돌';

  @override
  String get checkCodeStyle => '코드 스타일';

  @override
  String get checkDeadCode => '불필요한 코드';

  @override
  String get checkErrorHandling => '오류 처리';

  @override
  String get checkMemoryLeaks => '메모리 누수';

  @override
  String get checkPerformanceIssues => '성능 문제';

  @override
  String get checkSecurityVulnerabilities => '보안 취약점';

  @override
  String get checksToRun => '실행할 점검:';

  @override
  String get claudeMdHint => '프로젝트 규칙, 빌드 명령, 지침...';

  @override
  String get claudeMdSaved => 'CLAUDE.md를 저장했습니다';

  @override
  String get claudeMdSubtitle => '이 앱을 작업하는 AI 에이전트를 위한 프로젝트 지침입니다.';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => '지우기';

  @override
  String get clearFilters => '필터 지우기';

  @override
  String get clearMessages => '메시지 지우기';

  @override
  String clearMessagesConfirm(Object count) {
    return '이 채팅의 메시지 $count개를 모두 삭제할까요?';
  }

  @override
  String get close => '닫기';

  @override
  String get codeCheck => '코드 점검';

  @override
  String get codeCheckBody => 'AI 에이전트가 코드를 검토하고 발견한 내용을 이슈로 등록하는 작업을 만듭니다.';

  @override
  String get codeCheckRequested => '코드 점검을 요청했습니다';

  @override
  String get codeCheckResults => '코드 점검 결과';

  @override
  String get codeReview => '코드 리뷰';

  @override
  String get codeReviewSubtitle => '버그, 충돌, 코드 품질';

  @override
  String get complete => '완료';

  @override
  String completedCount(Object count) {
    return '완료됨 ($count)';
  }

  @override
  String get connectToYourServer => '내 서버에 연결';

  @override
  String get connectYourPhone => '휴대전화 연결';

  @override
  String get connectedSuccessfully => '연결되었습니다';

  @override
  String connectedTo(Object server) {
    return '$server에 연결됨';
  }

  @override
  String get connecting => '연결 중...';

  @override
  String get connectionFailed => '연결 실패';

  @override
  String get connectionSuccessful => '연결 성공!';

  @override
  String get connectionTimedOut => '연결 시간이 초과되었습니다';

  @override
  String get consistencyCheck => '일관성 점검';

  @override
  String get consistencyCheckSubtitle => 'GDD, 코드, 데이터 간 차이';

  @override
  String get consistencyCheckTaskCreated => '일관성 점검 작업을 만들었습니다';

  @override
  String get console => '콘솔';

  @override
  String get contentAudit => '콘텐츠 점검';

  @override
  String get contentAuditSubtitle => '레벨, 캐릭터, 아이템, 텍스트';

  @override
  String get contentAuditTaskCreated => '콘텐츠 점검 작업을 만들었습니다';

  @override
  String get continueLabel => '계속';

  @override
  String get control => '제어';

  @override
  String get copiedToClipboard => '클립보드에 복사했습니다';

  @override
  String copiedToClipboardNamed(Object label) {
    return '$label 복사됨';
  }

  @override
  String get copy => '복사';

  @override
  String get copyAiResponse => 'AI 응답 복사';

  @override
  String get copyDescription => '설명 복사';

  @override
  String get copyTitle => '제목 복사';

  @override
  String get copyUrl => 'URL 복사';

  @override
  String get couldNotDownloadPdf => 'PDF를 다운로드할 수 없습니다';

  @override
  String get couldNotLoadBuildTargets => '빌드 대상을 불러올 수 없습니다';

  @override
  String get couldNotLoadDirectives => '지시를 불러올 수 없습니다';

  @override
  String get couldNotOpenLink => '링크를 열 수 없습니다';

  @override
  String couldNotOpenPdf(Object error) {
    return 'PDF를 열 수 없습니다: $error';
  }

  @override
  String get couldNotOpenPicker => '선택 창을 열 수 없습니다.';

  @override
  String get create => '만들기';

  @override
  String get createApp => '앱 만들기';

  @override
  String get createFirstApp => '첫 앱을 만들어 시작하세요';

  @override
  String get createIssue => '이슈 만들기';

  @override
  String createdAgo(Object time) {
    return '$time 생성';
  }

  @override
  String get creating => '만드는 중...';

  @override
  String criticalCount(Object count) {
    return '심각 $count';
  }

  @override
  String get customAutomationPromptHint => '사용자 지정 자동화 프롬프트...';

  @override
  String get customPrompt => '사용자 지정 프롬프트';

  @override
  String get dashboard => '대시보드';

  @override
  String get delete => '삭제';

  @override
  String get deleteAutomation => '자동화 삭제';

  @override
  String deleteAutomationConfirm(Object app) {
    return '$app의 자동화를 삭제할까요?';
  }

  @override
  String get deleteChat => '채팅 삭제';

  @override
  String get deleteChatConfirm => '이 대화를 삭제할까요?';

  @override
  String deleteConfirmTitled(Object title) {
    return '\"$title\"을(를) 삭제할까요?\n되돌릴 수 없습니다.';
  }

  @override
  String get deleteFailed => '삭제 실패';

  @override
  String get deleteReportBody => '신고와 스크린샷이 영구 삭제됩니다.';

  @override
  String get deleteReportTitle => '신고를 삭제할까요?';

  @override
  String get deleted => '삭제됨';

  @override
  String get dependsOn => '종속 대상';

  @override
  String get deploy => '배포';

  @override
  String get deployToProduction => '프로덕션에 배포';

  @override
  String get deployToProductionBody =>
      '앱을 빌드해 Google Play의 모든 사용자에게 게시합니다.\n\n먼저 internal/beta에서 테스트했는지 확인하세요.';

  @override
  String get deployToProductionTitle => '프로덕션에 배포할까요?';

  @override
  String get descriptionHint => '설명...';

  @override
  String get designDoc => '디자인 문서';

  @override
  String get designDocHint => '앱의 비전, 기능, 목표를 설명하세요...';

  @override
  String get designDocSaved => '디자인 문서를 저장했습니다';

  @override
  String get designDocShort => '디자인 문서';

  @override
  String get designDocSubtitle => 'AI가 이 앱의 모든 작업에서 참고합니다.';

  @override
  String designDocTitle(Object app) {
    return '디자인 문서 - $app';
  }

  @override
  String get designDocument => '디자인 문서';

  @override
  String get designReview => '디자인 리뷰';

  @override
  String get designReviewSubtitle => 'GDD, 메커니즘, UX 점검';

  @override
  String get designReviewTaskCreated => '디자인 리뷰 작업을 만들었습니다';

  @override
  String get details => '상세 정보';

  @override
  String get detectingServer => '서버 찾는 중...';

  @override
  String get developer => '개발자';

  @override
  String get directServerUrlLan => '서버 직접 URL (LAN)';

  @override
  String get directiveHistory => '지시 기록';

  @override
  String get dismiss => '닫기';

  @override
  String get display => '화면';

  @override
  String get doIt => '실행';

  @override
  String get done => '완료';

  @override
  String doneOfTotal(Object done, Object total) {
    return '$done / $total 완료';
  }

  @override
  String durationLabelWith(Object seconds) {
    return '소요 시간: $seconds초';
  }

  @override
  String get edit => '수정';

  @override
  String editNamed(Object label) {
    return '$label 수정';
  }

  @override
  String editTitleNamed(Object app) {
    return '수정: $app';
  }

  @override
  String get editWorkerUrl => 'Worker URL 수정';

  @override
  String get engine => '엔진';

  @override
  String engineChanged(Object previous, Object current) {
    return '엔진 변경됨: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return '엔진 확인됨: $engine';
  }

  @override
  String get engineDetectionFailed => '엔진을 감지하지 못했습니다';

  @override
  String get enhance => '개선';

  @override
  String get enhanceConfirmBody => 'AI가 문서를 다시 씁니다. 되돌릴 수 없습니다.';

  @override
  String enhanceConfirmTitle(Object label) {
    return '$label을(를) 개선할까요?';
  }

  @override
  String enhanceError(Object label, Object error) {
    return '$label 개선 오류: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return '서버에서 $label 개선을 시작했습니다...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return '$label 개선을 마쳤습니다';
  }

  @override
  String get enhancementFailed => '개선 실패';

  @override
  String get enterConceptOrName => '아이디어나 프로젝트 이름을 입력하세요';

  @override
  String get enterServerUrlDesc => 'Auto Game Builder 서버의 URL을 입력하세요';

  @override
  String get enterUrlInPhoneApp => '원격으로 연결하려면 휴대전화 앱에 이 URL을 입력하세요';

  @override
  String get enterValidUrl => '올바른 URL을 입력하세요 (예: http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc => '원격으로 연결하려면 Worker URL을 입력하세요';

  @override
  String errorWithMessage(Object error) {
    return '오류: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return '$minutes분마다';
  }

  @override
  String exitLabelWith(Object code) {
    return '종료 코드: $code';
  }

  @override
  String get expandFoldersOrCreate => '아래 폴더를 펼치거나 새 앱을 만드세요';

  @override
  String get failed => '실패';

  @override
  String failedCountLabel(Object count) {
    return '실패 $count';
  }

  @override
  String get failedToBrainstorm => '브레인스토밍 실패';

  @override
  String get failedToCreateApp => '앱을 만들지 못했습니다';

  @override
  String get failedToCreateItem => '항목을 만들지 못했습니다';

  @override
  String get failedToCreateTestTask => '테스트 작업을 만들지 못했습니다';

  @override
  String get failedToDelete => '삭제하지 못했습니다';

  @override
  String get failedToLoadApp => '앱을 불러오지 못했습니다';

  @override
  String get failedToLoadAutomations => '자동화를 불러오지 못했습니다';

  @override
  String get failedToLoadLogs => '로그를 불러오지 못했습니다';

  @override
  String get failedToLoadTasks => '작업을 불러오지 못했습니다';

  @override
  String failedToLoadWithError(Object error) {
    return '불러오지 못했습니다: $error';
  }

  @override
  String get failedToRefreshApp => '앱을 새로고침하지 못했습니다';

  @override
  String get failedToRequestCodeCheck => '코드 점검을 요청하지 못했습니다';

  @override
  String get failedToRequestIdeas => '아이디어를 요청하지 못했습니다';

  @override
  String get failedToReset => '재시작하지 못했습니다';

  @override
  String get failedToRunTask => '작업을 실행하지 못했습니다';

  @override
  String failedToSave(Object error) {
    return '저장하지 못했습니다: $error';
  }

  @override
  String get failedToStartReupload => '재업로드를 시작하지 못했습니다';

  @override
  String failedToStartServer(Object error) {
    return '서버를 시작하지 못했습니다: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return '시작하지 못했습니다: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return '$action 실행 실패';
  }

  @override
  String get failedToTriggerRun => '실행을 시작하지 못했습니다';

  @override
  String get failedToUpdate => '업데이트하지 못했습니다';

  @override
  String get failedToUpdateAiAgent => 'AI 에이전트를 변경하지 못했습니다';

  @override
  String get failedToUpdateMcp => 'MCP를 업데이트하지 못했습니다';

  @override
  String get favoritesOnly => '즐겨찾기만';

  @override
  String get feedback => '피드백';

  @override
  String fileTooLarge(Object max, Object files) {
    return '너무 큼 (최대 ${max}MB): $files';
  }

  @override
  String get filterAll => '전체';

  @override
  String get filterClosed => '닫힘';

  @override
  String get filterOpen => '열림';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '발견 $count건',
      one: '발견 1건',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return '$time 완료';
  }

  @override
  String finishedFailedAgo(Object time) {
    return '$time 실패';
  }

  @override
  String forceRefreshFailed(Object error) {
    return '전체 새로고침 실패: $error';
  }

  @override
  String get forceRefreshTooltip => '서버에서 전체 새로고침 (로컬 캐시 삭제)';

  @override
  String get fullAutoMode => '완전 자동 모드';

  @override
  String get fullAutoModeOn => 'AI가 작업을 읽고, 수정하고, 새 아이디어를 내며 반복합니다';

  @override
  String get generate => '생성';

  @override
  String get generateIdeas => '아이디어 생성';

  @override
  String get generateIdeasHint => '예: \"UI 개선 아이디어\"';

  @override
  String get genre => '장르';

  @override
  String get genreAction => '액션';

  @override
  String get genreAny => '상관없음';

  @override
  String get genreArcade => '아케이드';

  @override
  String get genreCardGame => '카드 게임';

  @override
  String get genreIdleClicker => '방치형/클리커';

  @override
  String get genrePuzzle => '퍼즐';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => '시뮬레이션';

  @override
  String get genreStrategy => '전략';

  @override
  String get genreTowerDefense => '타워 디펜스';

  @override
  String get getStarted => '시작하기';

  @override
  String get googleAccount => 'Google 계정';

  @override
  String get hide => '숨기기';

  @override
  String highCount(Object count) {
    return '높음 $count';
  }

  @override
  String get ideaGenerationRequested => '아이디어 생성을 요청했습니다';

  @override
  String get installed => '설치됨';

  @override
  String get intervalMinLabel => '간격 (분): ';

  @override
  String get invalidQrData => 'QR 코드 데이터가 올바르지 않습니다';

  @override
  String get issueCreated => '이슈를 만들었습니다';

  @override
  String get issueTitleHint => '이슈 제목';

  @override
  String get issues => '이슈';

  @override
  String get itemCreated => '항목을 만들었습니다';

  @override
  String get justNow => '방금';

  @override
  String get language => '언어';

  @override
  String get later => '나중에';

  @override
  String get links => '링크';

  @override
  String get loginTagline => '어디서나 게임 프로젝트를 관리하세요';

  @override
  String get logs => '로그';

  @override
  String get maintenanceOnly => '유지보수만';

  @override
  String get markAsCompleted => '완료로 표시';

  @override
  String get markComplete => '완료로 표시';

  @override
  String markCompleteConfirm(Object title) {
    return '\"$title\"을(를) 완료로 표시할까요?';
  }

  @override
  String get markedAsCompleted => '완료로 표시했습니다';

  @override
  String maxMinutes(Object minutes) {
    return '최대 $minutes분';
  }

  @override
  String get maxSessionMinLabel => '최대 세션 (분): ';

  @override
  String get mcpConfiguredPerApp => 'MCP 서버는 앱 상세 페이지에서 앱마다 설정합니다.';

  @override
  String get mcpServers => 'MCP 서버';

  @override
  String mcpServersActive(Object count) {
    return 'MCP 서버 ($count개 활성)';
  }

  @override
  String get mcpServersDesc => '이 앱의 모든 AI 실행에서 쓸 수 있는 도구 서버';

  @override
  String mediumCount(Object count) {
    return '보통 $count';
  }

  @override
  String get moveBackToActive => '활성으로 되돌리기';

  @override
  String get moveToCompletedFolder => '완료 폴더로 이동';

  @override
  String get nameIsRequired => '이름을 입력해야 합니다';

  @override
  String get needHelpSettingUp => '설정에 도움이 필요하신가요?';

  @override
  String get newApp => '새 앱';

  @override
  String get newAutomation => '새 자동화';

  @override
  String get newChat => '새 채팅';

  @override
  String get newItem => '새 항목';

  @override
  String get newPrompt => '새 프롬프트';

  @override
  String newReportsCount(Object count) {
    return '새 신고 $count건';
  }

  @override
  String get nextRunIn => '다음 실행까지';

  @override
  String get noApiKeyFound => 'API 키가 없습니다. 서버를 재시작해 생성하세요';

  @override
  String get noAppsMatch => '일치하는 앱이 없습니다';

  @override
  String get noAppsYet => '아직 앱이 없습니다';

  @override
  String get noArtBibleYet => '아직 아트 바이블이 없습니다. 추가를 눌러 팔레트, 서체, 금지 사항을 정하세요.';

  @override
  String get noAutomationsMatchFilters => '필터에 맞는 자동화가 없습니다';

  @override
  String get noAutomationsYet => '아직 자동화가 없습니다';

  @override
  String noBuildTargetsFor(Object type) {
    return '$type 프로젝트의 빌드 대상이 없습니다.';
  }

  @override
  String get noBuildsYet => '아직 빌드가 없습니다';

  @override
  String get noChatsYet => '아직 채팅이 없습니다';

  @override
  String get noClaudeMdYet => '아직 CLAUDE.md가 없습니다. 추가를 눌러 AI용 프로젝트 지침을 작성하세요.';

  @override
  String get noDesignDocYet => '아직 디자인 문서가 없습니다. 추가를 눌러 앱의 비전을 설명하세요.';

  @override
  String get noDirectivesYet => '아직 보낸 지시가 없습니다.';

  @override
  String get noFavoritePrompts => '아직 즐겨찾는 프롬프트가 없습니다';

  @override
  String get noItemsFound => '항목이 없습니다';

  @override
  String get noLogsFound => '로그가 없습니다';

  @override
  String get noNewReports => '새 신고가 없습니다';

  @override
  String get noOpenReports => '열린 신고가 없습니다';

  @override
  String get noOpenTasksToDependOn => '종속할 수 있는 열린 작업이 없습니다';

  @override
  String get noPendingItems => '작업할 대기 항목이 없습니다';

  @override
  String get noPromptHistory => '아직 프롬프트 기록이 없습니다.\n아이디어를 생성하면 기록이 쌓입니다.';

  @override
  String get noReportsHere => '신고가 없습니다';

  @override
  String get noWorkerUrlDetected =>
      'settings.json에 Worker URL이 없습니다.\n원격 접속을 쓰려면 Cloudflare Worker를 설정하세요.';

  @override
  String get notAvailableShort => '해당 없음';

  @override
  String get notConfigured => '설정 안 됨';

  @override
  String get notConnected => '연결 안 됨';

  @override
  String get notInstalled => '설치 안 됨';

  @override
  String get notPaired => '페어링 안 됨';

  @override
  String get notSet => '(설정 안 됨)';

  @override
  String get notYetUploaded => '아직 업로드 안 됨';

  @override
  String get onHold => '보류 중';

  @override
  String get oneShotRunEndsIn => '1회 실행 종료까지';

  @override
  String oneTimeRunTriggered(Object app) {
    return '$app 1회 실행을 시작했습니다';
  }

  @override
  String openCountLabel(Object count) {
    return '열림 $count';
  }

  @override
  String get openPdf => 'PDF 열기';

  @override
  String get openingPdf => 'PDF 여는 중…';

  @override
  String get orSeparator => '또는';

  @override
  String get output => '출력';

  @override
  String get packageName => '패키지 이름';

  @override
  String get paired => '페어링됨';

  @override
  String get pairedSuccessfully => '페어링되었습니다!';

  @override
  String get perfProfileTaskCreated => '성능 분석 작업을 만들었습니다';

  @override
  String get performanceProfile => '성능 분석';

  @override
  String get performanceProfileSubtitle => '프레임 저하, 메모리, 로딩 시간';

  @override
  String get photo => '사진';

  @override
  String get postpone => '보류';

  @override
  String postponedCount(Object count) {
    return '보류됨 ($count)';
  }

  @override
  String get pressBackAgainToExit => '종료하려면 뒤로를 한 번 더 누르세요';

  @override
  String get previousChat => '이전 채팅';

  @override
  String get priority => '우선순위';

  @override
  String processingTasks(Object done, Object total) {
    return '작업 $total개 중 $done개 처리 중...';
  }

  @override
  String get projectPath => '프로젝트 경로';

  @override
  String get promptHistory => '프롬프트 기록';

  @override
  String get promptHistoryTooltip => '프롬프트 기록';

  @override
  String get publish => '게시';

  @override
  String get pullAndRebuild => '받아서 다시 빌드';

  @override
  String get pullFailed => '가져오기 실패';

  @override
  String get pullNow => '지금 가져오기';

  @override
  String get pullOnly => '가져오기만';

  @override
  String purchaseFailed(Object error) {
    return '구매 실패: $error';
  }

  @override
  String get putOnHoldForLater => '나중을 위해 보류';

  @override
  String get pythonSectionDesc => '서버를 통해 스크립트를 실행하고 Python 프로젝트를 관리하세요.';

  @override
  String get quickIssue => '빠른 이슈';

  @override
  String get rePairWithQr => 'QR 코드로 다시 페어링';

  @override
  String get rebuild => '다시 빌드';

  @override
  String get rebuildBody => '처음부터 새로 빌드할까요?';

  @override
  String get rebuildTitle => '다시 빌드할까요?';

  @override
  String get recentBuilds => '최근 빌드';

  @override
  String get refresh => '새로고침';

  @override
  String refreshFailedShowingCached(Object message) {
    return '새로고침 실패: 마지막으로 동기화된 데이터를 표시합니다. $message';
  }

  @override
  String get refreshedFromServer => '서버에서 새로고침했습니다';

  @override
  String get reload => '다시 불러오기';

  @override
  String get reopen => '다시 열기';

  @override
  String get reportBugOrSuggestion => '버그 신고 / 제안';

  @override
  String get reportBugSubtitle => '고치거나 추가할 점을 알려주세요';

  @override
  String get shareUsageStats => '익명 사용 통계 공유';

  @override
  String get shareUsageStatsDesc =>
      '세션 수와 열린 화면 수를 익명으로 집계합니다. 프로젝트 이름, 작업 내용, 경로는 보내지 않습니다.';

  @override
  String get reportConsent =>
      '문제 해결을 돕기 위해 기기 정보(모델, OS, 앱 버전)와 함께 이 신고를 개발자에게 보내는 데 동의합니다.';

  @override
  String get reportHint => '무슨 일이 있었나요? 또는 무엇이 있으면 좋을까요?';

  @override
  String get reportSentThanks => '감사합니다! 신고를 보냈습니다.';

  @override
  String get reset => '재시작';

  @override
  String get resetServer => '서버 재시작';

  @override
  String get resetServerBody => '백엔드 서버를 재시작합니다.';

  @override
  String resetServerRunningNote(Object count) {
    return '자동으로 다시 시작되지 않도록 실행 중인 자동화 $count개를 먼저 중지합니다.';
  }

  @override
  String get resumeActiveDevelopment => '활성 개발 재개';

  @override
  String get retry => '다시 시도';

  @override
  String get retryUpload => '업로드 재시도';

  @override
  String get reuploadStarted => '재업로드를 시작했습니다';

  @override
  String get run => '실행';

  @override
  String get runAgainBody =>
      '1회 실행이 이미 진행 중이지만 AI가 일찍 끝났을 수 있습니다. 한 번 더 실행할까요?';

  @override
  String get runAgainTitle => '다시 실행할까요?';

  @override
  String get runAnyway => '그래도 실행';

  @override
  String get runCheck => '점검 실행';

  @override
  String get runOnce => '한 번 실행';

  @override
  String get runOnceInProgress => '한 번 실행 (진행 중)';

  @override
  String get running => '실행 중';

  @override
  String get save => '저장';

  @override
  String get saveChanges => '변경 사항 저장';

  @override
  String get saveEmptyGddBody => '현재 디자인 문서가 지워집니다.';

  @override
  String get saveEmptyGddTitle => '빈 GDD를 저장할까요?';

  @override
  String get saving => '저장 중...';

  @override
  String scanError(Object error) {
    return '검색 오류: $error';
  }

  @override
  String get scanForProjects => '프로젝트 찾기';

  @override
  String get scanPairingQrTitle => '페어링 QR 코드 스캔';

  @override
  String get scanQrToPair => 'QR 코드를 스캔해 페어링';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return '폴더 $found개 확인: $imported개 가져옴, $skipped개 건너뜀';
  }

  @override
  String get scanThisQr => '휴대전화로 이 QR을 스캔하세요';

  @override
  String get scanToInstall => '스캔해서 휴대전화에 설치';

  @override
  String get scopeCheck => '범위 점검';

  @override
  String get scopeCheckSubtitle => '줄일 항목과 현실성 검토';

  @override
  String get scopeCheckTaskCreated => '범위 점검 작업을 만들었습니다';

  @override
  String get screenshotsOptional => '스크린샷 (선택 사항)';

  @override
  String get screenshotsTooLarge => '스크린샷이 큽니다. 하나를 빼야 할 수 있습니다.';

  @override
  String get searchAppsHint => '앱 검색...';

  @override
  String searchFilterChip(Object query) {
    return '검색: \"$query\"';
  }

  @override
  String get searchHint => '검색...';

  @override
  String get sectionAiAgents => 'AI 에이전트';

  @override
  String get sectionGameEngines => '게임 엔진';

  @override
  String get sectionPaths => '경로';

  @override
  String get sectionServices => '서비스';

  @override
  String get sectionSystemTools => '시스템 도구';

  @override
  String get selectAnApp => '앱을 선택하세요';

  @override
  String get selectAnAppFirst => '먼저 앱을 선택하세요';

  @override
  String get selectApp => '앱 선택';

  @override
  String get selectAppForContext => '앱을 선택해 맥락을 주거나 일반 질문을 하세요';

  @override
  String get selectAppToViewItems => '항목을 보려면 앱을 선택하세요';

  @override
  String get selectCategoriesOrPrompt => '카테고리를 선택하거나 직접 프롬프트를 입력하세요.';

  @override
  String get sendReport => '신고 보내기';

  @override
  String get sending => '보내는 중…';

  @override
  String get server => '서버';

  @override
  String get serverConfiguration => '서버 설정';

  @override
  String get serverConnection => '서버 연결';

  @override
  String serverReturnedStatus(Object status) {
    return '서버가 상태 $status을(를) 반환했습니다';
  }

  @override
  String get serverStarted => '서버를 시작했습니다!';

  @override
  String get serverStartedHealthFailed => '서버는 시작했지만 상태 확인에 실패했습니다';

  @override
  String get serverStopped => '서버를 중지했습니다';

  @override
  String get serverUnreachable => '서버에 연결할 수 없음';

  @override
  String get serverUrl => '서버 URL';

  @override
  String get sessionEndsIn => '세션 종료까지';

  @override
  String get sessionRefreshed => '세션을 새로 시작했습니다. 최근 맥락은 유지됩니다';

  @override
  String get settings => '설정';

  @override
  String get settingsJsonNotFound => 'settings.json을 찾을 수 없습니다';

  @override
  String get settingsJsonRestartNote => 'settings.json: 변경 후 서버를 재시작하세요';

  @override
  String get settingsSavedRestart => '설정을 저장했습니다. 적용하려면 서버를 재시작하세요';

  @override
  String get setupInstructions => '설정 방법';

  @override
  String get setupServerFirst => '먼저 PC에 서버를 설정하세요';

  @override
  String get setupStepCloneRepo => '저장소를 복제하세요:';

  @override
  String get setupStepEnterUrl =>
      '터미널에 표시된 URL을 입력하세요 (예: http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => '종속 항목을 설치하세요:';

  @override
  String get setupStepInstallPython => 'PC에 Python 3.10+를 설치하세요';

  @override
  String get setupStepRunWizard => '설정 마법사를 실행하세요:';

  @override
  String get setupStepStartServer => '서버를 시작하세요:';

  @override
  String get show => '표시';

  @override
  String get showAll => '모두 표시';

  @override
  String get showAppIcons => '앱 아이콘 표시';

  @override
  String get showAppIconsDesc => '대시보드에 일반 아이콘 대신 실제 앱 아이콘을 표시합니다';

  @override
  String get showPairingQr => '페어링 QR 코드 표시';

  @override
  String get signInCancelled => '로그인을 취소했습니다';

  @override
  String signInFailed(Object error) {
    return '로그인 실패: $error';
  }

  @override
  String get signInWithGoogle => 'Google로 로그인';

  @override
  String get signOut => '로그아웃';

  @override
  String get signingIn => '로그인 중...';

  @override
  String get start => '시작';

  @override
  String get startBuildFromCardAbove => '위 카드에서 빌드를 시작하세요';

  @override
  String get startServer => '서버 시작';

  @override
  String get startServerNotFound => 'start_server.py를 찾을 수 없습니다';

  @override
  String get status => '상태';

  @override
  String get statusActive => '활성';

  @override
  String get statusBuilt => '빌드됨';

  @override
  String get statusBuiltLower => '빌드됨';

  @override
  String get statusCompleted => '완료됨';

  @override
  String get statusDivided => '분할됨';

  @override
  String get statusDone => '완료';

  @override
  String get statusFailedLower => '실패';

  @override
  String statusFilterChip(Object value) {
    return '상태: $value';
  }

  @override
  String get statusInProgress => '진행 중';

  @override
  String get statusPending => '대기 중';

  @override
  String get statusPendingLower => '대기 중';

  @override
  String get statusPostponed => '보류됨';

  @override
  String get stop => '중지';

  @override
  String get stopServer => '서버 중지';

  @override
  String get stoppedLabel => '중지됨';

  @override
  String stuckSuffix(Object time) {
    return '$time 멈춤';
  }

  @override
  String get studioReviews => '스튜디오 리뷰';

  @override
  String get submit => '보내기';

  @override
  String get submitting => '보내는 중...';

  @override
  String get suggestApiBackend => 'API 및 백엔드';

  @override
  String get suggestFeatureIntegration => '기능 통합';

  @override
  String get suggestFixFailures => '실패 수정';

  @override
  String get suggestGddAligned => 'GDD 기준';

  @override
  String get suggestImproveCodebase => '코드 개선';

  @override
  String get suggestNextMilestone => '다음 마일스톤';

  @override
  String get suggestPerformanceBoost => '성능 향상';

  @override
  String get suggestRevenueIdeas => '수익 아이디어';

  @override
  String get suggestSecurityHardening => '보안 강화';

  @override
  String get suggestTaskPrioritization => '작업 우선순위';

  @override
  String get suggestTestingQa => '테스트 및 QA';

  @override
  String get suggestUserEngagement => '사용자 참여';

  @override
  String get suggestUxPolish => 'UX 다듬기';

  @override
  String get suggestedForYou => '추천';

  @override
  String get summary => '요약';

  @override
  String get supportDevelopment => '개발 후원';

  @override
  String get supportDevelopmentDesc => '앱이 마음에 드시나요? 개발을 후원해 주세요!';

  @override
  String get syncFailed => '동기화 실패';

  @override
  String syncedAgo(Object time) {
    return '$time 동기화됨';
  }

  @override
  String get tapPlusToCreateAutomation => '+를 눌러 첫 자동화를 만드세요';

  @override
  String get tapPlusToStartConversation => '+를 눌러 대화를 시작하세요';

  @override
  String get tapToAddLongPressToEdit => '눌러서 추가, 길게 눌러 수정';

  @override
  String get tapToOpenLongPressToEdit => '눌러서 열기, 길게 눌러 수정';

  @override
  String get tapToRedetectEngine => '눌러서 디스크에서 엔진을 다시 감지';

  @override
  String taskLabelWith(Object task) {
    return '작업: $task';
  }

  @override
  String get taskOverview => '작업 개요';

  @override
  String get taskResetToPending => '작업을 대기 중으로 되돌렸습니다';

  @override
  String get tasks => '작업';

  @override
  String get techDebtScan => '기술 부채 점검';

  @override
  String get techDebtScanSubtitle => '거대 스크립트, 중복, TODO';

  @override
  String get techDebtTaskCreated => '기술 부채 작업을 만들었습니다';

  @override
  String get tellUsMore => '자세히 알려주세요';

  @override
  String get test => '테스트';

  @override
  String get testConnection => '연결 테스트';

  @override
  String get testTaskCreated => '테스트 작업을 만들었습니다';

  @override
  String get testing => '테스트 중...';

  @override
  String get theme => '테마';

  @override
  String get thinking => '생각 중...';

  @override
  String timeDaysAgo(Object days) {
    return '$days일 전';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours시간 전';
  }

  @override
  String get timeJustNow => '방금';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes분 전';
  }

  @override
  String timeMonthsAgo(Object months) {
    return '$months개월 전';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return '$seconds초 전';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return '$weeks주 전';
  }

  @override
  String get titleHint => '제목';

  @override
  String get titleIsRequired => '제목을 입력해야 합니다';

  @override
  String get trackAlpha => '알파';

  @override
  String get trackBeta => '베타';

  @override
  String get trackInternal => '내부';

  @override
  String get trackProd => '프로덕션';

  @override
  String triggeredOfItems(Object done, Object total) {
    return '$total개 중 $done개 항목 실행됨';
  }

  @override
  String get tryChangingFilters => '카테고리나 상태 필터를 바꿔 보세요';

  @override
  String get type => '유형';

  @override
  String get typeBug => '버그';

  @override
  String get typeFeature => '기능';

  @override
  String typeFilterChip(Object value) {
    return '유형: $value';
  }

  @override
  String get typeFix => '수정';

  @override
  String get typeIdea => '아이디어';

  @override
  String get typeIssue => '이슈';

  @override
  String get updateAvailable => '업데이트 있음';

  @override
  String get updateAvailableBody =>
      'GitHub에 새 버전이 있습니다.\n최신 코드를 받아 다시 빌드하면 업데이트됩니다.';

  @override
  String get updateFailed => '업데이트 실패';

  @override
  String updatedAgo(Object time) {
    return '$time 업데이트';
  }

  @override
  String updatedNamed(Object label) {
    return '$label 업데이트됨';
  }

  @override
  String get uploadToGooglePlay => 'Google Play에 업로드';

  @override
  String urgentCountLabel(Object count) {
    return '긴급 $count';
  }

  @override
  String get urgentLabel => '긴급';

  @override
  String get userFallback => '사용자';

  @override
  String get version => '버전';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => '실패한 작업 보기';

  @override
  String get viewIssues => '이슈 보기';

  @override
  String get viewOnGitHub => 'GitHub에서 보기';

  @override
  String get warningPublishesToAll => '주의: 모든 사용자에게 게시됩니다!';

  @override
  String get webDeploy => '웹 배포';

  @override
  String get webDeploySectionDesc => '서버를 통해 웹 앱을 빌드하고 배포하세요.';

  @override
  String get website => '웹사이트';

  @override
  String get whatIsThis => '이게 뭔가요?';

  @override
  String get workOnAll => '모두 작업';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n(막힌 항목 $count개는 건너뜁니다.)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return '대기 중인 항목 $count개에 모두 AI를 실행할까요?\n차례대로 처리됩니다.';
  }

  @override
  String get workOnAllPending => '대기 항목 모두 작업';

  @override
  String get workOnThis => '이 항목 작업';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return '$agent 실행 대상:\n\"$title\"';
  }

  @override
  String get workerUrl => 'Worker URL';

  @override
  String get workerUrlAutoDetected => 'settings.json에서 자동 감지됨 (읽기 전용)';

  @override
  String get workerUrlCopied => 'Worker URL을 복사했습니다';

  @override
  String get workerUrlHelp => '이 URL은 데스크톱 앱이나 서버 관리자에게서 확인하세요';

  @override
  String get workerUrlSaved => 'Worker URL을 저장했습니다';

  @override
  String get workerUrlSetHint =>
      'server/config/settings.json에 cloudflare.worker_url을 설정하세요';

  @override
  String get youreAllSet => '준비가 끝났습니다!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet => '아직 AGENTS.md가 없습니다. 추가를 눌러 AI용 프로젝트 지침을 작성하세요.';

  @override
  String get cannotSaveEmptyAgentsMd => '빈 AGENTS.md는 저장할 수 없습니다';

  @override
  String get agentsMdSaved => 'AGENTS.md를 저장했습니다';

  @override
  String get reportEmailLabel => '이메일 (선택 사항)';

  @override
  String get reportEmailHint => '답변을 원하면 이메일을 입력하세요';

  @override
  String get reportEmailNote => '이 신고에 답할 때만 사용합니다. 익명으로 남으려면 비워 두세요.';

  @override
  String get reportEmailInvalid => '이메일 주소 형식이 아닌 것 같습니다.';

  @override
  String get reportReply => '답장';

  @override
  String reportReplySubject(String app) {
    return '$app 신고 관련';
  }

  @override
  String get navDelivery => '배포 관리';

  @override
  String get navBuckets => '버킷';

  @override
  String get deliveryModeTooltip => '배포 관리 모드';

  @override
  String get apiKeyRefusedBanner => 'API 키가 거부되었습니다. 눌러서 설정에서 고치세요';

  @override
  String get errOffline => '서버에 연결할 수 없습니다. 연결을 확인하세요';

  @override
  String get errTimeout => '서버 응답이 너무 오래 걸립니다. 다시 시도하세요';

  @override
  String errGatewayTimeout(int status) {
    return '서버가 제때 응답하지 않았습니다 (게이트웨이 시간 초과 $status)';
  }

  @override
  String errGateway(int status) {
    return '게이트웨이 뒤의 서버에 연결할 수 없습니다 (오류 $status). 실행 중인지 확인하세요';
  }

  @override
  String errServer(int status) {
    return '서버 오류 ($status). 나중에 다시 시도하세요';
  }

  @override
  String errUnauthorized(int status) {
    return '권한 없음 ($status). 설정에서 API 키를 확인하세요';
  }

  @override
  String errNotFound(int status) {
    return '서버에서 찾을 수 없습니다 ($status)';
  }

  @override
  String errRateLimited(int status) {
    return '요청이 너무 많습니다 ($status). 잠시 후 다시 시도하세요';
  }

  @override
  String errTooLarge(int status) {
    return '서버가 받기에 너무 큽니다 ($status)';
  }

  @override
  String errRejected(int status) {
    return '서버가 요청을 거부했습니다 ($status)';
  }

  @override
  String get errBadResponse => '서버가 앱이 읽을 수 없는 응답을 보냈습니다';

  @override
  String get errUnknown => '요청에 실패했습니다. 다시 시도하세요';

  @override
  String bucketsCounting(String bucket) {
    return '$bucket 세는 중...';
  }

  @override
  String get bucketsTakedownTitle => '게시 중단 (신규 + 기존)';

  @override
  String get bucketsDeleteForeverTitle => '영구 삭제';

  @override
  String bucketsDeleteWarning(int count) {
    return '객체 $count개가 삭제됩니다. 되돌릴 수 없습니다.';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return '키 $count개는 기존 쌍둥이 버킷에 짝이 없어 이 버킷에서만 삭제됩니다.';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return '확인하려면 버킷 이름을 입력하세요: $bucket';
  }

  @override
  String get bucketsTakedown => '게시 중단';

  @override
  String bucketsDeleted(int count) {
    return '객체 $count개 삭제됨';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return '객체 $count개 삭제됨, 기존 쌍둥이에서 $twin개';
  }

  @override
  String bucketsCopySource(String path) {
    return '원본: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return '원본 폴더: $path';
  }

  @override
  String get bucketsWholeBucket => '(버킷 전체)';

  @override
  String get bucketsCopyNote => '복사는 저장소 서비스 안에서 이루어지며 휴대전화를 거치지 않습니다.';

  @override
  String get bucketsTargetKey => '대상 키';

  @override
  String get bucketsTargetPrefix => '대상 접두사';

  @override
  String bucketsCopyStarted(String op) {
    return '복사 시작됨 ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => '헤더 고치기';

  @override
  String bucketsFixHeadersBody(String path) {
    return '$path 아래 객체의 Cache-Control 헤더를 확인하고, 표준과 다른 객체는 그 자리에서 다시 씁니다 (Content-Type 유지). 다운로드는 없습니다.\n\n일부러 변경 가능하게 둔 접두사는 건너뜁니다.';
  }

  @override
  String bucketsFixStarted(String op) {
    return '헤더 복구 시작됨 ($op)';
  }

  @override
  String get bucketsOperations => '작업 내역';

  @override
  String get bucketsNoOperations => '아직 작업 내역이 없습니다';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  성공 $ok  ·  실패 $failed';
  }

  @override
  String get bucketsTwinDiffRunning => '쌍둥이 버킷과 비교 중...';

  @override
  String get bucketsLocalDiffRunning => '로컬과 비교 중...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (기존 쌍둥이)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return '로컬 게시 폴더 <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => '기존 쌍둥이에 없음';

  @override
  String get bucketsMissingInBucket => '버킷에 없음';

  @override
  String get bucketsOnlyInLegacy => '기존 쌍둥이에만 있음';

  @override
  String get bucketsOnlyInBucket => '버킷에만 있음';

  @override
  String get bucketsSizeMismatch => '크기 다름';

  @override
  String get bucketsUnmapped => '짝 없음 (규칙 없음)';

  @override
  String get bucketsDerived => '버킷에서 생성됨 (썸네일)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => '이 폴더의 헤더 고치기';

  @override
  String get bucketsDiffs => '차이';

  @override
  String get bucketsTwinDiff => '기존 쌍둥이와 비교';

  @override
  String get bucketsLocalDiff => '로컬 폴더와 비교';

  @override
  String get bucketsIntro =>
      '버킷은 내용의 이름을 딴 저장소입니다. 개수는 요청할 때만 셉니다 (목록만 읽고 다운로드 없음).';

  @override
  String get bucketsBadgeLegacy => '기존';

  @override
  String get bucketsBadgePrivate => '비공개';

  @override
  String get bucketsBadgeContent => '콘텐츠';

  @override
  String get bucketsNotCounted => '세지 않음';

  @override
  String bucketsObjectCount(int count) {
    return '객체 $count개';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return '쌍둥이: $twin';
  }

  @override
  String get bucketsCount => '세기';

  @override
  String get bucketsEmptyFolder => '빈 폴더입니다';

  @override
  String get bucketsTruncated => '목록이 잘렸습니다. 더 작은 폴더를 여세요';

  @override
  String bucketsSelectedCount(int count) {
    return '$count개 선택됨';
  }

  @override
  String get bucketsClearSelection => '선택 해제';

  @override
  String get bucketsTakedownTooltip => '게시 중단 (기존 쌍둥이에서도 삭제)';

  @override
  String get bucketsSize => '크기';

  @override
  String get bucketsContentType => '유형';

  @override
  String get bucketsModified => '수정일';

  @override
  String get bucketsNone => '(없음)';

  @override
  String get bucketsMutableOnPurpose => '일부러 변경 가능하게 둠: 적용되는 표준 없음';

  @override
  String bucketsHeaderOk(String kind) {
    return '캐시 표준 충족 ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return '표준: $expected';
  }

  @override
  String get bucketsLegacyTwin => '기존 쌍둥이';

  @override
  String get bucketsAddressCopied => '주소를 복사했습니다';

  @override
  String get bucketsCopyAddress => '주소 복사';

  @override
  String get bucketsOpen => '열기';

  @override
  String get bucketsPrivateNoAddress => '비공개 버킷이라 공개 주소가 없습니다';

  @override
  String get kindCard => '카드';

  @override
  String get assetCodeMode => '코드 모드';

  @override
  String get deliveryPoolNeverRan => '실행한 적 없음';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (시험 실행)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · 이미지 $total개, 정상 $valid, 태그 $tagged, 실패 $failed';
  }

  @override
  String get reportErrEmpty => '먼저 메시지를 작성하세요.';

  @override
  String get reportErrTooLarge => '첨부 파일이 너무 큽니다. 하나를 빼고 다시 시도하세요.';

  @override
  String deliverySavedLive(Object time) {
    return '저장되어 바로 적용됨 ($time): 개수를 새로고침합니다';
  }

  @override
  String get deliveryReindexTitle => '메타데이터 다시 읽기';

  @override
  String get deliveryReindexBody =>
      '버킷에서 EXIF가 바뀐 이미지용입니다. 파일 이름을 쉼표로 구분해 입력하세요 (예: 12.jpg, 340.jpg). 비워 두면 Generic 전체를 다시 읽습니다 (약 1500개, 몇 분).';

  @override
  String get deliveryReindexNames => '파일 이름';

  @override
  String get deliveryReindexAction => '읽기';

  @override
  String deliveryReindexed(Object count) {
    return '이미지 $count개를 다시 읽고 매니페스트를 갱신했습니다';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return '이미지 $count개를 다시 읽음, $missing개 없음, 매니페스트 갱신됨';
  }

  @override
  String get deliveryDryRunStarted => '시험 실행 시작됨: 보고서만 만듭니다';

  @override
  String get deliveryNormalizeStarted => '정규화를 시작했습니다';

  @override
  String get deliveryCancelRequested => '취소를 요청했습니다';

  @override
  String get deliveryNeverSaved => '저장한 적 없음';

  @override
  String get deliveryPoolJigsaw => 'Jigsaw 풀';

  @override
  String get deliveryPoolCards => '카드';

  @override
  String get deliveryPoolEvents => '이벤트';

  @override
  String get deliveryEvent => '이벤트';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return '$pool 풀: 이미지 $total개, 태그 $tagged, 태그 없음 $untagged';
  }

  @override
  String get deliverySaveBeforeSwitch => '풀을 바꾸기 전에 변경 사항을 저장하세요.';

  @override
  String get deliveryReindexTooltip => '메타데이터 다시 읽기 (EXIF가 바뀐 경우)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return '마지막 규칙: $time  ·  기본 제공: $served / $total';
  }

  @override
  String get deliveryIntro =>
      '스위치 끔 = 해당 값의 이미지가 매니페스트에서 빠집니다. 저장하면 바로 적용되며 이제 모든 컬렉션 / 덱을 거릅니다. 규칙이 놓친 항목은 차단 목록으로 막습니다.';

  @override
  String get deliveryNormalizeTitle => '정규화: 빠진 태그 생성';

  @override
  String get deliveryDryRun => '시험 실행';

  @override
  String get deliveryNormalizeNoStatus =>
      '상태 확인 불가: 서버가 /api/normalize/status에 응답하지 않았습니다';

  @override
  String deliveryIndex(Object index) {
    return '색인: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return '마지막 실행: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => '모든 앱 (전역)';

  @override
  String deliveryBlockTitle(Object scope) {
    return '차단 · $scope';
  }

  @override
  String get deliveryOpenList => '목록 열기';

  @override
  String get deliveryBlockIntro =>
      '전역 차단은 모든 앱에 적용됩니다. 한 앱에서만 막으려면 앱을 선택하세요. 규칙 다음에 적용됩니다.';

  @override
  String get deliveryBlockEmpty => '이 풀에는 차단할 것이 없습니다 (버킷이 비어 있음).';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return '항목 $count개 · 태그 $tagged/$count';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return '항목 $count개 · 태그 $tagged/$count · 모두 차단됨';
  }

  @override
  String get deliveryAppsHint => '앱: 눌러서 그 앱의 규칙 수정';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return '기본  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      '기본 규칙: ?app=을 보내지 않는 이전 버전과 자체 규칙이 없는 앱';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return '$app 전용 규칙';
  }

  @override
  String get deliveryCustomRuleOn => '끄면 기본 규칙으로 돌아갑니다';

  @override
  String get deliveryCustomRuleOff => '꺼짐: 기본 규칙이 적용됩니다. 켜면 기본 규칙의 사본에서 시작합니다.';

  @override
  String get deliveryScopeTitle => '선택한 컬렉션만';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return '컬렉션 $selected/$total개: 새로 게시된 것은 이 앱에 오지 않습니다';
  }

  @override
  String get deliveryScopeOff => '꺼짐: 새로 게시된 컬렉션이 모두 이 앱에도 옵니다';

  @override
  String get deliveryScopeNone => '선택 없음: 빈 목록은 저장되지 않으며 규칙은 \"전체\"로 돌아갑니다.';

  @override
  String get deliveryRulesEnabled => '규칙 사용';

  @override
  String get deliveryRulesEnabledHint => '끔 = 이 규칙은 아무것도 거르지 않습니다';

  @override
  String get deliveryServeUntagged => '태그 없는 이미지 제공';

  @override
  String deliveryUntaggedCount(Object count) {
    return '메타데이터 없는 이미지 $count개';
  }

  @override
  String get deliveryQuick => '빠른 선택:';

  @override
  String deliveryOffCount(Object count) {
    return '꺼짐 $count';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · 값 $count개';
  }

  @override
  String get deliveryUnsaved => '저장하지 않은 변경 사항이 있습니다';

  @override
  String get deliveryInSync => '서버와 같음';

  @override
  String get deliverySavePublish => '저장하고 게시';

  @override
  String get notesTab => '메모';

  @override
  String get filterUnread => '읽지 않음';

  @override
  String get noNotices => '아직 메모가 없습니다';

  @override
  String get noUnreadNotices => '읽지 않은 메모가 없습니다';

  @override
  String get markUnread => '읽지 않음으로 표시';

  @override
  String get deleteNoticeTitle => '메모를 삭제할까요?';

  @override
  String get deleteNoticeBody => '이 메모가 영구 삭제됩니다.';

  @override
  String get usersTitle => '사용자';

  @override
  String get usersManage => '사용자 관리';

  @override
  String get usersManageSubtitle => '멤버 추가, 새 키 발급, 키 끄기';

  @override
  String get agbAccountTitle => '서버 계정';

  @override
  String signedInAs(Object name) {
    return '$name(으)로 로그인됨';
  }

  @override
  String get roleAdmin => '관리자';

  @override
  String get roleMember => '멤버';

  @override
  String get usersAddMember => '멤버 추가';

  @override
  String get usersName => '이름';

  @override
  String get usersProjectsRoot => '서버의 프로젝트 폴더';

  @override
  String get usersProjectsRootHint => '이 멤버의 새 앱은 이 폴더에 만들어집니다';

  @override
  String get usersCreate => '만들기';

  @override
  String get usersNameRequired => '이름을 입력하세요';

  @override
  String usersKeyTitle(Object name) {
    return '$name의 키';
  }

  @override
  String get usersKeyOnce => '이 키는 한 번만 표시됩니다. 지금 복사해 비공개로 전달하세요.';

  @override
  String get usersCopyKey => '키 복사';

  @override
  String get usersKeyCopied => '복사됨';

  @override
  String get usersScanToPair => '멤버의 휴대전화에서: 설정 > QR 스캔으로 페어링.';

  @override
  String usersAppCount(int count) {
    return '앱: $count';
  }

  @override
  String get usersInactive => '비활성';

  @override
  String get usersDeactivate => '비활성화';

  @override
  String usersDeactivateTitle(Object name) {
    return '$name을(를) 비활성화할까요?';
  }

  @override
  String get usersDeactivateBody => '키가 즉시 작동을 멈춥니다. 앱은 서버에 남습니다.';

  @override
  String get usersRotateKey => '새 키';

  @override
  String usersRotateTitle(Object name) {
    return '$name에게 새 키를 줄까요?';
  }

  @override
  String get usersRotateBody => '현재 키가 즉시 작동을 멈춥니다.';

  @override
  String get usersEmpty => '아직 사용자가 없습니다';

  @override
  String buildStartedBy(Object name) {
    return '시작한 사람: $name';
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
  String get storeNotOnStore => '아직 스토어에 없음';

  @override
  String get storeNotChecked => '아직 확인 안 됨';

  @override
  String get trackProduction => '프로덕션';

  @override
  String get trackLive => '출시됨';

  @override
  String get trackApproved => '승인됨, 출시 준비 완료';

  @override
  String get storeNotReleasedYet => '아직 출시 안 됨';

  @override
  String get trackReview => '심사 중';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => '준비 중';

  @override
  String get storeRefreshStatus => '스토어 상태 새로고침';

  @override
  String storeLastChecked(Object time) {
    return '마지막 확인 $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return '마지막 확인 실패: $error';
  }

  @override
  String get storeShowDetails => '스토어 상세 보기';

  @override
  String get storeHideDetails => '스토어 상세 숨기기';

  @override
  String get storeNoBuildAttached => '연결된 빌드 없음';

  @override
  String storeActionFailed(Object error) {
    return '실패: $error';
  }

  @override
  String get promoteToProduction => '프로덕션으로 승격';

  @override
  String get promoteChooseSource => '어느 트랙을 프로덕션으로 보낼까요?';

  @override
  String promoteBody(Object version, Object track) {
    return '$track의 버전 $version이(가) 모든 사용자에게 프로덕션으로 나갑니다. 다시 빌드하지 않습니다.';
  }

  @override
  String get promoteNoSource => '승격할 출시 버전이 있는 트랙이 없습니다.';

  @override
  String get promoteConfirm => '승격';

  @override
  String promoteDone(Object version, Object track) {
    return '버전 $version이(가) 이제 $track에 있습니다.';
  }

  @override
  String get submitForReview => '심사 제출';

  @override
  String get submitReviewTitle => 'App Review에 제출할까요?';

  @override
  String submitReviewBody(Object version) {
    return '버전 $version을(를) Apple 심사에 보냅니다. 승인되면 모든 App Store 사용자에게 공개될 수 있습니다. 이 앱에서는 되돌릴 수 없습니다.';
  }

  @override
  String get submitReviewConfirm => '네, 제출';

  @override
  String submitReviewDone(Object version) {
    return '버전 $version을(를) 심사에 제출했습니다.';
  }

  @override
  String get tryDemo => '데모 체험';

  @override
  String get tryDemoSubtitle => '샘플 데이터로 모든 화면을 둘러보세요. 서버가 필요 없습니다.';

  @override
  String get demoBanner => '데모: 샘플 데이터이며 동작은 시뮬레이션입니다';

  @override
  String get exitDemo => '데모 종료';

  @override
  String get signInWithApple => 'Apple로 로그인';

  @override
  String get continueWithoutAccount => '계정 없이 계속';

  @override
  String get continueWithoutAccountHint =>
      '모두 정상입니다. 서버 목록은 이 기기에 남으며, 나중에 설정에서 로그인할 수 있습니다.';

  @override
  String get appleAccount => 'Apple 계정';

  @override
  String get appleAccountHint => '서버 목록을 Apple ID에 보관해 새 기기에서도 서버를 찾을 수 있습니다.';

  @override
  String get deleteAccount => '계정 삭제';

  @override
  String get deleteAccountTitle => '계정을 삭제할까요?';

  @override
  String get deleteAccountBody =>
      '저장된 서버 목록이 저희 서버에서 삭제되고 AGB의 Apple로 로그인이 해지됩니다. 내 AGB 서버와 프로젝트는 그대로 유지됩니다.';

  @override
  String get accountDeleted => '계정을 삭제했습니다';

  @override
  String get storeNotAvailable => '스토어를 사용할 수 없습니다';

  @override
  String get storesTitle => '스토어';

  @override
  String get storesHint => 'AGB는 켜진 스토어에만 빌드하고 업로드합니다. 끔 = 누가 요청해도 거부합니다.';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => '앱 목록을 불러오지 못했습니다';

  @override
  String get savedServersUnavailable =>
      '저장된 서버를 읽지 못했습니다. 주소를 직접 입력하거나 나중에 다시 시도하세요.';

  @override
  String get uploadToBothStores => 'Google Play와 App Store에 업로드';

  @override
  String get uploadToAppStore => 'TestFlight / App Store에 업로드';

  @override
  String get deployToBothStoresBody =>
      '앱이 Google Play와 App Store 프로덕션에 바로 출시됩니다.';

  @override
  String get deployStatusUnreachable => '서버가 응답하지 않습니다. 다시 시도하는 중...';

  @override
  String get buildStarted => '빌드를 시작했습니다';

  @override
  String get serverResetDone => '서버를 재시작했습니다';

  @override
  String get phaseQueued => '대기열';

  @override
  String get phaseWaiting => '대기 중';

  @override
  String get phasePreparing => '준비 중';

  @override
  String get phaseBuilding => '빌드 중';

  @override
  String get phaseUploading => '업로드 중';

  @override
  String get phaseFixing => '수정 중';

  @override
  String get appleAppId => 'Apple 앱 ID';

  @override
  String get agentDefault => '기본 에이전트';

  @override
  String get priorityUrgent => '긴급';

  @override
  String get priorityHigh => '높음';

  @override
  String get priorityNormal => '보통';

  @override
  String get priorityLow => '낮음';

  @override
  String get levelError => '오류';

  @override
  String get levelWarning => '경고';

  @override
  String get levelSuccess => '성공';

  @override
  String get levelInfo => '정보';

  @override
  String get unknownApp => '알 수 없는 앱';

  @override
  String get updateRepoNotFound => '프로젝트 폴더를 찾을 수 없습니다';

  @override
  String get updateAlreadyCurrent => '이미 최신입니다';

  @override
  String get openAppStoreConnect => 'App Store Connect 열기';

  @override
  String get openGooglePlay => 'Google Play 열기';

  @override
  String get themeNavy => '네이비';

  @override
  String get themeLight => '라이트';

  @override
  String get themePink => '핑크';
}
