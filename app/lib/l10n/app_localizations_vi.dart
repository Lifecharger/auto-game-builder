// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get about => 'Giới thiệu';

  @override
  String get aboutApp => 'Ứng dụng';

  @override
  String actionTriggered(Object action) {
    return 'Đã chạy $action';
  }

  @override
  String get add => 'Thêm';

  @override
  String agentLabelWith(Object agent) {
    return 'Tác nhân: $agent';
  }

  @override
  String get agentLocal => 'Cục bộ';

  @override
  String get agentNone => 'Không có';

  @override
  String get agentRunsOnServer =>
      'Tác nhân chạy trên máy chủ và có quyền truy cập dự án';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return 'Đã chạy $agent cho \"$title\"';
  }

  @override
  String get aiAgent => 'Tác nhân AI';

  @override
  String get aiAgentUpdated => 'Đã cập nhật tác nhân AI';

  @override
  String get aiResponse => 'Phản hồi của AI';

  @override
  String get allApps => 'Mọi ứng dụng';

  @override
  String get allAppsCompletedOrPostponed =>
      'Mọi ứng dụng đều đã hoàn thành hoặc tạm hoãn';

  @override
  String get allAppsHaveAutomations => 'Mọi ứng dụng đều đã có tự động hóa';

  @override
  String get allAppsHint => 'Mọi ứng dụng';

  @override
  String get allPendingBlocked => 'Mọi mục đang chờ đều bị chặn bởi phụ thuộc';

  @override
  String get apiConnection => 'Kết nối API';

  @override
  String get apiUrlSaved => 'Đã lưu URL API';

  @override
  String get appCreated => 'Đã tạo ứng dụng!';

  @override
  String get appDetail => 'Chi tiết ứng dụng';

  @override
  String get appFallback => 'Ứng dụng';

  @override
  String get appNameHint => 'Tên ứng dụng (vd: My Game)';

  @override
  String get appStatusBuilding => 'đang build';

  @override
  String get appStatusDeploying => 'đang triển khai';

  @override
  String get appStatusError => 'lỗi';

  @override
  String get appStatusFixing => 'đang sửa';

  @override
  String get appStatusIdle => 'rảnh';

  @override
  String get appStatusPublished => 'đã phát hành';

  @override
  String get appStatusQueued => 'đang xếp hàng';

  @override
  String get appStatusUploading => 'đang tải lên';

  @override
  String get appStatusWorking => 'đang làm việc';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc =>
      'Ứng dụng di động/máy tính, có triển khai lên Google Play';

  @override
  String get appTypeGodotDesc =>
      'Dự án game có đích xuất (Windows, Android, Web)';

  @override
  String get appTypePhaserDesc =>
      'Game Phaser 3 + TypeScript, đóng gói thành AAB Android qua Capacitor';

  @override
  String get appTypePythonDesc => 'Dự án Python có chạy script và quản lý pip';

  @override
  String get appTypeWebDesc => 'Ứng dụng web, có triển khai lên hosting tĩnh';

  @override
  String get apps => 'Ứng dụng';

  @override
  String get archivedLabel => 'đã lưu trữ';

  @override
  String get artAndAssets => 'Mỹ thuật & tài nguyên';

  @override
  String get artBible => 'Sổ tay mỹ thuật';

  @override
  String get artBibleCardSubtitle => 'Tài liệu gốc về phong cách hình ảnh';

  @override
  String get artBibleHint =>
      'Bản sắc, bảng màu (hex), kiểu chữ, điều cấm, thông số kỹ thuật...';

  @override
  String get artBibleSaved => 'Đã lưu sổ tay mỹ thuật';

  @override
  String get artBibleShort => 'Sổ tay mỹ thuật';

  @override
  String get artBibleSubtitle =>
      'Nền tảng phong cách hình ảnh: bảng màu, kiểu chữ, điều cấm. Mọi nhiệm vụ tài nguyên đều dựa vào đây.';

  @override
  String get artBibleTaskCreated => 'Đã tạo nhiệm vụ sổ tay mỹ thuật';

  @override
  String artBibleTitle(Object app) {
    return 'Sổ tay mỹ thuật - $app';
  }

  @override
  String get askAQuestionHint => 'Đặt câu hỏi...';

  @override
  String get askAgent => 'Hỏi tác nhân';

  @override
  String get askAnythingAboutYourApps =>
      'Hỏi bất cứ điều gì về ứng dụng của bạn';

  @override
  String get assetAudit => 'Kiểm tra tài nguyên';

  @override
  String get assetAuditSubtitle => 'Tham chiếu hỏng, tệp thừa, tài nguyên tạm';

  @override
  String get assetAuditTaskCreated => 'Đã tạo nhiệm vụ kiểm tra tài nguyên';

  @override
  String get assetSpecTaskCreated => 'Đã tạo nhiệm vụ mô tả tài nguyên';

  @override
  String get assetSpecs => 'Mô tả tài nguyên';

  @override
  String get assetSpecsSubtitle => 'Prompt cho từng tài nguyên từ sổ tay';

  @override
  String get attachments => 'Tệp đính kèm';

  @override
  String attachmentsCount(Object count) {
    return 'Tệp đính kèm ($count)';
  }

  @override
  String get automationCreated => 'Đã tạo tự động hóa';

  @override
  String get automationStateStarted => 'đã bắt đầu';

  @override
  String get automationStateStopped => 'đã dừng';

  @override
  String automationToggled(Object app, Object state) {
    return '$app $state';
  }

  @override
  String get automationUpdated => 'Đã cập nhật tự động hóa';

  @override
  String get back => 'Quay lại';

  @override
  String get backend => 'Backend';

  @override
  String get balanceCheck => 'Kiểm tra cân bằng';

  @override
  String get balanceCheckSubtitle => 'Kinh tế, tiến trình, phần thưởng';

  @override
  String get balanceCheckTaskCreated => 'Đã tạo nhiệm vụ kiểm tra cân bằng';

  @override
  String batchRunError(Object error) {
    return 'Lỗi khi chạy hàng loạt: $error';
  }

  @override
  String blockedByList(Object ids) {
    return 'bị chặn bởi $ids';
  }

  @override
  String blockedByTask(Object id) {
    return 'Bị chặn bởi #$id';
  }

  @override
  String blockedCountLabel(Object count) {
    return '$count bị chặn';
  }

  @override
  String blockerNotInList(Object id) {
    return 'Nhiệm vụ #$id không có trong danh sách hiện tại (đã lưu trữ hoặc đã xóa)';
  }

  @override
  String get brainstormAndCreate => 'Lên ý tưởng & tạo';

  @override
  String get brainstormConceptHint =>
      'Ý tưởng ban đầu (vd: \"game idle đàn kiến\", \"giải đố trọng lực\")';

  @override
  String get brainstormCreated => 'Đã tạo dự án kèm nhiệm vụ lên ý tưởng!';

  @override
  String get brainstormDesc =>
      'Tạo dự án mới kèm nhiệm vụ lên ý tưởng. Khi nhiệm vụ chạy, AI viết GDD đầy đủ và các nhiệm vụ đầu tiên.';

  @override
  String get brainstormNameHint =>
      'Tên dự án (không bắt buộc, AI có thể gợi ý)';

  @override
  String get brainstormNewGame => 'Lên ý tưởng game mới';

  @override
  String get build => 'Build';

  @override
  String get buildAndDeploy => 'Build & triển khai';

  @override
  String get buildCancelled => 'Đã hủy build';

  @override
  String get buildFailedLabel => 'build thất bại';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => 'Đích build';

  @override
  String get builds => 'Bản build';

  @override
  String builtCount(Object count) {
    return 'Đã build ($count)';
  }

  @override
  String get buyMeACoffee => 'Mời tôi ly cà phê';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return 'Mời tôi ly cà phê  $price';
  }

  @override
  String get cancel => 'Hủy';

  @override
  String get cannotReachServer => 'Không kết nối được máy chủ';

  @override
  String cannotReachServerWith(Object error) {
    return 'Không kết nối được máy chủ: $error';
  }

  @override
  String get cannotSaveEmptyArtBible => 'Không thể lưu sổ tay mỹ thuật trống';

  @override
  String get cannotSaveEmptyClaudeMd => 'Không thể lưu CLAUDE.md trống';

  @override
  String get cannotSaveEmptyDesignDoc =>
      'Không thể lưu tài liệu thiết kế trống';

  @override
  String get catBugsCrashes => 'Lỗi & sự cố';

  @override
  String get catCodeStyle => 'Phong cách mã';

  @override
  String get catDeadCode => 'Mã thừa';

  @override
  String get catErrorHandling => 'Xử lý lỗi';

  @override
  String get catMemory => 'Bộ nhớ';

  @override
  String get categoryAccessibility => 'Trợ năng';

  @override
  String get categoryBug => 'Lỗi';

  @override
  String get categoryFeatures => 'Tính năng';

  @override
  String get categoryMonetization => 'Kiếm tiền';

  @override
  String get categoryOther => 'Khác';

  @override
  String get categoryGameRequest => 'Yêu cầu game';

  @override
  String get filterGameRequests => 'Game';

  @override
  String get gameRequestsEmpty => 'Chưa có yêu cầu game';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yêu cầu',
      one: '1 yêu cầu',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => 'Người chơi đã viết gì';

  @override
  String get categoryPerformance => 'Hiệu năng';

  @override
  String get categorySecurity => 'Bảo mật';

  @override
  String get categorySuggestion => 'Góp ý';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return '$count ký tự';
  }

  @override
  String get chatHistory => 'Lịch sử trò chuyện';

  @override
  String get chatLogs => 'Báo cáo';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return '$count tin nhắn • $date';
  }

  @override
  String get checkBugsCrashes => 'Lỗi & sự cố';

  @override
  String get checkCodeStyle => 'Phong cách mã';

  @override
  String get checkDeadCode => 'Mã thừa';

  @override
  String get checkErrorHandling => 'Xử lý lỗi';

  @override
  String get checkMemoryLeaks => 'Rò rỉ bộ nhớ';

  @override
  String get checkPerformanceIssues => 'Vấn đề hiệu năng';

  @override
  String get checkSecurityVulnerabilities => 'Lỗ hổng bảo mật';

  @override
  String get checksToRun => 'Các kiểm tra cần chạy:';

  @override
  String get claudeMdHint => 'Quy ước dự án, lệnh build, quy tắc...';

  @override
  String get claudeMdSaved => 'Đã lưu CLAUDE.md';

  @override
  String get claudeMdSubtitle =>
      'Hướng dẫn dự án cho các tác nhân AI làm việc với ứng dụng này.';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => 'Xóa';

  @override
  String get clearFilters => 'Xóa bộ lọc';

  @override
  String get clearMessages => 'Xóa tin nhắn';

  @override
  String clearMessagesConfirm(Object count) {
    return 'Xóa tất cả $count tin nhắn trong cuộc trò chuyện này?';
  }

  @override
  String get close => 'Đóng';

  @override
  String get codeCheck => 'Kiểm tra mã';

  @override
  String get codeCheckBody =>
      'Thao tác này tạo nhiệm vụ để tác nhân AI xem lại mã và ghi những gì tìm thấy thành vấn đề.';

  @override
  String get codeCheckRequested => 'Đã yêu cầu kiểm tra mã';

  @override
  String get codeCheckResults => 'Kết quả kiểm tra mã';

  @override
  String get codeReview => 'Đánh giá mã';

  @override
  String get codeReviewSubtitle => 'Lỗi, sự cố, chất lượng mã';

  @override
  String get complete => 'Hoàn thành';

  @override
  String completedCount(Object count) {
    return 'Đã hoàn thành ($count)';
  }

  @override
  String get connectToYourServer => 'Kết nối với máy chủ của bạn';

  @override
  String get connectYourPhone => 'Kết nối điện thoại của bạn';

  @override
  String get connectedSuccessfully => 'Đã kết nối';

  @override
  String connectedTo(Object server) {
    return 'Đã kết nối với $server';
  }

  @override
  String get connecting => 'Đang kết nối...';

  @override
  String get connectionFailed => 'Kết nối thất bại';

  @override
  String get connectionSuccessful => 'Kết nối thành công!';

  @override
  String get connectionTimedOut => 'Hết thời gian kết nối';

  @override
  String get consistencyCheck => 'Kiểm tra nhất quán';

  @override
  String get consistencyCheckSubtitle => 'Sai lệch giữa GDD, mã và dữ liệu';

  @override
  String get consistencyCheckTaskCreated =>
      'Đã tạo nhiệm vụ kiểm tra nhất quán';

  @override
  String get console => 'Bảng điều khiển';

  @override
  String get contentAudit => 'Kiểm tra nội dung';

  @override
  String get contentAuditSubtitle => 'Màn chơi, nhân vật, vật phẩm, văn bản';

  @override
  String get contentAuditTaskCreated => 'Đã tạo nhiệm vụ kiểm tra nội dung';

  @override
  String get continueLabel => 'Tiếp tục';

  @override
  String get control => 'Điều khiển';

  @override
  String get copiedToClipboard => 'Đã sao chép';

  @override
  String copiedToClipboardNamed(Object label) {
    return 'Đã sao chép $label';
  }

  @override
  String get copy => 'Sao chép';

  @override
  String get copyAiResponse => 'Sao chép phản hồi của AI';

  @override
  String get copyDescription => 'Sao chép mô tả';

  @override
  String get copyTitle => 'Sao chép tiêu đề';

  @override
  String get copyUrl => 'Sao chép URL';

  @override
  String get couldNotDownloadPdf => 'Không tải được PDF';

  @override
  String get couldNotLoadBuildTargets => 'Không tải được đích build';

  @override
  String get couldNotLoadDirectives => 'Không tải được chỉ thị';

  @override
  String get couldNotOpenLink => 'Không mở được liên kết';

  @override
  String couldNotOpenPdf(Object error) {
    return 'Không mở được PDF: $error';
  }

  @override
  String get couldNotOpenPicker => 'Không mở được trình chọn.';

  @override
  String get create => 'Tạo';

  @override
  String get createApp => 'Tạo ứng dụng';

  @override
  String get createFirstApp => 'Tạo ứng dụng đầu tiên để bắt đầu';

  @override
  String get createIssue => 'Tạo vấn đề';

  @override
  String createdAgo(Object time) {
    return 'tạo $time';
  }

  @override
  String get creating => 'Đang tạo...';

  @override
  String criticalCount(Object count) {
    return '$count nghiêm trọng';
  }

  @override
  String get customAutomationPromptHint => 'Prompt tự động hóa tùy chỉnh...';

  @override
  String get customPrompt => 'Prompt tùy chỉnh';

  @override
  String get dashboard => 'Tổng quan';

  @override
  String get delete => 'Xóa';

  @override
  String get deleteAutomation => 'Xóa tự động hóa';

  @override
  String deleteAutomationConfirm(Object app) {
    return 'Gỡ tự động hóa của $app?';
  }

  @override
  String get deleteChat => 'Xóa cuộc trò chuyện';

  @override
  String get deleteChatConfirm => 'Xóa cuộc trò chuyện này?';

  @override
  String deleteConfirmTitled(Object title) {
    return 'Xóa \"$title\"?\nKhông thể hoàn tác.';
  }

  @override
  String get deleteFailed => 'Xóa thất bại';

  @override
  String get deleteReportBody =>
      'Báo cáo và ảnh chụp màn hình sẽ bị xóa vĩnh viễn.';

  @override
  String get deleteReportTitle => 'Xóa báo cáo?';

  @override
  String get deleted => 'Đã xóa';

  @override
  String get dependsOn => 'Phụ thuộc vào';

  @override
  String get deploy => 'Triển khai';

  @override
  String get deployToProduction => 'Triển khai lên chính thức';

  @override
  String get deployToProductionBody =>
      'Ứng dụng sẽ được build và phát hành cho TẤT CẢ người dùng trên Google Play.\n\nHãy chắc chắn bạn đã thử trên internal/beta.';

  @override
  String get deployToProductionTitle => 'Triển khai lên chính thức?';

  @override
  String get descriptionHint => 'Mô tả...';

  @override
  String get designDoc => 'TL thiết kế';

  @override
  String get designDocHint =>
      'Mô tả tầm nhìn, tính năng, mục tiêu của ứng dụng...';

  @override
  String get designDocSaved => 'Đã lưu tài liệu thiết kế';

  @override
  String get designDocShort => 'Tài liệu thiết kế';

  @override
  String get designDocSubtitle =>
      'AI sẽ dùng tài liệu này làm ngữ cảnh cho mọi việc trên ứng dụng này.';

  @override
  String designDocTitle(Object app) {
    return 'Tài liệu thiết kế - $app';
  }

  @override
  String get designDocument => 'Tài liệu thiết kế';

  @override
  String get designReview => 'Đánh giá thiết kế';

  @override
  String get designReviewSubtitle => 'Kiểm tra GDD, cơ chế, UX';

  @override
  String get designReviewTaskCreated => 'Đã tạo nhiệm vụ đánh giá thiết kế';

  @override
  String get details => 'Chi tiết';

  @override
  String get detectingServer => 'Đang tìm máy chủ...';

  @override
  String get developer => 'Nhà phát triển';

  @override
  String get directServerUrlLan => 'URL máy chủ trực tiếp (LAN)';

  @override
  String get directiveHistory => 'Lịch sử chỉ thị';

  @override
  String get dismiss => 'Bỏ qua';

  @override
  String get display => 'Hiển thị';

  @override
  String get doIt => 'Thực hiện';

  @override
  String get done => 'Xong';

  @override
  String doneOfTotal(Object done, Object total) {
    return 'Xong $done / $total';
  }

  @override
  String durationLabelWith(Object seconds) {
    return 'Thời lượng: $seconds giây';
  }

  @override
  String get edit => 'Sửa';

  @override
  String editNamed(Object label) {
    return 'Sửa $label';
  }

  @override
  String editTitleNamed(Object app) {
    return 'Sửa: $app';
  }

  @override
  String get editWorkerUrl => 'Sửa URL Worker';

  @override
  String get engine => 'Engine';

  @override
  String engineChanged(Object previous, Object current) {
    return 'Engine đã đổi: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return 'Đã xác nhận engine: $engine';
  }

  @override
  String get engineDetectionFailed => 'Không nhận diện được engine';

  @override
  String get enhance => 'Cải thiện';

  @override
  String get enhanceConfirmBody =>
      'AI sẽ viết lại tài liệu. Không thể hoàn tác.';

  @override
  String enhanceConfirmTitle(Object label) {
    return 'Cải thiện $label?';
  }

  @override
  String enhanceError(Object label, Object error) {
    return 'Lỗi khi cải thiện $label: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return 'Đã bắt đầu cải thiện $label trên máy chủ...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return 'Đã cải thiện $label';
  }

  @override
  String get enhancementFailed => 'Cải thiện thất bại';

  @override
  String get enterConceptOrName => 'Nhập ý tưởng hoặc tên dự án';

  @override
  String get enterServerUrlDesc => 'Nhập URL máy chủ Auto Game Builder của bạn';

  @override
  String get enterUrlInPhoneApp =>
      'Nhập URL này trong ứng dụng điện thoại để kết nối từ xa';

  @override
  String get enterValidUrl => 'Nhập URL hợp lệ (vd: http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc => 'Nhập URL Worker để kết nối từ xa';

  @override
  String errorWithMessage(Object error) {
    return 'Lỗi: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return 'Mỗi $minutes phút';
  }

  @override
  String exitLabelWith(Object code) {
    return 'Mã thoát: $code';
  }

  @override
  String get expandFoldersOrCreate =>
      'Mở các thư mục bên dưới hoặc tạo ứng dụng mới';

  @override
  String get failed => 'Thất bại';

  @override
  String failedCountLabel(Object count) {
    return '$count thất bại';
  }

  @override
  String get failedToBrainstorm => 'Lên ý tưởng thất bại';

  @override
  String get failedToCreateApp => 'Tạo ứng dụng thất bại';

  @override
  String get failedToCreateItem => 'Tạo mục thất bại';

  @override
  String get failedToCreateTestTask => 'Tạo nhiệm vụ thử nghiệm thất bại';

  @override
  String get failedToDelete => 'Xóa thất bại';

  @override
  String get failedToLoadApp => 'Không tải được ứng dụng';

  @override
  String get failedToLoadAutomations => 'Không tải được tự động hóa';

  @override
  String get failedToLoadLogs => 'Không tải được nhật ký';

  @override
  String get failedToLoadTasks => 'Không tải được nhiệm vụ';

  @override
  String failedToLoadWithError(Object error) {
    return 'Không tải được: $error';
  }

  @override
  String get failedToRefreshApp => 'Làm mới ứng dụng thất bại';

  @override
  String get failedToRequestCodeCheck => 'Yêu cầu kiểm tra mã thất bại';

  @override
  String get failedToRequestIdeas => 'Yêu cầu ý tưởng thất bại';

  @override
  String get failedToReset => 'Khởi động lại thất bại';

  @override
  String get failedToRunTask => 'Chạy nhiệm vụ thất bại';

  @override
  String failedToSave(Object error) {
    return 'Lưu thất bại: $error';
  }

  @override
  String get failedToStartReupload => 'Không bắt đầu tải lên lại được';

  @override
  String failedToStartServer(Object error) {
    return 'Khởi động máy chủ thất bại: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return 'Bắt đầu thất bại: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return 'Chạy $action thất bại';
  }

  @override
  String get failedToTriggerRun => 'Không bắt đầu lượt chạy được';

  @override
  String get failedToUpdate => 'Cập nhật thất bại';

  @override
  String get failedToUpdateAiAgent => 'Cập nhật tác nhân AI thất bại';

  @override
  String get failedToUpdateMcp => 'Cập nhật MCP thất bại';

  @override
  String get favoritesOnly => 'Chỉ mục yêu thích';

  @override
  String get feedback => 'Phản hồi';

  @override
  String fileTooLarge(Object max, Object files) {
    return 'Quá lớn (tối đa $max MB): $files';
  }

  @override
  String get filterAll => 'Tất cả';

  @override
  String get filterClosed => 'Đã đóng';

  @override
  String get filterOpen => 'Đang mở';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phát hiện',
      one: '1 phát hiện',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return 'xong $time';
  }

  @override
  String finishedFailedAgo(Object time) {
    return 'thất bại $time';
  }

  @override
  String forceRefreshFailed(Object error) {
    return 'Làm mới toàn bộ thất bại: $error';
  }

  @override
  String get forceRefreshTooltip =>
      'Làm mới toàn bộ từ máy chủ (xóa bộ nhớ đệm)';

  @override
  String get fullAutoMode => 'Chế độ tự động hoàn toàn';

  @override
  String get fullAutoModeOn =>
      'AI đọc nhiệm vụ, sửa, nghĩ ý tưởng mới rồi lặp lại';

  @override
  String get generate => 'Tạo';

  @override
  String get generateIdeas => 'Tạo ý tưởng';

  @override
  String get generateIdeasHint => 'vd: \"Ý tưởng cải thiện giao diện\"';

  @override
  String get genre => 'Thể loại';

  @override
  String get genreAction => 'Hành động';

  @override
  String get genreAny => 'Bất kỳ';

  @override
  String get genreArcade => 'Arcade';

  @override
  String get genreCardGame => 'Game thẻ bài';

  @override
  String get genreIdleClicker => 'Idle/Clicker';

  @override
  String get genrePuzzle => 'Giải đố';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => 'Mô phỏng';

  @override
  String get genreStrategy => 'Chiến thuật';

  @override
  String get genreTowerDefense => 'Thủ thành';

  @override
  String get getStarted => 'Bắt đầu';

  @override
  String get googleAccount => 'Tài khoản Google';

  @override
  String get hide => 'Ẩn';

  @override
  String highCount(Object count) {
    return '$count cao';
  }

  @override
  String get ideaGenerationRequested => 'Đã yêu cầu tạo ý tưởng';

  @override
  String get installed => 'đã cài';

  @override
  String get intervalMinLabel => 'Khoảng cách (phút): ';

  @override
  String get invalidQrData => 'Dữ liệu mã QR không hợp lệ';

  @override
  String get issueCreated => 'Đã tạo vấn đề';

  @override
  String get issueTitleHint => 'Tiêu đề vấn đề';

  @override
  String get issues => 'Vấn đề';

  @override
  String get itemCreated => 'Đã tạo mục';

  @override
  String get justNow => 'Vừa xong';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get later => 'Để sau';

  @override
  String get links => 'Liên kết';

  @override
  String get loginTagline => 'Quản lý dự án game của bạn từ mọi nơi';

  @override
  String get logs => 'Nhật ký';

  @override
  String get maintenanceOnly => 'Chỉ bảo trì';

  @override
  String get markAsCompleted => 'Đánh dấu hoàn thành';

  @override
  String get markComplete => 'Đánh dấu hoàn thành';

  @override
  String markCompleteConfirm(Object title) {
    return 'Đánh dấu \"$title\" là hoàn thành?';
  }

  @override
  String get markedAsCompleted => 'Đã đánh dấu hoàn thành';

  @override
  String maxMinutes(Object minutes) {
    return 'Tối đa $minutes phút';
  }

  @override
  String get maxSessionMinLabel => 'Phiên tối đa (phút): ';

  @override
  String get mcpConfiguredPerApp =>
      'Máy chủ MCP được cài cho từng ứng dụng ở trang chi tiết.';

  @override
  String get mcpServers => 'Máy chủ MCP';

  @override
  String mcpServersActive(Object count) {
    return 'Máy chủ MCP ($count đang bật)';
  }

  @override
  String get mcpServersDesc =>
      'Máy chủ công cụ dùng cho mọi lượt chạy AI trên ứng dụng này';

  @override
  String mediumCount(Object count) {
    return '$count trung bình';
  }

  @override
  String get moveBackToActive => 'Chuyển về đang hoạt động';

  @override
  String get moveToCompletedFolder => 'Chuyển vào thư mục hoàn thành';

  @override
  String get nameIsRequired => 'Cần nhập tên';

  @override
  String get needHelpSettingUp => 'Cần giúp cài đặt?';

  @override
  String get newApp => 'Ứng dụng mới';

  @override
  String get newAutomation => 'Tự động hóa mới';

  @override
  String get newChat => 'Trò chuyện mới';

  @override
  String get newItem => 'Mục mới';

  @override
  String get newPrompt => 'Prompt mới';

  @override
  String newReportsCount(Object count) {
    return '$count báo cáo mới';
  }

  @override
  String get nextRunIn => 'Lượt chạy tiếp theo sau';

  @override
  String get noApiKeyFound =>
      'Không có khóa API: khởi động lại máy chủ để tạo khóa';

  @override
  String get noAppsMatch => 'Không có ứng dụng phù hợp';

  @override
  String get noAppsYet => 'Chưa có ứng dụng';

  @override
  String get noArtBibleYet =>
      'Chưa có sổ tay mỹ thuật. Nhấn Thêm để xác định phong cách: bảng màu, kiểu chữ, điều cấm.';

  @override
  String get noAutomationsMatchFilters => 'Không có tự động hóa khớp bộ lọc';

  @override
  String get noAutomationsYet => 'Chưa có tự động hóa';

  @override
  String noBuildTargetsFor(Object type) {
    return 'Không có đích build cho dự án $type.';
  }

  @override
  String get noBuildsYet => 'Chưa có bản build';

  @override
  String get noChatsYet => 'Chưa có cuộc trò chuyện';

  @override
  String get noClaudeMdYet =>
      'Chưa có CLAUDE.md. Nhấn Thêm để viết hướng dẫn dự án cho AI.';

  @override
  String get noDesignDocYet =>
      'Chưa có tài liệu thiết kế. Nhấn Thêm để mô tả tầm nhìn ứng dụng.';

  @override
  String get noDirectivesYet => 'Chưa gửi chỉ thị nào.';

  @override
  String get noFavoritePrompts => 'Chưa có prompt yêu thích';

  @override
  String get noItemsFound => 'Không tìm thấy mục nào';

  @override
  String get noLogsFound => 'Không tìm thấy nhật ký';

  @override
  String get noNewReports => 'Không có báo cáo mới';

  @override
  String get noOpenReports => 'Không có báo cáo đang mở';

  @override
  String get noOpenTasksToDependOn => 'Không có nhiệm vụ đang mở để phụ thuộc';

  @override
  String get noPendingItems => 'Không có mục đang chờ để làm';

  @override
  String get noPromptHistory =>
      'Chưa có lịch sử prompt.\nHãy tạo ý tưởng để có lịch sử.';

  @override
  String get noReportsHere => 'Không có báo cáo ở đây';

  @override
  String get noWorkerUrlDetected =>
      'Không thấy URL Worker trong settings.json.\nHãy cài Cloudflare Worker để truy cập từ xa.';

  @override
  String get notAvailableShort => 'Không có';

  @override
  String get notConfigured => 'Chưa cấu hình';

  @override
  String get notConnected => 'Chưa kết nối';

  @override
  String get notInstalled => 'chưa cài';

  @override
  String get notPaired => 'Chưa ghép nối';

  @override
  String get notSet => '(chưa đặt)';

  @override
  String get notYetUploaded => 'chưa tải lên';

  @override
  String get onHold => 'Tạm giữ';

  @override
  String get oneShotRunEndsIn => 'Lượt chạy một lần kết thúc sau';

  @override
  String oneTimeRunTriggered(Object app) {
    return '$app: đã bắt đầu chạy một lần';
  }

  @override
  String openCountLabel(Object count) {
    return '$count đang mở';
  }

  @override
  String get openPdf => 'Mở PDF';

  @override
  String get openingPdf => 'Đang mở PDF…';

  @override
  String get orSeparator => 'HOẶC';

  @override
  String get output => 'Kết quả';

  @override
  String get packageName => 'Tên gói';

  @override
  String get paired => 'Đã ghép nối';

  @override
  String get pairedSuccessfully => 'Ghép nối thành công!';

  @override
  String get perfProfileTaskCreated => 'Đã tạo nhiệm vụ phân tích hiệu năng';

  @override
  String get performanceProfile => 'Phân tích hiệu năng';

  @override
  String get performanceProfileSubtitle =>
      'Tụt khung hình, bộ nhớ, thời gian tải';

  @override
  String get photo => 'Ảnh';

  @override
  String get postpone => 'Tạm hoãn';

  @override
  String postponedCount(Object count) {
    return 'Đã tạm hoãn ($count)';
  }

  @override
  String get pressBackAgainToExit => 'Nhấn quay lại lần nữa để thoát';

  @override
  String get previousChat => 'Cuộc trò chuyện trước';

  @override
  String get priority => 'Độ ưu tiên';

  @override
  String processingTasks(Object done, Object total) {
    return 'Đang xử lý $done trên $total nhiệm vụ...';
  }

  @override
  String get projectPath => 'Đường dẫn dự án';

  @override
  String get promptHistory => 'Lịch sử prompt';

  @override
  String get promptHistoryTooltip => 'Lịch sử prompt';

  @override
  String get publish => 'Phát hành';

  @override
  String get pullAndRebuild => 'Kéo mã & build lại';

  @override
  String get pullFailed => 'Kéo mã thất bại';

  @override
  String get pullNow => 'Kéo ngay';

  @override
  String get pullOnly => 'Chỉ kéo mã';

  @override
  String purchaseFailed(Object error) {
    return 'Mua thất bại: $error';
  }

  @override
  String get putOnHoldForLater => 'Giữ lại để sau';

  @override
  String get pythonSectionDesc =>
      'Chạy script và quản lý dự án Python qua máy chủ.';

  @override
  String get quickIssue => 'Vấn đề nhanh';

  @override
  String get rePairWithQr => 'Ghép nối lại bằng mã QR';

  @override
  String get rebuild => 'Build lại';

  @override
  String get rebuildBody => 'Bắt đầu build mới từ đầu?';

  @override
  String get rebuildTitle => 'Build lại?';

  @override
  String get recentBuilds => 'Bản build gần đây';

  @override
  String get refresh => 'Làm mới';

  @override
  String refreshFailedShowingCached(Object message) {
    return 'Làm mới thất bại: đang hiện dữ liệu đồng bộ gần nhất. $message';
  }

  @override
  String get refreshedFromServer => 'Đã làm mới từ máy chủ';

  @override
  String get reload => 'Tải lại';

  @override
  String get reopen => 'Mở lại';

  @override
  String get reportBugOrSuggestion => 'Báo lỗi / góp ý';

  @override
  String get reportBugSubtitle => 'Cho chúng tôi biết cần sửa hay thêm gì';

  @override
  String get shareUsageStats => 'Chia sẻ thống kê sử dụng ẩn danh';

  @override
  String get shareUsageStatsDesc =>
      'Số phiên và màn hình đã mở, hoàn toàn ẩn danh. Không có tên dự án, nội dung nhiệm vụ hay đường dẫn.';

  @override
  String get reportConsent =>
      'Tôi đồng ý gửi báo cáo này cùng thông tin thiết bị (kiểu máy, hệ điều hành và phiên bản ứng dụng) cho nhà phát triển để giúp sửa lỗi.';

  @override
  String get reportHint => 'Đã xảy ra chuyện gì, hoặc bạn muốn có điều gì?';

  @override
  String get reportSentThanks => 'Cảm ơn! Báo cáo của bạn đã được gửi.';

  @override
  String get reset => 'Khởi động lại';

  @override
  String get resetServer => 'Khởi động lại máy chủ';

  @override
  String get resetServerBody => 'Máy chủ backend sẽ khởi động lại.';

  @override
  String resetServerRunningNote(Object count) {
    return '$count tự động hóa đang chạy sẽ được dừng trước để không tự chạy lại.';
  }

  @override
  String get resumeActiveDevelopment => 'Tiếp tục phát triển';

  @override
  String get retry => 'Thử lại';

  @override
  String get retryUpload => 'Thử tải lên lại';

  @override
  String get reuploadStarted => 'Đã bắt đầu tải lên lại';

  @override
  String get run => 'Chạy';

  @override
  String get runAgainBody =>
      'Đang có một lượt chạy một lần, nhưng AI có thể đã dừng sớm. Chạy thêm lượt nữa?';

  @override
  String get runAgainTitle => 'Chạy lại?';

  @override
  String get runAnyway => 'Vẫn chạy';

  @override
  String get runCheck => 'Chạy kiểm tra';

  @override
  String get runOnce => 'Chạy một lần';

  @override
  String get runOnceInProgress => 'Chạy một lần (đang chạy)';

  @override
  String get running => 'Đang chạy';

  @override
  String get save => 'Lưu';

  @override
  String get saveChanges => 'Lưu thay đổi';

  @override
  String get saveEmptyGddBody => 'Tài liệu thiết kế hiện tại sẽ bị xóa.';

  @override
  String get saveEmptyGddTitle => 'Lưu GDD trống?';

  @override
  String get saving => 'Đang lưu...';

  @override
  String scanError(Object error) {
    return 'Lỗi quét: $error';
  }

  @override
  String get scanForProjects => 'Tìm dự án';

  @override
  String get scanPairingQrTitle => 'Quét mã QR ghép nối';

  @override
  String get scanQrToPair => 'Quét mã QR để ghép nối';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return 'Đã quét $found thư mục: nhập $imported, bỏ qua $skipped';
  }

  @override
  String get scanThisQr => 'Quét mã QR này bằng điện thoại';

  @override
  String get scanToInstall => 'Quét để cài trên điện thoại';

  @override
  String get scopeCheck => 'Kiểm tra phạm vi';

  @override
  String get scopeCheckSubtitle => 'Danh sách cắt giảm và tính khả thi';

  @override
  String get scopeCheckTaskCreated => 'Đã tạo nhiệm vụ kiểm tra phạm vi';

  @override
  String get screenshotsOptional => 'Ảnh chụp màn hình (không bắt buộc)';

  @override
  String get screenshotsTooLarge =>
      'Ảnh chụp màn hình khá lớn: có thể bạn cần bỏ bớt một ảnh.';

  @override
  String get searchAppsHint => 'Tìm ứng dụng...';

  @override
  String searchFilterChip(Object query) {
    return 'Tìm kiếm: \"$query\"';
  }

  @override
  String get searchHint => 'Tìm kiếm...';

  @override
  String get sectionAiAgents => 'Tác nhân AI';

  @override
  String get sectionGameEngines => 'Engine game';

  @override
  String get sectionPaths => 'Đường dẫn';

  @override
  String get sectionServices => 'Dịch vụ';

  @override
  String get sectionSystemTools => 'Công cụ hệ thống';

  @override
  String get selectAnApp => 'Chọn một ứng dụng';

  @override
  String get selectAnAppFirst => 'Hãy chọn ứng dụng trước';

  @override
  String get selectApp => 'Chọn ứng dụng';

  @override
  String get selectAppForContext =>
      'Chọn ứng dụng làm ngữ cảnh hoặc hỏi câu hỏi chung';

  @override
  String get selectAppToViewItems => 'Chọn ứng dụng để xem các mục';

  @override
  String get selectCategoriesOrPrompt => 'Chọn danh mục hoặc tự viết prompt.';

  @override
  String get sendReport => 'Gửi báo cáo';

  @override
  String get sending => 'Đang gửi…';

  @override
  String get server => 'Máy chủ';

  @override
  String get serverConfiguration => 'Cấu hình máy chủ';

  @override
  String get serverConnection => 'Kết nối máy chủ';

  @override
  String serverReturnedStatus(Object status) {
    return 'Máy chủ trả về trạng thái $status';
  }

  @override
  String get serverStarted => 'Đã khởi động máy chủ!';

  @override
  String get serverStartedHealthFailed =>
      'Máy chủ đã khởi động nhưng kiểm tra hoạt động thất bại';

  @override
  String get serverStopped => 'Máy chủ đã dừng';

  @override
  String get serverUnreachable => 'Không kết nối được máy chủ';

  @override
  String get serverUrl => 'URL máy chủ';

  @override
  String get sessionEndsIn => 'Phiên kết thúc sau';

  @override
  String get sessionRefreshed =>
      'Đã làm mới phiên: ngữ cảnh gần đây được giữ lại';

  @override
  String get settings => 'Cài đặt';

  @override
  String get settingsJsonNotFound => 'Không tìm thấy settings.json';

  @override
  String get settingsJsonRestartNote =>
      'settings.json: khởi động lại máy chủ sau khi thay đổi';

  @override
  String get settingsSavedRestart =>
      'Đã lưu cài đặt: khởi động lại máy chủ để áp dụng';

  @override
  String get setupInstructions => 'Hướng dẫn cài đặt';

  @override
  String get setupServerFirst => 'Trước tiên hãy cài máy chủ trên PC của bạn';

  @override
  String get setupStepCloneRepo => 'Sao chép kho mã:';

  @override
  String get setupStepEnterUrl =>
      'Nhập URL hiện trong cửa sổ lệnh (vd: http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => 'Cài các gói phụ thuộc:';

  @override
  String get setupStepInstallPython => 'Cài Python 3.10+ trên PC';

  @override
  String get setupStepRunWizard => 'Chạy trình hướng dẫn cài đặt:';

  @override
  String get setupStepStartServer => 'Khởi động máy chủ:';

  @override
  String get show => 'Hiện';

  @override
  String get showAll => 'Hiện tất cả';

  @override
  String get showAppIcons => 'Hiện biểu tượng ứng dụng';

  @override
  String get showAppIconsDesc =>
      'Hiện biểu tượng thật của ứng dụng ở trang tổng quan thay cho biểu tượng chung';

  @override
  String get showPairingQr => 'Hiện mã QR ghép nối';

  @override
  String get signInCancelled => 'Đã hủy đăng nhập';

  @override
  String signInFailed(Object error) {
    return 'Đăng nhập thất bại: $error';
  }

  @override
  String get signInWithGoogle => 'Đăng nhập bằng Google';

  @override
  String get signOut => 'Đăng xuất';

  @override
  String get signingIn => 'Đang đăng nhập...';

  @override
  String get start => 'Bắt đầu';

  @override
  String get startBuildFromCardAbove => 'Bắt đầu build từ thẻ phía trên';

  @override
  String get startServer => 'Khởi động máy chủ';

  @override
  String get startServerNotFound => 'Không tìm thấy start_server.py';

  @override
  String get status => 'Trạng thái';

  @override
  String get statusActive => 'Đang hoạt động';

  @override
  String get statusBuilt => 'Đã build';

  @override
  String get statusBuiltLower => 'Đã build';

  @override
  String get statusCompleted => 'Đã hoàn thành';

  @override
  String get statusDivided => 'Đã chia nhỏ';

  @override
  String get statusDone => 'Xong';

  @override
  String get statusFailedLower => 'Thất bại';

  @override
  String statusFilterChip(Object value) {
    return 'Trạng thái: $value';
  }

  @override
  String get statusInProgress => 'Đang làm';

  @override
  String get statusPending => 'Đang chờ';

  @override
  String get statusPendingLower => 'Đang chờ';

  @override
  String get statusPostponed => 'Tạm hoãn';

  @override
  String get stop => 'Dừng';

  @override
  String get stopServer => 'Dừng máy chủ';

  @override
  String get stoppedLabel => 'Đã dừng';

  @override
  String stuckSuffix(Object time) {
    return '$time BỊ KẸT';
  }

  @override
  String get studioReviews => 'Đánh giá của studio';

  @override
  String get submit => 'Gửi';

  @override
  String get submitting => 'Đang gửi...';

  @override
  String get suggestApiBackend => 'API & backend';

  @override
  String get suggestFeatureIntegration => 'Tích hợp tính năng';

  @override
  String get suggestFixFailures => 'Sửa lỗi thất bại';

  @override
  String get suggestGddAligned => 'Theo GDD';

  @override
  String get suggestImproveCodebase => 'Cải thiện mã nguồn';

  @override
  String get suggestNextMilestone => 'Cột mốc tiếp theo';

  @override
  String get suggestPerformanceBoost => 'Tăng hiệu năng';

  @override
  String get suggestRevenueIdeas => 'Ý tưởng doanh thu';

  @override
  String get suggestSecurityHardening => 'Tăng cường bảo mật';

  @override
  String get suggestTaskPrioritization => 'Ưu tiên nhiệm vụ';

  @override
  String get suggestTestingQa => 'Kiểm thử & QA';

  @override
  String get suggestUserEngagement => 'Gắn kết người dùng';

  @override
  String get suggestUxPolish => 'Trau chuốt UX';

  @override
  String get suggestedForYou => 'Gợi ý cho bạn';

  @override
  String get summary => 'Tóm tắt';

  @override
  String get supportDevelopment => 'Ủng hộ phát triển';

  @override
  String get supportDevelopmentDesc =>
      'Bạn thích ứng dụng? Hãy cân nhắc ủng hộ việc phát triển!';

  @override
  String get syncFailed => 'Đồng bộ thất bại';

  @override
  String syncedAgo(Object time) {
    return 'Đồng bộ $time';
  }

  @override
  String get tapPlusToCreateAutomation => 'Nhấn + để tạo tự động hóa đầu tiên';

  @override
  String get tapPlusToStartConversation => 'Nhấn + để bắt đầu trò chuyện';

  @override
  String get tapToAddLongPressToEdit => 'Nhấn để thêm, nhấn giữ để sửa';

  @override
  String get tapToOpenLongPressToEdit => 'Nhấn để mở, nhấn giữ để sửa';

  @override
  String get tapToRedetectEngine => 'Nhấn để nhận diện lại engine từ ổ đĩa';

  @override
  String taskLabelWith(Object task) {
    return 'Nhiệm vụ: $task';
  }

  @override
  String get taskOverview => 'Tổng quan nhiệm vụ';

  @override
  String get taskResetToPending => 'Đã đưa nhiệm vụ về trạng thái chờ';

  @override
  String get tasks => 'Nhiệm vụ';

  @override
  String get techDebtScan => 'Quét nợ kỹ thuật';

  @override
  String get techDebtScanSubtitle => 'Script quá lớn, trùng lặp, TODO';

  @override
  String get techDebtTaskCreated => 'Đã tạo nhiệm vụ nợ kỹ thuật';

  @override
  String get tellUsMore => 'Cho chúng tôi biết thêm';

  @override
  String get test => 'Kiểm tra';

  @override
  String get testConnection => 'Kiểm tra kết nối';

  @override
  String get testTaskCreated => 'Đã tạo nhiệm vụ thử nghiệm';

  @override
  String get testing => 'Đang kiểm tra...';

  @override
  String get theme => 'Giao diện';

  @override
  String get thinking => 'Đang suy nghĩ...';

  @override
  String timeDaysAgo(Object days) {
    return '$days ngày trước';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours giờ trước';
  }

  @override
  String get timeJustNow => 'vừa xong';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes phút trước';
  }

  @override
  String timeMonthsAgo(Object months) {
    return '$months tháng trước';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return '$seconds giây trước';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return '$weeks tuần trước';
  }

  @override
  String get titleHint => 'Tiêu đề';

  @override
  String get titleIsRequired => 'Cần nhập tiêu đề';

  @override
  String get trackAlpha => 'Alpha';

  @override
  String get trackBeta => 'Beta';

  @override
  String get trackInternal => 'Nội bộ';

  @override
  String get trackProd => 'Chính thức';

  @override
  String triggeredOfItems(Object done, Object total) {
    return 'Đã chạy $done trên $total mục';
  }

  @override
  String get tryChangingFilters =>
      'Hãy thử đổi bộ lọc danh mục hoặc trạng thái';

  @override
  String get type => 'Loại';

  @override
  String get typeBug => 'Lỗi';

  @override
  String get typeFeature => 'Tính năng';

  @override
  String typeFilterChip(Object value) {
    return 'Loại: $value';
  }

  @override
  String get typeFix => 'Sửa lỗi';

  @override
  String get typeIdea => 'Ý tưởng';

  @override
  String get typeIssue => 'Vấn đề';

  @override
  String get updateAvailable => 'Có bản cập nhật';

  @override
  String get updateAvailableBody =>
      'Đã có phiên bản mới trên GitHub.\nKéo mã mới nhất và build lại để cập nhật.';

  @override
  String get updateFailed => 'Cập nhật thất bại';

  @override
  String updatedAgo(Object time) {
    return 'cập nhật $time';
  }

  @override
  String updatedNamed(Object label) {
    return 'Đã cập nhật $label';
  }

  @override
  String get uploadToGooglePlay => 'Tải lên Google Play';

  @override
  String urgentCountLabel(Object count) {
    return '$count khẩn cấp';
  }

  @override
  String get urgentLabel => 'khẩn cấp';

  @override
  String get userFallback => 'Người dùng';

  @override
  String get version => 'Phiên bản';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => 'Xem nhiệm vụ thất bại';

  @override
  String get viewIssues => 'Xem vấn đề';

  @override
  String get viewOnGitHub => 'Xem trên GitHub';

  @override
  String get warningPublishesToAll =>
      'Cảnh báo: sẽ phát hành cho tất cả người dùng!';

  @override
  String get webDeploy => 'Triển khai web';

  @override
  String get webDeploySectionDesc =>
      'Build và triển khai ứng dụng web qua máy chủ.';

  @override
  String get website => 'Trang web';

  @override
  String get whatIsThis => 'Đây là gì?';

  @override
  String get workOnAll => 'Làm tất cả';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n(Sẽ bỏ qua $count mục bị chặn.)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return 'Chạy AI cho tất cả $count mục đang chờ?\nCác mục được xử lý lần lượt.';
  }

  @override
  String get workOnAllPending => 'Làm tất cả mục đang chờ';

  @override
  String get workOnThis => 'Làm mục này';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return 'Chạy $agent cho:\n\"$title\"';
  }

  @override
  String get workerUrl => 'URL Worker';

  @override
  String get workerUrlAutoDetected => 'Tự nhận diện từ settings.json (chỉ đọc)';

  @override
  String get workerUrlCopied => 'Đã sao chép URL Worker';

  @override
  String get workerUrlHelp =>
      'Lấy URL này từ ứng dụng máy tính hoặc quản trị viên máy chủ';

  @override
  String get workerUrlSaved => 'Đã lưu URL Worker';

  @override
  String get workerUrlSetHint =>
      'Đặt cloudflare.worker_url trong server/config/settings.json';

  @override
  String get youreAllSet => 'Mọi thứ đã sẵn sàng!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet =>
      'Chưa có AGENTS.md. Nhấn Thêm để viết hướng dẫn dự án cho AI.';

  @override
  String get cannotSaveEmptyAgentsMd => 'Không thể lưu AGENTS.md trống';

  @override
  String get agentsMdSaved => 'Đã lưu AGENTS.md';

  @override
  String get reportEmailLabel => 'E-mail (không bắt buộc)';

  @override
  String get reportEmailHint => 'e-mail của bạn, nếu muốn được trả lời';

  @override
  String get reportEmailNote =>
      'Chỉ dùng để trả lời báo cáo này. Để trống nếu muốn ẩn danh.';

  @override
  String get reportEmailInvalid => 'Đây có vẻ không phải địa chỉ e-mail.';

  @override
  String get reportReply => 'Trả lời';

  @override
  String reportReplySubject(String app) {
    return 'Về báo cáo $app của bạn';
  }

  @override
  String get navDelivery => 'Phân phối';

  @override
  String get navBuckets => 'Bucket';

  @override
  String get deliveryModeTooltip => 'Chế độ phân phối';

  @override
  String get apiKeyRefusedBanner =>
      'Khóa API bị từ chối: nhấn để sửa trong Cài đặt';

  @override
  String get errOffline => 'Không kết nối được máy chủ: hãy kiểm tra mạng';

  @override
  String get errTimeout => 'Máy chủ trả lời quá lâu: hãy thử lại';

  @override
  String errGatewayTimeout(int status) {
    return 'Máy chủ không trả lời kịp (hết thời gian cổng $status)';
  }

  @override
  String errGateway(int status) {
    return 'Không kết nối được máy chủ phía sau cổng (lỗi $status): hãy kiểm tra máy chủ có đang chạy không';
  }

  @override
  String errServer(int status) {
    return 'Lỗi máy chủ ($status): hãy thử lại sau';
  }

  @override
  String errUnauthorized(int status) {
    return 'Không được phép ($status): hãy kiểm tra khóa API trong Cài đặt';
  }

  @override
  String errNotFound(int status) {
    return 'Không tìm thấy trên máy chủ ($status)';
  }

  @override
  String errRateLimited(int status) {
    return 'Quá nhiều yêu cầu ($status): đợi một lát rồi thử lại';
  }

  @override
  String errTooLarge(int status) {
    return 'Quá lớn đối với máy chủ ($status)';
  }

  @override
  String errRejected(int status) {
    return 'Máy chủ đã từ chối yêu cầu ($status)';
  }

  @override
  String get errBadResponse =>
      'Máy chủ gửi phản hồi mà ứng dụng không đọc được';

  @override
  String get errUnknown => 'Yêu cầu thất bại: hãy thử lại';

  @override
  String bucketsCounting(String bucket) {
    return 'Đang đếm $bucket...';
  }

  @override
  String get bucketsTakedownTitle => 'Gỡ xuống (mới + cũ)';

  @override
  String get bucketsDeleteForeverTitle => 'Xóa vĩnh viễn';

  @override
  String bucketsDeleteWarning(int count) {
    return '$count đối tượng sẽ bị xóa. KHÔNG THỂ HOÀN TÁC.';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return '$count khóa không có bản tương ứng trong bucket song sinh cũ: chỉ bị xóa khỏi bucket này.';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return 'Nhập tên bucket để xác nhận: $bucket';
  }

  @override
  String get bucketsTakedown => 'Gỡ xuống';

  @override
  String bucketsDeleted(int count) {
    return 'Đã xóa $count đối tượng';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return 'Đã xóa $count đối tượng, trong đó $twin từ bản song sinh cũ';
  }

  @override
  String bucketsCopySource(String path) {
    return 'Nguồn: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return 'Thư mục nguồn: $path';
  }

  @override
  String get bucketsWholeBucket => '(toàn bộ bucket)';

  @override
  String get bucketsCopyNote =>
      'Việc sao chép diễn ra trong dịch vụ lưu trữ: không có dữ liệu nào đi qua điện thoại.';

  @override
  String get bucketsTargetKey => 'Khóa đích';

  @override
  String get bucketsTargetPrefix => 'Tiền tố đích';

  @override
  String bucketsCopyStarted(String op) {
    return 'Đã bắt đầu sao chép ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => 'Sửa header';

  @override
  String bucketsFixHeadersBody(String path) {
    return 'Kiểm tra header Cache-Control của các đối tượng trong $path; đối tượng lệch chuẩn được ghi lại tại chỗ (giữ nguyên Content-Type). Không tải xuống dữ liệu nào.\n\nCác tiền tố cố ý để thay đổi được sẽ bị bỏ qua.';
  }

  @override
  String bucketsFixStarted(String op) {
    return 'Đã bắt đầu sửa header ($op)';
  }

  @override
  String get bucketsOperations => 'Thao tác';

  @override
  String get bucketsNoOperations => 'Chưa có thao tác nào';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  ok $ok  ·  thất bại $failed';
  }

  @override
  String get bucketsTwinDiffRunning => 'Đang so sánh với bản song sinh...';

  @override
  String get bucketsLocalDiffRunning => 'Đang so sánh với thư mục cục bộ...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (song sinh cũ)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return 'Thư mục cục bộ đã đẩy <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => 'Thiếu trong bản song sinh cũ';

  @override
  String get bucketsMissingInBucket => 'Thiếu trong bucket';

  @override
  String get bucketsOnlyInLegacy => 'Chỉ có trong bản song sinh cũ';

  @override
  String get bucketsOnlyInBucket => 'Chỉ có trong bucket';

  @override
  String get bucketsSizeMismatch => 'Kích thước khác nhau';

  @override
  String get bucketsUnmapped => 'Không khớp (không có quy tắc)';

  @override
  String get bucketsDerived => 'Tạo trong bucket (ảnh thu nhỏ)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => 'Sửa header của thư mục này';

  @override
  String get bucketsDiffs => 'Khác biệt';

  @override
  String get bucketsTwinDiff => 'So với bản song sinh cũ';

  @override
  String get bucketsLocalDiff => 'So với thư mục cục bộ';

  @override
  String get bucketsIntro =>
      'Bucket là kho đặt tên theo nội dung. Số lượng được đếm khi yêu cầu (chỉ liệt kê, không tải xuống).';

  @override
  String get bucketsBadgeLegacy => 'CŨ';

  @override
  String get bucketsBadgePrivate => 'riêng tư';

  @override
  String get bucketsBadgeContent => 'nội dung';

  @override
  String get bucketsNotCounted => 'chưa đếm';

  @override
  String bucketsObjectCount(int count) {
    return '$count đối tượng';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return 'song sinh: $twin';
  }

  @override
  String get bucketsCount => 'Đếm';

  @override
  String get bucketsEmptyFolder => 'Thư mục này trống';

  @override
  String get bucketsTruncated => 'Danh sách bị cắt bớt: hãy mở thư mục nhỏ hơn';

  @override
  String bucketsSelectedCount(int count) {
    return 'Đã chọn $count';
  }

  @override
  String get bucketsClearSelection => 'Bỏ chọn';

  @override
  String get bucketsTakedownTooltip => 'Gỡ xuống (xóa cả ở bản song sinh cũ)';

  @override
  String get bucketsSize => 'Kích thước';

  @override
  String get bucketsContentType => 'Loại';

  @override
  String get bucketsModified => 'Sửa đổi';

  @override
  String get bucketsNone => '(không có)';

  @override
  String get bucketsMutableOnPurpose =>
      'Cố ý để thay đổi được: không áp dụng chuẩn nào';

  @override
  String bucketsHeaderOk(String kind) {
    return 'Đạt chuẩn bộ nhớ đệm ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return 'Chuẩn: $expected';
  }

  @override
  String get bucketsLegacyTwin => 'Song sinh cũ';

  @override
  String get bucketsAddressCopied => 'Đã sao chép địa chỉ';

  @override
  String get bucketsCopyAddress => 'Sao chép địa chỉ';

  @override
  String get bucketsOpen => 'Mở';

  @override
  String get bucketsPrivateNoAddress =>
      'Bucket này riêng tư: không có địa chỉ công khai';

  @override
  String get kindCard => 'Thẻ';

  @override
  String get assetCodeMode => 'Chế độ mã';

  @override
  String get deliveryPoolNeverRan => 'chưa từng chạy';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (chạy thử)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · $total ảnh, $valid hợp lệ, $tagged có thẻ, $failed thất bại';
  }

  @override
  String get reportErrEmpty => 'Hãy viết tin nhắn trước.';

  @override
  String get reportErrTooLarge =>
      'Tệp đính kèm quá lớn. Bỏ bớt một tệp rồi thử lại.';

  @override
  String deliverySavedLive(Object time) {
    return 'Đã lưu và ĐANG HOẠT ĐỘNG ($time): đang làm mới số lượng';
  }

  @override
  String get deliveryReindexTitle => 'Đọc lại siêu dữ liệu';

  @override
  String get deliveryReindexBody =>
      'Dành cho ảnh có EXIF thay đổi trong bucket. Nhập tên tệp cách nhau bằng dấu phẩy (vd: 12.jpg, 340.jpg); để trống để đọc lại TOÀN BỘ Generic (~1500 tệp, vài phút).';

  @override
  String get deliveryReindexNames => 'Tên tệp';

  @override
  String get deliveryReindexAction => 'Đọc';

  @override
  String deliveryReindexed(Object count) {
    return 'Đã đọc lại $count ảnh và làm mới danh mục';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return 'Đã đọc lại $count ảnh, không thấy $missing, đã làm mới danh mục';
  }

  @override
  String get deliveryDryRunStarted => 'Đã bắt đầu chạy thử: chỉ tạo báo cáo';

  @override
  String get deliveryNormalizeStarted => 'Đã bắt đầu chuẩn hóa';

  @override
  String get deliveryCancelRequested => 'Đã yêu cầu hủy';

  @override
  String get deliveryNeverSaved => 'chưa từng lưu';

  @override
  String get deliveryPoolJigsaw => 'Kho Jigsaw';

  @override
  String get deliveryPoolCards => 'Thẻ bài';

  @override
  String get deliveryPoolEvents => 'Sự kiện';

  @override
  String get deliveryEvent => 'Sự kiện';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return 'Kho $pool: $total ảnh, $tagged có thẻ, $untagged chưa có thẻ';
  }

  @override
  String get deliverySaveBeforeSwitch => 'Hãy lưu thay đổi trước khi đổi kho.';

  @override
  String get deliveryReindexTooltip => 'Đọc lại siêu dữ liệu (nếu EXIF đã đổi)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return 'Quy tắc gần nhất: $time  ·  phục vụ mặc định: $served / $total';
  }

  @override
  String get deliveryIntro =>
      'TẮT = ảnh có giá trị đó rời khỏi danh mục. Lưu có hiệu lực ngay và giờ lọc MỌI bộ sưu tập / bộ bài; mục mà quy tắc bỏ sót được đóng bằng danh sách chặn.';

  @override
  String get deliveryNormalizeTitle => 'Chuẩn hóa: tạo các thẻ còn thiếu';

  @override
  String get deliveryDryRun => 'Chạy thử';

  @override
  String get deliveryNormalizeNoStatus =>
      'Không có trạng thái: máy chủ không trả lời /api/normalize/status';

  @override
  String deliveryIndex(Object index) {
    return 'Chỉ mục: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return 'Lần chạy gần nhất: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => 'mọi ứng dụng (toàn cục)';

  @override
  String deliveryBlockTitle(Object scope) {
    return 'Chặn · $scope';
  }

  @override
  String get deliveryOpenList => 'Mở danh sách';

  @override
  String get deliveryBlockIntro =>
      'Chặn toàn cục áp dụng cho MỌI ứng dụng; chọn một ứng dụng để chỉ chặn ở đó. Áp dụng SAU các quy tắc.';

  @override
  String get deliveryBlockEmpty =>
      'Không có gì để chặn trong kho này (bucket trống).';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return '$count mục · $tagged/$count có thẻ';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return '$count mục · $tagged/$count có thẻ · ĐÃ CHẶN HẾT';
  }

  @override
  String get deliveryAppsHint =>
      'Ứng dụng: nhấn để sửa quy tắc của ứng dụng đó';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return 'Mặc định  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      'Quy tắc mặc định: phiên bản cũ không gửi ?app= và ứng dụng không có quy tắc riêng';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return 'Quy tắc riêng cho $app';
  }

  @override
  String get deliveryCustomRuleOn => 'Tắt để quay về mặc định';

  @override
  String get deliveryCustomRuleOff =>
      'Tắt: áp dụng quy tắc mặc định. Khi bật sẽ bắt đầu từ bản sao của mặc định.';

  @override
  String get deliveryScopeTitle => 'Chỉ các bộ sưu tập đã chọn';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return '$selected/$total bộ sưu tập: bộ mới phát hành KHÔNG đến ứng dụng này';
  }

  @override
  String get deliveryScopeOff =>
      'Tắt: mọi bộ sưu tập mới phát hành cũng đến ứng dụng này';

  @override
  String get deliveryScopeNone =>
      'Chưa chọn gì: danh sách trống không được lưu, quy tắc trở về \"tất cả\".';

  @override
  String get deliveryRulesEnabled => 'Bật quy tắc';

  @override
  String get deliveryRulesEnabledHint => 'Tắt = bộ quy tắc này không lọc gì';

  @override
  String get deliveryServeUntagged => 'Phục vụ ảnh chưa có thẻ';

  @override
  String deliveryUntaggedCount(Object count) {
    return '$count ảnh không có siêu dữ liệu';
  }

  @override
  String get deliveryQuick => 'Nhanh:';

  @override
  String deliveryOffCount(Object count) {
    return '$count tắt';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · $count giá trị';
  }

  @override
  String get deliveryUnsaved => 'Có thay đổi chưa lưu';

  @override
  String get deliveryInSync => 'Giống máy chủ';

  @override
  String get deliverySavePublish => 'Lưu và phát hành';

  @override
  String get notesTab => 'Ghi chú';

  @override
  String get filterUnread => 'Chưa đọc';

  @override
  String get noNotices => 'Chưa có ghi chú';

  @override
  String get noUnreadNotices => 'Không có ghi chú chưa đọc';

  @override
  String get markUnread => 'Đánh dấu chưa đọc';

  @override
  String get deleteNoticeTitle => 'Xóa ghi chú?';

  @override
  String get deleteNoticeBody => 'Ghi chú này sẽ bị xóa vĩnh viễn.';

  @override
  String get usersTitle => 'Người dùng';

  @override
  String get usersManage => 'Quản lý người dùng';

  @override
  String get usersManageSubtitle => 'Thêm thành viên, cấp khóa mới, tắt khóa';

  @override
  String get agbAccountTitle => 'Tài khoản máy chủ';

  @override
  String signedInAs(Object name) {
    return 'Đã đăng nhập là $name';
  }

  @override
  String get roleAdmin => 'Quản trị viên';

  @override
  String get roleMember => 'Thành viên';

  @override
  String get usersAddMember => 'Thêm thành viên';

  @override
  String get usersName => 'Tên';

  @override
  String get usersProjectsRoot => 'Thư mục dự án trên máy chủ';

  @override
  String get usersProjectsRootHint =>
      'Ứng dụng mới của thành viên này được tạo trong thư mục này';

  @override
  String get usersCreate => 'Tạo';

  @override
  String get usersNameRequired => 'Nhập tên';

  @override
  String usersKeyTitle(Object name) {
    return 'Khóa cho $name';
  }

  @override
  String get usersKeyOnce =>
      'Khóa này chỉ hiện một lần. Hãy sao chép ngay và gửi riêng.';

  @override
  String get usersCopyKey => 'Sao chép khóa';

  @override
  String get usersKeyCopied => 'Đã sao chép';

  @override
  String get usersScanToPair =>
      'Trên điện thoại của thành viên: Cài đặt > Quét QR để ghép nối.';

  @override
  String usersAppCount(int count) {
    return 'Ứng dụng: $count';
  }

  @override
  String get usersInactive => 'Không hoạt động';

  @override
  String get usersDeactivate => 'Vô hiệu hóa';

  @override
  String usersDeactivateTitle(Object name) {
    return 'Vô hiệu hóa $name?';
  }

  @override
  String get usersDeactivateBody =>
      'Khóa của họ ngừng hoạt động ngay. Ứng dụng của họ vẫn ở trên máy chủ.';

  @override
  String get usersRotateKey => 'Khóa mới';

  @override
  String usersRotateTitle(Object name) {
    return 'Cấp khóa mới cho $name?';
  }

  @override
  String get usersRotateBody => 'Khóa hiện tại ngừng hoạt động ngay.';

  @override
  String get usersEmpty => 'Chưa có người dùng';

  @override
  String buildStartedBy(Object name) {
    return 'Bắt đầu bởi $name';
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
  String get storeNotOnStore => 'chưa có trên cửa hàng';

  @override
  String get storeNotChecked => 'chưa kiểm tra';

  @override
  String get trackProduction => 'Chính thức';

  @override
  String get trackLive => 'Đang phát hành';

  @override
  String get trackApproved => 'Đã duyệt, sẵn sàng phát hành';

  @override
  String get storeNotReleasedYet => 'Chưa phát hành';

  @override
  String get trackReview => 'Đang xét duyệt';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => 'Đang chuẩn bị';

  @override
  String get storeRefreshStatus => 'Làm mới trạng thái cửa hàng';

  @override
  String storeLastChecked(Object time) {
    return 'Kiểm tra lần cuối $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return 'Lần kiểm tra cuối thất bại: $error';
  }

  @override
  String get storeShowDetails => 'Hiện chi tiết cửa hàng';

  @override
  String get storeHideDetails => 'Ẩn chi tiết cửa hàng';

  @override
  String get storeNoBuildAttached => 'chưa gắn bản build';

  @override
  String storeActionFailed(Object error) {
    return 'Thất bại: $error';
  }

  @override
  String get promoteToProduction => 'Đưa lên chính thức';

  @override
  String get promoteChooseSource => 'Đưa kênh nào lên chính thức?';

  @override
  String promoteBody(Object version, Object track) {
    return 'Phiên bản $version từ $track sẽ lên chính thức cho mọi người dùng. Không build lại gì cả.';
  }

  @override
  String get promoteNoSource =>
      'Không kênh nào có bản phát hành đang chạy để đưa lên.';

  @override
  String get promoteConfirm => 'Đưa lên';

  @override
  String promoteDone(Object version, Object track) {
    return 'Phiên bản $version hiện ở $track.';
  }

  @override
  String get submitForReview => 'Gửi xét duyệt';

  @override
  String get submitReviewTitle => 'Gửi cho App Review?';

  @override
  String submitReviewBody(Object version) {
    return 'Phiên bản $version được gửi cho Apple xét duyệt. Khi được duyệt, bản này có thể đến mọi người dùng App Store. Không thể rút lại từ ứng dụng này.';
  }

  @override
  String get submitReviewConfirm => 'Có, gửi';

  @override
  String submitReviewDone(Object version) {
    return 'Đã gửi phiên bản $version để xét duyệt.';
  }

  @override
  String get tryDemo => 'Dùng thử bản demo';

  @override
  String get tryDemoSubtitle =>
      'Khám phá mọi màn hình với dữ liệu mẫu. Không cần máy chủ.';

  @override
  String get demoBanner => 'Demo: dữ liệu mẫu, thao tác chỉ là mô phỏng';

  @override
  String get exitDemo => 'Thoát demo';

  @override
  String get signInWithApple => 'Đăng nhập bằng Apple';

  @override
  String get continueWithoutAccount => 'Tiếp tục không cần tài khoản';

  @override
  String get continueWithoutAccountHint =>
      'Mọi thứ đều hoạt động. Danh sách máy chủ nằm trên thiết bị này; bạn có thể đăng nhập sau trong Cài đặt.';

  @override
  String get appleAccount => 'Tài khoản Apple';

  @override
  String get appleAccountHint =>
      'Giữ danh sách máy chủ trong Apple ID của bạn để thiết bị mới tìm lại được.';

  @override
  String get deleteAccount => 'Xóa tài khoản';

  @override
  String get deleteAccountTitle => 'Xóa tài khoản của bạn?';

  @override
  String get deleteAccountBody =>
      'Danh sách máy chủ đã lưu được xóa khỏi máy chủ của chúng tôi và Đăng nhập bằng Apple bị thu hồi cho AGB. Máy chủ AGB và dự án của bạn không bị ảnh hưởng.';

  @override
  String get accountDeleted => 'Đã xóa tài khoản';

  @override
  String get storeNotAvailable => 'Cửa hàng không khả dụng';

  @override
  String get storesTitle => 'Cửa hàng';

  @override
  String get storesHint =>
      'AGB chỉ build và tải lên cho các cửa hàng đang bật. Tắt = từ chối, bất kể ai yêu cầu.';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => 'Không tải được danh sách ứng dụng';

  @override
  String get savedServersUnavailable =>
      'Không đọc được các máy chủ đã lưu. Hãy tự nhập địa chỉ hoặc thử lại sau.';

  @override
  String get uploadToBothStores => 'Tải lên Google Play và App Store';

  @override
  String get uploadToAppStore => 'Tải lên TestFlight / App Store';

  @override
  String get deployToBothStoresBody =>
      'Ứng dụng được phát hành thẳng lên kênh chính thức trên Google Play và App Store.';

  @override
  String get deployStatusUnreachable =>
      'Máy chủ không trả lời. Vẫn đang thử...';

  @override
  String get buildStarted => 'Đã bắt đầu build';

  @override
  String get serverResetDone => 'Đã khởi động lại máy chủ';

  @override
  String get phaseQueued => 'Đang xếp hàng';

  @override
  String get phaseWaiting => 'Đang đợi';

  @override
  String get phasePreparing => 'Đang chuẩn bị';

  @override
  String get phaseBuilding => 'Đang build';

  @override
  String get phaseUploading => 'Đang tải lên';

  @override
  String get phaseFixing => 'Đang sửa';

  @override
  String get appleAppId => 'ID ứng dụng Apple';

  @override
  String get agentDefault => 'tác nhân mặc định';

  @override
  String get priorityUrgent => 'Khẩn cấp';

  @override
  String get priorityHigh => 'Cao';

  @override
  String get priorityNormal => 'Bình thường';

  @override
  String get priorityLow => 'Thấp';

  @override
  String get levelError => 'Lỗi';

  @override
  String get levelWarning => 'Cảnh báo';

  @override
  String get levelSuccess => 'Thành công';

  @override
  String get levelInfo => 'Thông tin';

  @override
  String get unknownApp => 'Ứng dụng không xác định';

  @override
  String get updateRepoNotFound => 'Không tìm thấy thư mục dự án';

  @override
  String get updateAlreadyCurrent => 'Đã là bản mới nhất';

  @override
  String get openAppStoreConnect => 'Mở App Store Connect';

  @override
  String get openGooglePlay => 'Mở Google Play';

  @override
  String get themeNavy => 'Xanh navy';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themePink => 'Hồng';
}
