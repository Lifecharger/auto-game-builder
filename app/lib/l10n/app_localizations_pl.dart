// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get about => 'Informacje';

  @override
  String get aboutApp => 'Aplikacja';

  @override
  String actionTriggered(Object action) {
    return 'Uruchomiono: $action';
  }

  @override
  String get add => 'Dodaj';

  @override
  String agentLabelWith(Object agent) {
    return 'Agent: $agent';
  }

  @override
  String get agentLocal => 'Lokalny';

  @override
  String get agentNone => 'Brak';

  @override
  String get agentRunsOnServer =>
      'Agent działa na serwerze i ma dostęp do projektu';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return 'Uruchomiono $agent dla \"$title\"';
  }

  @override
  String get aiAgent => 'Agent AI';

  @override
  String get aiAgentUpdated => 'Zaktualizowano agenta AI';

  @override
  String get aiResponse => 'Odpowiedź AI';

  @override
  String get allApps => 'Wszystkie aplikacje';

  @override
  String get allAppsCompletedOrPostponed =>
      'Wszystkie aplikacje są ukończone lub odłożone';

  @override
  String get allAppsHaveAutomations =>
      'Wszystkie aplikacje mają już automatyzacje';

  @override
  String get allAppsHint => 'Wszystkie aplikacje';

  @override
  String get allPendingBlocked =>
      'Wszystkie oczekujące elementy są zablokowane przez zależności';

  @override
  String get apiConnection => 'Połączenie z API';

  @override
  String get apiUrlSaved => 'Zapisano adres API';

  @override
  String get appCreated => 'Aplikacja utworzona!';

  @override
  String get appDetail => 'Szczegóły aplikacji';

  @override
  String get appFallback => 'Aplikacja';

  @override
  String get appNameHint => 'Nazwa aplikacji (np. My Game)';

  @override
  String get appStatusBuilding => 'kompilacja';

  @override
  String get appStatusDeploying => 'publikowanie';

  @override
  String get appStatusError => 'błąd';

  @override
  String get appStatusFixing => 'naprawa';

  @override
  String get appStatusIdle => 'bezczynna';

  @override
  String get appStatusPublished => 'opublikowana';

  @override
  String get appStatusQueued => 'w kolejce';

  @override
  String get appStatusUploading => 'wysyłanie';

  @override
  String get appStatusWorking => 'pracuje';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc =>
      'Aplikacja mobilna/desktopowa z publikacją w Google Play';

  @override
  String get appTypeGodotDesc =>
      'Projekt gry z platformami eksportu (Windows, Android, Web)';

  @override
  String get appTypePhaserDesc =>
      'Gra Phaser 3 + TypeScript, spakowana jako AAB na Androida przez Capacitor';

  @override
  String get appTypePythonDesc =>
      'Projekt Python z uruchamianiem skryptów i obsługą pip';

  @override
  String get appTypeWebDesc =>
      'Aplikacja webowa z publikacją na hostingu statycznym';

  @override
  String get apps => 'Aplikacje';

  @override
  String get archivedLabel => 'zarchiwizowane';

  @override
  String get artAndAssets => 'Grafika i zasoby';

  @override
  String get artBible => 'Biblia graficzna';

  @override
  String get artBibleCardSubtitle => 'Główny dokument stylu wizualnego';

  @override
  String get artBibleHint =>
      'Tożsamość, paleta (hex), typografia, zakazy, dane techniczne...';

  @override
  String get artBibleSaved => 'Zapisano biblię graficzną';

  @override
  String get artBibleShort => 'Biblia graficzna';

  @override
  String get artBibleSubtitle =>
      'Podstawa stylu wizualnego: paleta, typografia, zakazane style. Korzysta z niej każde zadanie dotyczące zasobów.';

  @override
  String get artBibleTaskCreated => 'Utworzono zadanie biblii graficznej';

  @override
  String artBibleTitle(Object app) {
    return 'Biblia graficzna - $app';
  }

  @override
  String get askAQuestionHint => 'Zadaj pytanie...';

  @override
  String get askAgent => 'Zapytaj agenta';

  @override
  String get askAnythingAboutYourApps =>
      'Zapytaj o cokolwiek o swoich aplikacjach';

  @override
  String get assetAudit => 'Przegląd zasobów';

  @override
  String get assetAuditSubtitle => 'Zepsute odwołania, sieroty, atrapy';

  @override
  String get assetAuditTaskCreated => 'Utworzono zadanie przeglądu zasobów';

  @override
  String get assetSpecTaskCreated => 'Utworzono zadanie specyfikacji zasobów';

  @override
  String get assetSpecs => 'Specyfikacje zasobów';

  @override
  String get assetSpecsSubtitle => 'Prompty dla zasobów z biblii';

  @override
  String get attachments => 'Załączniki';

  @override
  String attachmentsCount(Object count) {
    return 'Załączniki ($count)';
  }

  @override
  String get automationCreated => 'Utworzono automatyzację';

  @override
  String get automationStateStarted => 'uruchomiono';

  @override
  String get automationStateStopped => 'zatrzymano';

  @override
  String automationToggled(Object app, Object state) {
    return '$app: $state';
  }

  @override
  String get automationUpdated => 'Zaktualizowano automatyzację';

  @override
  String get back => 'Wstecz';

  @override
  String get backend => 'Backend';

  @override
  String get balanceCheck => 'Kontrola balansu';

  @override
  String get balanceCheckSubtitle => 'Ekonomia, postęp, nagrody';

  @override
  String get balanceCheckTaskCreated => 'Utworzono zadanie kontroli balansu';

  @override
  String batchRunError(Object error) {
    return 'Błąd podczas pracy seryjnej: $error';
  }

  @override
  String blockedByList(Object ids) {
    return 'zablokowane przez $ids';
  }

  @override
  String blockedByTask(Object id) {
    return 'Zablokowane przez #$id';
  }

  @override
  String blockedCountLabel(Object count) {
    return 'zablokowane: $count';
  }

  @override
  String blockerNotInList(Object id) {
    return 'Zadania #$id nie ma na bieżącej liście (zarchiwizowane lub usunięte)';
  }

  @override
  String get brainstormAndCreate => 'Wymyśl i utwórz';

  @override
  String get brainstormConceptHint =>
      'Pomysł na start (np. \"gra idle o mrówkach\", \"łamigłówka z grawitacją\")';

  @override
  String get brainstormCreated => 'Utworzono projekt z zadaniem burzy mózgów!';

  @override
  String get brainstormDesc =>
      'Tworzy nowy projekt z zadaniem burzy mózgów. Gdy zadanie ruszy, AI przygotuje pełny GDD i pierwsze zadania.';

  @override
  String get brainstormNameHint =>
      'Nazwa projektu (opcjonalnie, AI może zaproponować)';

  @override
  String get brainstormNewGame => 'Wymyśl nową grę';

  @override
  String get build => 'Kompilacja';

  @override
  String get buildAndDeploy => 'Skompiluj i opublikuj';

  @override
  String get buildCancelled => 'Anulowano kompilację';

  @override
  String get buildFailedLabel => 'kompilacja nieudana';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => 'Typ kompilacji';

  @override
  String get builds => 'Kompilacje';

  @override
  String builtCount(Object count) {
    return 'Skompilowane ($count)';
  }

  @override
  String get buyMeACoffee => 'Postaw mi kawę';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return 'Postaw mi kawę  $price';
  }

  @override
  String get cancel => 'Anuluj';

  @override
  String get cannotReachServer => 'Brak połączenia z serwerem';

  @override
  String cannotReachServerWith(Object error) {
    return 'Brak połączenia z serwerem: $error';
  }

  @override
  String get cannotSaveEmptyArtBible =>
      'Nie można zapisać pustej biblii graficznej';

  @override
  String get cannotSaveEmptyClaudeMd => 'Nie można zapisać pustego CLAUDE.md';

  @override
  String get cannotSaveEmptyDesignDoc =>
      'Nie można zapisać pustego dokumentu projektowego';

  @override
  String get catBugsCrashes => 'Błędy i awarie';

  @override
  String get catCodeStyle => 'Styl kodu';

  @override
  String get catDeadCode => 'Martwy kod';

  @override
  String get catErrorHandling => 'Obsługa błędów';

  @override
  String get catMemory => 'Pamięć';

  @override
  String get categoryAccessibility => 'Dostępność';

  @override
  String get categoryBug => 'Błąd';

  @override
  String get categoryFeatures => 'Funkcje';

  @override
  String get categoryMonetization => 'Monetyzacja';

  @override
  String get categoryOther => 'Inne';

  @override
  String get categoryGameRequest => 'Prośba o grę';

  @override
  String get filterGameRequests => 'Gry';

  @override
  String get gameRequestsEmpty => 'Nie ma jeszcze próśb o gry';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prośby',
      many: '$count próśb',
      few: '$count prośby',
      one: '1 prośba',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => 'Co napisali gracze';

  @override
  String get categoryPerformance => 'Wydajność';

  @override
  String get categorySecurity => 'Bezpieczeństwo';

  @override
  String get categorySuggestion => 'Sugestia';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return 'Znaki: $count';
  }

  @override
  String get chatHistory => 'Historia czatów';

  @override
  String get chatLogs => 'Zgłoszenia';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return 'Wiadomości: $count • $date';
  }

  @override
  String get checkBugsCrashes => 'Błędy i awarie';

  @override
  String get checkCodeStyle => 'Styl kodu';

  @override
  String get checkDeadCode => 'Martwy kod';

  @override
  String get checkErrorHandling => 'Obsługa błędów';

  @override
  String get checkMemoryLeaks => 'Wycieki pamięci';

  @override
  String get checkPerformanceIssues => 'Problemy z wydajnością';

  @override
  String get checkSecurityVulnerabilities => 'Luki w zabezpieczeniach';

  @override
  String get checksToRun => 'Kontrole do wykonania:';

  @override
  String get claudeMdHint => 'Zasady projektu, polecenia kompilacji, reguły...';

  @override
  String get claudeMdSaved => 'Zapisano CLAUDE.md';

  @override
  String get claudeMdSubtitle =>
      'Instrukcje projektu dla agentów AI pracujących nad tą aplikacją.';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => 'Wyczyść';

  @override
  String get clearFilters => 'Wyczyść filtry';

  @override
  String get clearMessages => 'Wyczyść wiadomości';

  @override
  String clearMessagesConfirm(Object count) {
    return 'Usunąć wszystkie wiadomości z tego czatu ($count)?';
  }

  @override
  String get close => 'Zamknij';

  @override
  String get codeCheck => 'Kontrola kodu';

  @override
  String get codeCheckBody =>
      'Powstanie zadanie, w którym agent AI przejrzy kod i zgłosi znalezione problemy.';

  @override
  String get codeCheckRequested => 'Zlecono kontrolę kodu';

  @override
  String get codeCheckResults => 'Wyniki kontroli kodu';

  @override
  String get codeReview => 'Przegląd kodu';

  @override
  String get codeReviewSubtitle => 'Błędy, awarie, jakość kodu';

  @override
  String get complete => 'Ukończ';

  @override
  String completedCount(Object count) {
    return 'Ukończone ($count)';
  }

  @override
  String get connectToYourServer => 'Połącz się ze swoim serwerem';

  @override
  String get connectYourPhone => 'Połącz telefon';

  @override
  String get connectedSuccessfully => 'Połączono';

  @override
  String connectedTo(Object server) {
    return 'Połączono z $server';
  }

  @override
  String get connecting => 'Łączenie...';

  @override
  String get connectionFailed => 'Połączenie nieudane';

  @override
  String get connectionSuccessful => 'Połączenie udane!';

  @override
  String get connectionTimedOut => 'Przekroczono czas połączenia';

  @override
  String get consistencyCheck => 'Kontrola spójności';

  @override
  String get consistencyCheckSubtitle =>
      'Rozbieżności między GDD, kodem i danymi';

  @override
  String get consistencyCheckTaskCreated =>
      'Utworzono zadanie kontroli spójności';

  @override
  String get console => 'Konsola';

  @override
  String get contentAudit => 'Przegląd treści';

  @override
  String get contentAuditSubtitle => 'Poziomy, postacie, przedmioty, teksty';

  @override
  String get contentAuditTaskCreated => 'Utworzono zadanie przeglądu treści';

  @override
  String get continueLabel => 'Kontynuuj';

  @override
  String get control => 'Sterowanie';

  @override
  String get copiedToClipboard => 'Skopiowano do schowka';

  @override
  String copiedToClipboardNamed(Object label) {
    return 'Skopiowano do schowka: $label';
  }

  @override
  String get copy => 'Kopiuj';

  @override
  String get copyAiResponse => 'Kopiuj odpowiedź AI';

  @override
  String get copyDescription => 'Kopiuj opis';

  @override
  String get copyTitle => 'Kopiuj tytuł';

  @override
  String get copyUrl => 'Kopiuj URL';

  @override
  String get couldNotDownloadPdf => 'Nie udało się pobrać pliku PDF';

  @override
  String get couldNotLoadBuildTargets =>
      'Nie udało się wczytać typów kompilacji';

  @override
  String get couldNotLoadDirectives => 'Nie udało się wczytać poleceń';

  @override
  String get couldNotOpenLink => 'Nie udało się otworzyć linku';

  @override
  String couldNotOpenPdf(Object error) {
    return 'Nie udało się otworzyć pliku PDF: $error';
  }

  @override
  String get couldNotOpenPicker => 'Nie udało się otworzyć okna wyboru.';

  @override
  String get create => 'Utwórz';

  @override
  String get createApp => 'Utwórz aplikację';

  @override
  String get createFirstApp => 'Utwórz pierwszą aplikację, aby zacząć';

  @override
  String get createIssue => 'Utwórz problem';

  @override
  String createdAgo(Object time) {
    return 'utworzono $time';
  }

  @override
  String get creating => 'Tworzenie...';

  @override
  String criticalCount(Object count) {
    return 'krytyczne: $count';
  }

  @override
  String get customAutomationPromptHint => 'Własny prompt automatyzacji...';

  @override
  String get customPrompt => 'Własny prompt';

  @override
  String get dashboard => 'Pulpit';

  @override
  String get delete => 'Usuń';

  @override
  String get deleteAutomation => 'Usuń automatyzację';

  @override
  String deleteAutomationConfirm(Object app) {
    return 'Usunąć automatyzację aplikacji $app?';
  }

  @override
  String get deleteChat => 'Usuń czat';

  @override
  String get deleteChatConfirm => 'Usunąć tę rozmowę?';

  @override
  String deleteConfirmTitled(Object title) {
    return 'Usunąć \"$title\"?\nTego nie można cofnąć.';
  }

  @override
  String get deleteFailed => 'Usuwanie nieudane';

  @override
  String get deleteReportBody =>
      'Zgłoszenie i jego zrzuty ekranu zostaną trwale usunięte.';

  @override
  String get deleteReportTitle => 'Usunąć zgłoszenie?';

  @override
  String get deleted => 'Usunięto';

  @override
  String get dependsOn => 'Zależy od';

  @override
  String get deploy => 'Opublikuj';

  @override
  String get deployToProduction => 'Opublikuj w produkcji';

  @override
  String get deployToProductionBody =>
      'Aplikacja zostanie skompilowana i opublikowana dla WSZYSTKICH użytkowników Google Play.\n\nNajpierw przetestuj ją w kanale internal/beta.';

  @override
  String get deployToProductionTitle => 'Opublikować w produkcji?';

  @override
  String get descriptionHint => 'Opis...';

  @override
  String get designDoc => 'Dok. projektowy';

  @override
  String get designDocHint => 'Opisz wizję, funkcje i cele aplikacji...';

  @override
  String get designDocSaved => 'Zapisano dokument projektowy';

  @override
  String get designDocShort => 'Dokument projektowy';

  @override
  String get designDocSubtitle =>
      'AI użyje tego jako kontekstu w całej pracy nad tą aplikacją.';

  @override
  String designDocTitle(Object app) {
    return 'Dokument projektowy - $app';
  }

  @override
  String get designDocument => 'Dokument projektowy';

  @override
  String get designReview => 'Przegląd projektu';

  @override
  String get designReviewSubtitle => 'Ocena GDD, mechanik i UX';

  @override
  String get designReviewTaskCreated => 'Utworzono zadanie przeglądu projektu';

  @override
  String get details => 'Szczegóły';

  @override
  String get detectingServer => 'Wykrywanie serwera...';

  @override
  String get developer => 'Deweloper';

  @override
  String get directServerUrlLan => 'Bezpośredni adres serwera (LAN)';

  @override
  String get directiveHistory => 'Historia poleceń';

  @override
  String get dismiss => 'Odrzuć';

  @override
  String get display => 'Wygląd';

  @override
  String get doIt => 'Zrób to';

  @override
  String get done => 'Gotowe';

  @override
  String doneOfTotal(Object done, Object total) {
    return 'Gotowe: $done / $total';
  }

  @override
  String durationLabelWith(Object seconds) {
    return 'Czas trwania: $seconds s';
  }

  @override
  String get edit => 'Edytuj';

  @override
  String editNamed(Object label) {
    return 'Edytuj: $label';
  }

  @override
  String editTitleNamed(Object app) {
    return 'Edycja: $app';
  }

  @override
  String get editWorkerUrl => 'Edytuj adres Workera';

  @override
  String get engine => 'Silnik';

  @override
  String engineChanged(Object previous, Object current) {
    return 'Zmieniono silnik: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return 'Potwierdzono silnik: $engine';
  }

  @override
  String get engineDetectionFailed => 'Nie udało się wykryć silnika';

  @override
  String get enhance => 'Ulepsz';

  @override
  String get enhanceConfirmBody =>
      'AI przepisze dokument. Tego nie można cofnąć.';

  @override
  String enhanceConfirmTitle(Object label) {
    return 'Ulepszyć: $label?';
  }

  @override
  String enhanceError(Object label, Object error) {
    return '$label: błąd ulepszania: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return '$label: rozpoczęto ulepszanie na serwerze...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return '$label: ulepszono';
  }

  @override
  String get enhancementFailed => 'Ulepszanie nieudane';

  @override
  String get enterConceptOrName => 'Wpisz pomysł lub nazwę projektu';

  @override
  String get enterServerUrlDesc =>
      'Wpisz adres swojego serwera Auto Game Builder';

  @override
  String get enterUrlInPhoneApp =>
      'Wpisz ten adres w aplikacji na telefonie, aby łączyć się zdalnie';

  @override
  String get enterValidUrl =>
      'Wpisz poprawny adres URL (np. http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc =>
      'Wpisz adres swojego Workera, aby łączyć się zdalnie';

  @override
  String errorWithMessage(Object error) {
    return 'Błąd: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return 'Co $minutes min';
  }

  @override
  String exitLabelWith(Object code) {
    return 'Kod wyjścia: $code';
  }

  @override
  String get expandFoldersOrCreate =>
      'Rozwiń foldery poniżej lub utwórz nową aplikację';

  @override
  String get failed => 'Nieudane';

  @override
  String failedCountLabel(Object count) {
    return 'nieudane: $count';
  }

  @override
  String get failedToBrainstorm => 'Burza mózgów nieudana';

  @override
  String get failedToCreateApp => 'Nie udało się utworzyć aplikacji';

  @override
  String get failedToCreateItem => 'Nie udało się utworzyć elementu';

  @override
  String get failedToCreateTestTask =>
      'Nie udało się utworzyć zadania testowego';

  @override
  String get failedToDelete => 'Nie udało się usunąć';

  @override
  String get failedToLoadApp => 'Nie udało się wczytać aplikacji';

  @override
  String get failedToLoadAutomations => 'Nie udało się wczytać automatyzacji';

  @override
  String get failedToLoadLogs => 'Nie udało się wczytać logów';

  @override
  String get failedToLoadTasks => 'Nie udało się wczytać zadań';

  @override
  String failedToLoadWithError(Object error) {
    return 'Nie udało się wczytać: $error';
  }

  @override
  String get failedToRefreshApp => 'Nie udało się odświeżyć aplikacji';

  @override
  String get failedToRequestCodeCheck => 'Nie udało się zlecić kontroli kodu';

  @override
  String get failedToRequestIdeas => 'Nie udało się poprosić o pomysły';

  @override
  String get failedToReset => 'Ponowne uruchomienie nieudane';

  @override
  String get failedToRunTask => 'Nie udało się uruchomić zadania';

  @override
  String failedToSave(Object error) {
    return 'Nie udało się zapisać: $error';
  }

  @override
  String get failedToStartReupload =>
      'Nie udało się rozpocząć ponownego wysyłania';

  @override
  String failedToStartServer(Object error) {
    return 'Nie udało się uruchomić serwera: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return 'Nie udało się uruchomić: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return 'Nie udało się uruchomić: $action';
  }

  @override
  String get failedToTriggerRun => 'Nie udało się rozpocząć pracy';

  @override
  String get failedToUpdate => 'Aktualizacja nieudana';

  @override
  String get failedToUpdateAiAgent => 'Nie udało się zaktualizować agenta AI';

  @override
  String get failedToUpdateMcp => 'Nie udało się zaktualizować MCP';

  @override
  String get favoritesOnly => 'Tylko ulubione';

  @override
  String get feedback => 'Opinie';

  @override
  String fileTooLarge(Object max, Object files) {
    return 'Za duże (maks. $max MB): $files';
  }

  @override
  String get filterAll => 'Wszystkie';

  @override
  String get filterClosed => 'Zamknięte';

  @override
  String get filterOpen => 'Otwarte';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wyniku',
      many: '$count wyników',
      few: '$count wyniki',
      one: '1 wynik',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return 'gotowe $time';
  }

  @override
  String finishedFailedAgo(Object time) {
    return 'nieudane $time';
  }

  @override
  String forceRefreshFailed(Object error) {
    return 'Pełne odświeżenie nieudane: $error';
  }

  @override
  String get forceRefreshTooltip =>
      'Odśwież wszystko z serwera (czyści lokalną pamięć)';

  @override
  String get fullAutoMode => 'Tryb w pełni automatyczny';

  @override
  String get fullAutoModeOn =>
      'AI czyta zadania, naprawia, tworzy nowe pomysły i powtarza';

  @override
  String get generate => 'Generuj';

  @override
  String get generateIdeas => 'Generuj pomysły';

  @override
  String get generateIdeasHint => 'np. \"Pomysły na lepszy interfejs\"';

  @override
  String get genre => 'Gatunek';

  @override
  String get genreAction => 'Akcja';

  @override
  String get genreAny => 'Dowolny';

  @override
  String get genreArcade => 'Zręcznościowa';

  @override
  String get genreCardGame => 'Karciana';

  @override
  String get genreIdleClicker => 'Idle/Clicker';

  @override
  String get genrePuzzle => 'Logiczna';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => 'Symulacja';

  @override
  String get genreStrategy => 'Strategia';

  @override
  String get genreTowerDefense => 'Tower defense';

  @override
  String get getStarted => 'Zaczynamy';

  @override
  String get googleAccount => 'Konto Google';

  @override
  String get hide => 'Ukryj';

  @override
  String highCount(Object count) {
    return 'wysokie: $count';
  }

  @override
  String get ideaGenerationRequested => 'Zlecono generowanie pomysłów';

  @override
  String get installed => 'zainstalowana';

  @override
  String get intervalMinLabel => 'Odstęp (min): ';

  @override
  String get invalidQrData => 'Nieprawidłowe dane kodu QR';

  @override
  String get issueCreated => 'Utworzono problem';

  @override
  String get issueTitleHint => 'Tytuł problemu';

  @override
  String get issues => 'Problemy';

  @override
  String get itemCreated => 'Utworzono element';

  @override
  String get justNow => 'Przed chwilą';

  @override
  String get language => 'Język';

  @override
  String get later => 'Później';

  @override
  String get links => 'Linki';

  @override
  String get loginTagline => 'Zarządzaj projektami gier z dowolnego miejsca';

  @override
  String get logs => 'Logi';

  @override
  String get maintenanceOnly => 'Tylko utrzymanie';

  @override
  String get markAsCompleted => 'Oznacz jako ukończone';

  @override
  String get markComplete => 'Oznacz jako ukończone';

  @override
  String markCompleteConfirm(Object title) {
    return 'Oznaczyć \"$title\" jako ukończone?';
  }

  @override
  String get markedAsCompleted => 'Oznaczono jako ukończone';

  @override
  String maxMinutes(Object minutes) {
    return 'Maks. $minutes min';
  }

  @override
  String get maxSessionMinLabel => 'Maks. sesja (min): ';

  @override
  String get mcpConfiguredPerApp =>
      'Serwery MCP ustawia się dla każdej aplikacji na stronie szczegółów.';

  @override
  String get mcpServers => 'Serwery MCP';

  @override
  String mcpServersActive(Object count) {
    return 'Serwery MCP (aktywne: $count)';
  }

  @override
  String get mcpServersDesc =>
      'Serwery narzędzi dostępne dla wszystkich prac AI w tej aplikacji';

  @override
  String mediumCount(Object count) {
    return 'średnie: $count';
  }

  @override
  String get moveBackToActive => 'Przenieś do aktywnych';

  @override
  String get moveToCompletedFolder => 'Przenieś do folderu ukończonych';

  @override
  String get nameIsRequired => 'Nazwa jest wymagana';

  @override
  String get needHelpSettingUp => 'Potrzebujesz pomocy z konfiguracją?';

  @override
  String get newApp => 'Nowa aplikacja';

  @override
  String get newAutomation => 'Nowa automatyzacja';

  @override
  String get newChat => 'Nowy czat';

  @override
  String get newItem => 'Nowy element';

  @override
  String get newPrompt => 'Nowy prompt';

  @override
  String newReportsCount(Object count) {
    return 'Nowe zgłoszenia: $count';
  }

  @override
  String get nextRunIn => 'Następna praca za';

  @override
  String get noApiKeyFound =>
      'Nie znaleziono klucza API: uruchom serwer ponownie, aby go utworzyć';

  @override
  String get noAppsMatch => 'Brak pasujących aplikacji';

  @override
  String get noAppsYet => 'Nie ma jeszcze aplikacji';

  @override
  String get noArtBibleYet =>
      'Nie ma jeszcze biblii graficznej. Dotknij Dodaj, aby określić styl: paletę, typografię, zakazy.';

  @override
  String get noAutomationsMatchFilters => 'Brak automatyzacji dla tych filtrów';

  @override
  String get noAutomationsYet => 'Nie ma jeszcze automatyzacji';

  @override
  String noBuildTargetsFor(Object type) {
    return 'Brak typów kompilacji dla projektów $type.';
  }

  @override
  String get noBuildsYet => 'Nie ma jeszcze kompilacji';

  @override
  String get noChatsYet => 'Nie ma jeszcze czatów';

  @override
  String get noClaudeMdYet =>
      'Nie ma jeszcze CLAUDE.md. Dotknij Dodaj, aby napisać instrukcje projektu dla AI.';

  @override
  String get noDesignDocYet =>
      'Nie ma jeszcze dokumentu projektowego. Dotknij Dodaj, aby opisać wizję aplikacji.';

  @override
  String get noDirectivesYet => 'Nie wysłano jeszcze poleceń.';

  @override
  String get noFavoritePrompts => 'Nie ma jeszcze ulubionych promptów';

  @override
  String get noItemsFound => 'Nie znaleziono elementów';

  @override
  String get noLogsFound => 'Nie znaleziono logów';

  @override
  String get noNewReports => 'Brak nowych zgłoszeń';

  @override
  String get noOpenReports => 'Brak otwartych zgłoszeń';

  @override
  String get noOpenTasksToDependOn =>
      'Brak otwartych zadań, od których można zależeć';

  @override
  String get noPendingItems => 'Brak oczekujących elementów';

  @override
  String get noPromptHistory =>
      'Nie ma jeszcze historii promptów.\nGeneruj pomysły, aby ją zbudować.';

  @override
  String get noReportsHere => 'Brak zgłoszeń';

  @override
  String get noWorkerUrlDetected =>
      'Nie znaleziono adresu Workera w settings.json.\nSkonfiguruj Cloudflare Worker, aby łączyć się zdalnie.';

  @override
  String get notAvailableShort => 'n/d';

  @override
  String get notConfigured => 'Nie skonfigurowano';

  @override
  String get notConnected => 'Brak połączenia';

  @override
  String get notInstalled => 'niezainstalowana';

  @override
  String get notPaired => 'Nie sparowano';

  @override
  String get notSet => '(nie ustawiono)';

  @override
  String get notYetUploaded => 'jeszcze nie wysłano';

  @override
  String get onHold => 'Wstrzymane';

  @override
  String get oneShotRunEndsIn => 'Jednorazowa praca kończy się za';

  @override
  String oneTimeRunTriggered(Object app) {
    return '$app: uruchomiono jednorazową pracę';
  }

  @override
  String openCountLabel(Object count) {
    return 'otwarte: $count';
  }

  @override
  String get openPdf => 'Otwórz PDF';

  @override
  String get openingPdf => 'Otwieranie PDF…';

  @override
  String get orSeparator => 'LUB';

  @override
  String get output => 'Wynik';

  @override
  String get packageName => 'Nazwa pakietu';

  @override
  String get paired => 'Sparowano';

  @override
  String get pairedSuccessfully => 'Parowanie udane!';

  @override
  String get perfProfileTaskCreated => 'Utworzono zadanie analizy wydajności';

  @override
  String get performanceProfile => 'Analiza wydajności';

  @override
  String get performanceProfileSubtitle =>
      'Spadki klatek, pamięć, czas wczytywania';

  @override
  String get photo => 'Zdjęcie';

  @override
  String get postpone => 'Odłóż';

  @override
  String postponedCount(Object count) {
    return 'Odłożone ($count)';
  }

  @override
  String get pressBackAgainToExit => 'Naciśnij wstecz jeszcze raz, aby wyjść';

  @override
  String get previousChat => 'Poprzedni czat';

  @override
  String get priority => 'Priorytet';

  @override
  String processingTasks(Object done, Object total) {
    return 'Przetwarzanie zadań: $done z $total...';
  }

  @override
  String get projectPath => 'Ścieżka projektu';

  @override
  String get promptHistory => 'Historia promptów';

  @override
  String get promptHistoryTooltip => 'Historia promptów';

  @override
  String get publish => 'Opublikuj';

  @override
  String get pullAndRebuild => 'Pobierz i skompiluj';

  @override
  String get pullFailed => 'Pobieranie nieudane';

  @override
  String get pullNow => 'Pobierz teraz';

  @override
  String get pullOnly => 'Tylko pobierz';

  @override
  String purchaseFailed(Object error) {
    return 'Zakup nieudany: $error';
  }

  @override
  String get putOnHoldForLater => 'Zostaw na później';

  @override
  String get pythonSectionDesc =>
      'Uruchamiaj skrypty i zarządzaj projektem Python przez serwer.';

  @override
  String get quickIssue => 'Szybki problem';

  @override
  String get rePairWithQr => 'Sparuj ponownie kodem QR';

  @override
  String get rebuild => 'Skompiluj ponownie';

  @override
  String get rebuildBody => 'Rozpocząć nową kompilację od zera?';

  @override
  String get rebuildTitle => 'Skompilować ponownie?';

  @override
  String get recentBuilds => 'Ostatnie kompilacje';

  @override
  String get refresh => 'Odśwież';

  @override
  String refreshFailedShowingCached(Object message) {
    return 'Odświeżanie nieudane: widzisz ostatnio zsynchronizowane dane. $message';
  }

  @override
  String get refreshedFromServer => 'Odświeżono z serwera';

  @override
  String get reload => 'Wczytaj ponownie';

  @override
  String get reopen => 'Otwórz ponownie';

  @override
  String get reportBugOrSuggestion => 'Zgłoś błąd / sugestię';

  @override
  String get reportBugSubtitle => 'Napisz, co poprawić lub dodać';

  @override
  String get shareUsageStats => 'Udostępniaj anonimowe statystyki użycia';

  @override
  String get shareUsageStatsDesc =>
      'Anonimowe liczby sesji i otwieranych ekranów. Bez nazw projektów, treści zadań i ścieżek.';

  @override
  String get reportConsent =>
      'Zgadzam się wysłać to zgłoszenie z informacjami o urządzeniu (model, system i wersja aplikacji) do dewelopera, aby pomóc w naprawie problemów.';

  @override
  String get reportHint => 'Co się stało albo co warto dodać?';

  @override
  String get reportSentThanks => 'Dziękujemy! Zgłoszenie zostało wysłane.';

  @override
  String get reset => 'Uruchom ponownie';

  @override
  String get resetServer => 'Uruchom serwer ponownie';

  @override
  String get resetServerBody =>
      'Serwer backendu zostanie uruchomiony ponownie.';

  @override
  String resetServerRunningNote(Object count) {
    return 'Działające automatyzacje ($count) zostaną najpierw zatrzymane, żeby same nie wystartowały.';
  }

  @override
  String get resumeActiveDevelopment => 'Wróć do aktywnego rozwoju';

  @override
  String get retry => 'Ponów';

  @override
  String get retryUpload => 'Ponów wysyłanie';

  @override
  String get reuploadStarted => 'Rozpoczęto ponowne wysyłanie';

  @override
  String get run => 'Uruchom';

  @override
  String get runAgainBody =>
      'Jednorazowa praca już trwa, ale AI mogło skończyć wcześniej. Uruchomić kolejną?';

  @override
  String get runAgainTitle => 'Uruchomić ponownie?';

  @override
  String get runAnyway => 'Uruchom mimo to';

  @override
  String get runCheck => 'Uruchom kontrolę';

  @override
  String get runOnce => 'Uruchom raz';

  @override
  String get runOnceInProgress => 'Uruchom raz (w toku)';

  @override
  String get running => 'Działa';

  @override
  String get save => 'Zapisz';

  @override
  String get saveChanges => 'Zapisz zmiany';

  @override
  String get saveEmptyGddBody =>
      'Obecny dokument projektowy zostanie wymazany.';

  @override
  String get saveEmptyGddTitle => 'Zapisać pusty GDD?';

  @override
  String get saving => 'Zapisywanie...';

  @override
  String scanError(Object error) {
    return 'Błąd skanowania: $error';
  }

  @override
  String get scanForProjects => 'Szukaj projektów';

  @override
  String get scanPairingQrTitle => 'Zeskanuj kod QR parowania';

  @override
  String get scanQrToPair => 'Zeskanuj kod QR, aby sparować';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return 'Sprawdzone foldery: $found, zaimportowane: $imported, pominięte: $skipped';
  }

  @override
  String get scanThisQr => 'Zeskanuj ten kod QR telefonem';

  @override
  String get scanToInstall => 'Zeskanuj, aby zainstalować na telefonie';

  @override
  String get scopeCheck => 'Kontrola zakresu';

  @override
  String get scopeCheckSubtitle => 'Lista cięć i ocena realności';

  @override
  String get scopeCheckTaskCreated => 'Utworzono zadanie kontroli zakresu';

  @override
  String get screenshotsOptional => 'Zrzuty ekranu (opcjonalnie)';

  @override
  String get screenshotsTooLarge =>
      'Zrzuty ekranu są duże: może trzeba będzie usunąć jeden.';

  @override
  String get searchAppsHint => 'Szukaj aplikacji...';

  @override
  String searchFilterChip(Object query) {
    return 'Szukano: \"$query\"';
  }

  @override
  String get searchHint => 'Szukaj...';

  @override
  String get sectionAiAgents => 'Agenci AI';

  @override
  String get sectionGameEngines => 'Silniki gier';

  @override
  String get sectionPaths => 'Ścieżki';

  @override
  String get sectionServices => 'Usługi';

  @override
  String get sectionSystemTools => 'Narzędzia systemowe';

  @override
  String get selectAnApp => 'Wybierz aplikację';

  @override
  String get selectAnAppFirst => 'Najpierw wybierz aplikację';

  @override
  String get selectApp => 'Wybierz aplikację';

  @override
  String get selectAppForContext =>
      'Wybierz aplikację jako kontekst lub pytaj ogólnie';

  @override
  String get selectAppToViewItems => 'Wybierz aplikację, aby zobaczyć elementy';

  @override
  String get selectCategoriesOrPrompt =>
      'Wybierz kategorie lub wpisz własny prompt.';

  @override
  String get sendReport => 'Wyślij zgłoszenie';

  @override
  String get sending => 'Wysyłanie…';

  @override
  String get server => 'Serwer';

  @override
  String get serverConfiguration => 'Konfiguracja serwera';

  @override
  String get serverConnection => 'Połączenie z serwerem';

  @override
  String serverReturnedStatus(Object status) {
    return 'Serwer zwrócił status $status';
  }

  @override
  String get serverStarted => 'Serwer uruchomiony!';

  @override
  String get serverStartedHealthFailed =>
      'Serwer uruchomiony, ale kontrola działania nie powiodła się';

  @override
  String get serverStopped => 'Serwer zatrzymany';

  @override
  String get serverUnreachable => 'Serwer nieosiągalny';

  @override
  String get serverUrl => 'Adres serwera';

  @override
  String get sessionEndsIn => 'Sesja kończy się za';

  @override
  String get sessionRefreshed => 'Sesja odświeżona: zachowano ostatni kontekst';

  @override
  String get settings => 'Ustawienia';

  @override
  String get settingsJsonNotFound => 'Nie znaleziono settings.json';

  @override
  String get settingsJsonRestartNote =>
      'settings.json: po zmianach uruchom serwer ponownie';

  @override
  String get settingsSavedRestart =>
      'Zapisano ustawienia: uruchom serwer ponownie, aby je zastosować';

  @override
  String get setupInstructions => 'Instrukcja konfiguracji';

  @override
  String get setupServerFirst => 'Najpierw skonfiguruj serwer na komputerze';

  @override
  String get setupStepCloneRepo => 'Sklonuj repozytorium:';

  @override
  String get setupStepEnterUrl =>
      'Wpisz adres pokazany w terminalu (np. http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => 'Zainstaluj zależności:';

  @override
  String get setupStepInstallPython => 'Zainstaluj Python 3.10+ na komputerze';

  @override
  String get setupStepRunWizard => 'Uruchom kreator konfiguracji:';

  @override
  String get setupStepStartServer => 'Uruchom serwer:';

  @override
  String get show => 'Pokaż';

  @override
  String get showAll => 'Pokaż wszystko';

  @override
  String get showAppIcons => 'Pokazuj ikony aplikacji';

  @override
  String get showAppIconsDesc =>
      'Pokazuje na pulpicie prawdziwe ikony aplikacji zamiast ogólnych';

  @override
  String get showPairingQr => 'Pokaż kod QR parowania';

  @override
  String get signInCancelled => 'Anulowano logowanie';

  @override
  String signInFailed(Object error) {
    return 'Logowanie nieudane: $error';
  }

  @override
  String get signInWithGoogle => 'Zaloguj się przez Google';

  @override
  String get signOut => 'Wyloguj się';

  @override
  String get signingIn => 'Logowanie...';

  @override
  String get start => 'Uruchom';

  @override
  String get startBuildFromCardAbove =>
      'Rozpocznij kompilację na karcie powyżej';

  @override
  String get startServer => 'Uruchom serwer';

  @override
  String get startServerNotFound => 'Nie znaleziono start_server.py';

  @override
  String get status => 'Status';

  @override
  String get statusActive => 'Aktywne';

  @override
  String get statusBuilt => 'Skompilowane';

  @override
  String get statusBuiltLower => 'Skompilowane';

  @override
  String get statusCompleted => 'Ukończone';

  @override
  String get statusDivided => 'Podzielone';

  @override
  String get statusDone => 'Gotowe';

  @override
  String get statusFailedLower => 'Nieudane';

  @override
  String statusFilterChip(Object value) {
    return 'Status: $value';
  }

  @override
  String get statusInProgress => 'W toku';

  @override
  String get statusPending => 'Oczekujące';

  @override
  String get statusPendingLower => 'Oczekujące';

  @override
  String get statusPostponed => 'Odłożone';

  @override
  String get stop => 'Zatrzymaj';

  @override
  String get stopServer => 'Zatrzymaj serwer';

  @override
  String get stoppedLabel => 'Zatrzymano';

  @override
  String stuckSuffix(Object time) {
    return '$time ZAWIESZONE';
  }

  @override
  String get studioReviews => 'Przeglądy studia';

  @override
  String get submit => 'Wyślij';

  @override
  String get submitting => 'Wysyłanie...';

  @override
  String get suggestApiBackend => 'API i backend';

  @override
  String get suggestFeatureIntegration => 'Integracja funkcji';

  @override
  String get suggestFixFailures => 'Napraw błędy';

  @override
  String get suggestGddAligned => 'Zgodnie z GDD';

  @override
  String get suggestImproveCodebase => 'Ulepsz kod';

  @override
  String get suggestNextMilestone => 'Następny etap';

  @override
  String get suggestPerformanceBoost => 'Lepsza wydajność';

  @override
  String get suggestRevenueIdeas => 'Pomysły na przychody';

  @override
  String get suggestSecurityHardening => 'Wzmocnienie zabezpieczeń';

  @override
  String get suggestTaskPrioritization => 'Priorytety zadań';

  @override
  String get suggestTestingQa => 'Testy i jakość';

  @override
  String get suggestUserEngagement => 'Zaangażowanie użytkowników';

  @override
  String get suggestUxPolish => 'Dopracowanie UX';

  @override
  String get suggestedForYou => 'Propozycje dla ciebie';

  @override
  String get summary => 'Podsumowanie';

  @override
  String get supportDevelopment => 'Wesprzyj rozwój';

  @override
  String get supportDevelopmentDesc =>
      'Podoba ci się aplikacja? Możesz wesprzeć jej rozwój!';

  @override
  String get syncFailed => 'Synchronizacja nieudana';

  @override
  String syncedAgo(Object time) {
    return 'Zsynchronizowano $time';
  }

  @override
  String get tapPlusToCreateAutomation =>
      'Dotknij +, aby utworzyć pierwszą automatyzację';

  @override
  String get tapPlusToStartConversation => 'Dotknij +, aby rozpocząć rozmowę';

  @override
  String get tapToAddLongPressToEdit =>
      'Dotknij, aby dodać; przytrzymaj, aby edytować';

  @override
  String get tapToOpenLongPressToEdit =>
      'Dotknij, aby otworzyć; przytrzymaj, aby edytować';

  @override
  String get tapToRedetectEngine =>
      'Dotknij, aby ponownie wykryć silnik z dysku';

  @override
  String taskLabelWith(Object task) {
    return 'Zadanie: $task';
  }

  @override
  String get taskOverview => 'Przegląd zadań';

  @override
  String get taskResetToPending => 'Zadanie wróciło do oczekujących';

  @override
  String get tasks => 'Zadania';

  @override
  String get techDebtScan => 'Szukanie długu technicznego';

  @override
  String get techDebtScanSubtitle => 'Zbyt duże skrypty, duplikaty, TODO';

  @override
  String get techDebtTaskCreated => 'Utworzono zadanie długu technicznego';

  @override
  String get tellUsMore => 'Napisz więcej';

  @override
  String get test => 'Testuj';

  @override
  String get testConnection => 'Sprawdź połączenie';

  @override
  String get testTaskCreated => 'Utworzono zadanie testowe';

  @override
  String get testing => 'Sprawdzanie...';

  @override
  String get theme => 'Motyw';

  @override
  String get thinking => 'Myślę...';

  @override
  String timeDaysAgo(Object days) {
    return '$days dn. temu';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours godz. temu';
  }

  @override
  String get timeJustNow => 'przed chwilą';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes min temu';
  }

  @override
  String timeMonthsAgo(Object months) {
    return '$months mies. temu';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return '$seconds s temu';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return '$weeks tyg. temu';
  }

  @override
  String get titleHint => 'Tytuł';

  @override
  String get titleIsRequired => 'Tytuł jest wymagany';

  @override
  String get trackAlpha => 'Alpha';

  @override
  String get trackBeta => 'Beta';

  @override
  String get trackInternal => 'Wewnętrzny';

  @override
  String get trackProd => 'Prod.';

  @override
  String triggeredOfItems(Object done, Object total) {
    return 'Uruchomiono $done z $total elementów';
  }

  @override
  String get tryChangingFilters =>
      'Spróbuj zmienić filtr kategorii lub statusu';

  @override
  String get type => 'Typ';

  @override
  String get typeBug => 'Błąd';

  @override
  String get typeFeature => 'Funkcja';

  @override
  String typeFilterChip(Object value) {
    return 'Typ: $value';
  }

  @override
  String get typeFix => 'Poprawka';

  @override
  String get typeIdea => 'Pomysł';

  @override
  String get typeIssue => 'Problem';

  @override
  String get updateAvailable => 'Dostępna aktualizacja';

  @override
  String get updateAvailableBody =>
      'Na GitHubie jest nowa wersja.\nPobierz najnowszy kod i skompiluj ponownie, aby zaktualizować.';

  @override
  String get updateFailed => 'Aktualizacja nieudana';

  @override
  String updatedAgo(Object time) {
    return 'zaktualizowano $time';
  }

  @override
  String updatedNamed(Object label) {
    return 'Zaktualizowano: $label';
  }

  @override
  String get uploadToGooglePlay => 'Wyślij do Google Play';

  @override
  String urgentCountLabel(Object count) {
    return 'pilne: $count';
  }

  @override
  String get urgentLabel => 'pilne';

  @override
  String get userFallback => 'Użytkownik';

  @override
  String get version => 'Wersja';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => 'Zobacz nieudane zadania';

  @override
  String get viewIssues => 'Zobacz problemy';

  @override
  String get viewOnGitHub => 'Zobacz na GitHubie';

  @override
  String get warningPublishesToAll =>
      'Uwaga: to publikuje dla wszystkich użytkowników!';

  @override
  String get webDeploy => 'Publikacja web';

  @override
  String get webDeploySectionDesc =>
      'Skompiluj i opublikuj aplikację webową przez serwer.';

  @override
  String get website => 'Strona WWW';

  @override
  String get whatIsThis => 'Co to jest?';

  @override
  String get workOnAll => 'Pracuj nad wszystkim';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n(Zablokowane elementy zostaną pominięte: $count.)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return 'Uruchomić AI dla wszystkich oczekujących elementów ($count)?\nZostaną przetworzone po kolei.';
  }

  @override
  String get workOnAllPending => 'Pracuj nad wszystkimi oczekującymi';

  @override
  String get workOnThis => 'Pracuj nad tym';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return 'Uruchomić $agent dla:\n\"$title\"';
  }

  @override
  String get workerUrl => 'Adres Workera';

  @override
  String get workerUrlAutoDetected =>
      'Wykryto w settings.json (tylko do odczytu)';

  @override
  String get workerUrlCopied => 'Skopiowano adres Workera';

  @override
  String get workerUrlHelp =>
      'Ten adres znajdziesz w aplikacji na komputer lub u administratora serwera';

  @override
  String get workerUrlSaved => 'Zapisano adres Workera';

  @override
  String get workerUrlSetHint =>
      'Ustaw cloudflare.worker_url w server/config/settings.json';

  @override
  String get youreAllSet => 'Wszystko gotowe!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet =>
      'Nie ma jeszcze AGENTS.md. Dotknij Dodaj, aby napisać instrukcje projektu dla AI.';

  @override
  String get cannotSaveEmptyAgentsMd => 'Nie można zapisać pustego AGENTS.md';

  @override
  String get agentsMdSaved => 'Zapisano AGENTS.md';

  @override
  String get reportEmailLabel => 'E-mail (opcjonalnie)';

  @override
  String get reportEmailHint => 'twój e-mail, jeśli chcesz odpowiedzi';

  @override
  String get reportEmailNote =>
      'Służy tylko do odpowiedzi na to zgłoszenie. Zostaw puste, aby zachować anonimowość.';

  @override
  String get reportEmailInvalid => 'To nie wygląda na adres e-mail.';

  @override
  String get reportReply => 'Odpowiedz';

  @override
  String reportReplySubject(String app) {
    return 'Twoje zgłoszenie dotyczące $app';
  }

  @override
  String get navDelivery => 'Dostarczanie';

  @override
  String get navBuckets => 'Zasobniki';

  @override
  String get deliveryModeTooltip => 'Tryb dostarczania';

  @override
  String get apiKeyRefusedBanner =>
      'Klucz API odrzucony: dotknij, aby poprawić w Ustawieniach';

  @override
  String get errOffline =>
      'Brak połączenia z serwerem: sprawdź swoje połączenie';

  @override
  String get errTimeout => 'Serwer odpowiadał zbyt długo: spróbuj ponownie';

  @override
  String errGatewayTimeout(int status) {
    return 'Serwer nie odpowiedział na czas (limit czasu bramy $status)';
  }

  @override
  String errGateway(int status) {
    return 'Serwer jest nieosiągalny za bramą (błąd $status): sprawdź, czy działa';
  }

  @override
  String errServer(int status) {
    return 'Błąd serwera ($status): spróbuj później';
  }

  @override
  String errUnauthorized(int status) {
    return 'Brak uprawnień ($status): sprawdź klucz API w Ustawieniach';
  }

  @override
  String errNotFound(int status) {
    return 'Nie znaleziono na serwerze ($status)';
  }

  @override
  String errRateLimited(int status) {
    return 'Zbyt wiele zapytań ($status): odczekaj chwilę i spróbuj ponownie';
  }

  @override
  String errTooLarge(int status) {
    return 'Za duże dla serwera ($status)';
  }

  @override
  String errRejected(int status) {
    return 'Serwer odrzucił zapytanie ($status)';
  }

  @override
  String get errBadResponse =>
      'Serwer wysłał odpowiedź, której aplikacja nie może odczytać';

  @override
  String get errUnknown => 'Zapytanie nieudane: spróbuj ponownie';

  @override
  String bucketsCounting(String bucket) {
    return 'Liczenie: $bucket...';
  }

  @override
  String get bucketsTakedownTitle => 'Wycofanie (nowy + stary)';

  @override
  String get bucketsDeleteForeverTitle => 'Usuń trwale';

  @override
  String bucketsDeleteWarning(int count) {
    return 'Obiekty do usunięcia: $count. TEGO NIE MOŻNA COFNĄĆ.';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return 'Klucze bez odpowiednika w starym bliźniaku: $count. Zostaną usunięte tylko z tego zasobnika.';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return 'Wpisz nazwę zasobnika, aby potwierdzić: $bucket';
  }

  @override
  String get bucketsTakedown => 'Wycofanie';

  @override
  String bucketsDeleted(int count) {
    return 'Usunięte obiekty: $count';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return 'Usunięte obiekty: $count, w tym ze starego bliźniaka: $twin';
  }

  @override
  String bucketsCopySource(String path) {
    return 'Źródło: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return 'Folder źródłowy: $path';
  }

  @override
  String get bucketsWholeBucket => '(cały zasobnik)';

  @override
  String get bucketsCopyNote =>
      'Kopiowanie odbywa się wewnątrz usługi przechowywania: nic nie przechodzi przez telefon.';

  @override
  String get bucketsTargetKey => 'Klucz docelowy';

  @override
  String get bucketsTargetPrefix => 'Prefiks docelowy';

  @override
  String bucketsCopyStarted(String op) {
    return 'Rozpoczęto kopiowanie ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => 'Napraw nagłówki';

  @override
  String bucketsFixHeadersBody(String path) {
    return 'Sprawdzany jest nagłówek Cache-Control obiektów w $path; obiekt odbiegający od standardu jest zapisywany na nowo w tym samym miejscu (Content-Type bez zmian). Nic nie jest pobierane.\n\nPrefiksy celowo zostawione jako zmienne są pomijane.';
  }

  @override
  String bucketsFixStarted(String op) {
    return 'Rozpoczęto naprawę nagłówków ($op)';
  }

  @override
  String get bucketsOperations => 'Operacje';

  @override
  String get bucketsNoOperations => 'Nie ma jeszcze operacji';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  ok $ok  ·  nieudane $failed';
  }

  @override
  String get bucketsTwinDiffRunning => 'Obliczanie różnic z bliźniakiem...';

  @override
  String get bucketsLocalDiffRunning => 'Obliczanie różnic lokalnych...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (stary bliźniak)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return 'Lokalny folder opublikowany <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => 'Brakuje w starym bliźniaku';

  @override
  String get bucketsMissingInBucket => 'Brakuje w zasobniku';

  @override
  String get bucketsOnlyInLegacy => 'Tylko w starym bliźniaku';

  @override
  String get bucketsOnlyInBucket => 'Tylko w zasobniku';

  @override
  String get bucketsSizeMismatch => 'Inny rozmiar';

  @override
  String get bucketsUnmapped => 'Bez dopasowania (brak reguły)';

  @override
  String get bucketsDerived => 'Utworzone w zasobniku (miniatury)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => 'Napraw nagłówki tego folderu';

  @override
  String get bucketsDiffs => 'Różnice';

  @override
  String get bucketsTwinDiff => 'Różnice ze starym bliźniakiem';

  @override
  String get bucketsLocalDiff => 'Różnice z folderem lokalnym';

  @override
  String get bucketsIntro =>
      'Zasobnik to magazyn nazwany od swojej zawartości. Liczenie odbywa się na żądanie (tylko lista, nic nie jest pobierane).';

  @override
  String get bucketsBadgeLegacy => 'STARY';

  @override
  String get bucketsBadgePrivate => 'prywatny';

  @override
  String get bucketsBadgeContent => 'zawartość';

  @override
  String get bucketsNotCounted => 'nie policzono';

  @override
  String bucketsObjectCount(int count) {
    return 'Obiekty: $count';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return 'bliźniak: $twin';
  }

  @override
  String get bucketsCount => 'Policz';

  @override
  String get bucketsEmptyFolder => 'Ten folder jest pusty';

  @override
  String get bucketsTruncated => 'Lista została ucięta: otwórz mniejszy folder';

  @override
  String bucketsSelectedCount(int count) {
    return 'Wybrano: $count';
  }

  @override
  String get bucketsClearSelection => 'Wyczyść wybór';

  @override
  String get bucketsTakedownTooltip =>
      'Wycofanie (usuń też ze starego bliźniaka)';

  @override
  String get bucketsSize => 'Rozmiar';

  @override
  String get bucketsContentType => 'Typ';

  @override
  String get bucketsModified => 'Zmieniono';

  @override
  String get bucketsNone => '(brak)';

  @override
  String get bucketsMutableOnPurpose =>
      'Celowo zmienne: nie obowiązuje standard';

  @override
  String bucketsHeaderOk(String kind) {
    return 'Zgodne ze standardem pamięci podręcznej ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return 'Standard: $expected';
  }

  @override
  String get bucketsLegacyTwin => 'Stary bliźniak';

  @override
  String get bucketsAddressCopied => 'Skopiowano adres';

  @override
  String get bucketsCopyAddress => 'Kopiuj adres';

  @override
  String get bucketsOpen => 'Otwórz';

  @override
  String get bucketsPrivateNoAddress =>
      'Ten zasobnik jest prywatny: nie ma publicznego adresu';

  @override
  String get kindCard => 'Karta';

  @override
  String get assetCodeMode => 'Tryb kodu';

  @override
  String get deliveryPoolNeverRan => 'nigdy nie uruchomiono';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (próba)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · obrazy: $total, poprawne: $valid, otagowane: $tagged, nieudane: $failed';
  }

  @override
  String get reportErrEmpty => 'Najpierw napisz wiadomość.';

  @override
  String get reportErrTooLarge =>
      'Załączniki są za duże. Usuń jeden i spróbuj ponownie.';

  @override
  String deliverySavedLive(Object time) {
    return 'Zapisano i działa NA ŻYWO ($time): odświeżanie liczb';
  }

  @override
  String get deliveryReindexTitle => 'Odczytaj metadane ponownie';

  @override
  String get deliveryReindexBody =>
      'Dla obrazów, których EXIF zmienił się w zasobniku. Wpisz nazwy plików oddzielone przecinkami (np. 12.jpg, 340.jpg); zostaw puste, aby odczytać CAŁY Generic (~1500 plików, kilka minut).';

  @override
  String get deliveryReindexNames => 'Nazwy plików';

  @override
  String get deliveryReindexAction => 'Odczytaj';

  @override
  String deliveryReindexed(Object count) {
    return 'Ponownie odczytane obrazy: $count, odświeżono manifesty';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return 'Ponownie odczytane obrazy: $count, nieznalezione: $missing, odświeżono manifesty';
  }

  @override
  String get deliveryDryRunStarted =>
      'Rozpoczęto próbę: powstanie tylko raport';

  @override
  String get deliveryNormalizeStarted => 'Rozpoczęto normalizację';

  @override
  String get deliveryCancelRequested => 'Zażądano anulowania';

  @override
  String get deliveryNeverSaved => 'nigdy nie zapisano';

  @override
  String get deliveryPoolJigsaw => 'Pula Jigsaw';

  @override
  String get deliveryPoolCards => 'Karty';

  @override
  String get deliveryPoolEvents => 'Wydarzenia';

  @override
  String get deliveryEvent => 'Wydarzenie';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return 'Pula $pool: obrazy: $total, otagowane: $tagged, bez tagów: $untagged';
  }

  @override
  String get deliverySaveBeforeSwitch => 'Zapisz zmiany przed zmianą puli.';

  @override
  String get deliveryReindexTooltip =>
      'Odczytaj metadane ponownie (jeśli EXIF się zmienił)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return 'Ostatnia reguła: $time  ·  domyślnie udostępniane: $served / $total';
  }

  @override
  String get deliveryIntro =>
      'Przełącznik WYŁĄCZONY = obrazy z tą wartością znikają z manifestu. Zapis działa od razu i filtruje teraz KAŻDĄ kolekcję / talię; element pominięty przez reguły zamyka się listą blokad.';

  @override
  String get deliveryNormalizeTitle => 'Normalizuj: utwórz brakujące tagi';

  @override
  String get deliveryDryRun => 'Próba';

  @override
  String get deliveryNormalizeNoStatus =>
      'Status niedostępny: serwer nie odpowiedział na /api/normalize/status';

  @override
  String deliveryIndex(Object index) {
    return 'Indeks: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return 'Ostatnia praca: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => 'wszystkie aplikacje (globalnie)';

  @override
  String deliveryBlockTitle(Object scope) {
    return 'Blokada · $scope';
  }

  @override
  String get deliveryOpenList => 'Otwórz listę';

  @override
  String get deliveryBlockIntro =>
      'Blokada globalna działa w KAŻDEJ aplikacji; wybierz aplikację, aby blokować tylko w niej. Stosowana PO regułach.';

  @override
  String get deliveryBlockEmpty =>
      'W tej puli nie ma czego blokować (zasobnik jest pusty).';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return 'Elementy: $count · otagowane $tagged/$count';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return 'Elementy: $count · otagowane $tagged/$count · WSZYSTKO ZABLOKOWANE';
  }

  @override
  String get deliveryAppsHint =>
      'Aplikacje: dotknij, aby edytować regułę aplikacji';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return 'Domyślna  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      'Reguła domyślna: stare wersje bez ?app= i aplikacje bez własnej reguły';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return 'Własna reguła dla $app';
  }

  @override
  String get deliveryCustomRuleOn => 'Wyłącz, aby wrócić do domyślnej';

  @override
  String get deliveryCustomRuleOff =>
      'Wyłączona: działa reguła domyślna. Włączenie zaczyna od jej kopii.';

  @override
  String get deliveryScopeTitle => 'Tylko wybrane kolekcje';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return 'Kolekcje: $selected/$total; nowo opublikowane NIE trafiają do tej aplikacji';
  }

  @override
  String get deliveryScopeOff =>
      'Wyłączone: każda nowa kolekcja trafia też do tej aplikacji';

  @override
  String get deliveryScopeNone =>
      'Nic nie wybrano: pusta lista nie jest zapisywana, reguła wraca do \"wszystkie\".';

  @override
  String get deliveryRulesEnabled => 'Reguły włączone';

  @override
  String get deliveryRulesEnabledHint =>
      'Wyłączone = ten zestaw reguł niczego nie filtruje';

  @override
  String get deliveryServeUntagged => 'Udostępniaj obrazy bez tagów';

  @override
  String deliveryUntaggedCount(Object count) {
    return 'Obrazy bez metadanych: $count';
  }

  @override
  String get deliveryQuick => 'Szybki wybór:';

  @override
  String deliveryOffCount(Object count) {
    return 'wyłączone: $count';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · wartości: $count';
  }

  @override
  String get deliveryUnsaved => 'Są niezapisane zmiany';

  @override
  String get deliveryInSync => 'Tak samo jak na serwerze';

  @override
  String get deliverySavePublish => 'Zapisz i opublikuj';

  @override
  String get notesTab => 'Notatki';

  @override
  String get filterUnread => 'Nieprzeczytane';

  @override
  String get noNotices => 'Nie ma jeszcze notatek';

  @override
  String get noUnreadNotices => 'Brak nieprzeczytanych notatek';

  @override
  String get markUnread => 'Oznacz jako nieprzeczytane';

  @override
  String get deleteNoticeTitle => 'Usunąć notatkę?';

  @override
  String get deleteNoticeBody => 'Ta notatka zostanie trwale usunięta.';

  @override
  String get usersTitle => 'Użytkownicy';

  @override
  String get usersManage => 'Zarządzaj użytkownikami';

  @override
  String get usersManageSubtitle =>
      'Dodaj członka, wydaj nowy klucz, wyłącz klucz';

  @override
  String get agbAccountTitle => 'Konto na serwerze';

  @override
  String signedInAs(Object name) {
    return 'Zalogowano jako $name';
  }

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleMember => 'Członek';

  @override
  String get usersAddMember => 'Dodaj członka';

  @override
  String get usersName => 'Nazwa';

  @override
  String get usersProjectsRoot => 'Folder projektów na serwerze';

  @override
  String get usersProjectsRootHint =>
      'Nowe aplikacje tego członka powstają w tym folderze';

  @override
  String get usersCreate => 'Utwórz';

  @override
  String get usersNameRequired => 'Wpisz nazwę';

  @override
  String usersKeyTitle(Object name) {
    return 'Klucz dla $name';
  }

  @override
  String get usersKeyOnce =>
      'Ten klucz jest pokazywany tylko raz. Skopiuj go teraz i wyślij prywatnie.';

  @override
  String get usersCopyKey => 'Kopiuj klucz';

  @override
  String get usersKeyCopied => 'Skopiowano';

  @override
  String get usersScanToPair =>
      'Na telefonie członka: Ustawienia > Zeskanuj QR, aby sparować.';

  @override
  String usersAppCount(int count) {
    return 'Aplikacje: $count';
  }

  @override
  String get usersInactive => 'Nieaktywny';

  @override
  String get usersDeactivate => 'Dezaktywuj';

  @override
  String usersDeactivateTitle(Object name) {
    return 'Dezaktywować $name?';
  }

  @override
  String get usersDeactivateBody =>
      'Klucz tej osoby od razu przestanie działać. Jej aplikacje zostaną na serwerze.';

  @override
  String get usersRotateKey => 'Nowy klucz';

  @override
  String usersRotateTitle(Object name) {
    return 'Wydać nowy klucz dla $name?';
  }

  @override
  String get usersRotateBody => 'Obecny klucz od razu przestanie działać.';

  @override
  String get usersEmpty => 'Nie ma jeszcze użytkowników';

  @override
  String buildStartedBy(Object name) {
    return 'Uruchomione przez: $name';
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
  String get storeNotOnStore => 'jeszcze nie w sklepie';

  @override
  String get storeNotChecked => 'jeszcze nie sprawdzono';

  @override
  String get trackProduction => 'Produkcja';

  @override
  String get trackLive => 'Na żywo';

  @override
  String get trackApproved => 'Zatwierdzona, gotowa do wydania';

  @override
  String get storeNotReleasedYet => 'Jeszcze nie wydana';

  @override
  String get trackReview => 'W trakcie oceny';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => 'W przygotowaniu';

  @override
  String get storeRefreshStatus => 'Odśwież status sklepu';

  @override
  String storeLastChecked(Object time) {
    return 'Ostatnio sprawdzono $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return 'Ostatnie sprawdzenie nieudane: $error';
  }

  @override
  String get storeShowDetails => 'Pokaż szczegóły sklepu';

  @override
  String get storeHideDetails => 'Ukryj szczegóły sklepu';

  @override
  String get storeNoBuildAttached => 'brak dołączonej kompilacji';

  @override
  String storeActionFailed(Object error) {
    return 'Nieudane: $error';
  }

  @override
  String get promoteToProduction => 'Przenieś do produkcji';

  @override
  String get promoteChooseSource => 'Który kanał trafia do produkcji?';

  @override
  String promoteBody(Object version, Object track) {
    return 'Wersja $version z kanału $track trafia do produkcji dla wszystkich użytkowników. Nic nie jest kompilowane od nowa.';
  }

  @override
  String get promoteNoSource =>
      'Żaden kanał nie ma aktywnego wydania do przeniesienia.';

  @override
  String get promoteConfirm => 'Przenieś';

  @override
  String promoteDone(Object version, Object track) {
    return 'Wersja $version jest teraz w kanale $track.';
  }

  @override
  String get submitForReview => 'Prześlij do oceny';

  @override
  String get submitReviewTitle => 'Przesłać do App Review?';

  @override
  String submitReviewBody(Object version) {
    return 'Wersja $version trafi do Apple do oceny. Po zatwierdzeniu może się pojawić u każdego użytkownika App Store. Z tej aplikacji nie można tego cofnąć.';
  }

  @override
  String get submitReviewConfirm => 'Tak, prześlij';

  @override
  String submitReviewDone(Object version) {
    return 'Wersja $version została przesłana do oceny.';
  }

  @override
  String get tryDemo => 'Wypróbuj demo';

  @override
  String get tryDemoSubtitle =>
      'Obejrzyj każdy ekran z przykładowymi danymi. Serwer nie jest potrzebny.';

  @override
  String get demoBanner => 'Demo: przykładowe dane, działania są symulowane';

  @override
  String get exitDemo => 'Zakończ demo';

  @override
  String get signInWithApple => 'Zaloguj się przez Apple';

  @override
  String get continueWithoutAccount => 'Kontynuuj bez konta';

  @override
  String get continueWithoutAccountHint =>
      'Wszystko działa. Lista serwerów zostaje na tym urządzeniu; możesz zalogować się później w Ustawieniach.';

  @override
  String get appleAccount => 'Konto Apple';

  @override
  String get appleAccountHint =>
      'Przechowuje listę serwerów w twoim Apple ID, żeby nowe urządzenie je odnalazło.';

  @override
  String get deleteAccount => 'Usuń konto';

  @override
  String get deleteAccountTitle => 'Usunąć twoje konto?';

  @override
  String get deleteAccountBody =>
      'Lista zapisanych serwerów zostanie usunięta z naszego serwera, a logowanie przez Apple zostanie wycofane dla AGB. Twój serwer AGB i projekty pozostaną bez zmian.';

  @override
  String get accountDeleted => 'Konto usunięte';

  @override
  String get storeNotAvailable => 'Sklep niedostępny';

  @override
  String get storesTitle => 'Sklepy';

  @override
  String get storesHint =>
      'AGB kompiluje i wysyła tylko do włączonych sklepów. Wyłączony = odmowa, niezależnie kto prosi.';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => 'Nie udało się wczytać aplikacji';

  @override
  String get savedServersUnavailable =>
      'Nie udało się odczytać zapisanych serwerów. Wpisz adres samodzielnie lub spróbuj później.';

  @override
  String get uploadToBothStores => 'Wyślij do Google Play i App Store';

  @override
  String get uploadToAppStore => 'Wyślij do TestFlight / App Store';

  @override
  String get deployToBothStoresBody =>
      'Aplikacja trafi od razu do produkcji w Google Play i App Store.';

  @override
  String get deployStatusUnreachable =>
      'Serwer nie odpowiada. Trwa ponawianie...';

  @override
  String get buildStarted => 'Rozpoczęto kompilację';

  @override
  String get serverResetDone => 'Serwer uruchomiony ponownie';

  @override
  String get phaseQueued => 'W kolejce';

  @override
  String get phaseWaiting => 'Oczekiwanie';

  @override
  String get phasePreparing => 'Przygotowanie';

  @override
  String get phaseBuilding => 'Kompilacja';

  @override
  String get phaseUploading => 'Wysyłanie';

  @override
  String get phaseFixing => 'Naprawa';

  @override
  String get appleAppId => 'Identyfikator aplikacji Apple';

  @override
  String get agentDefault => 'domyślnego agenta';

  @override
  String get priorityUrgent => 'Pilny';

  @override
  String get priorityHigh => 'Wysoki';

  @override
  String get priorityNormal => 'Normalny';

  @override
  String get priorityLow => 'Niski';

  @override
  String get levelError => 'Błąd';

  @override
  String get levelWarning => 'Ostrzeżenie';

  @override
  String get levelSuccess => 'Sukces';

  @override
  String get levelInfo => 'Informacja';

  @override
  String get unknownApp => 'Nieznana aplikacja';

  @override
  String get updateRepoNotFound => 'Nie znaleziono folderu projektu';

  @override
  String get updateAlreadyCurrent => 'Masz już najnowszą wersję';

  @override
  String get openAppStoreConnect => 'Otwórz App Store Connect';

  @override
  String get openGooglePlay => 'Otwórz Google Play';

  @override
  String get themeNavy => 'Granatowy';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themePink => 'Różowy';
}
