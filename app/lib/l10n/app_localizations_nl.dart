// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get about => 'Over';

  @override
  String get aboutApp => 'App';

  @override
  String actionTriggered(Object action) {
    return '$action gestart';
  }

  @override
  String get add => 'Toevoegen';

  @override
  String agentLabelWith(Object agent) {
    return 'Agent: $agent';
  }

  @override
  String get agentLocal => 'Lokaal';

  @override
  String get agentNone => 'Geen';

  @override
  String get agentRunsOnServer =>
      'De agent draait op de server en heeft toegang tot het project';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return '$agent gestart voor \"$title\"';
  }

  @override
  String get aiAgent => 'AI-agent';

  @override
  String get aiAgentUpdated => 'AI-agent bijgewerkt';

  @override
  String get aiResponse => 'Antwoord van de AI';

  @override
  String get allApps => 'Alle apps';

  @override
  String get allAppsCompletedOrPostponed =>
      'Alle apps zijn voltooid of uitgesteld';

  @override
  String get allAppsHaveAutomations => 'Alle apps hebben al een automatisering';

  @override
  String get allAppsHint => 'Alle apps';

  @override
  String get allPendingBlocked =>
      'Alle openstaande items worden geblokkeerd door afhankelijkheden';

  @override
  String get apiConnection => 'API-verbinding';

  @override
  String get apiUrlSaved => 'API-URL opgeslagen';

  @override
  String get appCreated => 'App gemaakt!';

  @override
  String get appDetail => 'App-details';

  @override
  String get appFallback => 'App';

  @override
  String get appNameHint => 'App-naam (bijv. My Game)';

  @override
  String get appStatusBuilding => 'bouwen';

  @override
  String get appStatusDeploying => 'publiceren';

  @override
  String get appStatusError => 'fout';

  @override
  String get appStatusFixing => 'herstellen';

  @override
  String get appStatusIdle => 'inactief';

  @override
  String get appStatusPublished => 'gepubliceerd';

  @override
  String get appStatusQueued => 'in wachtrij';

  @override
  String get appStatusUploading => 'uploaden';

  @override
  String get appStatusWorking => 'bezig';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc =>
      'Mobiele/desktop-app met publicatie via Google Play';

  @override
  String get appTypeGodotDesc =>
      'Gameproject met exportdoelen (Windows, Android, Web)';

  @override
  String get appTypePhaserDesc =>
      'Phaser 3 + TypeScript-game, verpakt als Android-AAB met Capacitor';

  @override
  String get appTypePythonDesc =>
      'Python-project met scriptuitvoering en pip-beheer';

  @override
  String get appTypeWebDesc => 'Web-app met publicatie op statische hosting';

  @override
  String get apps => 'Apps';

  @override
  String get archivedLabel => 'gearchiveerd';

  @override
  String get artAndAssets => 'Kunst en middelen';

  @override
  String get artBible => 'Art bible';

  @override
  String get artBibleCardSubtitle => 'Basisdocument voor de visuele stijl';

  @override
  String get artBibleHint =>
      'Identiteit, palet (hex), typografie, verboden, technische specificaties...';

  @override
  String get artBibleSaved => 'Art bible opgeslagen';

  @override
  String get artBibleShort => 'Art bible';

  @override
  String get artBibleSubtitle =>
      'Basis van de visuele stijl: palet, typografie, verboden stijlen. Elke taak voor middelen verwijst hiernaar.';

  @override
  String get artBibleTaskCreated => 'Taak voor art bible gemaakt';

  @override
  String artBibleTitle(Object app) {
    return 'Art bible - $app';
  }

  @override
  String get askAQuestionHint => 'Stel een vraag...';

  @override
  String get askAgent => 'Vraag de agent';

  @override
  String get askAnythingAboutYourApps => 'Vraag alles over je apps';

  @override
  String get assetAudit => 'Controle van middelen';

  @override
  String get assetAuditSubtitle => 'Kapotte verwijzingen, wezen, plaatshouders';

  @override
  String get assetAuditTaskCreated => 'Taak voor middelencontrole gemaakt';

  @override
  String get assetSpecTaskCreated => 'Taak voor specificaties gemaakt';

  @override
  String get assetSpecs => 'Specificaties van middelen';

  @override
  String get assetSpecsSubtitle => 'Prompts per middel uit de art bible';

  @override
  String get attachments => 'Bijlagen';

  @override
  String attachmentsCount(Object count) {
    return 'Bijlagen ($count)';
  }

  @override
  String get automationCreated => 'Automatisering gemaakt';

  @override
  String get automationStateStarted => 'gestart';

  @override
  String get automationStateStopped => 'gestopt';

  @override
  String automationToggled(Object app, Object state) {
    return '$app $state';
  }

  @override
  String get automationUpdated => 'Automatisering bijgewerkt';

  @override
  String get back => 'Terug';

  @override
  String get backend => 'Backend';

  @override
  String get balanceCheck => 'Balanscontrole';

  @override
  String get balanceCheckSubtitle => 'Economie, voortgang, beloningen';

  @override
  String get balanceCheckTaskCreated => 'Taak voor balanscontrole gemaakt';

  @override
  String batchRunError(Object error) {
    return 'Fout tijdens batchuitvoering: $error';
  }

  @override
  String blockedByList(Object ids) {
    return 'geblokkeerd door $ids';
  }

  @override
  String blockedByTask(Object id) {
    return 'Geblokkeerd door #$id';
  }

  @override
  String blockedCountLabel(Object count) {
    return '$count geblokkeerd';
  }

  @override
  String blockerNotInList(Object id) {
    return 'Taak #$id staat niet in de huidige lijst (gearchiveerd of verwijderd)';
  }

  @override
  String get brainstormAndCreate => 'Brainstormen en maken';

  @override
  String get brainstormConceptHint =>
      'Beginidee (bijv. \"idle game met mieren\", \"puzzel met zwaartekracht\")';

  @override
  String get brainstormCreated => 'Project gemaakt met een brainstormtaak!';

  @override
  String get brainstormDesc =>
      'Maakt een nieuw project met een brainstormtaak. Als die draait, schrijft de AI een volledig GDD en de eerste taken.';

  @override
  String get brainstormNameHint =>
      'Projectnaam (optioneel, de AI kan iets voorstellen)';

  @override
  String get brainstormNewGame => 'Nieuwe game bedenken';

  @override
  String get build => 'Build';

  @override
  String get buildAndDeploy => 'Bouwen en publiceren';

  @override
  String get buildCancelled => 'Build geannuleerd';

  @override
  String get buildFailedLabel => 'build mislukt';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => 'Builddoel';

  @override
  String get builds => 'Builds';

  @override
  String builtCount(Object count) {
    return 'Gebouwd ($count)';
  }

  @override
  String get buyMeACoffee => 'Trakteer me op koffie';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return 'Trakteer me op koffie  $price';
  }

  @override
  String get cancel => 'Annuleren';

  @override
  String get cannotReachServer => 'Server niet bereikbaar';

  @override
  String cannotReachServerWith(Object error) {
    return 'Server niet bereikbaar: $error';
  }

  @override
  String get cannotSaveEmptyArtBible =>
      'Een lege art bible kan niet worden opgeslagen';

  @override
  String get cannotSaveEmptyClaudeMd =>
      'Een lege CLAUDE.md kan niet worden opgeslagen';

  @override
  String get cannotSaveEmptyDesignDoc =>
      'Een leeg ontwerpdocument kan niet worden opgeslagen';

  @override
  String get catBugsCrashes => 'Bugs en crashes';

  @override
  String get catCodeStyle => 'Codestijl';

  @override
  String get catDeadCode => 'Dode code';

  @override
  String get catErrorHandling => 'Foutafhandeling';

  @override
  String get catMemory => 'Geheugen';

  @override
  String get categoryAccessibility => 'Toegankelijkheid';

  @override
  String get categoryBug => 'Bug';

  @override
  String get categoryFeatures => 'Functies';

  @override
  String get categoryMonetization => 'Inkomsten';

  @override
  String get categoryOther => 'Overig';

  @override
  String get categoryGameRequest => 'Gameverzoek';

  @override
  String get filterGameRequests => 'Games';

  @override
  String get gameRequestsEmpty => 'Nog geen gameverzoeken';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verzoeken',
      one: '1 verzoek',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => 'Wat spelers schreven';

  @override
  String get categoryPerformance => 'Prestaties';

  @override
  String get categorySecurity => 'Beveiliging';

  @override
  String get categorySuggestion => 'Suggestie';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return '$count tekens';
  }

  @override
  String get chatHistory => 'Chatgeschiedenis';

  @override
  String get chatLogs => 'Meldingen';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return '$count berichten • $date';
  }

  @override
  String get checkBugsCrashes => 'Bugs en crashes';

  @override
  String get checkCodeStyle => 'Codestijl';

  @override
  String get checkDeadCode => 'Dode code';

  @override
  String get checkErrorHandling => 'Foutafhandeling';

  @override
  String get checkMemoryLeaks => 'Geheugenlekken';

  @override
  String get checkPerformanceIssues => 'Prestatieproblemen';

  @override
  String get checkSecurityVulnerabilities => 'Beveiligingslekken';

  @override
  String get checksToRun => 'Uit te voeren controles:';

  @override
  String get claudeMdHint => 'Projectafspraken, buildopdrachten, regels...';

  @override
  String get claudeMdSaved => 'CLAUDE.md opgeslagen';

  @override
  String get claudeMdSubtitle =>
      'Projectinstructies voor AI-agents die aan deze app werken.';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => 'Wissen';

  @override
  String get clearFilters => 'Filters wissen';

  @override
  String get clearMessages => 'Berichten wissen';

  @override
  String clearMessagesConfirm(Object count) {
    return 'Alle $count berichten in deze chat verwijderen?';
  }

  @override
  String get close => 'Sluiten';

  @override
  String get codeCheck => 'Codecontrole';

  @override
  String get codeCheckBody =>
      'Er wordt een taak gemaakt waarin de AI-agent je code bekijkt en bevindingen als issues meldt.';

  @override
  String get codeCheckRequested => 'Codecontrole aangevraagd';

  @override
  String get codeCheckResults => 'Resultaten van codecontrole';

  @override
  String get codeReview => 'Codebeoordeling';

  @override
  String get codeReviewSubtitle => 'Bugs, crashes, codekwaliteit';

  @override
  String get complete => 'Voltooien';

  @override
  String completedCount(Object count) {
    return 'Voltooid ($count)';
  }

  @override
  String get connectToYourServer => 'Verbind met je server';

  @override
  String get connectYourPhone => 'Verbind je telefoon';

  @override
  String get connectedSuccessfully => 'Verbonden';

  @override
  String connectedTo(Object server) {
    return 'Verbonden met $server';
  }

  @override
  String get connecting => 'Verbinden...';

  @override
  String get connectionFailed => 'Verbinding mislukt';

  @override
  String get connectionSuccessful => 'Verbinding gelukt!';

  @override
  String get connectionTimedOut => 'Verbinding duurde te lang';

  @override
  String get consistencyCheck => 'Consistentiecontrole';

  @override
  String get consistencyCheckSubtitle => 'Verschillen tussen GDD, code en data';

  @override
  String get consistencyCheckTaskCreated =>
      'Taak voor consistentiecontrole gemaakt';

  @override
  String get console => 'Console';

  @override
  String get contentAudit => 'Inhoudscontrole';

  @override
  String get contentAuditSubtitle => 'Levels, personages, items, tekst';

  @override
  String get contentAuditTaskCreated => 'Taak voor inhoudscontrole gemaakt';

  @override
  String get continueLabel => 'Doorgaan';

  @override
  String get control => 'Beheer';

  @override
  String get copiedToClipboard => 'Gekopieerd naar klembord';

  @override
  String copiedToClipboardNamed(Object label) {
    return '$label gekopieerd naar klembord';
  }

  @override
  String get copy => 'Kopiëren';

  @override
  String get copyAiResponse => 'AI-antwoord kopiëren';

  @override
  String get copyDescription => 'Beschrijving kopiëren';

  @override
  String get copyTitle => 'Titel kopiëren';

  @override
  String get copyUrl => 'URL kopiëren';

  @override
  String get couldNotDownloadPdf => 'Kan de PDF niet downloaden';

  @override
  String get couldNotLoadBuildTargets => 'Kan de builddoelen niet laden';

  @override
  String get couldNotLoadDirectives => 'Kan de opdrachten niet laden';

  @override
  String get couldNotOpenLink => 'Kan de link niet openen';

  @override
  String couldNotOpenPdf(Object error) {
    return 'Kan de PDF niet openen: $error';
  }

  @override
  String get couldNotOpenPicker => 'Kan de kiezer niet openen.';

  @override
  String get create => 'Maken';

  @override
  String get createApp => 'App maken';

  @override
  String get createFirstApp => 'Maak je eerste app om te beginnen';

  @override
  String get createIssue => 'Issue maken';

  @override
  String createdAgo(Object time) {
    return 'gemaakt $time';
  }

  @override
  String get creating => 'Maken...';

  @override
  String criticalCount(Object count) {
    return '$count kritiek';
  }

  @override
  String get customAutomationPromptHint =>
      'Eigen prompt voor automatisering...';

  @override
  String get customPrompt => 'Eigen prompt';

  @override
  String get dashboard => 'Overzicht';

  @override
  String get delete => 'Verwijderen';

  @override
  String get deleteAutomation => 'Automatisering verwijderen';

  @override
  String deleteAutomationConfirm(Object app) {
    return 'Automatisering voor $app verwijderen?';
  }

  @override
  String get deleteChat => 'Chat verwijderen';

  @override
  String get deleteChatConfirm => 'Dit gesprek verwijderen?';

  @override
  String deleteConfirmTitled(Object title) {
    return '\"$title\" verwijderen?\nDit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get deleteFailed => 'Verwijderen mislukt';

  @override
  String get deleteReportBody =>
      'De melding en de screenshots worden definitief verwijderd.';

  @override
  String get deleteReportTitle => 'Melding verwijderen?';

  @override
  String get deleted => 'Verwijderd';

  @override
  String get dependsOn => 'Hangt af van';

  @override
  String get deploy => 'Publiceren';

  @override
  String get deployToProduction => 'Naar productie publiceren';

  @override
  String get deployToProductionBody =>
      'De app wordt gebouwd en gepubliceerd voor ALLE gebruikers op Google Play.\n\nTest eerst op internal/beta.';

  @override
  String get deployToProductionTitle => 'Naar productie publiceren?';

  @override
  String get descriptionHint => 'Beschrijving...';

  @override
  String get designDoc => 'Ontwerpdoc';

  @override
  String get designDocHint =>
      'Beschrijf de visie, functies en doelen van je app...';

  @override
  String get designDocSaved => 'Ontwerpdocument opgeslagen';

  @override
  String get designDocShort => 'Ontwerpdocument';

  @override
  String get designDocSubtitle =>
      'De AI gebruikt dit als context voor al het werk aan deze app.';

  @override
  String designDocTitle(Object app) {
    return 'Ontwerpdocument - $app';
  }

  @override
  String get designDocument => 'Ontwerpdocument';

  @override
  String get designReview => 'Ontwerpbeoordeling';

  @override
  String get designReviewSubtitle => 'Controle van GDD, mechanieken en UX';

  @override
  String get designReviewTaskCreated => 'Taak voor ontwerpbeoordeling gemaakt';

  @override
  String get details => 'Details';

  @override
  String get detectingServer => 'Server zoeken...';

  @override
  String get developer => 'Ontwikkelaar';

  @override
  String get directServerUrlLan => 'Directe server-URL (LAN)';

  @override
  String get directiveHistory => 'Opdrachtgeschiedenis';

  @override
  String get dismiss => 'Sluiten';

  @override
  String get display => 'Weergave';

  @override
  String get doIt => 'Doen';

  @override
  String get done => 'Klaar';

  @override
  String doneOfTotal(Object done, Object total) {
    return '$done / $total klaar';
  }

  @override
  String durationLabelWith(Object seconds) {
    return 'Duur: ${seconds}s';
  }

  @override
  String get edit => 'Bewerken';

  @override
  String editNamed(Object label) {
    return '$label bewerken';
  }

  @override
  String editTitleNamed(Object app) {
    return 'Bewerken: $app';
  }

  @override
  String get editWorkerUrl => 'Worker-URL bewerken';

  @override
  String get engine => 'Engine';

  @override
  String engineChanged(Object previous, Object current) {
    return 'Engine gewijzigd: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return 'Engine bevestigd: $engine';
  }

  @override
  String get engineDetectionFailed => 'Engine herkennen mislukt';

  @override
  String get enhance => 'Verbeteren';

  @override
  String get enhanceConfirmBody =>
      'De AI herschrijft het document. Dit kan niet ongedaan worden gemaakt.';

  @override
  String enhanceConfirmTitle(Object label) {
    return '$label verbeteren?';
  }

  @override
  String enhanceError(Object label, Object error) {
    return 'Fout bij verbeteren van $label: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return 'Verbeteren van $label gestart op de server...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return '$label is verbeterd';
  }

  @override
  String get enhancementFailed => 'Verbeteren mislukt';

  @override
  String get enterConceptOrName => 'Voer een idee of projectnaam in';

  @override
  String get enterServerUrlDesc =>
      'Voer de URL van je Auto Game Builder-server in';

  @override
  String get enterUrlInPhoneApp =>
      'Voer deze URL in de telefoon-app in om op afstand te verbinden';

  @override
  String get enterValidUrl =>
      'Voer een geldige URL in (bijv. http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc =>
      'Voer je Worker-URL in om op afstand te verbinden';

  @override
  String errorWithMessage(Object error) {
    return 'Fout: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return 'Elke $minutes min';
  }

  @override
  String exitLabelWith(Object code) {
    return 'Afsluitcode: $code';
  }

  @override
  String get expandFoldersOrCreate =>
      'Open de mappen hieronder of maak een nieuwe app';

  @override
  String get failed => 'Mislukt';

  @override
  String failedCountLabel(Object count) {
    return '$count mislukt';
  }

  @override
  String get failedToBrainstorm => 'Brainstormen mislukt';

  @override
  String get failedToCreateApp => 'App maken mislukt';

  @override
  String get failedToCreateItem => 'Item maken mislukt';

  @override
  String get failedToCreateTestTask => 'Testtaak maken mislukt';

  @override
  String get failedToDelete => 'Verwijderen mislukt';

  @override
  String get failedToLoadApp => 'App laden mislukt';

  @override
  String get failedToLoadAutomations => 'Automatiseringen laden mislukt';

  @override
  String get failedToLoadLogs => 'Logs laden mislukt';

  @override
  String get failedToLoadTasks => 'Taken laden mislukt';

  @override
  String failedToLoadWithError(Object error) {
    return 'Laden mislukt: $error';
  }

  @override
  String get failedToRefreshApp => 'App vernieuwen mislukt';

  @override
  String get failedToRequestCodeCheck => 'Codecontrole aanvragen mislukt';

  @override
  String get failedToRequestIdeas => 'Ideeën aanvragen mislukt';

  @override
  String get failedToReset => 'Herstarten mislukt';

  @override
  String get failedToRunTask => 'Taak uitvoeren mislukt';

  @override
  String failedToSave(Object error) {
    return 'Opslaan mislukt: $error';
  }

  @override
  String get failedToStartReupload => 'Opnieuw uploaden niet gestart';

  @override
  String failedToStartServer(Object error) {
    return 'Server starten mislukt: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return 'Starten mislukt: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return '$action starten mislukt';
  }

  @override
  String get failedToTriggerRun => 'Uitvoering starten mislukt';

  @override
  String get failedToUpdate => 'Bijwerken mislukt';

  @override
  String get failedToUpdateAiAgent => 'AI-agent bijwerken mislukt';

  @override
  String get failedToUpdateMcp => 'MCP bijwerken mislukt';

  @override
  String get favoritesOnly => 'Alleen favorieten';

  @override
  String get feedback => 'Feedback';

  @override
  String fileTooLarge(Object max, Object files) {
    return 'Te groot (max. $max MB): $files';
  }

  @override
  String get filterAll => 'Alle';

  @override
  String get filterClosed => 'Gesloten';

  @override
  String get filterOpen => 'Open';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bevindingen',
      one: '1 bevinding',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return 'klaar $time';
  }

  @override
  String finishedFailedAgo(Object time) {
    return 'mislukt $time';
  }

  @override
  String forceRefreshFailed(Object error) {
    return 'Volledig vernieuwen mislukt: $error';
  }

  @override
  String get forceRefreshTooltip =>
      'Alles vernieuwen vanaf de server (wist de lokale cache)';

  @override
  String get fullAutoMode => 'Volledig automatisch';

  @override
  String get fullAutoModeOn =>
      'De AI leest taken, lost op, bedenkt nieuwe ideeën en herhaalt';

  @override
  String get generate => 'Genereren';

  @override
  String get generateIdeas => 'Ideeën genereren';

  @override
  String get generateIdeasHint => 'bijv. \"Ideeën om de UI te verbeteren\"';

  @override
  String get genre => 'Genre';

  @override
  String get genreAction => 'Actie';

  @override
  String get genreAny => 'Maakt niet uit';

  @override
  String get genreArcade => 'Arcade';

  @override
  String get genreCardGame => 'Kaartspel';

  @override
  String get genreIdleClicker => 'Idle/Clicker';

  @override
  String get genrePuzzle => 'Puzzel';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => 'Simulatie';

  @override
  String get genreStrategy => 'Strategie';

  @override
  String get genreTowerDefense => 'Tower defense';

  @override
  String get getStarted => 'Aan de slag';

  @override
  String get googleAccount => 'Google-account';

  @override
  String get hide => 'Verbergen';

  @override
  String highCount(Object count) {
    return '$count hoog';
  }

  @override
  String get ideaGenerationRequested => 'Ideeën aangevraagd';

  @override
  String get installed => 'geïnstalleerd';

  @override
  String get intervalMinLabel => 'Interval (min): ';

  @override
  String get invalidQrData => 'Ongeldige QR-codegegevens';

  @override
  String get issueCreated => 'Issue gemaakt';

  @override
  String get issueTitleHint => 'Titel van issue';

  @override
  String get issues => 'Issues';

  @override
  String get itemCreated => 'Item gemaakt';

  @override
  String get justNow => 'Zojuist';

  @override
  String get language => 'Taal';

  @override
  String get later => 'Later';

  @override
  String get links => 'Links';

  @override
  String get loginTagline => 'Beheer je gameprojecten waar je ook bent';

  @override
  String get logs => 'Logs';

  @override
  String get maintenanceOnly => 'Alleen onderhoud';

  @override
  String get markAsCompleted => 'Markeren als voltooid';

  @override
  String get markComplete => 'Markeren als voltooid';

  @override
  String markCompleteConfirm(Object title) {
    return '\"$title\" markeren als voltooid?';
  }

  @override
  String get markedAsCompleted => 'Gemarkeerd als voltooid';

  @override
  String maxMinutes(Object minutes) {
    return 'Max. $minutes min';
  }

  @override
  String get maxSessionMinLabel => 'Max. sessie (min): ';

  @override
  String get mcpConfiguredPerApp =>
      'MCP-servers stel je per app in op de detailpagina.';

  @override
  String get mcpServers => 'MCP-servers';

  @override
  String mcpServersActive(Object count) {
    return 'MCP-servers ($count actief)';
  }

  @override
  String get mcpServersDesc =>
      'Toolservers voor alle AI-uitvoeringen van deze app';

  @override
  String mediumCount(Object count) {
    return '$count gemiddeld';
  }

  @override
  String get moveBackToActive => 'Terug naar actief';

  @override
  String get moveToCompletedFolder => 'Naar map met voltooide apps';

  @override
  String get nameIsRequired => 'Naam is verplicht';

  @override
  String get needHelpSettingUp => 'Hulp nodig bij het instellen?';

  @override
  String get newApp => 'Nieuwe app';

  @override
  String get newAutomation => 'Nieuwe automatisering';

  @override
  String get newChat => 'Nieuwe chat';

  @override
  String get newItem => 'Nieuw item';

  @override
  String get newPrompt => 'Nieuwe prompt';

  @override
  String newReportsCount(Object count) {
    return '$count nieuwe melding(en)';
  }

  @override
  String get nextRunIn => 'Volgende uitvoering over';

  @override
  String get noApiKeyFound =>
      'Geen API-sleutel gevonden: herstart de server om er een te maken';

  @override
  String get noAppsMatch => 'Geen apps gevonden';

  @override
  String get noAppsYet => 'Nog geen apps';

  @override
  String get noArtBibleYet =>
      'Nog geen art bible. Tik op Toevoegen om de visuele stijl vast te leggen: palet, typografie, verboden.';

  @override
  String get noAutomationsMatchFilters =>
      'Geen automatiseringen bij deze filters';

  @override
  String get noAutomationsYet => 'Nog geen automatiseringen';

  @override
  String noBuildTargetsFor(Object type) {
    return 'Geen builddoelen voor $type-projecten.';
  }

  @override
  String get noBuildsYet => 'Nog geen builds';

  @override
  String get noChatsYet => 'Nog geen chats';

  @override
  String get noClaudeMdYet =>
      'Nog geen CLAUDE.md. Tik op Toevoegen om projectinstructies voor de AI te schrijven.';

  @override
  String get noDesignDocYet =>
      'Nog geen ontwerpdocument. Tik op Toevoegen om de visie van je app te beschrijven.';

  @override
  String get noDirectivesYet => 'Nog geen opdrachten verstuurd.';

  @override
  String get noFavoritePrompts => 'Nog geen favoriete prompts';

  @override
  String get noItemsFound => 'Geen items gevonden';

  @override
  String get noLogsFound => 'Geen logs gevonden';

  @override
  String get noNewReports => 'Geen nieuwe meldingen';

  @override
  String get noOpenReports => 'Geen open meldingen';

  @override
  String get noOpenTasksToDependOn => 'Geen open taken om van af te hangen';

  @override
  String get noPendingItems => 'Geen openstaande items om aan te werken';

  @override
  String get noPromptHistory =>
      'Nog geen promptgeschiedenis.\nGenereer ideeën om die op te bouwen.';

  @override
  String get noReportsHere => 'Geen meldingen hier';

  @override
  String get noWorkerUrlDetected =>
      'Geen Worker-URL gevonden in settings.json.\nStel een Cloudflare Worker in voor toegang op afstand.';

  @override
  String get notAvailableShort => 'N.v.t.';

  @override
  String get notConfigured => 'Niet ingesteld';

  @override
  String get notConnected => 'Niet verbonden';

  @override
  String get notInstalled => 'niet geïnstalleerd';

  @override
  String get notPaired => 'Niet gekoppeld';

  @override
  String get notSet => '(niet ingesteld)';

  @override
  String get notYetUploaded => 'nog niet geüpload';

  @override
  String get onHold => 'In de wacht';

  @override
  String get oneShotRunEndsIn => 'Eenmalige uitvoering eindigt over';

  @override
  String oneTimeRunTriggered(Object app) {
    return '$app: eenmalige uitvoering gestart';
  }

  @override
  String openCountLabel(Object count) {
    return '$count open';
  }

  @override
  String get openPdf => 'PDF openen';

  @override
  String get openingPdf => 'PDF openen…';

  @override
  String get orSeparator => 'OF';

  @override
  String get output => 'Uitvoer';

  @override
  String get packageName => 'Pakketnaam';

  @override
  String get paired => 'Gekoppeld';

  @override
  String get pairedSuccessfully => 'Koppelen gelukt!';

  @override
  String get perfProfileTaskCreated => 'Taak voor prestatieanalyse gemaakt';

  @override
  String get performanceProfile => 'Prestatieanalyse';

  @override
  String get performanceProfileSubtitle => 'Framedrops, geheugen, laadtijd';

  @override
  String get photo => 'Foto';

  @override
  String get postpone => 'Uitstellen';

  @override
  String postponedCount(Object count) {
    return 'Uitgesteld ($count)';
  }

  @override
  String get pressBackAgainToExit => 'Druk nog eens op terug om af te sluiten';

  @override
  String get previousChat => 'Vorige chat';

  @override
  String get priority => 'Prioriteit';

  @override
  String processingTasks(Object done, Object total) {
    return '$done van $total taken verwerken...';
  }

  @override
  String get projectPath => 'Projectpad';

  @override
  String get promptHistory => 'Promptgeschiedenis';

  @override
  String get promptHistoryTooltip => 'Promptgeschiedenis';

  @override
  String get publish => 'Publiceren';

  @override
  String get pullAndRebuild => 'Ophalen en opnieuw bouwen';

  @override
  String get pullFailed => 'Ophalen mislukt';

  @override
  String get pullNow => 'Nu ophalen';

  @override
  String get pullOnly => 'Alleen ophalen';

  @override
  String purchaseFailed(Object error) {
    return 'Aankoop mislukt: $error';
  }

  @override
  String get putOnHoldForLater => 'Bewaren voor later';

  @override
  String get pythonSectionDesc =>
      'Voer scripts uit en beheer het Python-project via de server.';

  @override
  String get quickIssue => 'Snelle issue';

  @override
  String get rePairWithQr => 'Opnieuw koppelen met QR-code';

  @override
  String get rebuild => 'Opnieuw bouwen';

  @override
  String get rebuildBody => 'Een nieuwe build vanaf nul starten?';

  @override
  String get rebuildTitle => 'Opnieuw bouwen?';

  @override
  String get recentBuilds => 'Recente builds';

  @override
  String get refresh => 'Vernieuwen';

  @override
  String refreshFailedShowingCached(Object message) {
    return 'Vernieuwen mislukt: je ziet de laatst gesynchroniseerde gegevens. $message';
  }

  @override
  String get refreshedFromServer => 'Vernieuwd vanaf de server';

  @override
  String get reload => 'Opnieuw laden';

  @override
  String get reopen => 'Heropenen';

  @override
  String get reportBugOrSuggestion => 'Bug of suggestie melden';

  @override
  String get reportBugSubtitle => 'Vertel ons wat er beter of nieuw moet';

  @override
  String get shareUsageStats => 'Anonieme gebruiksstatistieken delen';

  @override
  String get shareUsageStatsDesc =>
      'Anonieme aantallen van sessies en geopende schermen. Geen projectnamen, geen taaktekst, geen paden.';

  @override
  String get reportConsent =>
      'Ik ga ermee akkoord dat deze melding met mijn apparaatgegevens (model, besturingssysteem en app-versie) naar de ontwikkelaar gaat om problemen op te lossen.';

  @override
  String get reportHint => 'Wat is er gebeurd, of wat zou je graag zien?';

  @override
  String get reportSentThanks => 'Bedankt! Je melding is verstuurd.';

  @override
  String get reset => 'Herstarten';

  @override
  String get resetServer => 'Server herstarten';

  @override
  String get resetServerBody => 'De backendserver wordt opnieuw gestart.';

  @override
  String resetServerRunningNote(Object count) {
    return '$count actieve automatisering(en) worden eerst gestopt, zodat ze niet vanzelf herstarten.';
  }

  @override
  String get resumeActiveDevelopment => 'Actieve ontwikkeling hervatten';

  @override
  String get retry => 'Opnieuw';

  @override
  String get retryUpload => 'Opnieuw uploaden';

  @override
  String get reuploadStarted => 'Opnieuw uploaden gestart';

  @override
  String get run => 'Uitvoeren';

  @override
  String get runAgainBody =>
      'Er loopt al een eenmalige uitvoering, maar de AI kan eerder gestopt zijn. Nog een starten?';

  @override
  String get runAgainTitle => 'Opnieuw uitvoeren?';

  @override
  String get runAnyway => 'Toch uitvoeren';

  @override
  String get runCheck => 'Controle uitvoeren';

  @override
  String get runOnce => 'Eén keer uitvoeren';

  @override
  String get runOnceInProgress => 'Eén keer uitvoeren (bezig)';

  @override
  String get running => 'Actief';

  @override
  String get save => 'Opslaan';

  @override
  String get saveChanges => 'Wijzigingen opslaan';

  @override
  String get saveEmptyGddBody => 'Het huidige ontwerpdocument wordt gewist.';

  @override
  String get saveEmptyGddTitle => 'Leeg GDD opslaan?';

  @override
  String get saving => 'Opslaan...';

  @override
  String scanError(Object error) {
    return 'Scanfout: $error';
  }

  @override
  String get scanForProjects => 'Projecten zoeken';

  @override
  String get scanPairingQrTitle => 'QR-code voor koppelen scannen';

  @override
  String get scanQrToPair => 'QR-code scannen om te koppelen';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return '$found mappen doorzocht: $imported geïmporteerd, $skipped overgeslagen';
  }

  @override
  String get scanThisQr => 'Scan deze QR met je telefoon';

  @override
  String get scanToInstall => 'Scan om op je telefoon te installeren';

  @override
  String get scopeCheck => 'Omvangcontrole';

  @override
  String get scopeCheckSubtitle => 'Schraplijst en haalbaarheid';

  @override
  String get scopeCheckTaskCreated => 'Taak voor omvangcontrole gemaakt';

  @override
  String get screenshotsOptional => 'Screenshots (optioneel)';

  @override
  String get screenshotsTooLarge =>
      'De screenshots zijn groot: misschien moet je er een weghalen.';

  @override
  String get searchAppsHint => 'Apps zoeken...';

  @override
  String searchFilterChip(Object query) {
    return 'Zoekopdracht: \"$query\"';
  }

  @override
  String get searchHint => 'Zoeken...';

  @override
  String get sectionAiAgents => 'AI-agents';

  @override
  String get sectionGameEngines => 'Game-engines';

  @override
  String get sectionPaths => 'Paden';

  @override
  String get sectionServices => 'Diensten';

  @override
  String get sectionSystemTools => 'Systeemtools';

  @override
  String get selectAnApp => 'Kies een app';

  @override
  String get selectAnAppFirst => 'Kies eerst een app';

  @override
  String get selectApp => 'App kiezen';

  @override
  String get selectAppForContext =>
      'Kies een app als context of stel algemene vragen';

  @override
  String get selectAppToViewItems => 'Kies een app om items te bekijken';

  @override
  String get selectCategoriesOrPrompt =>
      'Kies categorieën of typ je eigen prompt.';

  @override
  String get sendReport => 'Melding versturen';

  @override
  String get sending => 'Versturen…';

  @override
  String get server => 'Server';

  @override
  String get serverConfiguration => 'Serverconfiguratie';

  @override
  String get serverConnection => 'Serververbinding';

  @override
  String serverReturnedStatus(Object status) {
    return 'De server gaf status $status terug';
  }

  @override
  String get serverStarted => 'Server gestart!';

  @override
  String get serverStartedHealthFailed =>
      'Server gestart, maar de controle mislukte';

  @override
  String get serverStopped => 'Server gestopt';

  @override
  String get serverUnreachable => 'Server niet bereikbaar';

  @override
  String get serverUrl => 'Server-URL';

  @override
  String get sessionEndsIn => 'Sessie eindigt over';

  @override
  String get sessionRefreshed => 'Sessie vernieuwd: recente context is bewaard';

  @override
  String get settings => 'Instellingen';

  @override
  String get settingsJsonNotFound => 'settings.json niet gevonden';

  @override
  String get settingsJsonRestartNote =>
      'settings.json: herstart de server na wijzigingen';

  @override
  String get settingsSavedRestart =>
      'Instellingen opgeslagen: herstart de server om ze toe te passen';

  @override
  String get setupInstructions => 'Installatie-instructies';

  @override
  String get setupServerFirst => 'Stel eerst de server op je pc in';

  @override
  String get setupStepCloneRepo => 'Kloon de repository:';

  @override
  String get setupStepEnterUrl =>
      'Voer de URL uit de terminal in (bijv. http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => 'Installeer de afhankelijkheden:';

  @override
  String get setupStepInstallPython => 'Installeer Python 3.10+ op je pc';

  @override
  String get setupStepRunWizard => 'Start de installatiewizard:';

  @override
  String get setupStepStartServer => 'Start de server:';

  @override
  String get show => 'Tonen';

  @override
  String get showAll => 'Alles tonen';

  @override
  String get showAppIcons => 'App-pictogrammen tonen';

  @override
  String get showAppIconsDesc =>
      'Toon echte app-pictogrammen op het overzicht in plaats van algemene';

  @override
  String get showPairingQr => 'QR-code voor koppelen tonen';

  @override
  String get signInCancelled => 'Inloggen is geannuleerd';

  @override
  String signInFailed(Object error) {
    return 'Inloggen mislukt: $error';
  }

  @override
  String get signInWithGoogle => 'Inloggen met Google';

  @override
  String get signOut => 'Uitloggen';

  @override
  String get signingIn => 'Inloggen...';

  @override
  String get start => 'Starten';

  @override
  String get startBuildFromCardAbove =>
      'Start een build via de kaart hierboven';

  @override
  String get startServer => 'Server starten';

  @override
  String get startServerNotFound => 'start_server.py niet gevonden';

  @override
  String get status => 'Status';

  @override
  String get statusActive => 'Actief';

  @override
  String get statusBuilt => 'Gebouwd';

  @override
  String get statusBuiltLower => 'Gebouwd';

  @override
  String get statusCompleted => 'Voltooid';

  @override
  String get statusDivided => 'Opgesplitst';

  @override
  String get statusDone => 'Klaar';

  @override
  String get statusFailedLower => 'Mislukt';

  @override
  String statusFilterChip(Object value) {
    return 'Status: $value';
  }

  @override
  String get statusInProgress => 'Bezig';

  @override
  String get statusPending => 'Open';

  @override
  String get statusPendingLower => 'Open';

  @override
  String get statusPostponed => 'Uitgesteld';

  @override
  String get stop => 'Stoppen';

  @override
  String get stopServer => 'Server stoppen';

  @override
  String get stoppedLabel => 'Gestopt';

  @override
  String stuckSuffix(Object time) {
    return '$time VASTGELOPEN';
  }

  @override
  String get studioReviews => 'Studiobeoordelingen';

  @override
  String get submit => 'Versturen';

  @override
  String get submitting => 'Versturen...';

  @override
  String get suggestApiBackend => 'API en backend';

  @override
  String get suggestFeatureIntegration => 'Functies integreren';

  @override
  String get suggestFixFailures => 'Fouten herstellen';

  @override
  String get suggestGddAligned => 'Volgens het GDD';

  @override
  String get suggestImproveCodebase => 'Code verbeteren';

  @override
  String get suggestNextMilestone => 'Volgende mijlpaal';

  @override
  String get suggestPerformanceBoost => 'Betere prestaties';

  @override
  String get suggestRevenueIdeas => 'Ideeën voor inkomsten';

  @override
  String get suggestSecurityHardening => 'Beveiliging versterken';

  @override
  String get suggestTaskPrioritization => 'Taken prioriteren';

  @override
  String get suggestTestingQa => 'Testen en kwaliteit';

  @override
  String get suggestUserEngagement => 'Gebruikersbetrokkenheid';

  @override
  String get suggestUxPolish => 'UX-afwerking';

  @override
  String get suggestedForYou => 'Voorgesteld voor jou';

  @override
  String get summary => 'Samenvatting';

  @override
  String get supportDevelopment => 'Ontwikkeling steunen';

  @override
  String get supportDevelopmentDesc =>
      'Bevalt de app? Overweeg de ontwikkeling te steunen!';

  @override
  String get syncFailed => 'Synchroniseren mislukt';

  @override
  String syncedAgo(Object time) {
    return 'Gesynchroniseerd $time';
  }

  @override
  String get tapPlusToCreateAutomation =>
      'Tik op + om je eerste automatisering te maken';

  @override
  String get tapPlusToStartConversation =>
      'Tik op + om een gesprek te beginnen';

  @override
  String get tapToAddLongPressToEdit =>
      'Tik om toe te voegen, houd vast om te bewerken';

  @override
  String get tapToOpenLongPressToEdit =>
      'Tik om te openen, houd vast om te bewerken';

  @override
  String get tapToRedetectEngine =>
      'Tik om de engine opnieuw van schijf te herkennen';

  @override
  String taskLabelWith(Object task) {
    return 'Taak: $task';
  }

  @override
  String get taskOverview => 'Taakoverzicht';

  @override
  String get taskResetToPending => 'Taak teruggezet naar open';

  @override
  String get tasks => 'Taken';

  @override
  String get techDebtScan => 'Technische schuld zoeken';

  @override
  String get techDebtScanSubtitle => 'Te grote scripts, duplicaten, TODO\'s';

  @override
  String get techDebtTaskCreated => 'Taak voor technische schuld gemaakt';

  @override
  String get tellUsMore => 'Vertel ons meer';

  @override
  String get test => 'Testen';

  @override
  String get testConnection => 'Verbinding testen';

  @override
  String get testTaskCreated => 'Testtaak gemaakt';

  @override
  String get testing => 'Testen...';

  @override
  String get theme => 'Thema';

  @override
  String get thinking => 'Aan het nadenken...';

  @override
  String timeDaysAgo(Object days) {
    return '$days d geleden';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours u geleden';
  }

  @override
  String get timeJustNow => 'zojuist';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes min geleden';
  }

  @override
  String timeMonthsAgo(Object months) {
    return '$months mnd geleden';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return '$seconds s geleden';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return '$weeks w geleden';
  }

  @override
  String get titleHint => 'Titel';

  @override
  String get titleIsRequired => 'Titel is verplicht';

  @override
  String get trackAlpha => 'Alpha';

  @override
  String get trackBeta => 'Beta';

  @override
  String get trackInternal => 'Intern';

  @override
  String get trackProd => 'Prod.';

  @override
  String triggeredOfItems(Object done, Object total) {
    return '$done van $total items gestart';
  }

  @override
  String get tryChangingFilters =>
      'Probeer een ander categorie- of statusfilter';

  @override
  String get type => 'Type';

  @override
  String get typeBug => 'Bug';

  @override
  String get typeFeature => 'Functie';

  @override
  String typeFilterChip(Object value) {
    return 'Type: $value';
  }

  @override
  String get typeFix => 'Oplossing';

  @override
  String get typeIdea => 'Idee';

  @override
  String get typeIssue => 'Issue';

  @override
  String get updateAvailable => 'Update beschikbaar';

  @override
  String get updateAvailableBody =>
      'Er staat een nieuwe versie op GitHub.\nHaal de nieuwste code op en bouw opnieuw om bij te werken.';

  @override
  String get updateFailed => 'Update mislukt';

  @override
  String updatedAgo(Object time) {
    return 'bijgewerkt $time';
  }

  @override
  String updatedNamed(Object label) {
    return '$label bijgewerkt';
  }

  @override
  String get uploadToGooglePlay => 'Uploaden naar Google Play';

  @override
  String urgentCountLabel(Object count) {
    return '$count dringend';
  }

  @override
  String get urgentLabel => 'dringend';

  @override
  String get userFallback => 'Gebruiker';

  @override
  String get version => 'Versie';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => 'Mislukte taken bekijken';

  @override
  String get viewIssues => 'Issues bekijken';

  @override
  String get viewOnGitHub => 'Bekijken op GitHub';

  @override
  String get warningPublishesToAll =>
      'Let op: dit publiceert voor alle gebruikers!';

  @override
  String get webDeploy => 'Webpublicatie';

  @override
  String get webDeploySectionDesc =>
      'Bouw en publiceer de web-app via de server.';

  @override
  String get website => 'Website';

  @override
  String get whatIsThis => 'Wat is dit?';

  @override
  String get workOnAll => 'Aan alles werken';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n($count geblokkeerde item(s) worden overgeslagen.)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return 'De AI op alle $count openstaande item(s) starten?\nZe worden na elkaar verwerkt.';
  }

  @override
  String get workOnAllPending => 'Aan alle open items werken';

  @override
  String get workOnThis => 'Hieraan werken';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return '$agent starten voor:\n\"$title\"';
  }

  @override
  String get workerUrl => 'Worker-URL';

  @override
  String get workerUrlAutoDetected =>
      'Automatisch uit settings.json (alleen lezen)';

  @override
  String get workerUrlCopied => 'Worker-URL gekopieerd';

  @override
  String get workerUrlHelp =>
      'Je vindt deze URL in de desktop-app of bij je serverbeheerder';

  @override
  String get workerUrlSaved => 'Worker-URL opgeslagen';

  @override
  String get workerUrlSetHint =>
      'Stel cloudflare.worker_url in server/config/settings.json in';

  @override
  String get youreAllSet => 'Je bent er klaar voor!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet =>
      'Nog geen AGENTS.md. Tik op Toevoegen om projectinstructies voor de AI te schrijven.';

  @override
  String get cannotSaveEmptyAgentsMd =>
      'Een lege AGENTS.md kan niet worden opgeslagen';

  @override
  String get agentsMdSaved => 'AGENTS.md opgeslagen';

  @override
  String get reportEmailLabel => 'E-mail (optioneel)';

  @override
  String get reportEmailHint => 'je e-mailadres, als je antwoord wilt';

  @override
  String get reportEmailNote =>
      'Alleen gebruikt om deze melding te beantwoorden. Laat leeg om anoniem te blijven.';

  @override
  String get reportEmailInvalid => 'Dit lijkt geen e-mailadres te zijn.';

  @override
  String get reportReply => 'Antwoorden';

  @override
  String reportReplySubject(String app) {
    return 'Over je melding van $app';
  }

  @override
  String get navDelivery => 'Levering';

  @override
  String get navBuckets => 'Buckets';

  @override
  String get deliveryModeTooltip => 'Leveringsmodus';

  @override
  String get apiKeyRefusedBanner =>
      'API-sleutel geweigerd: tik om dit bij Instellingen te herstellen';

  @override
  String get errOffline => 'Server niet bereikbaar: controleer je verbinding';

  @override
  String get errTimeout =>
      'De server deed er te lang over: probeer het opnieuw';

  @override
  String errGatewayTimeout(int status) {
    return 'De server antwoordde niet op tijd (gateway-time-out $status)';
  }

  @override
  String errGateway(int status) {
    return 'De server is niet bereikbaar achter zijn gateway (fout $status): controleer of hij draait';
  }

  @override
  String errServer(int status) {
    return 'Serverfout ($status): probeer het later opnieuw';
  }

  @override
  String errUnauthorized(int status) {
    return 'Niet bevoegd ($status): controleer de API-sleutel bij Instellingen';
  }

  @override
  String errNotFound(int status) {
    return 'Niet gevonden op de server ($status)';
  }

  @override
  String errRateLimited(int status) {
    return 'Te veel verzoeken ($status): wacht even en probeer het opnieuw';
  }

  @override
  String errTooLarge(int status) {
    return 'Te groot voor de server ($status)';
  }

  @override
  String errRejected(int status) {
    return 'De server weigerde het verzoek ($status)';
  }

  @override
  String get errBadResponse =>
      'De server stuurde een antwoord dat de app niet kan lezen';

  @override
  String get errUnknown => 'Het verzoek is mislukt: probeer het opnieuw';

  @override
  String bucketsCounting(String bucket) {
    return '$bucket tellen...';
  }

  @override
  String get bucketsTakedownTitle => 'Weghalen (nieuw + oud)';

  @override
  String get bucketsDeleteForeverTitle => 'Definitief verwijderen';

  @override
  String bucketsDeleteWarning(int count) {
    return '$count objecten worden verwijderd. DIT KAN NIET ONGEDAAN WORDEN GEMAAKT.';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return '$count sleutels hebben geen tegenhanger in de oude tweeling: ze worden alleen uit deze bucket verwijderd.';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return 'Typ de bucketnaam om te bevestigen: $bucket';
  }

  @override
  String get bucketsTakedown => 'Weghalen';

  @override
  String bucketsDeleted(int count) {
    return '$count objecten verwijderd';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return '$count objecten verwijderd, $twin uit de oude tweeling';
  }

  @override
  String bucketsCopySource(String path) {
    return 'Bron: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return 'Bronmap: $path';
  }

  @override
  String get bucketsWholeBucket => '(hele bucket)';

  @override
  String get bucketsCopyNote =>
      'Het kopiëren gebeurt binnen de opslagdienst: er gaat niets via de telefoon.';

  @override
  String get bucketsTargetKey => 'Doelsleutel';

  @override
  String get bucketsTargetPrefix => 'Doelprefix';

  @override
  String bucketsCopyStarted(String op) {
    return 'Kopiëren gestart ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => 'Headers herstellen';

  @override
  String bucketsFixHeadersBody(String path) {
    return 'De Cache-Control-header van de objecten onder $path wordt gecontroleerd; een object dat afwijkt van de standaard wordt ter plekke herschreven (Content-Type blijft gelijk). Er wordt niets gedownload.\n\nPrefixen die bewust wijzigbaar zijn, worden overgeslagen.';
  }

  @override
  String bucketsFixStarted(String op) {
    return 'Herstel van headers gestart ($op)';
  }

  @override
  String get bucketsOperations => 'Bewerkingen';

  @override
  String get bucketsNoOperations => 'Nog geen bewerkingen';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  ok $ok  ·  mislukt $failed';
  }

  @override
  String get bucketsTwinDiffRunning => 'Verschil met de tweeling berekenen...';

  @override
  String get bucketsLocalDiffRunning => 'Lokaal verschil berekenen...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (oude tweeling)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return 'Lokale gepubliceerde map <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => 'Ontbreekt in de oude tweeling';

  @override
  String get bucketsMissingInBucket => 'Ontbreekt in de bucket';

  @override
  String get bucketsOnlyInLegacy => 'Alleen in de oude tweeling';

  @override
  String get bucketsOnlyInBucket => 'Alleen in de bucket';

  @override
  String get bucketsSizeMismatch => 'Grootte verschilt';

  @override
  String get bucketsUnmapped => 'Geen overeenkomst (geen regel)';

  @override
  String get bucketsDerived => 'Gemaakt in de bucket (miniaturen)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => 'Headers van deze map herstellen';

  @override
  String get bucketsDiffs => 'Verschillen';

  @override
  String get bucketsTwinDiff => 'Verschil met oude tweeling';

  @override
  String get bucketsLocalDiff => 'Verschil met lokale map';

  @override
  String get bucketsIntro =>
      'Een bucket is de opslag die naar zijn inhoud is genoemd. Tellen gebeurt op verzoek (alleen de lijst, er wordt niets gedownload).';

  @override
  String get bucketsBadgeLegacy => 'OUD';

  @override
  String get bucketsBadgePrivate => 'privé';

  @override
  String get bucketsBadgeContent => 'inhoud';

  @override
  String get bucketsNotCounted => 'niet geteld';

  @override
  String bucketsObjectCount(int count) {
    return '$count objecten';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return 'tweeling: $twin';
  }

  @override
  String get bucketsCount => 'Tellen';

  @override
  String get bucketsEmptyFolder => 'Deze map is leeg';

  @override
  String get bucketsTruncated => 'De lijst is afgekapt: open een kleinere map';

  @override
  String bucketsSelectedCount(int count) {
    return '$count geselecteerd';
  }

  @override
  String get bucketsClearSelection => 'Selectie wissen';

  @override
  String get bucketsTakedownTooltip => 'Weghalen (ook uit de oude tweeling)';

  @override
  String get bucketsSize => 'Grootte';

  @override
  String get bucketsContentType => 'Type';

  @override
  String get bucketsModified => 'Gewijzigd';

  @override
  String get bucketsNone => '(geen)';

  @override
  String get bucketsMutableOnPurpose =>
      'Bewust wijzigbaar: er geldt geen standaard';

  @override
  String bucketsHeaderOk(String kind) {
    return 'Voldoet aan de cachestandaard ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return 'Standaard: $expected';
  }

  @override
  String get bucketsLegacyTwin => 'Oude tweeling';

  @override
  String get bucketsAddressCopied => 'Adres gekopieerd';

  @override
  String get bucketsCopyAddress => 'Adres kopiëren';

  @override
  String get bucketsOpen => 'Openen';

  @override
  String get bucketsPrivateNoAddress =>
      'Deze bucket is privé: hij heeft geen openbaar adres';

  @override
  String get kindCard => 'Kaart';

  @override
  String get assetCodeMode => 'Codemodus';

  @override
  String get deliveryPoolNeverRan => 'nooit uitgevoerd';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (proef)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · $total afbeeldingen, $valid geldig, $tagged getagd, $failed mislukt';
  }

  @override
  String get reportErrEmpty => 'Schrijf eerst een bericht.';

  @override
  String get reportErrTooLarge =>
      'De bijlagen zijn te groot. Haal er een weg en probeer het opnieuw.';

  @override
  String deliverySavedLive(Object time) {
    return 'Opgeslagen en LIVE ($time): aantallen worden vernieuwd';
  }

  @override
  String get deliveryReindexTitle => 'Metadata opnieuw lezen';

  @override
  String get deliveryReindexBody =>
      'Voor afbeeldingen waarvan de EXIF in de bucket is gewijzigd. Typ de bestandsnamen met komma\'s ertussen (bijv. 12.jpg, 340.jpg); laat leeg om ALLES in Generic opnieuw te lezen (~1500 bestanden, een paar minuten).';

  @override
  String get deliveryReindexNames => 'Bestandsnamen';

  @override
  String get deliveryReindexAction => 'Lezen';

  @override
  String deliveryReindexed(Object count) {
    return '$count afbeeldingen opnieuw gelezen: manifesten vernieuwd';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return '$count afbeeldingen opnieuw gelezen, $missing niet gevonden: manifesten vernieuwd';
  }

  @override
  String get deliveryDryRunStarted =>
      'Proef gestart: levert alleen een rapport op';

  @override
  String get deliveryNormalizeStarted => 'Normaliseren gestart';

  @override
  String get deliveryCancelRequested => 'Annuleren aangevraagd';

  @override
  String get deliveryNeverSaved => 'nooit opgeslagen';

  @override
  String get deliveryPoolJigsaw => 'Jigsaw-verzameling';

  @override
  String get deliveryPoolCards => 'Kaarten';

  @override
  String get deliveryPoolEvents => 'Evenementen';

  @override
  String get deliveryEvent => 'Evenement';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return 'Verzameling $pool: $total afbeeldingen, $tagged getagd, $untagged zonder tag';
  }

  @override
  String get deliverySaveBeforeSwitch =>
      'Sla je wijzigingen op voordat je van verzameling wisselt.';

  @override
  String get deliveryReindexTooltip =>
      'Metadata opnieuw lezen (als de EXIF is gewijzigd)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return 'Laatste regel: $time  ·  standaard geleverd: $served / $total';
  }

  @override
  String get deliveryIntro =>
      'Schakelaar UIT = afbeeldingen met die waarde verdwijnen uit het manifest. Opslaan is meteen live en filtert nu ELKE collectie / elk deck; een item dat de regels missen, sluit je af met de blokkeerlijst.';

  @override
  String get deliveryNormalizeTitle => 'Normaliseren: ontbrekende tags maken';

  @override
  String get deliveryDryRun => 'Proef';

  @override
  String get deliveryNormalizeNoStatus =>
      'Status niet beschikbaar: de server antwoordde niet op /api/normalize/status';

  @override
  String deliveryIndex(Object index) {
    return 'Index: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return 'Laatste uitvoering: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => 'alle apps (algemeen)';

  @override
  String deliveryBlockTitle(Object scope) {
    return 'Blokkeren · $scope';
  }

  @override
  String get deliveryOpenList => 'Lijst openen';

  @override
  String get deliveryBlockIntro =>
      'Een algemene blokkering geldt in ELKE app; kies een app om alleen daar te blokkeren. Wordt NA de regels toegepast.';

  @override
  String get deliveryBlockEmpty =>
      'Niets te blokkeren in deze verzameling (de bucket is leeg).';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return '$count items · $tagged/$count getagd';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return '$count items · $tagged/$count getagd · ALLES GEBLOKKEERD';
  }

  @override
  String get deliveryAppsHint =>
      'Apps: tik om de regel van die app te bewerken';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return 'Standaard  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      'Standaardregel: oude versies die geen ?app= sturen en apps zonder eigen regel';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return 'Eigen regel voor $app';
  }

  @override
  String get deliveryCustomRuleOn =>
      'Zet uit om terug te gaan naar de standaard';

  @override
  String get deliveryCustomRuleOff =>
      'Uit: de standaardregel geldt. Aanzetten begint met een kopie van de standaard.';

  @override
  String get deliveryScopeTitle => 'Alleen de gekozen collecties';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return '$selected/$total collecties: nieuw gepubliceerde komen NIET bij deze app';
  }

  @override
  String get deliveryScopeOff =>
      'Uit: elke nieuw gepubliceerde collectie komt ook bij deze app';

  @override
  String get deliveryScopeNone =>
      'Niets gekozen: een lege lijst wordt niet opgeslagen, de regel gaat terug naar \"alle\".';

  @override
  String get deliveryRulesEnabled => 'Regels aan';

  @override
  String get deliveryRulesEnabledHint => 'Uit = deze regels filteren niets';

  @override
  String get deliveryServeUntagged => 'Afbeeldingen zonder tag leveren';

  @override
  String deliveryUntaggedCount(Object count) {
    return '$count afbeeldingen hebben geen metadata';
  }

  @override
  String get deliveryQuick => 'Snel:';

  @override
  String deliveryOffCount(Object count) {
    return '$count uit';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · $count waarden';
  }

  @override
  String get deliveryUnsaved => 'Er zijn niet-opgeslagen wijzigingen';

  @override
  String get deliveryInSync => 'Gelijk aan de server';

  @override
  String get deliverySavePublish => 'Opslaan en publiceren';

  @override
  String get notesTab => 'Notities';

  @override
  String get filterUnread => 'Ongelezen';

  @override
  String get noNotices => 'Nog geen notities';

  @override
  String get noUnreadNotices => 'Geen ongelezen notities';

  @override
  String get markUnread => 'Markeren als ongelezen';

  @override
  String get deleteNoticeTitle => 'Notitie verwijderen?';

  @override
  String get deleteNoticeBody => 'Deze notitie wordt definitief verwijderd.';

  @override
  String get usersTitle => 'Gebruikers';

  @override
  String get usersManage => 'Gebruikers beheren';

  @override
  String get usersManageSubtitle =>
      'Lid toevoegen, nieuwe sleutel geven, sleutel uitzetten';

  @override
  String get agbAccountTitle => 'Serveraccount';

  @override
  String signedInAs(Object name) {
    return 'Ingelogd als $name';
  }

  @override
  String get roleAdmin => 'Beheerder';

  @override
  String get roleMember => 'Lid';

  @override
  String get usersAddMember => 'Lid toevoegen';

  @override
  String get usersName => 'Naam';

  @override
  String get usersProjectsRoot => 'Projectmap op de server';

  @override
  String get usersProjectsRootHint =>
      'Nieuwe apps van dit lid worden in deze map gemaakt';

  @override
  String get usersCreate => 'Maken';

  @override
  String get usersNameRequired => 'Voer een naam in';

  @override
  String usersKeyTitle(Object name) {
    return 'Sleutel voor $name';
  }

  @override
  String get usersKeyOnce =>
      'Deze sleutel is maar één keer te zien. Kopieer hem nu en stuur hem privé.';

  @override
  String get usersCopyKey => 'Sleutel kopiëren';

  @override
  String get usersKeyCopied => 'Gekopieerd';

  @override
  String get usersScanToPair =>
      'Op de telefoon van het lid: Instellingen > QR scannen om te koppelen.';

  @override
  String usersAppCount(int count) {
    return 'Apps: $count';
  }

  @override
  String get usersInactive => 'Inactief';

  @override
  String get usersDeactivate => 'Deactiveren';

  @override
  String usersDeactivateTitle(Object name) {
    return '$name deactiveren?';
  }

  @override
  String get usersDeactivateBody =>
      'De sleutel werkt meteen niet meer. De apps blijven op de server staan.';

  @override
  String get usersRotateKey => 'Nieuwe sleutel';

  @override
  String usersRotateTitle(Object name) {
    return '$name een nieuwe sleutel geven?';
  }

  @override
  String get usersRotateBody => 'De huidige sleutel werkt meteen niet meer.';

  @override
  String get usersEmpty => 'Nog geen gebruikers';

  @override
  String buildStartedBy(Object name) {
    return 'Gestart door $name';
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
  String get storeNotOnStore => 'nog niet in de store';

  @override
  String get storeNotChecked => 'nog niet gecontroleerd';

  @override
  String get trackProduction => 'Productie';

  @override
  String get trackLive => 'Live';

  @override
  String get trackApproved => 'Goedgekeurd, klaar voor release';

  @override
  String get storeNotReleasedYet => 'Nog niet uitgebracht';

  @override
  String get trackReview => 'In beoordeling';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => 'Wordt voorbereid';

  @override
  String get storeRefreshStatus => 'Storestatus vernieuwen';

  @override
  String storeLastChecked(Object time) {
    return 'Laatst gecontroleerd $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return 'Laatste controle mislukt: $error';
  }

  @override
  String get storeShowDetails => 'Storedetails tonen';

  @override
  String get storeHideDetails => 'Storedetails verbergen';

  @override
  String get storeNoBuildAttached => 'geen build gekoppeld';

  @override
  String storeActionFailed(Object error) {
    return 'Mislukt: $error';
  }

  @override
  String get promoteToProduction => 'Naar productie brengen';

  @override
  String get promoteChooseSource => 'Welke track gaat naar productie?';

  @override
  String promoteBody(Object version, Object track) {
    return 'Versie $version van $track gaat naar productie voor alle gebruikers. Er wordt niets opnieuw gebouwd.';
  }

  @override
  String get promoteNoSource =>
      'Geen enkele track heeft een live release om door te zetten.';

  @override
  String get promoteConfirm => 'Doorzetten';

  @override
  String promoteDone(Object version, Object track) {
    return 'Versie $version staat nu op $track.';
  }

  @override
  String get submitForReview => 'Indienen voor beoordeling';

  @override
  String get submitReviewTitle => 'Indienen bij App Review?';

  @override
  String submitReviewBody(Object version) {
    return 'Versie $version gaat ter beoordeling naar Apple. Na goedkeuring kan die voor elke App Store-gebruiker live gaan. Dit is vanuit deze app niet terug te draaien.';
  }

  @override
  String get submitReviewConfirm => 'Ja, indienen';

  @override
  String submitReviewDone(Object version) {
    return 'Versie $version is ingediend voor beoordeling.';
  }

  @override
  String get tryDemo => 'Demo proberen';

  @override
  String get tryDemoSubtitle =>
      'Bekijk elk scherm met voorbeeldgegevens. Geen server nodig.';

  @override
  String get demoBanner => 'Demo: voorbeeldgegevens, acties zijn gesimuleerd';

  @override
  String get exitDemo => 'Demo verlaten';

  @override
  String get signInWithApple => 'Log in met Apple';

  @override
  String get continueWithoutAccount => 'Doorgaan zonder account';

  @override
  String get continueWithoutAccountHint =>
      'Alles werkt. Je serverlijst blijft op dit apparaat; je kunt later inloggen bij Instellingen.';

  @override
  String get appleAccount => 'Apple-account';

  @override
  String get appleAccountHint =>
      'Bewaart je serverlijst bij je Apple ID, zodat een nieuw apparaat je servers terugvindt.';

  @override
  String get deleteAccount => 'Account verwijderen';

  @override
  String get deleteAccountTitle => 'Je account verwijderen?';

  @override
  String get deleteAccountBody =>
      'Je opgeslagen serverlijst wordt van onze server verwijderd en Log in met Apple wordt voor AGB ingetrokken. Je AGB-server en je projecten blijven ongemoeid.';

  @override
  String get accountDeleted => 'Account verwijderd';

  @override
  String get storeNotAvailable => 'Store niet beschikbaar';

  @override
  String get storesTitle => 'Stores';

  @override
  String get storesHint =>
      'AGB bouwt en uploadt alleen voor de stores die aan staan. Uit = geweigerd, wie het ook vraagt.';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => 'Apps laden mislukt';

  @override
  String get savedServersUnavailable =>
      'Je opgeslagen servers konden niet worden gelezen. Voer het adres zelf in of probeer het later opnieuw.';

  @override
  String get uploadToBothStores => 'Uploaden naar Google Play en de App Store';

  @override
  String get uploadToAppStore => 'Uploaden naar TestFlight / App Store';

  @override
  String get deployToBothStoresBody =>
      'De app wordt direct in productie uitgebracht op Google Play en in de App Store.';

  @override
  String get deployStatusUnreachable =>
      'De server antwoordt niet. Nieuwe poging...';

  @override
  String get buildStarted => 'Build gestart';

  @override
  String get serverResetDone => 'Server herstart';

  @override
  String get phaseQueued => 'In wachtrij';

  @override
  String get phaseWaiting => 'Wachten';

  @override
  String get phasePreparing => 'Voorbereiden';

  @override
  String get phaseBuilding => 'Bouwen';

  @override
  String get phaseUploading => 'Uploaden';

  @override
  String get phaseFixing => 'Herstellen';

  @override
  String get appleAppId => 'Apple-app-ID';

  @override
  String get agentDefault => 'de standaardagent';

  @override
  String get priorityUrgent => 'Dringend';

  @override
  String get priorityHigh => 'Hoog';

  @override
  String get priorityNormal => 'Normaal';

  @override
  String get priorityLow => 'Laag';

  @override
  String get levelError => 'Fout';

  @override
  String get levelWarning => 'Waarschuwing';

  @override
  String get levelSuccess => 'Gelukt';

  @override
  String get levelInfo => 'Info';

  @override
  String get unknownApp => 'Onbekende app';

  @override
  String get updateRepoNotFound => 'De projectmap is niet gevonden';

  @override
  String get updateAlreadyCurrent => 'Al bijgewerkt';

  @override
  String get openAppStoreConnect => 'App Store Connect openen';

  @override
  String get openGooglePlay => 'Google Play openen';

  @override
  String get themeNavy => 'Marineblauw';

  @override
  String get themeLight => 'Licht';

  @override
  String get themePink => 'Roze';
}
