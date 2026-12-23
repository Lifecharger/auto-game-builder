// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get about => 'Tentang';

  @override
  String get aboutApp => 'Aplikasi';

  @override
  String actionTriggered(Object action) {
    return '$action dijalankan';
  }

  @override
  String get add => 'Tambah';

  @override
  String agentLabelWith(Object agent) {
    return 'Agen: $agent';
  }

  @override
  String get agentLocal => 'Lokal';

  @override
  String get agentNone => 'Tidak ada';

  @override
  String get agentRunsOnServer =>
      'Agen berjalan di server dengan akses ke proyek';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return '$agent dijalankan untuk \"$title\"';
  }

  @override
  String get aiAgent => 'Agen AI';

  @override
  String get aiAgentUpdated => 'Agen AI diperbarui';

  @override
  String get aiResponse => 'Respons AI';

  @override
  String get allApps => 'Semua aplikasi';

  @override
  String get allAppsCompletedOrPostponed =>
      'Semua aplikasi sudah selesai atau ditunda';

  @override
  String get allAppsHaveAutomations => 'Semua aplikasi sudah punya otomatisasi';

  @override
  String get allAppsHint => 'Semua aplikasi';

  @override
  String get allPendingBlocked => 'Semua item tertunda terhalang dependensi';

  @override
  String get apiConnection => 'Koneksi API';

  @override
  String get apiUrlSaved => 'URL API disimpan';

  @override
  String get appCreated => 'Aplikasi dibuat!';

  @override
  String get appDetail => 'Detail aplikasi';

  @override
  String get appFallback => 'Aplikasi';

  @override
  String get appNameHint => 'Nama aplikasi (mis. My Game)';

  @override
  String get appStatusBuilding => 'sedang di-build';

  @override
  String get appStatusDeploying => 'sedang dirilis';

  @override
  String get appStatusError => 'kesalahan';

  @override
  String get appStatusFixing => 'sedang diperbaiki';

  @override
  String get appStatusIdle => 'diam';

  @override
  String get appStatusPublished => 'dirilis';

  @override
  String get appStatusQueued => 'dalam antrean';

  @override
  String get appStatusUploading => 'mengunggah';

  @override
  String get appStatusWorking => 'bekerja';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc =>
      'Aplikasi seluler/desktop dengan rilis ke Google Play';

  @override
  String get appTypeGodotDesc =>
      'Proyek game dengan target ekspor (Windows, Android, Web)';

  @override
  String get appTypePhaserDesc =>
      'Game Phaser 3 + TypeScript, dikemas sebagai AAB Android lewat Capacitor';

  @override
  String get appTypePythonDesc =>
      'Proyek Python dengan penjalan skrip dan pengelolaan pip';

  @override
  String get appTypeWebDesc => 'Aplikasi web dengan rilis ke hosting statis';

  @override
  String get apps => 'Aplikasi';

  @override
  String get archivedLabel => 'diarsipkan';

  @override
  String get artAndAssets => 'Seni & aset';

  @override
  String get artBible => 'Panduan seni';

  @override
  String get artBibleCardSubtitle => 'Dokumen acuan identitas visual';

  @override
  String get artBibleHint =>
      'Identitas, palet (hex), tipografi, larangan, spesifikasi teknis...';

  @override
  String get artBibleSaved => 'Panduan seni disimpan';

  @override
  String get artBibleShort => 'Panduan seni';

  @override
  String get artBibleSubtitle =>
      'Acuan identitas visual: palet, tipografi, gaya terlarang. Setiap tugas aset merujuk ke sini.';

  @override
  String get artBibleTaskCreated => 'Tugas panduan seni dibuat';

  @override
  String artBibleTitle(Object app) {
    return 'Panduan seni - $app';
  }

  @override
  String get askAQuestionHint => 'Ajukan pertanyaan...';

  @override
  String get askAgent => 'Tanya agen';

  @override
  String get askAnythingAboutYourApps => 'Tanyakan apa saja tentang aplikasimu';

  @override
  String get assetAudit => 'Audit aset';

  @override
  String get assetAuditSubtitle =>
      'Referensi rusak, file yatim, aset sementara';

  @override
  String get assetAuditTaskCreated => 'Tugas audit aset dibuat';

  @override
  String get assetSpecTaskCreated => 'Tugas spesifikasi aset dibuat';

  @override
  String get assetSpecs => 'Spesifikasi aset';

  @override
  String get assetSpecsSubtitle => 'Prompt per aset dari panduan';

  @override
  String get attachments => 'Lampiran';

  @override
  String attachmentsCount(Object count) {
    return 'Lampiran ($count)';
  }

  @override
  String get automationCreated => 'Otomatisasi dibuat';

  @override
  String get automationStateStarted => 'dimulai';

  @override
  String get automationStateStopped => 'dihentikan';

  @override
  String automationToggled(Object app, Object state) {
    return '$app $state';
  }

  @override
  String get automationUpdated => 'Otomatisasi diperbarui';

  @override
  String get back => 'Kembali';

  @override
  String get backend => 'Backend';

  @override
  String get balanceCheck => 'Cek keseimbangan';

  @override
  String get balanceCheckSubtitle => 'Ekonomi, progres, hadiah';

  @override
  String get balanceCheckTaskCreated => 'Tugas cek keseimbangan dibuat';

  @override
  String batchRunError(Object error) {
    return 'Kesalahan saat menjalankan massal: $error';
  }

  @override
  String blockedByList(Object ids) {
    return 'terhalang oleh $ids';
  }

  @override
  String blockedByTask(Object id) {
    return 'Terhalang oleh #$id';
  }

  @override
  String blockedCountLabel(Object count) {
    return '$count terhalang';
  }

  @override
  String blockerNotInList(Object id) {
    return 'Tugas #$id tidak ada di daftar saat ini (diarsipkan atau dihapus)';
  }

  @override
  String get brainstormAndCreate => 'Cari ide & buat';

  @override
  String get brainstormConceptHint =>
      'Ide awal (mis. \"game idle koloni semut\", \"teka-teki gravitasi\")';

  @override
  String get brainstormCreated => 'Proyek dibuat dengan tugas curah ide!';

  @override
  String get brainstormDesc =>
      'Membuat proyek baru dengan tugas curah ide. Saat dijalankan, AI menulis GDD lengkap dan tugas-tugas awal.';

  @override
  String get brainstormNameHint =>
      'Nama proyek (opsional, AI bisa menyarankan)';

  @override
  String get brainstormNewGame => 'Cari ide game baru';

  @override
  String get build => 'Build';

  @override
  String get buildAndDeploy => 'Build & rilis';

  @override
  String get buildCancelled => 'Build dibatalkan';

  @override
  String get buildFailedLabel => 'build gagal';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => 'Target build';

  @override
  String get builds => 'Build';

  @override
  String builtCount(Object count) {
    return 'Sudah di-build ($count)';
  }

  @override
  String get buyMeACoffee => 'Traktir saya kopi';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return 'Traktir saya kopi  $price';
  }

  @override
  String get cancel => 'Batal';

  @override
  String get cannotReachServer => 'Server tidak terjangkau';

  @override
  String cannotReachServerWith(Object error) {
    return 'Server tidak terjangkau: $error';
  }

  @override
  String get cannotSaveEmptyArtBible =>
      'Panduan seni kosong tidak bisa disimpan';

  @override
  String get cannotSaveEmptyClaudeMd => 'CLAUDE.md kosong tidak bisa disimpan';

  @override
  String get cannotSaveEmptyDesignDoc =>
      'Dokumen desain kosong tidak bisa disimpan';

  @override
  String get catBugsCrashes => 'Bug & crash';

  @override
  String get catCodeStyle => 'Gaya kode';

  @override
  String get catDeadCode => 'Kode mati';

  @override
  String get catErrorHandling => 'Penanganan kesalahan';

  @override
  String get catMemory => 'Memori';

  @override
  String get categoryAccessibility => 'Aksesibilitas';

  @override
  String get categoryBug => 'Bug';

  @override
  String get categoryFeatures => 'Fitur';

  @override
  String get categoryMonetization => 'Monetisasi';

  @override
  String get categoryOther => 'Lainnya';

  @override
  String get categoryGameRequest => 'Permintaan game';

  @override
  String get filterGameRequests => 'Game';

  @override
  String get gameRequestsEmpty => 'Belum ada permintaan game';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count permintaan',
      one: '1 permintaan',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => 'Yang ditulis pemain';

  @override
  String get categoryPerformance => 'Performa';

  @override
  String get categorySecurity => 'Keamanan';

  @override
  String get categorySuggestion => 'Saran';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return '$count karakter';
  }

  @override
  String get chatHistory => 'Riwayat chat';

  @override
  String get chatLogs => 'Laporan';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return '$count pesan • $date';
  }

  @override
  String get checkBugsCrashes => 'Bug & crash';

  @override
  String get checkCodeStyle => 'Gaya kode';

  @override
  String get checkDeadCode => 'Kode mati';

  @override
  String get checkErrorHandling => 'Penanganan kesalahan';

  @override
  String get checkMemoryLeaks => 'Kebocoran memori';

  @override
  String get checkPerformanceIssues => 'Masalah performa';

  @override
  String get checkSecurityVulnerabilities => 'Celah keamanan';

  @override
  String get checksToRun => 'Pemeriksaan yang dijalankan:';

  @override
  String get claudeMdHint => 'Konvensi proyek, perintah build, aturan...';

  @override
  String get claudeMdSaved => 'CLAUDE.md disimpan';

  @override
  String get claudeMdSubtitle =>
      'Instruksi proyek untuk agen AI yang mengerjakan aplikasi ini.';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => 'Hapus';

  @override
  String get clearFilters => 'Hapus filter';

  @override
  String get clearMessages => 'Hapus pesan';

  @override
  String clearMessagesConfirm(Object count) {
    return 'Hapus semua $count pesan di chat ini?';
  }

  @override
  String get close => 'Tutup';

  @override
  String get codeCheck => 'Cek kode';

  @override
  String get codeCheckBody =>
      'Ini membuat tugas agar agen AI meninjau kodemu dan melaporkan temuannya sebagai masalah.';

  @override
  String get codeCheckRequested => 'Cek kode diminta';

  @override
  String get codeCheckResults => 'Hasil cek kode';

  @override
  String get codeReview => 'Tinjauan kode';

  @override
  String get codeReviewSubtitle => 'Bug, crash, kualitas kode';

  @override
  String get complete => 'Selesai';

  @override
  String completedCount(Object count) {
    return 'Selesai ($count)';
  }

  @override
  String get connectToYourServer => 'Hubungkan ke servermu';

  @override
  String get connectYourPhone => 'Hubungkan ponselmu';

  @override
  String get connectedSuccessfully => 'Berhasil terhubung';

  @override
  String connectedTo(Object server) {
    return 'Terhubung ke $server';
  }

  @override
  String get connecting => 'Menghubungkan...';

  @override
  String get connectionFailed => 'Koneksi gagal';

  @override
  String get connectionSuccessful => 'Koneksi berhasil!';

  @override
  String get connectionTimedOut => 'Waktu koneksi habis';

  @override
  String get consistencyCheck => 'Cek konsistensi';

  @override
  String get consistencyCheckSubtitle => 'Perbedaan GDD, kode, dan data';

  @override
  String get consistencyCheckTaskCreated => 'Tugas cek konsistensi dibuat';

  @override
  String get console => 'Konsol';

  @override
  String get contentAudit => 'Audit konten';

  @override
  String get contentAuditSubtitle => 'Level, karakter, item, teks';

  @override
  String get contentAuditTaskCreated => 'Tugas audit konten dibuat';

  @override
  String get continueLabel => 'Lanjutkan';

  @override
  String get control => 'Kontrol';

  @override
  String get copiedToClipboard => 'Disalin ke papan klip';

  @override
  String copiedToClipboardNamed(Object label) {
    return '$label disalin ke papan klip';
  }

  @override
  String get copy => 'Salin';

  @override
  String get copyAiResponse => 'Salin respons AI';

  @override
  String get copyDescription => 'Salin deskripsi';

  @override
  String get copyTitle => 'Salin judul';

  @override
  String get copyUrl => 'Salin URL';

  @override
  String get couldNotDownloadPdf => 'PDF tidak bisa diunduh';

  @override
  String get couldNotLoadBuildTargets => 'Target build tidak bisa dimuat';

  @override
  String get couldNotLoadDirectives => 'Arahan tidak bisa dimuat';

  @override
  String get couldNotOpenLink => 'Tautan tidak bisa dibuka';

  @override
  String couldNotOpenPdf(Object error) {
    return 'PDF tidak bisa dibuka: $error';
  }

  @override
  String get couldNotOpenPicker => 'Pemilih tidak bisa dibuka.';

  @override
  String get create => 'Buat';

  @override
  String get createApp => 'Buat aplikasi';

  @override
  String get createFirstApp => 'Buat aplikasi pertamamu untuk mulai';

  @override
  String get createIssue => 'Buat masalah';

  @override
  String createdAgo(Object time) {
    return 'dibuat $time';
  }

  @override
  String get creating => 'Membuat...';

  @override
  String criticalCount(Object count) {
    return '$count kritis';
  }

  @override
  String get customAutomationPromptHint => 'Prompt otomatisasi khusus...';

  @override
  String get customPrompt => 'Prompt khusus';

  @override
  String get dashboard => 'Dasbor';

  @override
  String get delete => 'Hapus';

  @override
  String get deleteAutomation => 'Hapus otomatisasi';

  @override
  String deleteAutomationConfirm(Object app) {
    return 'Hapus otomatisasi untuk $app?';
  }

  @override
  String get deleteChat => 'Hapus chat';

  @override
  String get deleteChatConfirm => 'Hapus percakapan ini?';

  @override
  String deleteConfirmTitled(Object title) {
    return 'Hapus \"$title\"?\nIni tidak bisa dibatalkan.';
  }

  @override
  String get deleteFailed => 'Gagal menghapus';

  @override
  String get deleteReportBody =>
      'Laporan dan tangkapan layarnya dihapus permanen.';

  @override
  String get deleteReportTitle => 'Hapus laporan?';

  @override
  String get deleted => 'Dihapus';

  @override
  String get dependsOn => 'Bergantung pada';

  @override
  String get deploy => 'Rilis';

  @override
  String get deployToProduction => 'Rilis ke produksi';

  @override
  String get deployToProductionBody =>
      'Aplikasi akan di-build dan dirilis ke SEMUA pengguna di Google Play.\n\nPastikan kamu sudah mengujinya di internal/beta.';

  @override
  String get deployToProductionTitle => 'Rilis ke produksi?';

  @override
  String get descriptionHint => 'Deskripsi...';

  @override
  String get designDoc => 'Dok. desain';

  @override
  String get designDocHint => 'Jelaskan visi, fitur, dan tujuan aplikasimu...';

  @override
  String get designDocSaved => 'Dokumen desain disimpan';

  @override
  String get designDocShort => 'Dokumen desain';

  @override
  String get designDocSubtitle =>
      'AI memakainya sebagai konteks untuk semua pekerjaan di aplikasi ini.';

  @override
  String designDocTitle(Object app) {
    return 'Dokumen desain - $app';
  }

  @override
  String get designDocument => 'Dokumen desain';

  @override
  String get designReview => 'Tinjauan desain';

  @override
  String get designReviewSubtitle => 'Audit GDD, mekanik, UX';

  @override
  String get designReviewTaskCreated => 'Tugas tinjauan desain dibuat';

  @override
  String get details => 'Detail';

  @override
  String get detectingServer => 'Mencari server...';

  @override
  String get developer => 'Pengembang';

  @override
  String get directServerUrlLan => 'URL server langsung (LAN)';

  @override
  String get directiveHistory => 'Riwayat arahan';

  @override
  String get dismiss => 'Tutup';

  @override
  String get display => 'Tampilan';

  @override
  String get doIt => 'Kerjakan';

  @override
  String get done => 'Selesai';

  @override
  String doneOfTotal(Object done, Object total) {
    return '$done / $total selesai';
  }

  @override
  String durationLabelWith(Object seconds) {
    return 'Durasi: $seconds dtk';
  }

  @override
  String get edit => 'Edit';

  @override
  String editNamed(Object label) {
    return 'Edit $label';
  }

  @override
  String editTitleNamed(Object app) {
    return 'Edit: $app';
  }

  @override
  String get editWorkerUrl => 'Edit URL Worker';

  @override
  String get engine => 'Mesin';

  @override
  String engineChanged(Object previous, Object current) {
    return 'Mesin berubah: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return 'Mesin dikonfirmasi: $engine';
  }

  @override
  String get engineDetectionFailed => 'Gagal mendeteksi mesin';

  @override
  String get enhance => 'Sempurnakan';

  @override
  String get enhanceConfirmBody =>
      'AI akan menulis ulang dokumen. Ini tidak bisa dibatalkan.';

  @override
  String enhanceConfirmTitle(Object label) {
    return 'Sempurnakan $label?';
  }

  @override
  String enhanceError(Object label, Object error) {
    return 'Kesalahan menyempurnakan $label: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return 'Penyempurnaan $label dimulai di server...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return '$label berhasil disempurnakan';
  }

  @override
  String get enhancementFailed => 'Gagal menyempurnakan';

  @override
  String get enterConceptOrName => 'Masukkan ide atau nama proyek';

  @override
  String get enterServerUrlDesc =>
      'Masukkan URL server Auto Game Builder milikmu';

  @override
  String get enterUrlInPhoneApp =>
      'Masukkan URL ini di aplikasi ponsel untuk terhubung dari jauh';

  @override
  String get enterValidUrl =>
      'Masukkan URL yang valid (mis. http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc =>
      'Masukkan URL Worker untuk terhubung dari jauh';

  @override
  String errorWithMessage(Object error) {
    return 'Kesalahan: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return 'Tiap $minutes mnt';
  }

  @override
  String exitLabelWith(Object code) {
    return 'Kode keluar: $code';
  }

  @override
  String get expandFoldersOrCreate =>
      'Buka folder di bawah atau buat aplikasi baru';

  @override
  String get failed => 'Gagal';

  @override
  String failedCountLabel(Object count) {
    return '$count gagal';
  }

  @override
  String get failedToBrainstorm => 'Gagal mencari ide';

  @override
  String get failedToCreateApp => 'Gagal membuat aplikasi';

  @override
  String get failedToCreateItem => 'Gagal membuat item';

  @override
  String get failedToCreateTestTask => 'Gagal membuat tugas uji';

  @override
  String get failedToDelete => 'Gagal menghapus';

  @override
  String get failedToLoadApp => 'Gagal memuat aplikasi';

  @override
  String get failedToLoadAutomations => 'Gagal memuat otomatisasi';

  @override
  String get failedToLoadLogs => 'Gagal memuat log';

  @override
  String get failedToLoadTasks => 'Gagal memuat tugas';

  @override
  String failedToLoadWithError(Object error) {
    return 'Gagal memuat: $error';
  }

  @override
  String get failedToRefreshApp => 'Gagal menyegarkan aplikasi';

  @override
  String get failedToRequestCodeCheck => 'Gagal meminta cek kode';

  @override
  String get failedToRequestIdeas => 'Gagal meminta ide';

  @override
  String get failedToReset => 'Gagal memulai ulang';

  @override
  String get failedToRunTask => 'Gagal menjalankan tugas';

  @override
  String failedToSave(Object error) {
    return 'Gagal menyimpan: $error';
  }

  @override
  String get failedToStartReupload => 'Gagal memulai unggah ulang';

  @override
  String failedToStartServer(Object error) {
    return 'Gagal menyalakan server: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return 'Gagal memulai: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return 'Gagal menjalankan $action';
  }

  @override
  String get failedToTriggerRun => 'Gagal memulai eksekusi';

  @override
  String get failedToUpdate => 'Gagal memperbarui';

  @override
  String get failedToUpdateAiAgent => 'Gagal memperbarui agen AI';

  @override
  String get failedToUpdateMcp => 'Gagal memperbarui MCP';

  @override
  String get favoritesOnly => 'Favorit saja';

  @override
  String get feedback => 'Masukan';

  @override
  String fileTooLarge(Object max, Object files) {
    return 'Terlalu besar (maks. $max MB): $files';
  }

  @override
  String get filterAll => 'Semua';

  @override
  String get filterClosed => 'Ditutup';

  @override
  String get filterOpen => 'Terbuka';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temuan',
      one: '1 temuan',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return 'selesai $time';
  }

  @override
  String finishedFailedAgo(Object time) {
    return 'gagal $time';
  }

  @override
  String forceRefreshFailed(Object error) {
    return 'Penyegaran penuh gagal: $error';
  }

  @override
  String get forceRefreshTooltip =>
      'Segarkan penuh dari server (menghapus cache lokal)';

  @override
  String get fullAutoMode => 'Mode otomatis penuh';

  @override
  String get fullAutoModeOn =>
      'AI membaca tugas, memperbaiki, membuat ide baru, lalu mengulang';

  @override
  String get generate => 'Buat';

  @override
  String get generateIdeas => 'Buat ide';

  @override
  String get generateIdeasHint => 'mis. \"Ide untuk memperbaiki tampilan\"';

  @override
  String get genre => 'Genre';

  @override
  String get genreAction => 'Aksi';

  @override
  String get genreAny => 'Apa saja';

  @override
  String get genreArcade => 'Arcade';

  @override
  String get genreCardGame => 'Game kartu';

  @override
  String get genreIdleClicker => 'Idle/Clicker';

  @override
  String get genrePuzzle => 'Teka-teki';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => 'Simulasi';

  @override
  String get genreStrategy => 'Strategi';

  @override
  String get genreTowerDefense => 'Tower defense';

  @override
  String get getStarted => 'Mulai';

  @override
  String get googleAccount => 'Akun Google';

  @override
  String get hide => 'Sembunyikan';

  @override
  String highCount(Object count) {
    return '$count tinggi';
  }

  @override
  String get ideaGenerationRequested => 'Pembuatan ide diminta';

  @override
  String get installed => 'terpasang';

  @override
  String get intervalMinLabel => 'Interval (mnt): ';

  @override
  String get invalidQrData => 'Data kode QR tidak valid';

  @override
  String get issueCreated => 'Masalah dibuat';

  @override
  String get issueTitleHint => 'Judul masalah';

  @override
  String get issues => 'Masalah';

  @override
  String get itemCreated => 'Item dibuat';

  @override
  String get justNow => 'Baru saja';

  @override
  String get language => 'Bahasa';

  @override
  String get later => 'Nanti';

  @override
  String get links => 'Tautan';

  @override
  String get loginTagline => 'Kelola proyek gamemu dari mana saja';

  @override
  String get logs => 'Log';

  @override
  String get maintenanceOnly => 'Pemeliharaan saja';

  @override
  String get markAsCompleted => 'Tandai selesai';

  @override
  String get markComplete => 'Tandai selesai';

  @override
  String markCompleteConfirm(Object title) {
    return 'Tandai \"$title\" sebagai selesai?';
  }

  @override
  String get markedAsCompleted => 'Ditandai selesai';

  @override
  String maxMinutes(Object minutes) {
    return 'Maks. $minutes mnt';
  }

  @override
  String get maxSessionMinLabel => 'Sesi maks. (mnt): ';

  @override
  String get mcpConfiguredPerApp =>
      'Server MCP diatur per aplikasi di halaman detailnya.';

  @override
  String get mcpServers => 'Server MCP';

  @override
  String mcpServersActive(Object count) {
    return 'Server MCP ($count aktif)';
  }

  @override
  String get mcpServersDesc =>
      'Server alat yang tersedia untuk semua eksekusi AI di aplikasi ini';

  @override
  String mediumCount(Object count) {
    return '$count sedang';
  }

  @override
  String get moveBackToActive => 'Kembalikan ke aktif';

  @override
  String get moveToCompletedFolder => 'Pindahkan ke folder selesai';

  @override
  String get nameIsRequired => 'Nama wajib diisi';

  @override
  String get needHelpSettingUp => 'Butuh bantuan menyiapkan?';

  @override
  String get newApp => 'Aplikasi baru';

  @override
  String get newAutomation => 'Otomatisasi baru';

  @override
  String get newChat => 'Chat baru';

  @override
  String get newItem => 'Item baru';

  @override
  String get newPrompt => 'Prompt baru';

  @override
  String newReportsCount(Object count) {
    return '$count laporan baru';
  }

  @override
  String get nextRunIn => 'Eksekusi berikutnya dalam';

  @override
  String get noApiKeyFound =>
      'Kunci API tidak ditemukan: mulai ulang server untuk membuatnya';

  @override
  String get noAppsMatch => 'Tidak ada aplikasi yang cocok';

  @override
  String get noAppsYet => 'Belum ada aplikasi';

  @override
  String get noArtBibleYet =>
      'Belum ada panduan seni. Ketuk Tambah untuk menentukan identitas visual: palet, tipografi, larangan.';

  @override
  String get noAutomationsMatchFilters =>
      'Tidak ada otomatisasi yang cocok dengan filter';

  @override
  String get noAutomationsYet => 'Belum ada otomatisasi';

  @override
  String noBuildTargetsFor(Object type) {
    return 'Tidak ada target build untuk proyek $type.';
  }

  @override
  String get noBuildsYet => 'Belum ada build';

  @override
  String get noChatsYet => 'Belum ada chat';

  @override
  String get noClaudeMdYet =>
      'Belum ada CLAUDE.md. Ketuk Tambah untuk menulis instruksi proyek bagi AI.';

  @override
  String get noDesignDocYet =>
      'Belum ada dokumen desain. Ketuk Tambah untuk menjelaskan visi aplikasimu.';

  @override
  String get noDirectivesYet => 'Belum ada arahan yang dikirim.';

  @override
  String get noFavoritePrompts => 'Belum ada prompt favorit';

  @override
  String get noItemsFound => 'Item tidak ditemukan';

  @override
  String get noLogsFound => 'Log tidak ditemukan';

  @override
  String get noNewReports => 'Tidak ada laporan baru';

  @override
  String get noOpenReports => 'Tidak ada laporan terbuka';

  @override
  String get noOpenTasksToDependOn =>
      'Tidak ada tugas terbuka untuk dijadikan dependensi';

  @override
  String get noPendingItems => 'Tidak ada item tertunda untuk dikerjakan';

  @override
  String get noPromptHistory =>
      'Belum ada riwayat prompt.\nBuat ide untuk mengisinya.';

  @override
  String get noReportsHere => 'Tidak ada laporan di sini';

  @override
  String get noWorkerUrlDetected =>
      'URL Worker tidak ditemukan di settings.json.\nSiapkan Cloudflare Worker untuk akses jarak jauh.';

  @override
  String get notAvailableShort => 'T/A';

  @override
  String get notConfigured => 'Belum diatur';

  @override
  String get notConnected => 'Tidak terhubung';

  @override
  String get notInstalled => 'tidak terpasang';

  @override
  String get notPaired => 'Belum dipasangkan';

  @override
  String get notSet => '(belum diatur)';

  @override
  String get notYetUploaded => 'belum diunggah';

  @override
  String get onHold => 'Ditahan';

  @override
  String get oneShotRunEndsIn => 'Eksekusi sekali jalan berakhir dalam';

  @override
  String oneTimeRunTriggered(Object app) {
    return '$app: eksekusi sekali jalan dimulai';
  }

  @override
  String openCountLabel(Object count) {
    return '$count terbuka';
  }

  @override
  String get openPdf => 'Buka PDF';

  @override
  String get openingPdf => 'Membuka PDF…';

  @override
  String get orSeparator => 'ATAU';

  @override
  String get output => 'Keluaran';

  @override
  String get packageName => 'Nama paket';

  @override
  String get paired => 'Dipasangkan';

  @override
  String get pairedSuccessfully => 'Berhasil dipasangkan!';

  @override
  String get perfProfileTaskCreated => 'Tugas profil performa dibuat';

  @override
  String get performanceProfile => 'Profil performa';

  @override
  String get performanceProfileSubtitle => 'Frame turun, memori, waktu muat';

  @override
  String get photo => 'Foto';

  @override
  String get postpone => 'Tunda';

  @override
  String postponedCount(Object count) {
    return 'Ditunda ($count)';
  }

  @override
  String get pressBackAgainToExit => 'Tekan kembali sekali lagi untuk keluar';

  @override
  String get previousChat => 'Chat sebelumnya';

  @override
  String get priority => 'Prioritas';

  @override
  String processingTasks(Object done, Object total) {
    return 'Memproses $done dari $total tugas...';
  }

  @override
  String get projectPath => 'Lokasi proyek';

  @override
  String get promptHistory => 'Riwayat prompt';

  @override
  String get promptHistoryTooltip => 'Riwayat prompt';

  @override
  String get publish => 'Rilis';

  @override
  String get pullAndRebuild => 'Tarik & build ulang';

  @override
  String get pullFailed => 'Gagal menarik kode';

  @override
  String get pullNow => 'Tarik sekarang';

  @override
  String get pullOnly => 'Tarik saja';

  @override
  String purchaseFailed(Object error) {
    return 'Pembelian gagal: $error';
  }

  @override
  String get putOnHoldForLater => 'Tahan untuk nanti';

  @override
  String get pythonSectionDesc =>
      'Jalankan skrip dan kelola proyek Python lewat server.';

  @override
  String get quickIssue => 'Masalah cepat';

  @override
  String get rePairWithQr => 'Pasangkan ulang dengan kode QR';

  @override
  String get rebuild => 'Build ulang';

  @override
  String get rebuildBody => 'Mulai build baru dari awal?';

  @override
  String get rebuildTitle => 'Build ulang?';

  @override
  String get recentBuilds => 'Build terbaru';

  @override
  String get refresh => 'Segarkan';

  @override
  String refreshFailedShowingCached(Object message) {
    return 'Gagal menyegarkan: menampilkan data sinkron terakhir. $message';
  }

  @override
  String get refreshedFromServer => 'Disegarkan dari server';

  @override
  String get reload => 'Muat ulang';

  @override
  String get reopen => 'Buka lagi';

  @override
  String get reportBugOrSuggestion => 'Laporkan bug / saran';

  @override
  String get reportBugSubtitle =>
      'Beri tahu kami apa yang perlu diperbaiki atau ditambah';

  @override
  String get shareUsageStats => 'Bagikan statistik penggunaan anonim';

  @override
  String get shareUsageStatsDesc =>
      'Jumlah anonim sesi dan layar yang dibuka. Tanpa nama proyek, teks tugas, atau lokasi file.';

  @override
  String get reportConsent =>
      'Saya setuju mengirim laporan ini beserta info perangkat (model, OS, dan versi aplikasi) ke pengembang untuk membantu memperbaiki masalah.';

  @override
  String get reportHint => 'Apa yang terjadi, atau apa yang ingin kamu lihat?';

  @override
  String get reportSentThanks => 'Terima kasih! Laporanmu sudah dikirim.';

  @override
  String get reset => 'Mulai ulang';

  @override
  String get resetServer => 'Mulai ulang server';

  @override
  String get resetServerBody => 'Server backend akan dimulai ulang.';

  @override
  String resetServerRunningNote(Object count) {
    return '$count otomatisasi yang berjalan dihentikan dulu agar tidak menyala sendiri.';
  }

  @override
  String get resumeActiveDevelopment => 'Lanjutkan pengembangan aktif';

  @override
  String get retry => 'Coba lagi';

  @override
  String get retryUpload => 'Coba unggah lagi';

  @override
  String get reuploadStarted => 'Unggah ulang dimulai';

  @override
  String get run => 'Jalankan';

  @override
  String get runAgainBody =>
      'Eksekusi sekali jalan sudah berlangsung, tetapi AI mungkin berhenti lebih awal. Jalankan lagi?';

  @override
  String get runAgainTitle => 'Jalankan lagi?';

  @override
  String get runAnyway => 'Tetap jalankan';

  @override
  String get runCheck => 'Jalankan cek';

  @override
  String get runOnce => 'Jalankan sekali';

  @override
  String get runOnceInProgress => 'Jalankan sekali (berlangsung)';

  @override
  String get running => 'Berjalan';

  @override
  String get save => 'Simpan';

  @override
  String get saveChanges => 'Simpan perubahan';

  @override
  String get saveEmptyGddBody => 'Dokumen desain saat ini akan dihapus.';

  @override
  String get saveEmptyGddTitle => 'Simpan GDD kosong?';

  @override
  String get saving => 'Menyimpan...';

  @override
  String scanError(Object error) {
    return 'Kesalahan pemindaian: $error';
  }

  @override
  String get scanForProjects => 'Cari proyek';

  @override
  String get scanPairingQrTitle => 'Pindai kode QR pemasangan';

  @override
  String get scanQrToPair => 'Pindai kode QR untuk memasangkan';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return '$found folder dipindai: $imported diimpor, $skipped dilewati';
  }

  @override
  String get scanThisQr => 'Pindai QR ini dari ponselmu';

  @override
  String get scanToInstall => 'Pindai untuk memasang di ponselmu';

  @override
  String get scopeCheck => 'Cek cakupan';

  @override
  String get scopeCheckSubtitle => 'Daftar pangkas & uji kewajaran';

  @override
  String get scopeCheckTaskCreated => 'Tugas cek cakupan dibuat';

  @override
  String get screenshotsOptional => 'Tangkapan layar (opsional)';

  @override
  String get screenshotsTooLarge =>
      'Tangkapan layar besar: mungkin perlu menghapus satu.';

  @override
  String get searchAppsHint => 'Cari aplikasi...';

  @override
  String searchFilterChip(Object query) {
    return 'Pencarian: \"$query\"';
  }

  @override
  String get searchHint => 'Cari...';

  @override
  String get sectionAiAgents => 'Agen AI';

  @override
  String get sectionGameEngines => 'Mesin game';

  @override
  String get sectionPaths => 'Lokasi';

  @override
  String get sectionServices => 'Layanan';

  @override
  String get sectionSystemTools => 'Alat sistem';

  @override
  String get selectAnApp => 'Pilih aplikasi';

  @override
  String get selectAnAppFirst => 'Pilih aplikasi dulu';

  @override
  String get selectApp => 'Pilih aplikasi';

  @override
  String get selectAppForContext =>
      'Pilih aplikasi sebagai konteks, atau ajukan pertanyaan umum';

  @override
  String get selectAppToViewItems => 'Pilih aplikasi untuk melihat item';

  @override
  String get selectCategoriesOrPrompt =>
      'Pilih kategori atau tulis prompt sendiri.';

  @override
  String get sendReport => 'Kirim laporan';

  @override
  String get sending => 'Mengirim…';

  @override
  String get server => 'Server';

  @override
  String get serverConfiguration => 'Konfigurasi server';

  @override
  String get serverConnection => 'Koneksi server';

  @override
  String serverReturnedStatus(Object status) {
    return 'Server mengembalikan status $status';
  }

  @override
  String get serverStarted => 'Server menyala!';

  @override
  String get serverStartedHealthFailed =>
      'Server menyala tetapi pemeriksaan gagal';

  @override
  String get serverStopped => 'Server dihentikan';

  @override
  String get serverUnreachable => 'Server tidak terjangkau';

  @override
  String get serverUrl => 'URL server';

  @override
  String get sessionEndsIn => 'Sesi berakhir dalam';

  @override
  String get sessionRefreshed =>
      'Sesi disegarkan: konteks terbaru dipertahankan';

  @override
  String get settings => 'Setelan';

  @override
  String get settingsJsonNotFound => 'settings.json tidak ditemukan';

  @override
  String get settingsJsonRestartNote =>
      'settings.json: mulai ulang server setelah perubahan';

  @override
  String get settingsSavedRestart =>
      'Setelan disimpan: mulai ulang server untuk menerapkannya';

  @override
  String get setupInstructions => 'Petunjuk penyiapan';

  @override
  String get setupServerFirst => 'Siapkan server di PC-mu dulu';

  @override
  String get setupStepCloneRepo => 'Kloning repositori:';

  @override
  String get setupStepEnterUrl =>
      'Masukkan URL yang tampil di terminal (mis. http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => 'Pasang dependensi:';

  @override
  String get setupStepInstallPython => 'Pasang Python 3.10+ di PC-mu';

  @override
  String get setupStepRunWizard => 'Jalankan wizard penyiapan:';

  @override
  String get setupStepStartServer => 'Nyalakan server:';

  @override
  String get show => 'Tampilkan';

  @override
  String get showAll => 'Tampilkan semua';

  @override
  String get showAppIcons => 'Tampilkan ikon aplikasi';

  @override
  String get showAppIconsDesc =>
      'Tampilkan ikon asli aplikasi di dasbor, bukan ikon umum';

  @override
  String get showPairingQr => 'Tampilkan kode QR pemasangan';

  @override
  String get signInCancelled => 'Proses masuk dibatalkan';

  @override
  String signInFailed(Object error) {
    return 'Gagal masuk: $error';
  }

  @override
  String get signInWithGoogle => 'Masuk dengan Google';

  @override
  String get signOut => 'Keluar';

  @override
  String get signingIn => 'Sedang masuk...';

  @override
  String get start => 'Mulai';

  @override
  String get startBuildFromCardAbove => 'Mulai build dari kartu di atas';

  @override
  String get startServer => 'Nyalakan server';

  @override
  String get startServerNotFound => 'start_server.py tidak ditemukan';

  @override
  String get status => 'Status';

  @override
  String get statusActive => 'Aktif';

  @override
  String get statusBuilt => 'Sudah di-build';

  @override
  String get statusBuiltLower => 'Sudah di-build';

  @override
  String get statusCompleted => 'Selesai';

  @override
  String get statusDivided => 'Dibagi';

  @override
  String get statusDone => 'Selesai';

  @override
  String get statusFailedLower => 'Gagal';

  @override
  String statusFilterChip(Object value) {
    return 'Status: $value';
  }

  @override
  String get statusInProgress => 'Berlangsung';

  @override
  String get statusPending => 'Tertunda';

  @override
  String get statusPendingLower => 'Tertunda';

  @override
  String get statusPostponed => 'Ditunda';

  @override
  String get stop => 'Hentikan';

  @override
  String get stopServer => 'Hentikan server';

  @override
  String get stoppedLabel => 'Berhenti';

  @override
  String stuckSuffix(Object time) {
    return '$time MACET';
  }

  @override
  String get studioReviews => 'Tinjauan studio';

  @override
  String get submit => 'Kirim';

  @override
  String get submitting => 'Mengirim...';

  @override
  String get suggestApiBackend => 'API & backend';

  @override
  String get suggestFeatureIntegration => 'Integrasi fitur';

  @override
  String get suggestFixFailures => 'Perbaiki kegagalan';

  @override
  String get suggestGddAligned => 'Sesuai GDD';

  @override
  String get suggestImproveCodebase => 'Perbaiki kode';

  @override
  String get suggestNextMilestone => 'Target berikutnya';

  @override
  String get suggestPerformanceBoost => 'Tingkatkan performa';

  @override
  String get suggestRevenueIdeas => 'Ide pendapatan';

  @override
  String get suggestSecurityHardening => 'Perkuat keamanan';

  @override
  String get suggestTaskPrioritization => 'Prioritas tugas';

  @override
  String get suggestTestingQa => 'Pengujian & QA';

  @override
  String get suggestUserEngagement => 'Keterlibatan pengguna';

  @override
  String get suggestUxPolish => 'Poles UX';

  @override
  String get suggestedForYou => 'Disarankan untukmu';

  @override
  String get summary => 'Ringkasan';

  @override
  String get supportDevelopment => 'Dukung pengembangan';

  @override
  String get supportDevelopmentDesc =>
      'Suka aplikasi ini? Pertimbangkan untuk mendukung pengembangannya!';

  @override
  String get syncFailed => 'Sinkronisasi gagal';

  @override
  String syncedAgo(Object time) {
    return 'Disinkronkan $time';
  }

  @override
  String get tapPlusToCreateAutomation =>
      'Ketuk + untuk membuat otomatisasi pertamamu';

  @override
  String get tapPlusToStartConversation => 'Ketuk + untuk memulai percakapan';

  @override
  String get tapToAddLongPressToEdit =>
      'Ketuk untuk menambah, tahan untuk mengedit';

  @override
  String get tapToOpenLongPressToEdit =>
      'Ketuk untuk membuka, tahan untuk mengedit';

  @override
  String get tapToRedetectEngine =>
      'Ketuk untuk mendeteksi ulang mesin dari disk';

  @override
  String taskLabelWith(Object task) {
    return 'Tugas: $task';
  }

  @override
  String get taskOverview => 'Ringkasan tugas';

  @override
  String get taskResetToPending => 'Tugas dikembalikan ke tertunda';

  @override
  String get tasks => 'Tugas';

  @override
  String get techDebtScan => 'Pindai utang teknis';

  @override
  String get techDebtScanSubtitle => 'Skrip raksasa, duplikat, TODO';

  @override
  String get techDebtTaskCreated => 'Tugas utang teknis dibuat';

  @override
  String get tellUsMore => 'Ceritakan lebih lanjut';

  @override
  String get test => 'Uji';

  @override
  String get testConnection => 'Uji koneksi';

  @override
  String get testTaskCreated => 'Tugas uji dibuat';

  @override
  String get testing => 'Menguji...';

  @override
  String get theme => 'Tema';

  @override
  String get thinking => 'Berpikir...';

  @override
  String timeDaysAgo(Object days) {
    return '$days hr lalu';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours jam lalu';
  }

  @override
  String get timeJustNow => 'baru saja';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes mnt lalu';
  }

  @override
  String timeMonthsAgo(Object months) {
    return '$months bln lalu';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return '$seconds dtk lalu';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return '$weeks mgg lalu';
  }

  @override
  String get titleHint => 'Judul';

  @override
  String get titleIsRequired => 'Judul wajib diisi';

  @override
  String get trackAlpha => 'Alpha';

  @override
  String get trackBeta => 'Beta';

  @override
  String get trackInternal => 'Internal';

  @override
  String get trackProd => 'Prod.';

  @override
  String triggeredOfItems(Object done, Object total) {
    return '$done dari $total item dijalankan';
  }

  @override
  String get tryChangingFilters => 'Coba ubah filter kategori atau status';

  @override
  String get type => 'Jenis';

  @override
  String get typeBug => 'Bug';

  @override
  String get typeFeature => 'Fitur';

  @override
  String typeFilterChip(Object value) {
    return 'Jenis: $value';
  }

  @override
  String get typeFix => 'Perbaikan';

  @override
  String get typeIdea => 'Ide';

  @override
  String get typeIssue => 'Masalah';

  @override
  String get updateAvailable => 'Pembaruan tersedia';

  @override
  String get updateAvailableBody =>
      'Versi baru tersedia di GitHub.\nTarik kode terbaru dan build ulang untuk memperbarui.';

  @override
  String get updateFailed => 'Gagal memperbarui';

  @override
  String updatedAgo(Object time) {
    return 'diperbarui $time';
  }

  @override
  String updatedNamed(Object label) {
    return '$label diperbarui';
  }

  @override
  String get uploadToGooglePlay => 'Unggah ke Google Play';

  @override
  String urgentCountLabel(Object count) {
    return '$count mendesak';
  }

  @override
  String get urgentLabel => 'mendesak';

  @override
  String get userFallback => 'Pengguna';

  @override
  String get version => 'Versi';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => 'Lihat tugas yang gagal';

  @override
  String get viewIssues => 'Lihat masalah';

  @override
  String get viewOnGitHub => 'Lihat di GitHub';

  @override
  String get warningPublishesToAll =>
      'Peringatan: ini dirilis ke semua pengguna!';

  @override
  String get webDeploy => 'Rilis web';

  @override
  String get webDeploySectionDesc =>
      'Build dan rilis aplikasi web lewat server.';

  @override
  String get website => 'Situs web';

  @override
  String get whatIsThis => 'Apa ini?';

  @override
  String get workOnAll => 'Kerjakan semua';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n($count item terhalang akan dilewati.)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return 'Jalankan AI pada semua $count item tertunda?\nItem diproses satu per satu.';
  }

  @override
  String get workOnAllPending => 'Kerjakan semua yang tertunda';

  @override
  String get workOnThis => 'Kerjakan ini';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return 'Jalankan $agent pada:\n\"$title\"';
  }

  @override
  String get workerUrl => 'URL Worker';

  @override
  String get workerUrlAutoDetected =>
      'Terdeteksi dari settings.json (hanya baca)';

  @override
  String get workerUrlCopied => 'URL Worker disalin';

  @override
  String get workerUrlHelp =>
      'Dapatkan URL ini dari aplikasi desktop atau admin servermu';

  @override
  String get workerUrlSaved => 'URL Worker disimpan';

  @override
  String get workerUrlSetHint =>
      'Atur cloudflare.worker_url di server/config/settings.json';

  @override
  String get youreAllSet => 'Semua siap!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet =>
      'Belum ada AGENTS.md. Ketuk Tambah untuk menulis instruksi proyek bagi AI.';

  @override
  String get cannotSaveEmptyAgentsMd => 'AGENTS.md kosong tidak bisa disimpan';

  @override
  String get agentsMdSaved => 'AGENTS.md disimpan';

  @override
  String get reportEmailLabel => 'Email (opsional)';

  @override
  String get reportEmailHint => 'emailmu, jika ingin dibalas';

  @override
  String get reportEmailNote =>
      'Hanya dipakai untuk membalas laporan ini. Kosongkan agar tetap anonim.';

  @override
  String get reportEmailInvalid => 'Ini tidak terlihat seperti alamat email.';

  @override
  String get reportReply => 'Balas';

  @override
  String reportReplySubject(String app) {
    return 'Tentang laporanmu di $app';
  }

  @override
  String get navDelivery => 'Pengiriman';

  @override
  String get navBuckets => 'Bucket';

  @override
  String get deliveryModeTooltip => 'Mode pengiriman';

  @override
  String get apiKeyRefusedBanner =>
      'Kunci API ditolak: ketuk untuk memperbaikinya di Setelan';

  @override
  String get errOffline => 'Server tidak terjangkau: periksa koneksimu';

  @override
  String get errTimeout => 'Server terlalu lama menjawab: coba lagi';

  @override
  String errGatewayTimeout(int status) {
    return 'Server tidak menjawab tepat waktu (batas waktu gateway $status)';
  }

  @override
  String errGateway(int status) {
    return 'Server tidak terjangkau di balik gateway (kesalahan $status): pastikan server menyala';
  }

  @override
  String errServer(int status) {
    return 'Kesalahan server ($status): coba lagi nanti';
  }

  @override
  String errUnauthorized(int status) {
    return 'Tidak diizinkan ($status): periksa kunci API di Setelan';
  }

  @override
  String errNotFound(int status) {
    return 'Tidak ditemukan di server ($status)';
  }

  @override
  String errRateLimited(int status) {
    return 'Terlalu banyak permintaan ($status): tunggu sebentar lalu coba lagi';
  }

  @override
  String errTooLarge(int status) {
    return 'Terlalu besar untuk server ($status)';
  }

  @override
  String errRejected(int status) {
    return 'Server menolak permintaan ($status)';
  }

  @override
  String get errBadResponse =>
      'Server mengirim jawaban yang tidak bisa dibaca aplikasi';

  @override
  String get errUnknown => 'Permintaan gagal: coba lagi';

  @override
  String bucketsCounting(String bucket) {
    return 'Menghitung $bucket...';
  }

  @override
  String get bucketsTakedownTitle => 'Penarikan (baru + lama)';

  @override
  String get bucketsDeleteForeverTitle => 'Hapus permanen';

  @override
  String bucketsDeleteWarning(int count) {
    return '$count objek akan dihapus. INI TIDAK BISA DIBATALKAN.';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return '$count kunci tidak punya pasangan di kembaran lama: hanya dihapus dari bucket ini.';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return 'Ketik nama bucket untuk mengonfirmasi: $bucket';
  }

  @override
  String get bucketsTakedown => 'Penarikan';

  @override
  String bucketsDeleted(int count) {
    return '$count objek dihapus';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return '$count objek dihapus, $twin dari kembaran lama';
  }

  @override
  String bucketsCopySource(String path) {
    return 'Sumber: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return 'Folder sumber: $path';
  }

  @override
  String get bucketsWholeBucket => '(seluruh bucket)';

  @override
  String get bucketsCopyNote =>
      'Penyalinan berjalan di dalam layanan penyimpanan: tidak ada data yang lewat ponsel.';

  @override
  String get bucketsTargetKey => 'Kunci tujuan';

  @override
  String get bucketsTargetPrefix => 'Awalan tujuan';

  @override
  String bucketsCopyStarted(String op) {
    return 'Penyalinan dimulai ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => 'Perbaiki header';

  @override
  String bucketsFixHeadersBody(String path) {
    return 'Header Cache-Control objek di $path diperiksa; objek yang menyimpang dari standar ditulis ulang di tempat (Content-Type dipertahankan). Tidak ada yang diunduh.\n\nAwalan yang sengaja dibiarkan bisa berubah akan dilewati.';
  }

  @override
  String bucketsFixStarted(String op) {
    return 'Perbaikan header dimulai ($op)';
  }

  @override
  String get bucketsOperations => 'Operasi';

  @override
  String get bucketsNoOperations => 'Belum ada operasi';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  ok $ok  ·  gagal $failed';
  }

  @override
  String get bucketsTwinDiffRunning => 'Menghitung selisih dengan kembaran...';

  @override
  String get bucketsLocalDiffRunning => 'Menghitung selisih lokal...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (kembaran lama)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return 'Folder lokal yang dikirim <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => 'Tidak ada di kembaran lama';

  @override
  String get bucketsMissingInBucket => 'Tidak ada di bucket';

  @override
  String get bucketsOnlyInLegacy => 'Hanya di kembaran lama';

  @override
  String get bucketsOnlyInBucket => 'Hanya di bucket';

  @override
  String get bucketsSizeMismatch => 'Ukuran berbeda';

  @override
  String get bucketsUnmapped => 'Tidak cocok (tanpa aturan)';

  @override
  String get bucketsDerived => 'Dibuat di bucket (gambar mini)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => 'Perbaiki header folder ini';

  @override
  String get bucketsDiffs => 'Selisih';

  @override
  String get bucketsTwinDiff => 'Selisih dengan kembaran lama';

  @override
  String get bucketsLocalDiff => 'Selisih dengan folder lokal';

  @override
  String get bucketsIntro =>
      'Bucket adalah penyimpanan yang dinamai sesuai isinya. Jumlah dihitung saat diminta (hanya daftar, tidak ada yang diunduh).';

  @override
  String get bucketsBadgeLegacy => 'LAMA';

  @override
  String get bucketsBadgePrivate => 'privat';

  @override
  String get bucketsBadgeContent => 'konten';

  @override
  String get bucketsNotCounted => 'belum dihitung';

  @override
  String bucketsObjectCount(int count) {
    return '$count objek';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return 'kembaran: $twin';
  }

  @override
  String get bucketsCount => 'Hitung';

  @override
  String get bucketsEmptyFolder => 'Folder ini kosong';

  @override
  String get bucketsTruncated =>
      'Daftar terpotong: buka folder yang lebih kecil';

  @override
  String bucketsSelectedCount(int count) {
    return '$count dipilih';
  }

  @override
  String get bucketsClearSelection => 'Hapus pilihan';

  @override
  String get bucketsTakedownTooltip =>
      'Penarikan (hapus juga dari kembaran lama)';

  @override
  String get bucketsSize => 'Ukuran';

  @override
  String get bucketsContentType => 'Jenis';

  @override
  String get bucketsModified => 'Diubah';

  @override
  String get bucketsNone => '(tidak ada)';

  @override
  String get bucketsMutableOnPurpose =>
      'Sengaja bisa berubah: tidak ada standar yang berlaku';

  @override
  String bucketsHeaderOk(String kind) {
    return 'Memenuhi standar cache ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return 'Standar: $expected';
  }

  @override
  String get bucketsLegacyTwin => 'Kembaran lama';

  @override
  String get bucketsAddressCopied => 'Alamat disalin';

  @override
  String get bucketsCopyAddress => 'Salin alamat';

  @override
  String get bucketsOpen => 'Buka';

  @override
  String get bucketsPrivateNoAddress =>
      'Bucket ini privat: tidak punya alamat publik';

  @override
  String get kindCard => 'Kartu';

  @override
  String get assetCodeMode => 'Mode kode';

  @override
  String get deliveryPoolNeverRan => 'belum pernah dijalankan';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (uji coba)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · $total gambar, $valid valid, $tagged bertag, $failed gagal';
  }

  @override
  String get reportErrEmpty => 'Tulis pesan dulu.';

  @override
  String get reportErrTooLarge =>
      'Lampiran terlalu besar. Hapus satu lalu coba lagi.';

  @override
  String deliverySavedLive(Object time) {
    return 'Disimpan dan LANGSUNG AKTIF ($time): menyegarkan jumlah';
  }

  @override
  String get deliveryReindexTitle => 'Baca ulang metadata';

  @override
  String get deliveryReindexBody =>
      'Untuk gambar yang EXIF-nya berubah di bucket. Ketik nama file dipisah koma (mis. 12.jpg, 340.jpg); kosongkan untuk membaca ulang SEMUA Generic (~1500 file, beberapa menit).';

  @override
  String get deliveryReindexNames => 'Nama file';

  @override
  String get deliveryReindexAction => 'Baca';

  @override
  String deliveryReindexed(Object count) {
    return '$count gambar dibaca ulang: manifes disegarkan';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return '$count gambar dibaca ulang, $missing tidak ditemukan: manifes disegarkan';
  }

  @override
  String get deliveryDryRunStarted =>
      'Uji coba dimulai: hanya menghasilkan laporan';

  @override
  String get deliveryNormalizeStarted => 'Normalisasi dimulai';

  @override
  String get deliveryCancelRequested => 'Pembatalan diminta';

  @override
  String get deliveryNeverSaved => 'belum pernah disimpan';

  @override
  String get deliveryPoolJigsaw => 'Kumpulan Jigsaw';

  @override
  String get deliveryPoolCards => 'Kartu';

  @override
  String get deliveryPoolEvents => 'Acara';

  @override
  String get deliveryEvent => 'Acara';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return 'Kumpulan $pool: $total gambar, $tagged bertag, $untagged tanpa tag';
  }

  @override
  String get deliverySaveBeforeSwitch =>
      'Simpan perubahanmu sebelum berganti kumpulan.';

  @override
  String get deliveryReindexTooltip =>
      'Baca ulang metadata (jika EXIF berubah)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return 'Aturan terakhir: $time  ·  disajikan secara default: $served / $total';
  }

  @override
  String get deliveryIntro =>
      'Sakelar MATI = gambar dengan nilai itu keluar dari manifes. Simpan langsung aktif dan kini menyaring SETIAP koleksi / dek; item yang lolos dari aturan ditutup dengan daftar blokir.';

  @override
  String get deliveryNormalizeTitle => 'Normalisasi: buat tag yang kurang';

  @override
  String get deliveryDryRun => 'Uji coba';

  @override
  String get deliveryNormalizeNoStatus =>
      'Status tidak tersedia: server tidak menjawab /api/normalize/status';

  @override
  String deliveryIndex(Object index) {
    return 'Indeks: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return 'Eksekusi terakhir: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => 'semua aplikasi (global)';

  @override
  String deliveryBlockTitle(Object scope) {
    return 'Blokir · $scope';
  }

  @override
  String get deliveryOpenList => 'Buka daftar';

  @override
  String get deliveryBlockIntro =>
      'Blokir global berlaku di SETIAP aplikasi; pilih aplikasi untuk memblokir di sana saja. Diterapkan SETELAH aturan.';

  @override
  String get deliveryBlockEmpty =>
      'Tidak ada yang bisa diblokir di kumpulan ini (bucket kosong).';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return '$count item · $tagged/$count bertag';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return '$count item · $tagged/$count bertag · SEMUA DIBLOKIR';
  }

  @override
  String get deliveryAppsHint => 'Aplikasi: ketuk untuk mengedit aturannya';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return 'Default  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      'Aturan default: versi lama yang tidak mengirim ?app= dan aplikasi tanpa aturan sendiri';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return 'Aturan khusus untuk $app';
  }

  @override
  String get deliveryCustomRuleOn => 'Matikan untuk kembali ke default';

  @override
  String get deliveryCustomRuleOff =>
      'Mati: aturan default berlaku. Menyalakannya dimulai dari salinan default.';

  @override
  String get deliveryScopeTitle => 'Hanya koleksi yang dipilih';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return '$selected/$total koleksi: yang baru dirilis TIDAK sampai ke aplikasi ini';
  }

  @override
  String get deliveryScopeOff =>
      'Mati: setiap koleksi baru juga sampai ke aplikasi ini';

  @override
  String get deliveryScopeNone =>
      'Tidak ada yang dipilih: daftar kosong tidak disimpan, aturan kembali ke \"semua\".';

  @override
  String get deliveryRulesEnabled => 'Aturan aktif';

  @override
  String get deliveryRulesEnabledHint =>
      'Mati = kumpulan aturan ini tidak menyaring apa pun';

  @override
  String get deliveryServeUntagged => 'Sajikan gambar tanpa tag';

  @override
  String deliveryUntaggedCount(Object count) {
    return '$count gambar tidak punya metadata';
  }

  @override
  String get deliveryQuick => 'Cepat:';

  @override
  String deliveryOffCount(Object count) {
    return '$count mati';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · $count nilai';
  }

  @override
  String get deliveryUnsaved => 'Ada perubahan yang belum disimpan';

  @override
  String get deliveryInSync => 'Sama dengan server';

  @override
  String get deliverySavePublish => 'Simpan dan rilis';

  @override
  String get notesTab => 'Catatan';

  @override
  String get filterUnread => 'Belum dibaca';

  @override
  String get noNotices => 'Belum ada catatan';

  @override
  String get noUnreadNotices => 'Tidak ada catatan yang belum dibaca';

  @override
  String get markUnread => 'Tandai belum dibaca';

  @override
  String get deleteNoticeTitle => 'Hapus catatan?';

  @override
  String get deleteNoticeBody => 'Catatan ini akan dihapus permanen.';

  @override
  String get usersTitle => 'Pengguna';

  @override
  String get usersManage => 'Kelola pengguna';

  @override
  String get usersManageSubtitle =>
      'Tambah anggota, beri kunci baru, matikan kunci';

  @override
  String get agbAccountTitle => 'Akun server';

  @override
  String signedInAs(Object name) {
    return 'Masuk sebagai $name';
  }

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleMember => 'Anggota';

  @override
  String get usersAddMember => 'Tambah anggota';

  @override
  String get usersName => 'Nama';

  @override
  String get usersProjectsRoot => 'Folder proyek di server';

  @override
  String get usersProjectsRootHint =>
      'Aplikasi baru anggota ini dibuat di dalam folder ini';

  @override
  String get usersCreate => 'Buat';

  @override
  String get usersNameRequired => 'Masukkan nama';

  @override
  String usersKeyTitle(Object name) {
    return 'Kunci untuk $name';
  }

  @override
  String get usersKeyOnce =>
      'Kunci ini hanya ditampilkan sekali. Salin sekarang dan kirim secara pribadi.';

  @override
  String get usersCopyKey => 'Salin kunci';

  @override
  String get usersKeyCopied => 'Disalin';

  @override
  String get usersScanToPair =>
      'Di ponsel anggota: Setelan > Pindai QR untuk memasangkan.';

  @override
  String usersAppCount(int count) {
    return 'Aplikasi: $count';
  }

  @override
  String get usersInactive => 'Tidak aktif';

  @override
  String get usersDeactivate => 'Nonaktifkan';

  @override
  String usersDeactivateTitle(Object name) {
    return 'Nonaktifkan $name?';
  }

  @override
  String get usersDeactivateBody =>
      'Kuncinya langsung berhenti berfungsi. Aplikasinya tetap di server.';

  @override
  String get usersRotateKey => 'Kunci baru';

  @override
  String usersRotateTitle(Object name) {
    return 'Beri $name kunci baru?';
  }

  @override
  String get usersRotateBody => 'Kunci saat ini langsung berhenti berfungsi.';

  @override
  String get usersEmpty => 'Belum ada pengguna';

  @override
  String buildStartedBy(Object name) {
    return 'Dimulai oleh $name';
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
  String get storeNotOnStore => 'belum ada di toko';

  @override
  String get storeNotChecked => 'belum diperiksa';

  @override
  String get trackProduction => 'Produksi';

  @override
  String get trackLive => 'Tayang';

  @override
  String get trackApproved => 'Disetujui, siap dirilis';

  @override
  String get storeNotReleasedYet => 'Belum dirilis';

  @override
  String get trackReview => 'Sedang ditinjau';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => 'Sedang disiapkan';

  @override
  String get storeRefreshStatus => 'Segarkan status toko';

  @override
  String storeLastChecked(Object time) {
    return 'Terakhir diperiksa $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return 'Pemeriksaan terakhir gagal: $error';
  }

  @override
  String get storeShowDetails => 'Tampilkan detail toko';

  @override
  String get storeHideDetails => 'Sembunyikan detail toko';

  @override
  String get storeNoBuildAttached => 'tidak ada build terlampir';

  @override
  String storeActionFailed(Object error) {
    return 'Gagal: $error';
  }

  @override
  String get promoteToProduction => 'Naikkan ke produksi';

  @override
  String get promoteChooseSource => 'Jalur mana yang naik ke produksi?';

  @override
  String promoteBody(Object version, Object track) {
    return 'Versi $version dari $track naik ke produksi untuk semua pengguna. Tidak ada yang di-build ulang.';
  }

  @override
  String get promoteNoSource =>
      'Tidak ada jalur dengan rilis aktif untuk dinaikkan.';

  @override
  String get promoteConfirm => 'Naikkan';

  @override
  String promoteDone(Object version, Object track) {
    return 'Versi $version kini ada di $track.';
  }

  @override
  String get submitForReview => 'Kirim untuk ditinjau';

  @override
  String get submitReviewTitle => 'Kirim ke App Review?';

  @override
  String submitReviewBody(Object version) {
    return 'Versi $version dikirim ke Apple untuk ditinjau. Setelah disetujui, versi ini bisa tayang untuk semua pengguna App Store. Ini tidak bisa dibatalkan dari aplikasi ini.';
  }

  @override
  String get submitReviewConfirm => 'Ya, kirim';

  @override
  String submitReviewDone(Object version) {
    return 'Versi $version sudah dikirim untuk ditinjau.';
  }

  @override
  String get tryDemo => 'Coba demo';

  @override
  String get tryDemoSubtitle =>
      'Jelajahi setiap layar dengan data contoh. Tidak perlu server.';

  @override
  String get demoBanner => 'Demo: data contoh, tindakan hanya simulasi';

  @override
  String get exitDemo => 'Keluar dari demo';

  @override
  String get signInWithApple => 'Masuk dengan Apple';

  @override
  String get continueWithoutAccount => 'Lanjutkan tanpa akun';

  @override
  String get continueWithoutAccountHint =>
      'Semua berfungsi. Daftar servermu tersimpan di perangkat ini; kamu bisa masuk nanti di Setelan.';

  @override
  String get appleAccount => 'Akun Apple';

  @override
  String get appleAccountHint =>
      'Menyimpan daftar server di Apple ID-mu, agar perangkat baru menemukannya lagi.';

  @override
  String get deleteAccount => 'Hapus akun';

  @override
  String get deleteAccountTitle => 'Hapus akunmu?';

  @override
  String get deleteAccountBody =>
      'Daftar server tersimpan dihapus dari server kami dan Masuk dengan Apple dicabut untuk AGB. Server AGB dan proyekmu tidak tersentuh.';

  @override
  String get accountDeleted => 'Akun dihapus';

  @override
  String get storeNotAvailable => 'Toko tidak tersedia';

  @override
  String get storesTitle => 'Toko';

  @override
  String get storesHint =>
      'AGB hanya mem-build dan mengunggah untuk toko yang menyala. Mati = ditolak, siapa pun yang meminta.';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => 'Gagal memuat daftar aplikasi';

  @override
  String get savedServersUnavailable =>
      'Server tersimpanmu tidak bisa dibaca. Masukkan alamatnya sendiri atau coba lagi nanti.';

  @override
  String get uploadToBothStores => 'Unggah ke Google Play dan App Store';

  @override
  String get uploadToAppStore => 'Unggah ke TestFlight / App Store';

  @override
  String get deployToBothStoresBody =>
      'Aplikasi langsung dirilis ke produksi di Google Play dan App Store.';

  @override
  String get deployStatusUnreachable =>
      'Server tidak menjawab. Masih mencoba...';

  @override
  String get buildStarted => 'Build dimulai';

  @override
  String get serverResetDone => 'Server dimulai ulang';

  @override
  String get phaseQueued => 'Dalam antrean';

  @override
  String get phaseWaiting => 'Menunggu';

  @override
  String get phasePreparing => 'Menyiapkan';

  @override
  String get phaseBuilding => 'Mem-build';

  @override
  String get phaseUploading => 'Mengunggah';

  @override
  String get phaseFixing => 'Memperbaiki';

  @override
  String get appleAppId => 'ID aplikasi Apple';

  @override
  String get agentDefault => 'agen default';

  @override
  String get priorityUrgent => 'Mendesak';

  @override
  String get priorityHigh => 'Tinggi';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityLow => 'Rendah';

  @override
  String get levelError => 'Kesalahan';

  @override
  String get levelWarning => 'Peringatan';

  @override
  String get levelSuccess => 'Berhasil';

  @override
  String get levelInfo => 'Info';

  @override
  String get unknownApp => 'Aplikasi tidak dikenal';

  @override
  String get updateRepoNotFound => 'Folder proyek tidak ditemukan';

  @override
  String get updateAlreadyCurrent => 'Sudah versi terbaru';

  @override
  String get openAppStoreConnect => 'Buka App Store Connect';

  @override
  String get openGooglePlay => 'Buka Google Play';

  @override
  String get themeNavy => 'Biru navy';

  @override
  String get themeLight => 'Terang';

  @override
  String get themePink => 'Merah muda';
}
