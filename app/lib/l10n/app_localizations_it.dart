// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get about => 'Informazioni';

  @override
  String get aboutApp => 'App';

  @override
  String actionTriggered(Object action) {
    return '$action avviato';
  }

  @override
  String get add => 'Aggiungi';

  @override
  String agentLabelWith(Object agent) {
    return 'Agente: $agent';
  }

  @override
  String get agentLocal => 'Locale';

  @override
  String get agentNone => 'Nessuno';

  @override
  String get agentRunsOnServer =>
      'L\'agente lavora sul server con accesso al progetto';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return '$agent avviato per \"$title\"';
  }

  @override
  String get aiAgent => 'Agente IA';

  @override
  String get aiAgentUpdated => 'Agente IA aggiornato';

  @override
  String get aiResponse => 'Risposta dell\'IA';

  @override
  String get allApps => 'Tutte le app';

  @override
  String get allAppsCompletedOrPostponed =>
      'Tutte le app sono completate o rimandate';

  @override
  String get allAppsHaveAutomations => 'Tutte le app hanno già un\'automazione';

  @override
  String get allAppsHint => 'Tutte le app';

  @override
  String get allPendingBlocked =>
      'Tutti gli elementi in attesa sono bloccati da dipendenze';

  @override
  String get apiConnection => 'Connessione API';

  @override
  String get apiUrlSaved => 'URL dell\'API salvato';

  @override
  String get appCreated => 'App creata!';

  @override
  String get appDetail => 'Dettagli dell\'app';

  @override
  String get appFallback => 'App';

  @override
  String get appNameHint => 'Nome dell\'app (es. My Game)';

  @override
  String get appStatusBuilding => 'in compilazione';

  @override
  String get appStatusDeploying => 'in pubblicazione';

  @override
  String get appStatusError => 'errore';

  @override
  String get appStatusFixing => 'in correzione';

  @override
  String get appStatusIdle => 'inattiva';

  @override
  String get appStatusPublished => 'pubblicata';

  @override
  String get appStatusQueued => 'in coda';

  @override
  String get appStatusUploading => 'in caricamento';

  @override
  String get appStatusWorking => 'al lavoro';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc =>
      'App mobile/desktop con pubblicazione su Google Play';

  @override
  String get appTypeGodotDesc =>
      'Progetto di gioco con piattaforme di esportazione (Windows, Android, Web)';

  @override
  String get appTypePhaserDesc =>
      'Gioco in Phaser 3 + TypeScript, confezionato come AAB Android con Capacitor';

  @override
  String get appTypePythonDesc =>
      'Progetto Python con esecuzione di script e gestione di pip';

  @override
  String get appTypeWebDesc => 'App web con pubblicazione su hosting statico';

  @override
  String get apps => 'App';

  @override
  String get archivedLabel => 'archiviato';

  @override
  String get artAndAssets => 'Grafica e risorse';

  @override
  String get artBible => 'Bibbia grafica';

  @override
  String get artBibleCardSubtitle => 'Documento guida dell\'identità visiva';

  @override
  String get artBibleHint =>
      'Identità, palette (hex), tipografia, divieti, specifiche tecniche...';

  @override
  String get artBibleSaved => 'Bibbia grafica salvata';

  @override
  String get artBibleShort => 'Bibbia grafica';

  @override
  String get artBibleSubtitle =>
      'Guida dell\'identità visiva: palette, tipografia, stili vietati. Ogni attività sulle risorse la usa come riferimento.';

  @override
  String get artBibleTaskCreated => 'Attività per la bibbia grafica creata';

  @override
  String artBibleTitle(Object app) {
    return 'Bibbia grafica - $app';
  }

  @override
  String get askAQuestionHint => 'Fai una domanda...';

  @override
  String get askAgent => 'Chiedi all\'agente';

  @override
  String get askAnythingAboutYourApps => 'Chiedi qualsiasi cosa sulle tue app';

  @override
  String get assetAudit => 'Controllo risorse';

  @override
  String get assetAuditSubtitle => 'Riferimenti rotti, file orfani, segnaposto';

  @override
  String get assetAuditTaskCreated => 'Attività di controllo risorse creata';

  @override
  String get assetSpecTaskCreated =>
      'Attività per le specifiche delle risorse creata';

  @override
  String get assetSpecs => 'Specifiche risorse';

  @override
  String get assetSpecsSubtitle => 'Prompt per ogni risorsa dalla bibbia';

  @override
  String get attachments => 'Allegati';

  @override
  String attachmentsCount(Object count) {
    return 'Allegati ($count)';
  }

  @override
  String get automationCreated => 'Automazione creata';

  @override
  String get automationStateStarted => 'avviata';

  @override
  String get automationStateStopped => 'fermata';

  @override
  String automationToggled(Object app, Object state) {
    return '$app $state';
  }

  @override
  String get automationUpdated => 'Automazione aggiornata';

  @override
  String get back => 'Indietro';

  @override
  String get backend => 'Backend';

  @override
  String get balanceCheck => 'Controllo del bilanciamento';

  @override
  String get balanceCheckSubtitle => 'Economia, progressione, ricompense';

  @override
  String get balanceCheckTaskCreated => 'Attività di bilanciamento creata';

  @override
  String batchRunError(Object error) {
    return 'Errore durante l\'esecuzione in serie: $error';
  }

  @override
  String blockedByList(Object ids) {
    return 'bloccato da $ids';
  }

  @override
  String blockedByTask(Object id) {
    return 'Bloccato da #$id';
  }

  @override
  String blockedCountLabel(Object count) {
    return '$count bloccati';
  }

  @override
  String blockerNotInList(Object id) {
    return 'L\'attività #$id non è nell\'elenco attuale (archiviata o eliminata)';
  }

  @override
  String get brainstormAndCreate => 'Brainstorming e creazione';

  @override
  String get brainstormConceptHint =>
      'Idea di partenza (es. \"gioco idle con le formiche\", \"puzzle con la gravità\")';

  @override
  String get brainstormCreated =>
      'Progetto creato con un\'attività di brainstorming!';

  @override
  String get brainstormDesc =>
      'Crea un nuovo progetto con un\'attività di brainstorming. Quando viene eseguita, l\'IA genera un GDD completo e le prime attività.';

  @override
  String get brainstormNameHint =>
      'Nome del progetto (facoltativo, può proporlo l\'IA)';

  @override
  String get brainstormNewGame => 'Idea per un nuovo gioco';

  @override
  String get build => 'Build';

  @override
  String get buildAndDeploy => 'Compila e pubblica';

  @override
  String get buildCancelled => 'Build annullata';

  @override
  String get buildFailedLabel => 'build non riuscita';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => 'Tipo di build';

  @override
  String get builds => 'Build';

  @override
  String builtCount(Object count) {
    return 'Compilate ($count)';
  }

  @override
  String get buyMeACoffee => 'Offrimi un caffè';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return 'Offrimi un caffè  $price';
  }

  @override
  String get cancel => 'Annulla';

  @override
  String get cannotReachServer => 'Server non raggiungibile';

  @override
  String cannotReachServerWith(Object error) {
    return 'Server non raggiungibile: $error';
  }

  @override
  String get cannotSaveEmptyArtBible =>
      'Impossibile salvare una bibbia grafica vuota';

  @override
  String get cannotSaveEmptyClaudeMd =>
      'Impossibile salvare un CLAUDE.md vuoto';

  @override
  String get cannotSaveEmptyDesignDoc =>
      'Impossibile salvare un documento di design vuoto';

  @override
  String get catBugsCrashes => 'Bug e arresti anomali';

  @override
  String get catCodeStyle => 'Stile del codice';

  @override
  String get catDeadCode => 'Codice inutilizzato';

  @override
  String get catErrorHandling => 'Gestione degli errori';

  @override
  String get catMemory => 'Memoria';

  @override
  String get categoryAccessibility => 'Accessibilità';

  @override
  String get categoryBug => 'Bug';

  @override
  String get categoryFeatures => 'Funzioni';

  @override
  String get categoryMonetization => 'Monetizzazione';

  @override
  String get categoryOther => 'Altro';

  @override
  String get categoryGameRequest => 'Richiesta di gioco';

  @override
  String get filterGameRequests => 'Giochi';

  @override
  String get gameRequestsEmpty => 'Ancora nessuna richiesta di giochi';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count richieste',
      one: '1 richiesta',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => 'Cosa hanno scritto i giocatori';

  @override
  String get categoryPerformance => 'Prestazioni';

  @override
  String get categorySecurity => 'Sicurezza';

  @override
  String get categorySuggestion => 'Suggerimento';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return '$count caratteri';
  }

  @override
  String get chatHistory => 'Cronologia chat';

  @override
  String get chatLogs => 'Segnalazioni';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return '$count messaggi • $date';
  }

  @override
  String get checkBugsCrashes => 'Bug e arresti anomali';

  @override
  String get checkCodeStyle => 'Stile del codice';

  @override
  String get checkDeadCode => 'Codice inutilizzato';

  @override
  String get checkErrorHandling => 'Gestione degli errori';

  @override
  String get checkMemoryLeaks => 'Perdite di memoria';

  @override
  String get checkPerformanceIssues => 'Problemi di prestazioni';

  @override
  String get checkSecurityVulnerabilities => 'Vulnerabilità di sicurezza';

  @override
  String get checksToRun => 'Controlli da eseguire:';

  @override
  String get claudeMdHint =>
      'Convenzioni del progetto, comandi di build, regole...';

  @override
  String get claudeMdSaved => 'CLAUDE.md salvato';

  @override
  String get claudeMdSubtitle =>
      'Istruzioni del progetto per gli agenti IA che lavorano su questa app.';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => 'Cancella';

  @override
  String get clearFilters => 'Rimuovi filtri';

  @override
  String get clearMessages => 'Cancella messaggi';

  @override
  String clearMessagesConfirm(Object count) {
    return 'Eliminare tutti i $count messaggi di questa chat?';
  }

  @override
  String get close => 'Chiudi';

  @override
  String get codeCheck => 'Controllo del codice';

  @override
  String get codeCheckBody =>
      'Verrà creata un\'attività con cui l\'agente IA esamina il codice e segnala ciò che trova come problemi.';

  @override
  String get codeCheckRequested => 'Controllo del codice richiesto';

  @override
  String get codeCheckResults => 'Risultati del controllo del codice';

  @override
  String get codeReview => 'Revisione del codice';

  @override
  String get codeReviewSubtitle => 'Bug, arresti anomali, qualità del codice';

  @override
  String get complete => 'Completa';

  @override
  String completedCount(Object count) {
    return 'Completate ($count)';
  }

  @override
  String get connectToYourServer => 'Collegati al tuo server';

  @override
  String get connectYourPhone => 'Collega il telefono';

  @override
  String get connectedSuccessfully => 'Connessione riuscita';

  @override
  String connectedTo(Object server) {
    return 'Connesso a $server';
  }

  @override
  String get connecting => 'Connessione...';

  @override
  String get connectionFailed => 'Connessione non riuscita';

  @override
  String get connectionSuccessful => 'Connessione riuscita!';

  @override
  String get connectionTimedOut => 'Tempo di connessione scaduto';

  @override
  String get consistencyCheck => 'Controllo di coerenza';

  @override
  String get consistencyCheckSubtitle => 'Differenze tra GDD, codice e dati';

  @override
  String get consistencyCheckTaskCreated => 'Attività di coerenza creata';

  @override
  String get console => 'Console';

  @override
  String get contentAudit => 'Controllo dei contenuti';

  @override
  String get contentAuditSubtitle => 'Livelli, personaggi, oggetti, testi';

  @override
  String get contentAuditTaskCreated => 'Attività sui contenuti creata';

  @override
  String get continueLabel => 'Continua';

  @override
  String get control => 'Controllo';

  @override
  String get copiedToClipboard => 'Copiato negli appunti';

  @override
  String copiedToClipboardNamed(Object label) {
    return '$label: copiato negli appunti';
  }

  @override
  String get copy => 'Copia';

  @override
  String get copyAiResponse => 'Copia risposta dell\'IA';

  @override
  String get copyDescription => 'Copia descrizione';

  @override
  String get copyTitle => 'Copia titolo';

  @override
  String get copyUrl => 'Copia URL';

  @override
  String get couldNotDownloadPdf => 'Impossibile scaricare il PDF';

  @override
  String get couldNotLoadBuildTargets => 'Impossibile caricare i tipi di build';

  @override
  String get couldNotLoadDirectives => 'Impossibile caricare le direttive';

  @override
  String get couldNotOpenLink => 'Impossibile aprire il link';

  @override
  String couldNotOpenPdf(Object error) {
    return 'Impossibile aprire il PDF: $error';
  }

  @override
  String get couldNotOpenPicker => 'Impossibile aprire il selettore.';

  @override
  String get create => 'Crea';

  @override
  String get createApp => 'Crea app';

  @override
  String get createFirstApp => 'Crea la tua prima app per iniziare';

  @override
  String get createIssue => 'Crea problema';

  @override
  String createdAgo(Object time) {
    return 'creato $time';
  }

  @override
  String get creating => 'Creazione...';

  @override
  String criticalCount(Object count) {
    return '$count critici';
  }

  @override
  String get customAutomationPromptHint =>
      'Prompt di automazione personalizzato...';

  @override
  String get customPrompt => 'Prompt personalizzato';

  @override
  String get dashboard => 'Panoramica';

  @override
  String get delete => 'Elimina';

  @override
  String get deleteAutomation => 'Elimina automazione';

  @override
  String deleteAutomationConfirm(Object app) {
    return 'Rimuovere l\'automazione di $app?';
  }

  @override
  String get deleteChat => 'Elimina chat';

  @override
  String get deleteChatConfirm => 'Eliminare questa conversazione?';

  @override
  String deleteConfirmTitled(Object title) {
    return 'Eliminare \"$title\"?\nL\'operazione non può essere annullata.';
  }

  @override
  String get deleteFailed => 'Eliminazione non riuscita';

  @override
  String get deleteReportBody =>
      'La segnalazione e i suoi screenshot vengono eliminati per sempre.';

  @override
  String get deleteReportTitle => 'Eliminare la segnalazione?';

  @override
  String get deleted => 'Eliminato';

  @override
  String get dependsOn => 'Dipende da';

  @override
  String get deploy => 'Pubblica';

  @override
  String get deployToProduction => 'Pubblica in produzione';

  @override
  String get deployToProductionBody =>
      'L\'app viene compilata e pubblicata per TUTTI gli utenti su Google Play.\n\nAssicurati di averla prima provata su internal/beta.';

  @override
  String get deployToProductionTitle => 'Pubblicare in produzione?';

  @override
  String get descriptionHint => 'Descrizione...';

  @override
  String get designDoc => 'Doc di design';

  @override
  String get designDocHint =>
      'Descrivi la visione, le funzioni e gli obiettivi dell\'app...';

  @override
  String get designDocSaved => 'Documento di design salvato';

  @override
  String get designDocShort => 'Documento di design';

  @override
  String get designDocSubtitle =>
      'L\'IA lo userà come contesto per tutto il lavoro su questa app.';

  @override
  String designDocTitle(Object app) {
    return 'Documento di design - $app';
  }

  @override
  String get designDocument => 'Documento di design';

  @override
  String get designReview => 'Revisione del design';

  @override
  String get designReviewSubtitle => 'Esame di GDD, meccaniche e UX';

  @override
  String get designReviewTaskCreated =>
      'Attività di revisione del design creata';

  @override
  String get details => 'Dettagli';

  @override
  String get detectingServer => 'Ricerca del server...';

  @override
  String get developer => 'Sviluppatore';

  @override
  String get directServerUrlLan => 'URL diretto del server (LAN)';

  @override
  String get directiveHistory => 'Cronologia delle direttive';

  @override
  String get dismiss => 'Ignora';

  @override
  String get display => 'Schermo';

  @override
  String get doIt => 'Fallo';

  @override
  String get done => 'Fatto';

  @override
  String doneOfTotal(Object done, Object total) {
    return '$done / $total fatte';
  }

  @override
  String durationLabelWith(Object seconds) {
    return 'Durata: ${seconds}s';
  }

  @override
  String get edit => 'Modifica';

  @override
  String editNamed(Object label) {
    return 'Modifica $label';
  }

  @override
  String editTitleNamed(Object app) {
    return 'Modifica: $app';
  }

  @override
  String get editWorkerUrl => 'Modifica URL del Worker';

  @override
  String get engine => 'Motore';

  @override
  String engineChanged(Object previous, Object current) {
    return 'Motore cambiato: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return 'Motore confermato: $engine';
  }

  @override
  String get engineDetectionFailed => 'Rilevamento del motore non riuscito';

  @override
  String get enhance => 'Migliora';

  @override
  String get enhanceConfirmBody =>
      'L\'IA riscriverà il documento. L\'operazione non può essere annullata.';

  @override
  String enhanceConfirmTitle(Object label) {
    return 'Migliorare $label?';
  }

  @override
  String enhanceError(Object label, Object error) {
    return '$label: errore nel miglioramento: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return '$label: miglioramento avviato sul server...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return '$label: migliorato';
  }

  @override
  String get enhancementFailed => 'Miglioramento non riuscito';

  @override
  String get enterConceptOrName => 'Inserisci un\'idea o il nome del progetto';

  @override
  String get enterServerUrlDesc =>
      'Inserisci l\'URL del tuo server Auto Game Builder';

  @override
  String get enterUrlInPhoneApp =>
      'Inserisci questo URL nell\'app del telefono per collegarti da remoto';

  @override
  String get enterValidUrl =>
      'Inserisci un URL valido (es. http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc =>
      'Inserisci l\'URL del tuo Worker per collegarti da remoto';

  @override
  String errorWithMessage(Object error) {
    return 'Errore: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return 'Ogni $minutes min';
  }

  @override
  String exitLabelWith(Object code) {
    return 'Uscita: $code';
  }

  @override
  String get expandFoldersOrCreate =>
      'Apri le cartelle qui sotto o crea una nuova app';

  @override
  String get failed => 'Non riuscito';

  @override
  String failedCountLabel(Object count) {
    return '$count non riusciti';
  }

  @override
  String get failedToBrainstorm => 'Brainstorming non riuscito';

  @override
  String get failedToCreateApp => 'Creazione dell\'app non riuscita';

  @override
  String get failedToCreateItem => 'Creazione dell\'elemento non riuscita';

  @override
  String get failedToCreateTestTask =>
      'Creazione dell\'attività di test non riuscita';

  @override
  String get failedToDelete => 'Eliminazione non riuscita';

  @override
  String get failedToLoadApp => 'Caricamento dell\'app non riuscito';

  @override
  String get failedToLoadAutomations =>
      'Caricamento delle automazioni non riuscito';

  @override
  String get failedToLoadLogs => 'Caricamento dei log non riuscito';

  @override
  String get failedToLoadTasks => 'Caricamento delle attività non riuscito';

  @override
  String failedToLoadWithError(Object error) {
    return 'Caricamento non riuscito: $error';
  }

  @override
  String get failedToRefreshApp => 'Aggiornamento dell\'app non riuscito';

  @override
  String get failedToRequestCodeCheck =>
      'Richiesta del controllo del codice non riuscita';

  @override
  String get failedToRequestIdeas => 'Richiesta di idee non riuscita';

  @override
  String get failedToReset => 'Ripristino non riuscito';

  @override
  String get failedToRunTask => 'Esecuzione dell\'attività non riuscita';

  @override
  String failedToSave(Object error) {
    return 'Salvataggio non riuscito: $error';
  }

  @override
  String get failedToStartReupload => 'Nuovo caricamento non avviato';

  @override
  String failedToStartServer(Object error) {
    return 'Avvio del server non riuscito: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return 'Avvio non riuscito: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return '$action: avvio non riuscito';
  }

  @override
  String get failedToTriggerRun => 'Esecuzione non avviata';

  @override
  String get failedToUpdate => 'Aggiornamento non riuscito';

  @override
  String get failedToUpdateAiAgent =>
      'Aggiornamento dell\'agente IA non riuscito';

  @override
  String get failedToUpdateMcp => 'Aggiornamento di MCP non riuscito';

  @override
  String get favoritesOnly => 'Solo preferiti';

  @override
  String get feedback => 'Feedback';

  @override
  String fileTooLarge(Object max, Object files) {
    return 'Troppo grande (max $max MB): $files';
  }

  @override
  String get filterAll => 'Tutti';

  @override
  String get filterClosed => 'Chiusi';

  @override
  String get filterOpen => 'Aperti';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count risultati',
      one: '1 risultato',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return 'fatto $time';
  }

  @override
  String finishedFailedAgo(Object time) {
    return 'non riuscito $time';
  }

  @override
  String forceRefreshFailed(Object error) {
    return 'Aggiornamento forzato non riuscito: $error';
  }

  @override
  String get forceRefreshTooltip =>
      'Aggiorna tutto dal server (svuota la cache locale)';

  @override
  String get fullAutoMode => 'Modalità automatica completa';

  @override
  String get fullAutoModeOn =>
      'L\'IA legge le attività, corregge, genera nuove idee e ripete';

  @override
  String get generate => 'Genera';

  @override
  String get generateIdeas => 'Genera idee';

  @override
  String get generateIdeasHint => 'es. \"Idee per migliorare l\'interfaccia\"';

  @override
  String get genre => 'Genere';

  @override
  String get genreAction => 'Azione';

  @override
  String get genreAny => 'Qualsiasi';

  @override
  String get genreArcade => 'Arcade';

  @override
  String get genreCardGame => 'Gioco di carte';

  @override
  String get genreIdleClicker => 'Idle/Clicker';

  @override
  String get genrePuzzle => 'Puzzle';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => 'Simulazione';

  @override
  String get genreStrategy => 'Strategia';

  @override
  String get genreTowerDefense => 'Tower defense';

  @override
  String get getStarted => 'Inizia';

  @override
  String get googleAccount => 'Account Google';

  @override
  String get hide => 'Nascondi';

  @override
  String highCount(Object count) {
    return '$count alti';
  }

  @override
  String get ideaGenerationRequested => 'Generazione di idee richiesta';

  @override
  String get installed => 'installata';

  @override
  String get intervalMinLabel => 'Intervallo (min): ';

  @override
  String get invalidQrData => 'Dati del codice QR non validi';

  @override
  String get issueCreated => 'Problema creato';

  @override
  String get issueTitleHint => 'Titolo del problema';

  @override
  String get issues => 'Problemi';

  @override
  String get itemCreated => 'Elemento creato';

  @override
  String get justNow => 'Proprio ora';

  @override
  String get language => 'Lingua';

  @override
  String get later => 'Più tardi';

  @override
  String get links => 'Link';

  @override
  String get loginTagline =>
      'Gestisci i tuoi progetti di giochi ovunque ti trovi';

  @override
  String get logs => 'Log';

  @override
  String get maintenanceOnly => 'Solo manutenzione';

  @override
  String get markAsCompleted => 'Segna come completata';

  @override
  String get markComplete => 'Segna come fatta';

  @override
  String markCompleteConfirm(Object title) {
    return 'Segnare \"$title\" come completata?';
  }

  @override
  String get markedAsCompleted => 'Segnata come completata';

  @override
  String maxMinutes(Object minutes) {
    return 'Max $minutes min';
  }

  @override
  String get maxSessionMinLabel => 'Sessione max (min): ';

  @override
  String get mcpConfiguredPerApp =>
      'I server MCP si configurano per ogni app nella pagina dei dettagli.';

  @override
  String get mcpServers => 'Server MCP';

  @override
  String mcpServersActive(Object count) {
    return 'Server MCP ($count attivi)';
  }

  @override
  String get mcpServersDesc =>
      'Server di strumenti disponibili per tutte le esecuzioni IA di questa app';

  @override
  String mediumCount(Object count) {
    return '$count medi';
  }

  @override
  String get moveBackToActive => 'Riporta tra gli attivi';

  @override
  String get moveToCompletedFolder => 'Sposta nella cartella dei completati';

  @override
  String get nameIsRequired => 'Il nome è obbligatorio';

  @override
  String get needHelpSettingUp => 'Serve aiuto per la configurazione?';

  @override
  String get newApp => 'Nuova app';

  @override
  String get newAutomation => 'Nuova automazione';

  @override
  String get newChat => 'Nuova chat';

  @override
  String get newItem => 'Nuovo elemento';

  @override
  String get newPrompt => 'Nuovo prompt';

  @override
  String newReportsCount(Object count) {
    return '$count nuove segnalazioni';
  }

  @override
  String get nextRunIn => 'Prossima esecuzione tra';

  @override
  String get noApiKeyFound =>
      'Nessuna chiave API trovata: riavvia il server per generarne una';

  @override
  String get noAppsMatch => 'Nessuna app corrisponde';

  @override
  String get noAppsYet => 'Ancora nessuna app';

  @override
  String get noArtBibleYet =>
      'Ancora nessuna bibbia grafica. Tocca Aggiungi per definire l\'identità visiva: palette, tipografia, divieti.';

  @override
  String get noAutomationsMatchFilters =>
      'Nessuna automazione corrisponde ai filtri';

  @override
  String get noAutomationsYet => 'Ancora nessuna automazione';

  @override
  String noBuildTargetsFor(Object type) {
    return 'Nessun tipo di build per i progetti $type.';
  }

  @override
  String get noBuildsYet => 'Ancora nessuna build';

  @override
  String get noChatsYet => 'Ancora nessuna chat';

  @override
  String get noClaudeMdYet =>
      'Ancora nessun CLAUDE.md. Tocca Aggiungi per scrivere le istruzioni del progetto per l\'IA.';

  @override
  String get noDesignDocYet =>
      'Ancora nessun documento di design. Tocca Aggiungi per descrivere la visione dell\'app.';

  @override
  String get noDirectivesYet => 'Nessuna direttiva ancora inviata.';

  @override
  String get noFavoritePrompts => 'Ancora nessun prompt preferito';

  @override
  String get noItemsFound => 'Nessun elemento trovato';

  @override
  String get noLogsFound => 'Nessun log trovato';

  @override
  String get noNewReports => 'Nessuna nuova segnalazione';

  @override
  String get noOpenReports => 'Nessuna segnalazione aperta';

  @override
  String get noOpenTasksToDependOn =>
      'Nessuna attività aperta da cui dipendere';

  @override
  String get noPendingItems => 'Nessun elemento in attesa su cui lavorare';

  @override
  String get noPromptHistory =>
      'Ancora nessuna cronologia dei prompt.\nGenera idee per crearla.';

  @override
  String get noReportsHere => 'Nessuna segnalazione qui';

  @override
  String get noWorkerUrlDetected =>
      'Nessun URL del Worker trovato in settings.json.\nConfigura un Cloudflare Worker per l\'accesso remoto.';

  @override
  String get notAvailableShort => 'N/D';

  @override
  String get notConfigured => 'Non configurato';

  @override
  String get notConnected => 'Non connesso';

  @override
  String get notInstalled => 'non installata';

  @override
  String get notPaired => 'Non associato';

  @override
  String get notSet => '(non impostato)';

  @override
  String get notYetUploaded => 'non ancora caricata';

  @override
  String get onHold => 'In pausa';

  @override
  String get oneShotRunEndsIn => 'L\'esecuzione singola termina tra';

  @override
  String oneTimeRunTriggered(Object app) {
    return '$app: esecuzione singola avviata';
  }

  @override
  String openCountLabel(Object count) {
    return '$count aperti';
  }

  @override
  String get openPdf => 'Apri PDF';

  @override
  String get openingPdf => 'Apertura del PDF…';

  @override
  String get orSeparator => 'OPPURE';

  @override
  String get output => 'Output';

  @override
  String get packageName => 'Nome del pacchetto';

  @override
  String get paired => 'Associato';

  @override
  String get pairedSuccessfully => 'Associazione riuscita!';

  @override
  String get perfProfileTaskCreated =>
      'Attività di analisi delle prestazioni creata';

  @override
  String get performanceProfile => 'Analisi delle prestazioni';

  @override
  String get performanceProfileSubtitle =>
      'Cali di frame, memoria, tempi di caricamento';

  @override
  String get photo => 'Foto';

  @override
  String get postpone => 'Rimanda';

  @override
  String postponedCount(Object count) {
    return 'Rimandate ($count)';
  }

  @override
  String get pressBackAgainToExit => 'Premi di nuovo indietro per uscire';

  @override
  String get previousChat => 'Chat precedente';

  @override
  String get priority => 'Priorità';

  @override
  String processingTasks(Object done, Object total) {
    return 'Elaborazione di $done attività su $total...';
  }

  @override
  String get projectPath => 'Percorso del progetto';

  @override
  String get promptHistory => 'Cronologia dei prompt';

  @override
  String get promptHistoryTooltip => 'Cronologia dei prompt';

  @override
  String get publish => 'Pubblica';

  @override
  String get pullAndRebuild => 'Scarica e ricompila';

  @override
  String get pullFailed => 'Pull non riuscito';

  @override
  String get pullNow => 'Scarica ora';

  @override
  String get pullOnly => 'Solo download';

  @override
  String purchaseFailed(Object error) {
    return 'Acquisto non riuscito: $error';
  }

  @override
  String get putOnHoldForLater => 'Metti in pausa per dopo';

  @override
  String get pythonSectionDesc =>
      'Esegui gli script e gestisci il progetto Python tramite il server.';

  @override
  String get quickIssue => 'Problema rapido';

  @override
  String get rePairWithQr => 'Associa di nuovo con il codice QR';

  @override
  String get rebuild => 'Ricompila';

  @override
  String get rebuildBody => 'Avviare una nuova build da zero?';

  @override
  String get rebuildTitle => 'Ricompilare?';

  @override
  String get recentBuilds => 'Build recenti';

  @override
  String get refresh => 'Aggiorna';

  @override
  String refreshFailedShowingCached(Object message) {
    return 'Aggiornamento non riuscito: vedi gli ultimi dati sincronizzati. $message';
  }

  @override
  String get refreshedFromServer => 'Aggiornato dal server';

  @override
  String get reload => 'Ricarica';

  @override
  String get reopen => 'Riapri';

  @override
  String get reportBugOrSuggestion => 'Segnala un bug / suggerimento';

  @override
  String get reportBugSubtitle => 'Dicci cosa correggere o aggiungere';

  @override
  String get shareUsageStats => 'Condividi statistiche d\'uso anonime';

  @override
  String get shareUsageStatsDesc =>
      'Conteggi anonimi delle sessioni e delle schermate aperte. Nessun nome di progetto, nessun testo di attività, nessun percorso.';

  @override
  String get reportConsent =>
      'Accetto di inviare questa segnalazione con le informazioni del dispositivo (modello, sistema operativo e versione dell\'app) allo sviluppatore per aiutare a risolvere i problemi.';

  @override
  String get reportHint => 'Cos\'è successo, o cosa vorresti vedere?';

  @override
  String get reportSentThanks => 'Grazie! La segnalazione è stata inviata.';

  @override
  String get reset => 'Riavvia';

  @override
  String get resetServer => 'Riavvia server';

  @override
  String get resetServerBody => 'Il server backend verrà riavviato.';

  @override
  String resetServerRunningNote(Object count) {
    return 'Le $count automazioni in corso verranno prima fermate, così non ripartono da sole.';
  }

  @override
  String get resumeActiveDevelopment => 'Riprendi lo sviluppo attivo';

  @override
  String get retry => 'Riprova';

  @override
  String get retryUpload => 'Riprova caricamento';

  @override
  String get reuploadStarted => 'Nuovo caricamento avviato';

  @override
  String get run => 'Esegui';

  @override
  String get runAgainBody =>
      'Un\'esecuzione singola è già in corso, ma l\'IA potrebbe essersi fermata prima. Avviarne un\'altra?';

  @override
  String get runAgainTitle => 'Eseguire di nuovo?';

  @override
  String get runAnyway => 'Esegui comunque';

  @override
  String get runCheck => 'Avvia controllo';

  @override
  String get runOnce => 'Esegui una volta';

  @override
  String get runOnceInProgress => 'Esegui una volta (in corso)';

  @override
  String get running => 'In esecuzione';

  @override
  String get save => 'Salva';

  @override
  String get saveChanges => 'Salva modifiche';

  @override
  String get saveEmptyGddBody =>
      'Il documento di design attuale verrà cancellato.';

  @override
  String get saveEmptyGddTitle => 'Salvare un GDD vuoto?';

  @override
  String get saving => 'Salvataggio...';

  @override
  String scanError(Object error) {
    return 'Errore di scansione: $error';
  }

  @override
  String get scanForProjects => 'Cerca progetti';

  @override
  String get scanPairingQrTitle => 'Scansiona codice QR di associazione';

  @override
  String get scanQrToPair => 'Scansiona il codice QR per associare';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return '$found cartelle esaminate: $imported importate, $skipped saltate';
  }

  @override
  String get scanThisQr => 'Scansiona questo QR con il telefono';

  @override
  String get scanToInstall => 'Scansiona per installare sul telefono';

  @override
  String get scopeCheck => 'Controllo dell\'ambito';

  @override
  String get scopeCheckSubtitle => 'Elenco dei tagli e verifica di realismo';

  @override
  String get scopeCheckTaskCreated => 'Attività sull\'ambito creata';

  @override
  String get screenshotsOptional => 'Screenshot (facoltativi)';

  @override
  String get screenshotsTooLarge =>
      'Gli screenshot sono pesanti: potresti doverne rimuovere uno.';

  @override
  String get searchAppsHint => 'Cerca app...';

  @override
  String searchFilterChip(Object query) {
    return 'Ricerca: \"$query\"';
  }

  @override
  String get searchHint => 'Cerca...';

  @override
  String get sectionAiAgents => 'Agenti IA';

  @override
  String get sectionGameEngines => 'Motori di gioco';

  @override
  String get sectionPaths => 'Percorsi';

  @override
  String get sectionServices => 'Servizi';

  @override
  String get sectionSystemTools => 'Strumenti di sistema';

  @override
  String get selectAnApp => 'Seleziona un\'app';

  @override
  String get selectAnAppFirst => 'Seleziona prima un\'app';

  @override
  String get selectApp => 'Seleziona app';

  @override
  String get selectAppForContext =>
      'Seleziona un\'app come contesto o fai domande generali';

  @override
  String get selectAppToViewItems =>
      'Seleziona un\'app per vedere gli elementi';

  @override
  String get selectCategoriesOrPrompt =>
      'Seleziona le categorie o scrivi un tuo prompt.';

  @override
  String get sendReport => 'Invia segnalazione';

  @override
  String get sending => 'Invio…';

  @override
  String get server => 'Server';

  @override
  String get serverConfiguration => 'Configurazione del server';

  @override
  String get serverConnection => 'Connessione al server';

  @override
  String serverReturnedStatus(Object status) {
    return 'Il server ha risposto con lo stato $status';
  }

  @override
  String get serverStarted => 'Server avviato!';

  @override
  String get serverStartedHealthFailed =>
      'Server avviato, ma il controllo di funzionamento non è riuscito';

  @override
  String get serverStopped => 'Server fermato';

  @override
  String get serverUnreachable => 'Server non raggiungibile';

  @override
  String get serverUrl => 'URL del server';

  @override
  String get sessionEndsIn => 'La sessione termina tra';

  @override
  String get sessionRefreshed =>
      'Sessione rinnovata: il contesto recente è stato mantenuto';

  @override
  String get settings => 'Impostazioni';

  @override
  String get settingsJsonNotFound => 'settings.json non trovato';

  @override
  String get settingsJsonRestartNote =>
      'settings.json: riavvia il server dopo le modifiche';

  @override
  String get settingsSavedRestart =>
      'Impostazioni salvate: riavvia il server per applicarle';

  @override
  String get setupInstructions => 'Istruzioni di configurazione';

  @override
  String get setupServerFirst => 'Configura prima il server sul PC';

  @override
  String get setupStepCloneRepo => 'Clona il repository:';

  @override
  String get setupStepEnterUrl =>
      'Inserisci l\'URL mostrato nel terminale (es. http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => 'Installa le dipendenze:';

  @override
  String get setupStepInstallPython => 'Installa Python 3.10+ sul PC';

  @override
  String get setupStepRunWizard => 'Avvia la configurazione guidata:';

  @override
  String get setupStepStartServer => 'Avvia il server:';

  @override
  String get show => 'Mostra';

  @override
  String get showAll => 'Mostra tutto';

  @override
  String get showAppIcons => 'Mostra icone delle app';

  @override
  String get showAppIconsDesc =>
      'Mostra le vere icone delle app nella panoramica invece di quelle generiche';

  @override
  String get showPairingQr => 'Mostra codice QR di associazione';

  @override
  String get signInCancelled => 'Accesso annullato';

  @override
  String signInFailed(Object error) {
    return 'Accesso non riuscito: $error';
  }

  @override
  String get signInWithGoogle => 'Accedi con Google';

  @override
  String get signOut => 'Esci';

  @override
  String get signingIn => 'Accesso in corso...';

  @override
  String get start => 'Avvia';

  @override
  String get startBuildFromCardAbove =>
      'Avvia una build dalla scheda qui sopra';

  @override
  String get startServer => 'Avvia server';

  @override
  String get startServerNotFound => 'start_server.py non trovato';

  @override
  String get status => 'Stato';

  @override
  String get statusActive => 'Attive';

  @override
  String get statusBuilt => 'Compilate';

  @override
  String get statusBuiltLower => 'Compilata';

  @override
  String get statusCompleted => 'Completate';

  @override
  String get statusDivided => 'Suddivisa';

  @override
  String get statusDone => 'Fatta';

  @override
  String get statusFailedLower => 'Non riuscita';

  @override
  String statusFilterChip(Object value) {
    return 'Stato: $value';
  }

  @override
  String get statusInProgress => 'In corso';

  @override
  String get statusPending => 'In attesa';

  @override
  String get statusPendingLower => 'In attesa';

  @override
  String get statusPostponed => 'Rimandata';

  @override
  String get stop => 'Ferma';

  @override
  String get stopServer => 'Ferma server';

  @override
  String get stoppedLabel => 'Fermo';

  @override
  String stuckSuffix(Object time) {
    return '$time BLOCCATA';
  }

  @override
  String get studioReviews => 'Revisioni dello studio';

  @override
  String get submit => 'Invia';

  @override
  String get submitting => 'Invio...';

  @override
  String get suggestApiBackend => 'API e backend';

  @override
  String get suggestFeatureIntegration => 'Integrazione di funzioni';

  @override
  String get suggestFixFailures => 'Correggi gli errori';

  @override
  String get suggestGddAligned => 'In linea con il GDD';

  @override
  String get suggestImproveCodebase => 'Migliora il codice';

  @override
  String get suggestNextMilestone => 'Prossimo traguardo';

  @override
  String get suggestPerformanceBoost => 'Più prestazioni';

  @override
  String get suggestRevenueIdeas => 'Idee per i ricavi';

  @override
  String get suggestSecurityHardening => 'Più sicurezza';

  @override
  String get suggestTaskPrioritization => 'Priorità delle attività';

  @override
  String get suggestTestingQa => 'Test e qualità';

  @override
  String get suggestUserEngagement => 'Coinvolgimento degli utenti';

  @override
  String get suggestUxPolish => 'Rifiniture UX';

  @override
  String get suggestedForYou => 'Consigliati per te';

  @override
  String get summary => 'Riepilogo';

  @override
  String get supportDevelopment => 'Sostieni lo sviluppo';

  @override
  String get supportDevelopmentDesc =>
      'Ti piace l\'app? Puoi sostenere lo sviluppo!';

  @override
  String get syncFailed => 'Sincronizzazione non riuscita';

  @override
  String syncedAgo(Object time) {
    return 'Sincronizzato $time';
  }

  @override
  String get tapPlusToCreateAutomation =>
      'Tocca + per creare la prima automazione';

  @override
  String get tapPlusToStartConversation =>
      'Tocca + per iniziare una conversazione';

  @override
  String get tapToAddLongPressToEdit =>
      'Tocca per aggiungere, tieni premuto per modificare';

  @override
  String get tapToOpenLongPressToEdit =>
      'Tocca per aprire, tieni premuto per modificare';

  @override
  String get tapToRedetectEngine =>
      'Tocca per rilevare di nuovo il motore dal disco';

  @override
  String taskLabelWith(Object task) {
    return 'Attività: $task';
  }

  @override
  String get taskOverview => 'Panoramica delle attività';

  @override
  String get taskResetToPending => 'Attività riportata in attesa';

  @override
  String get tasks => 'Attività';

  @override
  String get techDebtScan => 'Ricerca di debito tecnico';

  @override
  String get techDebtScanSubtitle => 'Script troppo grandi, duplicati, TODO';

  @override
  String get techDebtTaskCreated => 'Attività sul debito tecnico creata';

  @override
  String get tellUsMore => 'Raccontaci di più';

  @override
  String get test => 'Prova';

  @override
  String get testConnection => 'Prova connessione';

  @override
  String get testTaskCreated => 'Attività di test creata';

  @override
  String get testing => 'Prova in corso...';

  @override
  String get theme => 'Tema';

  @override
  String get thinking => 'Sto pensando...';

  @override
  String timeDaysAgo(Object days) {
    return '$days g fa';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours h fa';
  }

  @override
  String get timeJustNow => 'proprio ora';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes min fa';
  }

  @override
  String timeMonthsAgo(Object months) {
    return '$months mesi fa';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return '$seconds s fa';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return '$weeks sett. fa';
  }

  @override
  String get titleHint => 'Titolo';

  @override
  String get titleIsRequired => 'Il titolo è obbligatorio';

  @override
  String get trackAlpha => 'Alpha';

  @override
  String get trackBeta => 'Beta';

  @override
  String get trackInternal => 'Interno';

  @override
  String get trackProd => 'Prod.';

  @override
  String triggeredOfItems(Object done, Object total) {
    return 'Avviati $done elementi su $total';
  }

  @override
  String get tryChangingFilters =>
      'Prova a cambiare il filtro di categoria o stato';

  @override
  String get type => 'Tipo';

  @override
  String get typeBug => 'Bug';

  @override
  String get typeFeature => 'Funzione';

  @override
  String typeFilterChip(Object value) {
    return 'Tipo: $value';
  }

  @override
  String get typeFix => 'Correzione';

  @override
  String get typeIdea => 'Idea';

  @override
  String get typeIssue => 'Problema';

  @override
  String get updateAvailable => 'Aggiornamento disponibile';

  @override
  String get updateAvailableBody =>
      'Una nuova versione è disponibile su GitHub.\nScarica il codice più recente e ricompila per aggiornare.';

  @override
  String get updateFailed => 'Aggiornamento non riuscito';

  @override
  String updatedAgo(Object time) {
    return 'aggiornato $time';
  }

  @override
  String updatedNamed(Object label) {
    return '$label: aggiornato';
  }

  @override
  String get uploadToGooglePlay => 'Carica su Google Play';

  @override
  String urgentCountLabel(Object count) {
    return '$count urgenti';
  }

  @override
  String get urgentLabel => 'urgente';

  @override
  String get userFallback => 'Utente';

  @override
  String get version => 'Versione';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => 'Vedi attività non riuscite';

  @override
  String get viewIssues => 'Vedi problemi';

  @override
  String get viewOnGitHub => 'Vedi su GitHub';

  @override
  String get warningPublishesToAll =>
      'Attenzione: pubblica per tutti gli utenti!';

  @override
  String get webDeploy => 'Pubblicazione web';

  @override
  String get webDeploySectionDesc =>
      'Compila e pubblica l\'app web tramite il server.';

  @override
  String get website => 'Sito web';

  @override
  String get whatIsThis => 'Che cos\'è?';

  @override
  String get workOnAll => 'Lavora su tutto';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n($count elementi bloccati verranno saltati.)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return 'Avviare l\'IA su tutti i $count elementi in attesa?\nVerranno elaborati uno dopo l\'altro.';
  }

  @override
  String get workOnAllPending => 'Lavora su tutto ciò che è in attesa';

  @override
  String get workOnThis => 'Lavora su questo';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return 'Avviare $agent su:\n\"$title\"';
  }

  @override
  String get workerUrl => 'URL del Worker';

  @override
  String get workerUrlAutoDetected =>
      'Rilevato da settings.json (sola lettura)';

  @override
  String get workerUrlCopied => 'URL del Worker copiato';

  @override
  String get workerUrlHelp =>
      'Trovi questo URL nell\'app desktop o presso l\'amministratore del server';

  @override
  String get workerUrlSaved => 'URL del Worker salvato';

  @override
  String get workerUrlSetHint =>
      'Imposta cloudflare.worker_url in server/config/settings.json';

  @override
  String get youreAllSet => 'Tutto pronto!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet =>
      'Ancora nessun AGENTS.md. Tocca Aggiungi per scrivere le istruzioni del progetto per l\'IA.';

  @override
  String get cannotSaveEmptyAgentsMd =>
      'Impossibile salvare un AGENTS.md vuoto';

  @override
  String get agentsMdSaved => 'AGENTS.md salvato';

  @override
  String get reportEmailLabel => 'E-mail (facoltativa)';

  @override
  String get reportEmailHint => 'la tua e-mail, se vuoi una risposta';

  @override
  String get reportEmailNote =>
      'Serve solo per rispondere a questa segnalazione. Lasciala vuota per restare anonimo.';

  @override
  String get reportEmailInvalid => 'Non sembra un indirizzo e-mail.';

  @override
  String get reportReply => 'Rispondi';

  @override
  String reportReplySubject(String app) {
    return 'La tua segnalazione su $app';
  }

  @override
  String get navDelivery => 'Distribuzione';

  @override
  String get navBuckets => 'Bucket';

  @override
  String get deliveryModeTooltip => 'Modalità distribuzione';

  @override
  String get apiKeyRefusedBanner =>
      'Chiave API rifiutata: tocca per correggerla nelle Impostazioni';

  @override
  String get errOffline => 'Server non raggiungibile: controlla la connessione';

  @override
  String get errTimeout => 'Il server ha impiegato troppo tempo: riprova';

  @override
  String errGatewayTimeout(int status) {
    return 'Il server non ha risposto in tempo (timeout del gateway $status)';
  }

  @override
  String errGateway(int status) {
    return 'Il server non è raggiungibile dietro il gateway (errore $status): controlla che sia attivo';
  }

  @override
  String errServer(int status) {
    return 'Errore del server ($status): riprova più tardi';
  }

  @override
  String errUnauthorized(int status) {
    return 'Non autorizzato ($status): controlla la chiave API nelle Impostazioni';
  }

  @override
  String errNotFound(int status) {
    return 'Non trovato sul server ($status)';
  }

  @override
  String errRateLimited(int status) {
    return 'Troppe richieste ($status): attendi un momento e riprova';
  }

  @override
  String errTooLarge(int status) {
    return 'Troppo grande per il server ($status)';
  }

  @override
  String errRejected(int status) {
    return 'Il server ha rifiutato la richiesta ($status)';
  }

  @override
  String get errBadResponse =>
      'Il server ha inviato una risposta che l\'app non può leggere';

  @override
  String get errUnknown => 'Richiesta non riuscita: riprova';

  @override
  String bucketsCounting(String bucket) {
    return 'Conteggio di $bucket...';
  }

  @override
  String get bucketsTakedownTitle => 'Rimozione (nuovo + vecchio)';

  @override
  String get bucketsDeleteForeverTitle => 'Elimina per sempre';

  @override
  String bucketsDeleteWarning(int count) {
    return '$count oggetti verranno eliminati. NON SI PUÒ ANNULLARE.';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return '$count chiavi non hanno corrispondenza nel gemello vecchio: vengono eliminate solo da questo bucket.';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return 'Scrivi il nome del bucket per confermare: $bucket';
  }

  @override
  String get bucketsTakedown => 'Rimozione';

  @override
  String bucketsDeleted(int count) {
    return '$count oggetti eliminati';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return '$count oggetti eliminati, $twin dal gemello vecchio';
  }

  @override
  String bucketsCopySource(String path) {
    return 'Origine: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return 'Cartella di origine: $path';
  }

  @override
  String get bucketsWholeBucket => '(tutto il bucket)';

  @override
  String get bucketsCopyNote =>
      'La copia avviene dentro il servizio di archiviazione: nessun dato passa dal telefono.';

  @override
  String get bucketsTargetKey => 'Chiave di destinazione';

  @override
  String get bucketsTargetPrefix => 'Prefisso di destinazione';

  @override
  String bucketsCopyStarted(String op) {
    return 'Copia avviata ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => 'Correggi intestazioni';

  @override
  String bucketsFixHeadersBody(String path) {
    return 'Viene controllata l\'intestazione Cache-Control degli oggetti in $path; chi si discosta dallo standard viene riscritto sul posto (Content-Type resta uguale). Non viene scaricato nulla.\n\nI prefissi lasciati modificabili di proposito vengono saltati.';
  }

  @override
  String bucketsFixStarted(String op) {
    return 'Correzione delle intestazioni avviata ($op)';
  }

  @override
  String get bucketsOperations => 'Operazioni';

  @override
  String get bucketsNoOperations => 'Ancora nessuna operazione';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  ok $ok  ·  non riusciti $failed';
  }

  @override
  String get bucketsTwinDiffRunning =>
      'Calcolo delle differenze con il gemello...';

  @override
  String get bucketsLocalDiffRunning => 'Calcolo delle differenze locali...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (gemello vecchio)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return 'Cartella locale pubblicata <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => 'Mancanti nel gemello vecchio';

  @override
  String get bucketsMissingInBucket => 'Mancanti nel bucket';

  @override
  String get bucketsOnlyInLegacy => 'Solo nel gemello vecchio';

  @override
  String get bucketsOnlyInBucket => 'Solo nel bucket';

  @override
  String get bucketsSizeMismatch => 'Dimensione diversa';

  @override
  String get bucketsUnmapped => 'Senza corrispondenza (nessuna regola)';

  @override
  String get bucketsDerived => 'Generati nel bucket (miniature)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders =>
      'Correggi le intestazioni di questa cartella';

  @override
  String get bucketsDiffs => 'Differenze';

  @override
  String get bucketsTwinDiff => 'Differenze con il gemello vecchio';

  @override
  String get bucketsLocalDiff => 'Differenze con la cartella locale';

  @override
  String get bucketsIntro =>
      'Un bucket è l\'archivio che porta il nome del suo contenuto. I conteggi si calcolano su richiesta (solo elenco, non viene scaricato nulla).';

  @override
  String get bucketsBadgeLegacy => 'VECCHIO';

  @override
  String get bucketsBadgePrivate => 'privato';

  @override
  String get bucketsBadgeContent => 'contenuto';

  @override
  String get bucketsNotCounted => 'non contato';

  @override
  String bucketsObjectCount(int count) {
    return '$count oggetti';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return 'gemello: $twin';
  }

  @override
  String get bucketsCount => 'Conta';

  @override
  String get bucketsEmptyFolder => 'Questa cartella è vuota';

  @override
  String get bucketsTruncated =>
      'L\'elenco è stato troncato: apri una cartella più piccola';

  @override
  String bucketsSelectedCount(int count) {
    return '$count selezionati';
  }

  @override
  String get bucketsClearSelection => 'Annulla selezione';

  @override
  String get bucketsTakedownTooltip =>
      'Rimozione (elimina anche dal gemello vecchio)';

  @override
  String get bucketsSize => 'Dimensione';

  @override
  String get bucketsContentType => 'Tipo';

  @override
  String get bucketsModified => 'Modificato';

  @override
  String get bucketsNone => '(nessuno)';

  @override
  String get bucketsMutableOnPurpose =>
      'Modificabile di proposito: nessuno standard previsto';

  @override
  String bucketsHeaderOk(String kind) {
    return 'Rispetta lo standard della cache ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return 'Standard: $expected';
  }

  @override
  String get bucketsLegacyTwin => 'Gemello vecchio';

  @override
  String get bucketsAddressCopied => 'Indirizzo copiato';

  @override
  String get bucketsCopyAddress => 'Copia indirizzo';

  @override
  String get bucketsOpen => 'Apri';

  @override
  String get bucketsPrivateNoAddress =>
      'Questo bucket è privato: non ha un indirizzo pubblico';

  @override
  String get kindCard => 'Carta';

  @override
  String get assetCodeMode => 'Modalità codice';

  @override
  String get deliveryPoolNeverRan => 'mai eseguito';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (simulazione)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · $total immagini, $valid valide, $tagged etichettate, $failed non riuscite';
  }

  @override
  String get reportErrEmpty => 'Scrivi prima un messaggio.';

  @override
  String get reportErrTooLarge =>
      'Gli allegati sono troppo grandi. Rimuovine uno e riprova.';

  @override
  String deliverySavedLive(Object time) {
    return 'Salvato e ONLINE ($time): aggiorno i conteggi';
  }

  @override
  String get deliveryReindexTitle => 'Rileggi metadati';

  @override
  String get deliveryReindexBody =>
      'Per immagini con EXIF cambiato nel bucket. Scrivi i nomi dei file separati da virgole (es. 12.jpg, 340.jpg); lascia vuoto per rileggere TUTTO Generic (~1500 file, qualche minuto).';

  @override
  String get deliveryReindexNames => 'Nomi dei file';

  @override
  String get deliveryReindexAction => 'Leggi';

  @override
  String deliveryReindexed(Object count) {
    return '$count immagini rilette: manifest aggiornati';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return '$count immagini rilette, $missing non trovate: manifest aggiornati';
  }

  @override
  String get deliveryDryRunStarted =>
      'Simulazione avviata: produce solo un rapporto';

  @override
  String get deliveryNormalizeStarted => 'Normalizzazione avviata';

  @override
  String get deliveryCancelRequested => 'Annullamento richiesto';

  @override
  String get deliveryNeverSaved => 'mai salvato';

  @override
  String get deliveryPoolJigsaw => 'Raccolta Jigsaw';

  @override
  String get deliveryPoolCards => 'Carte';

  @override
  String get deliveryPoolEvents => 'Eventi';

  @override
  String get deliveryEvent => 'Evento';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return 'Raccolta $pool: $total immagini, $tagged etichettate, $untagged senza etichetta';
  }

  @override
  String get deliverySaveBeforeSwitch =>
      'Salva le modifiche prima di cambiare raccolta.';

  @override
  String get deliveryReindexTooltip =>
      'Rileggi metadati (se l\'EXIF è cambiato)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return 'Ultima regola: $time  ·  servite in modo predefinito: $served / $total';
  }

  @override
  String get deliveryIntro =>
      'Interruttore SPENTO = le immagini con quel valore escono dal manifest. Il salvataggio è subito online e ora filtra OGNI collezione / mazzo; ciò che sfugge alle regole si chiude con l\'elenco di blocco.';

  @override
  String get deliveryNormalizeTitle =>
      'Normalizza: genera le etichette mancanti';

  @override
  String get deliveryDryRun => 'Simulazione';

  @override
  String get deliveryNormalizeNoStatus =>
      'Stato non disponibile: il server non ha risposto a /api/normalize/status';

  @override
  String deliveryIndex(Object index) {
    return 'Indice: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return 'Ultima esecuzione: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => 'tutte le app (globale)';

  @override
  String deliveryBlockTitle(Object scope) {
    return 'Blocco · $scope';
  }

  @override
  String get deliveryOpenList => 'Apri l\'elenco';

  @override
  String get deliveryBlockIntro =>
      'Un blocco globale vale in OGNI app; seleziona un\'app per bloccare solo lì. Si applica DOPO le regole.';

  @override
  String get deliveryBlockEmpty =>
      'Nulla da bloccare in questa raccolta (il bucket è vuoto).';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return '$count elementi · $tagged/$count etichettati';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return '$count elementi · $tagged/$count etichettati · TUTTI BLOCCATI';
  }

  @override
  String get deliveryAppsHint =>
      'App: tocca per modificare la regola di quell\'app';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return 'Predefinita  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      'Regola predefinita: vecchie versioni che non inviano ?app= e app senza una propria regola';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return 'Regola personalizzata per $app';
  }

  @override
  String get deliveryCustomRuleOn =>
      'Spegnila per tornare alla regola predefinita';

  @override
  String get deliveryCustomRuleOff =>
      'Spenta: vale la regola predefinita. Accendendola si parte da una copia di quella.';

  @override
  String get deliveryScopeTitle => 'Solo le collezioni selezionate';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return '$selected/$total collezioni: quelle appena pubblicate NON arrivano a questa app';
  }

  @override
  String get deliveryScopeOff =>
      'Spento: ogni nuova collezione pubblicata arriva anche a questa app';

  @override
  String get deliveryScopeNone =>
      'Nessuna selezionata: un elenco vuoto non viene salvato, la regola torna a \"tutte\".';

  @override
  String get deliveryRulesEnabled => 'Regole attive';

  @override
  String get deliveryRulesEnabledHint =>
      'Spento = queste regole non filtrano nulla';

  @override
  String get deliveryServeUntagged => 'Servi immagini senza etichetta';

  @override
  String deliveryUntaggedCount(Object count) {
    return '$count immagini non hanno metadati';
  }

  @override
  String get deliveryQuick => 'Rapido:';

  @override
  String deliveryOffCount(Object count) {
    return '$count spenti';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · $count valori';
  }

  @override
  String get deliveryUnsaved => 'Ci sono modifiche non salvate';

  @override
  String get deliveryInSync => 'Uguale al server';

  @override
  String get deliverySavePublish => 'Salva e pubblica';

  @override
  String get notesTab => 'Note';

  @override
  String get filterUnread => 'Non lette';

  @override
  String get noNotices => 'Ancora nessuna nota';

  @override
  String get noUnreadNotices => 'Nessuna nota da leggere';

  @override
  String get markUnread => 'Segna come non letta';

  @override
  String get deleteNoticeTitle => 'Eliminare la nota?';

  @override
  String get deleteNoticeBody => 'Questa nota verrà eliminata per sempre.';

  @override
  String get usersTitle => 'Utenti';

  @override
  String get usersManage => 'Gestisci utenti';

  @override
  String get usersManageSubtitle =>
      'Aggiungi un membro, assegna una nuova chiave, disattiva una chiave';

  @override
  String get agbAccountTitle => 'Account del server';

  @override
  String signedInAs(Object name) {
    return 'Accesso come $name';
  }

  @override
  String get roleAdmin => 'Amministratore';

  @override
  String get roleMember => 'Membro';

  @override
  String get usersAddMember => 'Aggiungi membro';

  @override
  String get usersName => 'Nome';

  @override
  String get usersProjectsRoot => 'Cartella dei progetti sul server';

  @override
  String get usersProjectsRootHint =>
      'Le nuove app di questo membro vengono create in questa cartella';

  @override
  String get usersCreate => 'Crea';

  @override
  String get usersNameRequired => 'Inserisci un nome';

  @override
  String usersKeyTitle(Object name) {
    return 'Chiave per $name';
  }

  @override
  String get usersKeyOnce =>
      'Questa chiave viene mostrata una sola volta. Copiala ora e inviala in privato.';

  @override
  String get usersCopyKey => 'Copia chiave';

  @override
  String get usersKeyCopied => 'Copiata';

  @override
  String get usersScanToPair =>
      'Sul telefono del membro: Impostazioni > Scansiona QR per associare.';

  @override
  String usersAppCount(int count) {
    return 'App: $count';
  }

  @override
  String get usersInactive => 'Inattivo';

  @override
  String get usersDeactivate => 'Disattiva';

  @override
  String usersDeactivateTitle(Object name) {
    return 'Disattivare $name?';
  }

  @override
  String get usersDeactivateBody =>
      'La sua chiave smette subito di funzionare. Le sue app restano sul server.';

  @override
  String get usersRotateKey => 'Nuova chiave';

  @override
  String usersRotateTitle(Object name) {
    return 'Assegnare a $name una nuova chiave?';
  }

  @override
  String get usersRotateBody =>
      'La chiave attuale smette subito di funzionare.';

  @override
  String get usersEmpty => 'Ancora nessun utente';

  @override
  String buildStartedBy(Object name) {
    return 'Avviata da $name';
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
  String get storeNotOnStore => 'non ancora sullo store';

  @override
  String get storeNotChecked => 'non ancora controllato';

  @override
  String get trackProduction => 'Produzione';

  @override
  String get trackLive => 'Online';

  @override
  String get trackApproved => 'Approvata, pronta per l\'uscita';

  @override
  String get storeNotReleasedYet => 'Non ancora pubblicata';

  @override
  String get trackReview => 'In revisione';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => 'In preparazione';

  @override
  String get storeRefreshStatus => 'Aggiorna stato dello store';

  @override
  String storeLastChecked(Object time) {
    return 'Ultimo controllo $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return 'Ultimo controllo non riuscito: $error';
  }

  @override
  String get storeShowDetails => 'Mostra dettagli dello store';

  @override
  String get storeHideDetails => 'Nascondi dettagli dello store';

  @override
  String get storeNoBuildAttached => 'nessuna build collegata';

  @override
  String storeActionFailed(Object error) {
    return 'Non riuscito: $error';
  }

  @override
  String get promoteToProduction => 'Promuovi in produzione';

  @override
  String get promoteChooseSource => 'Quale canale va in produzione?';

  @override
  String promoteBody(Object version, Object track) {
    return 'La versione $version di $track va in produzione per tutti gli utenti. Non viene ricompilato nulla.';
  }

  @override
  String get promoteNoSource =>
      'Nessun canale ha una versione attiva da promuovere.';

  @override
  String get promoteConfirm => 'Promuovi';

  @override
  String promoteDone(Object version, Object track) {
    return 'La versione $version è ora su $track.';
  }

  @override
  String get submitForReview => 'Invia per la revisione';

  @override
  String get submitReviewTitle => 'Inviare ad App Review?';

  @override
  String submitReviewBody(Object version) {
    return 'La versione $version viene inviata ad Apple per la revisione. Una volta approvata può essere pubblicata per tutti gli utenti dell\'App Store. Da questa app non si può annullare.';
  }

  @override
  String get submitReviewConfirm => 'Sì, invia';

  @override
  String submitReviewDone(Object version) {
    return 'La versione $version è stata inviata per la revisione.';
  }

  @override
  String get tryDemo => 'Prova la demo';

  @override
  String get tryDemoSubtitle =>
      'Esplora ogni schermata con dati di esempio. Non serve un server.';

  @override
  String get demoBanner => 'Demo: dati di esempio, le azioni sono simulate';

  @override
  String get exitDemo => 'Esci dalla demo';

  @override
  String get signInWithApple => 'Accedi con Apple';

  @override
  String get continueWithoutAccount => 'Continua senza account';

  @override
  String get continueWithoutAccountHint =>
      'Tutto funziona. L\'elenco dei server resta su questo dispositivo; puoi accedere più tardi dalle Impostazioni.';

  @override
  String get appleAccount => 'Account Apple';

  @override
  String get appleAccountHint =>
      'Conserva l\'elenco dei server nel tuo ID Apple, così un nuovo dispositivo li ritrova.';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountTitle => 'Eliminare il tuo account?';

  @override
  String get deleteAccountBody =>
      'L\'elenco dei server salvati viene rimosso dal nostro server e Accedi con Apple viene revocato per AGB. Il tuo server AGB e i tuoi progetti non vengono toccati.';

  @override
  String get accountDeleted => 'Account eliminato';

  @override
  String get storeNotAvailable => 'Store non disponibile';

  @override
  String get storesTitle => 'Store';

  @override
  String get storesHint =>
      'AGB compila e carica solo per gli store attivi. Spento = rifiutato, chiunque lo chieda.';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => 'Caricamento delle app non riuscito';

  @override
  String get savedServersUnavailable =>
      'Impossibile leggere i server salvati. Inserisci l\'indirizzo a mano o riprova più tardi.';

  @override
  String get uploadToBothStores => 'Carica su Google Play e App Store';

  @override
  String get uploadToAppStore => 'Carica su TestFlight / App Store';

  @override
  String get deployToBothStoresBody =>
      'L\'app viene pubblicata direttamente in produzione su Google Play e App Store.';

  @override
  String get deployStatusUnreachable =>
      'Il server non risponde. Nuovo tentativo...';

  @override
  String get buildStarted => 'Build avviata';

  @override
  String get serverResetDone => 'Server riavviato';

  @override
  String get phaseQueued => 'In coda';

  @override
  String get phaseWaiting => 'In attesa';

  @override
  String get phasePreparing => 'Preparazione';

  @override
  String get phaseBuilding => 'Compilazione';

  @override
  String get phaseUploading => 'Caricamento';

  @override
  String get phaseFixing => 'Correzione';

  @override
  String get appleAppId => 'ID app Apple';

  @override
  String get agentDefault => 'l\'agente predefinito';

  @override
  String get priorityUrgent => 'Urgente';

  @override
  String get priorityHigh => 'Alta';

  @override
  String get priorityNormal => 'Normale';

  @override
  String get priorityLow => 'Bassa';

  @override
  String get levelError => 'Errore';

  @override
  String get levelWarning => 'Avviso';

  @override
  String get levelSuccess => 'Riuscito';

  @override
  String get levelInfo => 'Info';

  @override
  String get unknownApp => 'App sconosciuta';

  @override
  String get updateRepoNotFound =>
      'La cartella del progetto non è stata trovata';

  @override
  String get updateAlreadyCurrent => 'Già aggiornato';

  @override
  String get openAppStoreConnect => 'Apri App Store Connect';

  @override
  String get openGooglePlay => 'Apri Google Play';

  @override
  String get themeNavy => 'Blu navy';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themePink => 'Rosa';
}
