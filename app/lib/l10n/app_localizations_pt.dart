// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get about => 'Sobre';

  @override
  String get aboutApp => 'App';

  @override
  String actionTriggered(Object action) {
    return '$action iniciado';
  }

  @override
  String get add => 'Adicionar';

  @override
  String agentLabelWith(Object agent) {
    return 'Agente: $agent';
  }

  @override
  String get agentLocal => 'Local';

  @override
  String get agentNone => 'Nenhum';

  @override
  String get agentRunsOnServer =>
      'O agente roda no servidor com acesso ao projeto';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return '$agent iniciado para \"$title\"';
  }

  @override
  String get aiAgent => 'Agente de IA';

  @override
  String get aiAgentUpdated => 'Agente de IA atualizado';

  @override
  String get aiResponse => 'Resposta da IA';

  @override
  String get allApps => 'Todos os apps';

  @override
  String get allAppsCompletedOrPostponed =>
      'Todos os apps estão concluídos ou adiados';

  @override
  String get allAppsHaveAutomations => 'Todos os apps já têm automações';

  @override
  String get allAppsHint => 'Todos os apps';

  @override
  String get allPendingBlocked =>
      'Todos os itens pendentes estão bloqueados por dependências';

  @override
  String get apiConnection => 'Conexão com a API';

  @override
  String get apiUrlSaved => 'URL da API salva';

  @override
  String get appCreated => 'App criado!';

  @override
  String get appDetail => 'Detalhes do app';

  @override
  String get appFallback => 'App';

  @override
  String get appNameHint => 'Nome do app (ex.: My Game)';

  @override
  String get appStatusBuilding => 'compilando';

  @override
  String get appStatusDeploying => 'publicando';

  @override
  String get appStatusError => 'erro';

  @override
  String get appStatusFixing => 'corrigindo';

  @override
  String get appStatusIdle => 'parado';

  @override
  String get appStatusPublished => 'publicado';

  @override
  String get appStatusQueued => 'na fila';

  @override
  String get appStatusUploading => 'enviando';

  @override
  String get appStatusWorking => 'trabalhando';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc =>
      'App mobile/desktop com publicação no Google Play';

  @override
  String get appTypeGodotDesc =>
      'Projeto de jogo com plataformas de exportação (Windows, Android, Web)';

  @override
  String get appTypePhaserDesc =>
      'Jogo em Phaser 3 + TypeScript, empacotado como AAB Android com Capacitor';

  @override
  String get appTypePythonDesc =>
      'Projeto Python com execução de scripts e gerenciamento do pip';

  @override
  String get appTypeWebDesc => 'App web com publicação em hospedagem estática';

  @override
  String get apps => 'Apps';

  @override
  String get archivedLabel => 'arquivado';

  @override
  String get artAndAssets => 'Arte e recursos';

  @override
  String get artBible => 'Bíblia de arte';

  @override
  String get artBibleCardSubtitle => 'Documento base da identidade visual';

  @override
  String get artBibleHint =>
      'Identidade, paleta (hex), tipografia, proibições, especificações técnicas...';

  @override
  String get artBibleSaved => 'Bíblia de arte salva';

  @override
  String get artBibleShort => 'Bíblia de arte';

  @override
  String get artBibleSubtitle =>
      'Base da identidade visual: paleta, tipografia, estilos proibidos. Toda tarefa de recursos usa isto como referência.';

  @override
  String get artBibleTaskCreated => 'Tarefa da bíblia de arte criada';

  @override
  String artBibleTitle(Object app) {
    return 'Bíblia de arte - $app';
  }

  @override
  String get askAQuestionHint => 'Faça uma pergunta...';

  @override
  String get askAgent => 'Perguntar ao agente';

  @override
  String get askAnythingAboutYourApps =>
      'Pergunte qualquer coisa sobre seus apps';

  @override
  String get assetAudit => 'Auditoria de recursos';

  @override
  String get assetAuditSubtitle =>
      'Referências quebradas, arquivos órfãos, provisórios';

  @override
  String get assetAuditTaskCreated => 'Tarefa de auditoria de recursos criada';

  @override
  String get assetSpecTaskCreated =>
      'Tarefa de especificação de recursos criada';

  @override
  String get assetSpecs => 'Especificações de recursos';

  @override
  String get assetSpecsSubtitle => 'Prompts por recurso a partir da bíblia';

  @override
  String get attachments => 'Anexos';

  @override
  String attachmentsCount(Object count) {
    return 'Anexos ($count)';
  }

  @override
  String get automationCreated => 'Automação criada';

  @override
  String get automationStateStarted => 'iniciada';

  @override
  String get automationStateStopped => 'parada';

  @override
  String automationToggled(Object app, Object state) {
    return '$app $state';
  }

  @override
  String get automationUpdated => 'Automação atualizada';

  @override
  String get back => 'Voltar';

  @override
  String get backend => 'Backend';

  @override
  String get balanceCheck => 'Checagem de balanceamento';

  @override
  String get balanceCheckSubtitle => 'Economia, progressão, recompensas';

  @override
  String get balanceCheckTaskCreated => 'Tarefa de balanceamento criada';

  @override
  String batchRunError(Object error) {
    return 'Erro durante a execução em lote: $error';
  }

  @override
  String blockedByList(Object ids) {
    return 'bloqueado por $ids';
  }

  @override
  String blockedByTask(Object id) {
    return 'Bloqueado por #$id';
  }

  @override
  String blockedCountLabel(Object count) {
    return '$count bloqueados';
  }

  @override
  String blockerNotInList(Object id) {
    return 'A tarefa #$id não está na lista atual (arquivada ou excluída)';
  }

  @override
  String get brainstormAndCreate => 'Gerar ideia e criar';

  @override
  String get brainstormConceptHint =>
      'Ideia inicial (ex.: \"jogo idle de formigas\", \"puzzle com gravidade\")';

  @override
  String get brainstormCreated => 'Projeto criado com tarefa de brainstorm!';

  @override
  String get brainstormDesc =>
      'Cria um novo projeto com uma tarefa de brainstorm. Quando ela roda, a IA gera um GDD completo e as primeiras tarefas.';

  @override
  String get brainstormNameHint =>
      'Nome do projeto (opcional, a IA pode sugerir)';

  @override
  String get brainstormNewGame => 'Ideia para um novo jogo';

  @override
  String get build => 'Build';

  @override
  String get buildAndDeploy => 'Compilar e publicar';

  @override
  String get buildCancelled => 'Build cancelada';

  @override
  String get buildFailedLabel => 'build falhou';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => 'Tipo de build';

  @override
  String get builds => 'Builds';

  @override
  String builtCount(Object count) {
    return 'Compiladas ($count)';
  }

  @override
  String get buyMeACoffee => 'Me pague um café';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return 'Me pague um café  $price';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get cannotReachServer => 'Servidor inacessível';

  @override
  String cannotReachServerWith(Object error) {
    return 'Servidor inacessível: $error';
  }

  @override
  String get cannotSaveEmptyArtBible =>
      'Não é possível salvar uma bíblia de arte vazia';

  @override
  String get cannotSaveEmptyClaudeMd =>
      'Não é possível salvar um CLAUDE.md vazio';

  @override
  String get cannotSaveEmptyDesignDoc =>
      'Não é possível salvar um documento de design vazio';

  @override
  String get catBugsCrashes => 'Bugs e travamentos';

  @override
  String get catCodeStyle => 'Estilo de código';

  @override
  String get catDeadCode => 'Código morto';

  @override
  String get catErrorHandling => 'Tratamento de erros';

  @override
  String get catMemory => 'Memória';

  @override
  String get categoryAccessibility => 'Acessibilidade';

  @override
  String get categoryBug => 'Bug';

  @override
  String get categoryFeatures => 'Recursos';

  @override
  String get categoryMonetization => 'Monetização';

  @override
  String get categoryOther => 'Outros';

  @override
  String get categoryGameRequest => 'Pedido de jogo';

  @override
  String get filterGameRequests => 'Jogos';

  @override
  String get gameRequestsEmpty => 'Nenhum pedido de jogo ainda';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pedidos',
      one: '1 pedido',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => 'O que os jogadores escreveram';

  @override
  String get categoryPerformance => 'Desempenho';

  @override
  String get categorySecurity => 'Segurança';

  @override
  String get categorySuggestion => 'Sugestão';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return '$count caracteres';
  }

  @override
  String get chatHistory => 'Histórico de conversas';

  @override
  String get chatLogs => 'Relatos';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return '$count mensagens • $date';
  }

  @override
  String get checkBugsCrashes => 'Bugs e travamentos';

  @override
  String get checkCodeStyle => 'Estilo de código';

  @override
  String get checkDeadCode => 'Código morto';

  @override
  String get checkErrorHandling => 'Tratamento de erros';

  @override
  String get checkMemoryLeaks => 'Vazamentos de memória';

  @override
  String get checkPerformanceIssues => 'Problemas de desempenho';

  @override
  String get checkSecurityVulnerabilities => 'Vulnerabilidades de segurança';

  @override
  String get checksToRun => 'Checagens a executar:';

  @override
  String get claudeMdHint =>
      'Convenções do projeto, comandos de build, regras...';

  @override
  String get claudeMdSaved => 'CLAUDE.md salvo';

  @override
  String get claudeMdSubtitle =>
      'Instruções do projeto para os agentes de IA que trabalham neste app.';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => 'Limpar';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get clearMessages => 'Limpar mensagens';

  @override
  String clearMessagesConfirm(Object count) {
    return 'Excluir todas as $count mensagens desta conversa?';
  }

  @override
  String get close => 'Fechar';

  @override
  String get codeCheck => 'Checagem de código';

  @override
  String get codeCheckBody =>
      'Será criada uma tarefa para o agente de IA revisar seu código e registrar o que encontrar como problemas.';

  @override
  String get codeCheckRequested => 'Checagem de código solicitada';

  @override
  String get codeCheckResults => 'Resultados da checagem de código';

  @override
  String get codeReview => 'Revisão de código';

  @override
  String get codeReviewSubtitle => 'Bugs, travamentos, qualidade do código';

  @override
  String get complete => 'Concluir';

  @override
  String completedCount(Object count) {
    return 'Concluídas ($count)';
  }

  @override
  String get connectToYourServer => 'Conecte-se ao seu servidor';

  @override
  String get connectYourPhone => 'Conecte seu celular';

  @override
  String get connectedSuccessfully => 'Conectado com sucesso';

  @override
  String connectedTo(Object server) {
    return 'Conectado a $server';
  }

  @override
  String get connecting => 'Conectando...';

  @override
  String get connectionFailed => 'Falha na conexão';

  @override
  String get connectionSuccessful => 'Conexão bem-sucedida!';

  @override
  String get connectionTimedOut => 'Tempo de conexão esgotado';

  @override
  String get consistencyCheck => 'Checagem de consistência';

  @override
  String get consistencyCheckSubtitle => 'Diferenças entre GDD, código e dados';

  @override
  String get consistencyCheckTaskCreated => 'Tarefa de consistência criada';

  @override
  String get console => 'Console';

  @override
  String get contentAudit => 'Auditoria de conteúdo';

  @override
  String get contentAuditSubtitle => 'Fases, personagens, itens, textos';

  @override
  String get contentAuditTaskCreated =>
      'Tarefa de auditoria de conteúdo criada';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get control => 'Controle';

  @override
  String get copiedToClipboard => 'Copiado';

  @override
  String copiedToClipboardNamed(Object label) {
    return '$label: copiado';
  }

  @override
  String get copy => 'Copiar';

  @override
  String get copyAiResponse => 'Copiar resposta da IA';

  @override
  String get copyDescription => 'Copiar descrição';

  @override
  String get copyTitle => 'Copiar título';

  @override
  String get copyUrl => 'Copiar URL';

  @override
  String get couldNotDownloadPdf => 'Não foi possível baixar o PDF';

  @override
  String get couldNotLoadBuildTargets =>
      'Não foi possível carregar os tipos de build';

  @override
  String get couldNotLoadDirectives => 'Não foi possível carregar as diretivas';

  @override
  String get couldNotOpenLink => 'Não foi possível abrir o link';

  @override
  String couldNotOpenPdf(Object error) {
    return 'Não foi possível abrir o PDF: $error';
  }

  @override
  String get couldNotOpenPicker => 'Não foi possível abrir o seletor.';

  @override
  String get create => 'Criar';

  @override
  String get createApp => 'Criar app';

  @override
  String get createFirstApp => 'Crie seu primeiro app para começar';

  @override
  String get createIssue => 'Criar problema';

  @override
  String createdAgo(Object time) {
    return 'criado $time';
  }

  @override
  String get creating => 'Criando...';

  @override
  String criticalCount(Object count) {
    return '$count críticos';
  }

  @override
  String get customAutomationPromptHint =>
      'Prompt de automação personalizado...';

  @override
  String get customPrompt => 'Prompt personalizado';

  @override
  String get dashboard => 'Painel';

  @override
  String get delete => 'Excluir';

  @override
  String get deleteAutomation => 'Excluir automação';

  @override
  String deleteAutomationConfirm(Object app) {
    return 'Remover a automação de $app?';
  }

  @override
  String get deleteChat => 'Excluir conversa';

  @override
  String get deleteChatConfirm => 'Excluir esta conversa?';

  @override
  String deleteConfirmTitled(Object title) {
    return 'Excluir \"$title\"?\nNão é possível desfazer.';
  }

  @override
  String get deleteFailed => 'Falha ao excluir';

  @override
  String get deleteReportBody =>
      'O relato e suas capturas de tela serão removidos para sempre.';

  @override
  String get deleteReportTitle => 'Excluir relato?';

  @override
  String get deleted => 'Excluído';

  @override
  String get dependsOn => 'Depende de';

  @override
  String get deploy => 'Publicar';

  @override
  String get deployToProduction => 'Publicar em produção';

  @override
  String get deployToProductionBody =>
      'O app será compilado e publicado para TODOS os usuários no Google Play.\n\nTeste antes em internal/beta.';

  @override
  String get deployToProductionTitle => 'Publicar em produção?';

  @override
  String get descriptionHint => 'Descrição...';

  @override
  String get designDoc => 'Doc de design';

  @override
  String get designDocHint =>
      'Descreva a visão, os recursos e os objetivos do app...';

  @override
  String get designDocSaved => 'Documento de design salvo';

  @override
  String get designDocShort => 'Documento de design';

  @override
  String get designDocSubtitle =>
      'A IA usará isto como contexto em todo o trabalho neste app.';

  @override
  String designDocTitle(Object app) {
    return 'Documento de design - $app';
  }

  @override
  String get designDocument => 'Documento de design';

  @override
  String get designReview => 'Revisão de design';

  @override
  String get designReviewSubtitle => 'Análise de GDD, mecânicas e UX';

  @override
  String get designReviewTaskCreated => 'Tarefa de revisão de design criada';

  @override
  String get details => 'Detalhes';

  @override
  String get detectingServer => 'Procurando o servidor...';

  @override
  String get developer => 'Desenvolvedor';

  @override
  String get directServerUrlLan => 'URL direta do servidor (LAN)';

  @override
  String get directiveHistory => 'Histórico de diretivas';

  @override
  String get dismiss => 'Dispensar';

  @override
  String get display => 'Exibição';

  @override
  String get doIt => 'Fazer';

  @override
  String get done => 'Pronto';

  @override
  String doneOfTotal(Object done, Object total) {
    return '$done / $total prontas';
  }

  @override
  String durationLabelWith(Object seconds) {
    return 'Duração: ${seconds}s';
  }

  @override
  String get edit => 'Editar';

  @override
  String editNamed(Object label) {
    return 'Editar $label';
  }

  @override
  String editTitleNamed(Object app) {
    return 'Editar: $app';
  }

  @override
  String get editWorkerUrl => 'Editar URL do Worker';

  @override
  String get engine => 'Motor';

  @override
  String engineChanged(Object previous, Object current) {
    return 'Motor alterado: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return 'Motor confirmado: $engine';
  }

  @override
  String get engineDetectionFailed => 'Falha ao detectar o motor';

  @override
  String get enhance => 'Melhorar';

  @override
  String get enhanceConfirmBody =>
      'A IA vai reescrever o documento. Não é possível desfazer.';

  @override
  String enhanceConfirmTitle(Object label) {
    return 'Melhorar $label?';
  }

  @override
  String enhanceError(Object label, Object error) {
    return '$label: erro ao melhorar: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return '$label: melhoria iniciada no servidor...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return '$label: melhorado com sucesso';
  }

  @override
  String get enhancementFailed => 'Falha ao melhorar';

  @override
  String get enterConceptOrName => 'Digite uma ideia ou o nome do projeto';

  @override
  String get enterServerUrlDesc =>
      'Digite a URL do seu servidor Auto Game Builder';

  @override
  String get enterUrlInPhoneApp =>
      'Digite esta URL no app do celular para conectar de longe';

  @override
  String get enterValidUrl =>
      'Digite uma URL válida (ex.: http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc =>
      'Digite a URL do seu Worker para conectar de longe';

  @override
  String errorWithMessage(Object error) {
    return 'Erro: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return 'A cada $minutes min';
  }

  @override
  String exitLabelWith(Object code) {
    return 'Saída: $code';
  }

  @override
  String get expandFoldersOrCreate =>
      'Abra as pastas abaixo ou crie um novo app';

  @override
  String get failed => 'Falhou';

  @override
  String failedCountLabel(Object count) {
    return '$count com falha';
  }

  @override
  String get failedToBrainstorm => 'Falha no brainstorm';

  @override
  String get failedToCreateApp => 'Falha ao criar o app';

  @override
  String get failedToCreateItem => 'Falha ao criar o item';

  @override
  String get failedToCreateTestTask => 'Falha ao criar a tarefa de teste';

  @override
  String get failedToDelete => 'Falha ao excluir';

  @override
  String get failedToLoadApp => 'Falha ao carregar o app';

  @override
  String get failedToLoadAutomations => 'Falha ao carregar as automações';

  @override
  String get failedToLoadLogs => 'Falha ao carregar os logs';

  @override
  String get failedToLoadTasks => 'Falha ao carregar as tarefas';

  @override
  String failedToLoadWithError(Object error) {
    return 'Falha ao carregar: $error';
  }

  @override
  String get failedToRefreshApp => 'Falha ao atualizar o app';

  @override
  String get failedToRequestCodeCheck =>
      'Falha ao solicitar a checagem de código';

  @override
  String get failedToRequestIdeas => 'Falha ao solicitar ideias';

  @override
  String get failedToReset => 'Falha ao reiniciar';

  @override
  String get failedToRunTask => 'Falha ao executar a tarefa';

  @override
  String failedToSave(Object error) {
    return 'Falha ao salvar: $error';
  }

  @override
  String get failedToStartReupload => 'Falha ao iniciar o reenvio';

  @override
  String failedToStartServer(Object error) {
    return 'Falha ao iniciar o servidor: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return 'Falha ao iniciar: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return '$action: falha ao iniciar';
  }

  @override
  String get failedToTriggerRun => 'Falha ao iniciar a execução';

  @override
  String get failedToUpdate => 'Falha ao atualizar';

  @override
  String get failedToUpdateAiAgent => 'Falha ao atualizar o agente de IA';

  @override
  String get failedToUpdateMcp => 'Falha ao atualizar o MCP';

  @override
  String get favoritesOnly => 'Só favoritos';

  @override
  String get feedback => 'Feedback';

  @override
  String fileTooLarge(Object max, Object files) {
    return 'Grande demais (máx. $max MB): $files';
  }

  @override
  String get filterAll => 'Todos';

  @override
  String get filterClosed => 'Fechados';

  @override
  String get filterOpen => 'Abertos';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '1 resultado',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return 'pronto $time';
  }

  @override
  String finishedFailedAgo(Object time) {
    return 'falhou $time';
  }

  @override
  String forceRefreshFailed(Object error) {
    return 'Falha na atualização completa: $error';
  }

  @override
  String get forceRefreshTooltip =>
      'Atualizar tudo do servidor (limpa o cache local)';

  @override
  String get fullAutoMode => 'Modo totalmente automático';

  @override
  String get fullAutoModeOn =>
      'A IA lê as tarefas, corrige, gera novas ideias e repete';

  @override
  String get generate => 'Gerar';

  @override
  String get generateIdeas => 'Gerar ideias';

  @override
  String get generateIdeasHint => 'ex.: \"Ideias para melhorar a interface\"';

  @override
  String get genre => 'Gênero';

  @override
  String get genreAction => 'Ação';

  @override
  String get genreAny => 'Qualquer um';

  @override
  String get genreArcade => 'Arcade';

  @override
  String get genreCardGame => 'Jogo de cartas';

  @override
  String get genreIdleClicker => 'Idle/Clicker';

  @override
  String get genrePuzzle => 'Puzzle';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => 'Simulação';

  @override
  String get genreStrategy => 'Estratégia';

  @override
  String get genreTowerDefense => 'Tower defense';

  @override
  String get getStarted => 'Começar';

  @override
  String get googleAccount => 'Conta do Google';

  @override
  String get hide => 'Ocultar';

  @override
  String highCount(Object count) {
    return '$count altos';
  }

  @override
  String get ideaGenerationRequested => 'Geração de ideias solicitada';

  @override
  String get installed => 'instalado';

  @override
  String get intervalMinLabel => 'Intervalo (min): ';

  @override
  String get invalidQrData => 'Dados do QR code inválidos';

  @override
  String get issueCreated => 'Problema criado';

  @override
  String get issueTitleHint => 'Título do problema';

  @override
  String get issues => 'Problemas';

  @override
  String get itemCreated => 'Item criado';

  @override
  String get justNow => 'Agora mesmo';

  @override
  String get language => 'Idioma';

  @override
  String get later => 'Depois';

  @override
  String get links => 'Links';

  @override
  String get loginTagline =>
      'Gerencie seus projetos de jogos de qualquer lugar';

  @override
  String get logs => 'Logs';

  @override
  String get maintenanceOnly => 'Só manutenção';

  @override
  String get markAsCompleted => 'Marcar como concluído';

  @override
  String get markComplete => 'Marcar como concluída';

  @override
  String markCompleteConfirm(Object title) {
    return 'Marcar \"$title\" como concluída?';
  }

  @override
  String get markedAsCompleted => 'Marcada como concluída';

  @override
  String maxMinutes(Object minutes) {
    return 'Máx. $minutes min';
  }

  @override
  String get maxSessionMinLabel => 'Sessão máx. (min): ';

  @override
  String get mcpConfiguredPerApp =>
      'Os servidores MCP são configurados por app, na página de detalhes.';

  @override
  String get mcpServers => 'Servidores MCP';

  @override
  String mcpServersActive(Object count) {
    return 'Servidores MCP ($count ativos)';
  }

  @override
  String get mcpServersDesc =>
      'Servidores de ferramentas disponíveis em todas as execuções de IA deste app';

  @override
  String mediumCount(Object count) {
    return '$count médios';
  }

  @override
  String get moveBackToActive => 'Voltar para ativos';

  @override
  String get moveToCompletedFolder => 'Mover para a pasta de concluídos';

  @override
  String get nameIsRequired => 'O nome é obrigatório';

  @override
  String get needHelpSettingUp => 'Precisa de ajuda para configurar?';

  @override
  String get newApp => 'Novo app';

  @override
  String get newAutomation => 'Nova automação';

  @override
  String get newChat => 'Nova conversa';

  @override
  String get newItem => 'Novo item';

  @override
  String get newPrompt => 'Novo prompt';

  @override
  String newReportsCount(Object count) {
    return '$count novos relatos';
  }

  @override
  String get nextRunIn => 'Próxima execução em';

  @override
  String get noApiKeyFound =>
      'Nenhuma chave de API encontrada: reinicie o servidor para gerar uma';

  @override
  String get noAppsMatch => 'Nenhum app corresponde';

  @override
  String get noAppsYet => 'Nenhum app ainda';

  @override
  String get noArtBibleYet =>
      'Nenhuma bíblia de arte ainda. Toque em Adicionar para definir a identidade visual: paleta, tipografia, proibições.';

  @override
  String get noAutomationsMatchFilters =>
      'Nenhuma automação corresponde aos filtros';

  @override
  String get noAutomationsYet => 'Nenhuma automação ainda';

  @override
  String noBuildTargetsFor(Object type) {
    return 'Não há tipos de build para projetos $type.';
  }

  @override
  String get noBuildsYet => 'Nenhuma build ainda';

  @override
  String get noChatsYet => 'Nenhuma conversa ainda';

  @override
  String get noClaudeMdYet =>
      'Nenhum CLAUDE.md ainda. Toque em Adicionar para definir as instruções do projeto para a IA.';

  @override
  String get noDesignDocYet =>
      'Nenhum documento de design ainda. Toque em Adicionar para descrever a visão do app.';

  @override
  String get noDirectivesYet => 'Nenhuma diretiva enviada ainda.';

  @override
  String get noFavoritePrompts => 'Nenhum prompt favorito ainda';

  @override
  String get noItemsFound => 'Nenhum item encontrado';

  @override
  String get noLogsFound => 'Nenhum log encontrado';

  @override
  String get noNewReports => 'Nenhum relato novo';

  @override
  String get noOpenReports => 'Nenhum relato aberto';

  @override
  String get noOpenTasksToDependOn => 'Nenhuma tarefa aberta da qual depender';

  @override
  String get noPendingItems => 'Nenhum item pendente para trabalhar';

  @override
  String get noPromptHistory =>
      'Nenhum histórico de prompts ainda.\nGere ideias para criá-lo.';

  @override
  String get noReportsHere => 'Nenhum relato aqui';

  @override
  String get noWorkerUrlDetected =>
      'Nenhuma URL do Worker em settings.json.\nConfigure um Cloudflare Worker para o acesso remoto.';

  @override
  String get notAvailableShort => 'N/D';

  @override
  String get notConfigured => 'Não configurado';

  @override
  String get notConnected => 'Não conectado';

  @override
  String get notInstalled => 'não instalado';

  @override
  String get notPaired => 'Não pareado';

  @override
  String get notSet => '(não definido)';

  @override
  String get notYetUploaded => 'ainda não enviado';

  @override
  String get onHold => 'Em espera';

  @override
  String get oneShotRunEndsIn => 'A execução única termina em';

  @override
  String oneTimeRunTriggered(Object app) {
    return '$app: execução única iniciada';
  }

  @override
  String openCountLabel(Object count) {
    return '$count abertos';
  }

  @override
  String get openPdf => 'Abrir PDF';

  @override
  String get openingPdf => 'Abrindo PDF…';

  @override
  String get orSeparator => 'OU';

  @override
  String get output => 'Saída';

  @override
  String get packageName => 'Nome do pacote';

  @override
  String get paired => 'Pareado';

  @override
  String get pairedSuccessfully => 'Pareado com sucesso!';

  @override
  String get perfProfileTaskCreated => 'Tarefa de análise de desempenho criada';

  @override
  String get performanceProfile => 'Análise de desempenho';

  @override
  String get performanceProfileSubtitle =>
      'Quedas de quadros, memória, tempo de carregamento';

  @override
  String get photo => 'Foto';

  @override
  String get postpone => 'Adiar';

  @override
  String postponedCount(Object count) {
    return 'Adiados ($count)';
  }

  @override
  String get pressBackAgainToExit => 'Pressione voltar de novo para sair';

  @override
  String get previousChat => 'Conversa anterior';

  @override
  String get priority => 'Prioridade';

  @override
  String processingTasks(Object done, Object total) {
    return 'Processando $done de $total tarefas...';
  }

  @override
  String get projectPath => 'Caminho do projeto';

  @override
  String get promptHistory => 'Histórico de prompts';

  @override
  String get promptHistoryTooltip => 'Histórico de prompts';

  @override
  String get publish => 'Publicar';

  @override
  String get pullAndRebuild => 'Baixar e recompilar';

  @override
  String get pullFailed => 'Falha no pull';

  @override
  String get pullNow => 'Baixar agora';

  @override
  String get pullOnly => 'Só baixar';

  @override
  String purchaseFailed(Object error) {
    return 'Falha na compra: $error';
  }

  @override
  String get putOnHoldForLater => 'Deixar em espera para depois';

  @override
  String get pythonSectionDesc =>
      'Execute scripts e gerencie o projeto Python pelo servidor.';

  @override
  String get quickIssue => 'Problema rápido';

  @override
  String get rePairWithQr => 'Parear de novo com QR code';

  @override
  String get rebuild => 'Recompilar';

  @override
  String get rebuildBody => 'Iniciar uma nova build do zero?';

  @override
  String get rebuildTitle => 'Recompilar?';

  @override
  String get recentBuilds => 'Builds recentes';

  @override
  String get refresh => 'Atualizar';

  @override
  String refreshFailedShowingCached(Object message) {
    return 'Falha ao atualizar: mostrando os últimos dados sincronizados. $message';
  }

  @override
  String get refreshedFromServer => 'Atualizado do servidor';

  @override
  String get reload => 'Recarregar';

  @override
  String get reopen => 'Reabrir';

  @override
  String get reportBugOrSuggestion => 'Relatar bug / sugestão';

  @override
  String get reportBugSubtitle => 'Diga o que corrigir ou adicionar';

  @override
  String get shareUsageStats => 'Compartilhar estatísticas de uso anônimas';

  @override
  String get shareUsageStatsDesc =>
      'Contagens anônimas de sessões e de telas abertas. Sem nomes de projetos, sem textos de tarefas, sem caminhos.';

  @override
  String get reportConsent =>
      'Concordo em enviar este relato com as informações do aparelho (modelo, sistema e versão do app) ao desenvolvedor para ajudar a corrigir problemas.';

  @override
  String get reportHint => 'O que aconteceu, ou o que você gostaria de ver?';

  @override
  String get reportSentThanks => 'Obrigado! Seu relato foi enviado.';

  @override
  String get reset => 'Reiniciar';

  @override
  String get resetServer => 'Reiniciar servidor';

  @override
  String get resetServerBody => 'O servidor backend será reiniciado.';

  @override
  String resetServerRunningNote(Object count) {
    return '$count automação(ões) em execução serão paradas antes, para não reiniciarem sozinhas.';
  }

  @override
  String get resumeActiveDevelopment => 'Retomar o desenvolvimento ativo';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get retryUpload => 'Tentar envio de novo';

  @override
  String get reuploadStarted => 'Reenvio iniciado';

  @override
  String get run => 'Executar';

  @override
  String get runAgainBody =>
      'Já há uma execução única em andamento, mas a IA pode ter parado antes. Iniciar outra?';

  @override
  String get runAgainTitle => 'Executar de novo?';

  @override
  String get runAnyway => 'Executar mesmo assim';

  @override
  String get runCheck => 'Executar checagem';

  @override
  String get runOnce => 'Executar uma vez';

  @override
  String get runOnceInProgress => 'Executar uma vez (em andamento)';

  @override
  String get running => 'Em execução';

  @override
  String get save => 'Salvar';

  @override
  String get saveChanges => 'Salvar alterações';

  @override
  String get saveEmptyGddBody => 'O documento de design atual será apagado.';

  @override
  String get saveEmptyGddTitle => 'Salvar GDD vazio?';

  @override
  String get saving => 'Salvando...';

  @override
  String scanError(Object error) {
    return 'Erro na busca: $error';
  }

  @override
  String get scanForProjects => 'Procurar projetos';

  @override
  String get scanPairingQrTitle => 'Ler QR code de pareamento';

  @override
  String get scanQrToPair => 'Ler QR code para parear';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return '$found pastas verificadas: $imported importadas, $skipped ignoradas';
  }

  @override
  String get scanThisQr => 'Leia este QR com o celular';

  @override
  String get scanToInstall => 'Leia para instalar no celular';

  @override
  String get scopeCheck => 'Checagem de escopo';

  @override
  String get scopeCheckSubtitle => 'Lista de cortes e teste de realismo';

  @override
  String get scopeCheckTaskCreated => 'Tarefa de escopo criada';

  @override
  String get screenshotsOptional => 'Capturas de tela (opcional)';

  @override
  String get screenshotsTooLarge =>
      'As capturas são grandes: talvez seja preciso remover uma.';

  @override
  String get searchAppsHint => 'Buscar apps...';

  @override
  String searchFilterChip(Object query) {
    return 'Busca: \"$query\"';
  }

  @override
  String get searchHint => 'Buscar...';

  @override
  String get sectionAiAgents => 'Agentes de IA';

  @override
  String get sectionGameEngines => 'Motores de jogo';

  @override
  String get sectionPaths => 'Caminhos';

  @override
  String get sectionServices => 'Serviços';

  @override
  String get sectionSystemTools => 'Ferramentas do sistema';

  @override
  String get selectAnApp => 'Selecione um app';

  @override
  String get selectAnAppFirst => 'Selecione um app primeiro';

  @override
  String get selectApp => 'Selecionar app';

  @override
  String get selectAppForContext =>
      'Selecione um app como contexto ou faça perguntas gerais';

  @override
  String get selectAppToViewItems => 'Selecione um app para ver os itens';

  @override
  String get selectCategoriesOrPrompt =>
      'Selecione categorias ou escreva seu próprio prompt.';

  @override
  String get sendReport => 'Enviar relato';

  @override
  String get sending => 'Enviando…';

  @override
  String get server => 'Servidor';

  @override
  String get serverConfiguration => 'Configuração do servidor';

  @override
  String get serverConnection => 'Conexão com o servidor';

  @override
  String serverReturnedStatus(Object status) {
    return 'O servidor respondeu com o status $status';
  }

  @override
  String get serverStarted => 'Servidor iniciado!';

  @override
  String get serverStartedHealthFailed =>
      'Servidor iniciado, mas a verificação falhou';

  @override
  String get serverStopped => 'Servidor parado';

  @override
  String get serverUnreachable => 'Servidor inacessível';

  @override
  String get serverUrl => 'URL do servidor';

  @override
  String get sessionEndsIn => 'A sessão termina em';

  @override
  String get sessionRefreshed =>
      'Sessão renovada: o contexto recente foi mantido';

  @override
  String get settings => 'Configurações';

  @override
  String get settingsJsonNotFound => 'settings.json não encontrado';

  @override
  String get settingsJsonRestartNote =>
      'settings.json: reinicie o servidor após alterar';

  @override
  String get settingsSavedRestart =>
      'Configurações salvas: reinicie o servidor para aplicar';

  @override
  String get setupInstructions => 'Instruções de configuração';

  @override
  String get setupServerFirst => 'Primeiro configure o servidor no seu PC';

  @override
  String get setupStepCloneRepo => 'Clone o repositório:';

  @override
  String get setupStepEnterUrl =>
      'Digite a URL mostrada no terminal (ex.: http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => 'Instale as dependências:';

  @override
  String get setupStepInstallPython => 'Instale o Python 3.10+ no seu PC';

  @override
  String get setupStepRunWizard => 'Execute o assistente de configuração:';

  @override
  String get setupStepStartServer => 'Inicie o servidor:';

  @override
  String get show => 'Mostrar';

  @override
  String get showAll => 'Mostrar tudo';

  @override
  String get showAppIcons => 'Mostrar ícones dos apps';

  @override
  String get showAppIconsDesc =>
      'Mostra os ícones reais dos apps no painel em vez dos genéricos';

  @override
  String get showPairingQr => 'Mostrar QR code de pareamento';

  @override
  String get signInCancelled => 'Login cancelado';

  @override
  String signInFailed(Object error) {
    return 'Falha no login: $error';
  }

  @override
  String get signInWithGoogle => 'Entrar com o Google';

  @override
  String get signOut => 'Sair';

  @override
  String get signingIn => 'Entrando...';

  @override
  String get start => 'Iniciar';

  @override
  String get startBuildFromCardAbove => 'Inicie uma build no cartão acima';

  @override
  String get startServer => 'Iniciar servidor';

  @override
  String get startServerNotFound => 'start_server.py não encontrado';

  @override
  String get status => 'Status';

  @override
  String get statusActive => 'Ativas';

  @override
  String get statusBuilt => 'Compiladas';

  @override
  String get statusBuiltLower => 'Compilada';

  @override
  String get statusCompleted => 'Concluídas';

  @override
  String get statusDivided => 'Dividida';

  @override
  String get statusDone => 'Pronta';

  @override
  String get statusFailedLower => 'Falhou';

  @override
  String statusFilterChip(Object value) {
    return 'Status: $value';
  }

  @override
  String get statusInProgress => 'Em andamento';

  @override
  String get statusPending => 'Pendentes';

  @override
  String get statusPendingLower => 'Pendente';

  @override
  String get statusPostponed => 'Adiada';

  @override
  String get stop => 'Parar';

  @override
  String get stopServer => 'Parar servidor';

  @override
  String get stoppedLabel => 'Parado';

  @override
  String stuckSuffix(Object time) {
    return '$time TRAVADA';
  }

  @override
  String get studioReviews => 'Revisões do estúdio';

  @override
  String get submit => 'Enviar';

  @override
  String get submitting => 'Enviando...';

  @override
  String get suggestApiBackend => 'API e backend';

  @override
  String get suggestFeatureIntegration => 'Integração de recursos';

  @override
  String get suggestFixFailures => 'Corrigir falhas';

  @override
  String get suggestGddAligned => 'Alinhado ao GDD';

  @override
  String get suggestImproveCodebase => 'Melhorar o código';

  @override
  String get suggestNextMilestone => 'Próximo marco';

  @override
  String get suggestPerformanceBoost => 'Mais desempenho';

  @override
  String get suggestRevenueIdeas => 'Ideias de receita';

  @override
  String get suggestSecurityHardening => 'Reforço de segurança';

  @override
  String get suggestTaskPrioritization => 'Priorizar tarefas';

  @override
  String get suggestTestingQa => 'Testes e qualidade';

  @override
  String get suggestUserEngagement => 'Engajamento dos usuários';

  @override
  String get suggestUxPolish => 'Polimento de UX';

  @override
  String get suggestedForYou => 'Sugestões para você';

  @override
  String get summary => 'Resumo';

  @override
  String get supportDevelopment => 'Apoiar o desenvolvimento';

  @override
  String get supportDevelopmentDesc =>
      'Gostando do app? Considere apoiar o desenvolvimento!';

  @override
  String get syncFailed => 'Falha na sincronização';

  @override
  String syncedAgo(Object time) {
    return 'Sincronizado $time';
  }

  @override
  String get tapPlusToCreateAutomation =>
      'Toque em + para criar sua primeira automação';

  @override
  String get tapPlusToStartConversation =>
      'Toque em + para iniciar uma conversa';

  @override
  String get tapToAddLongPressToEdit =>
      'Toque para adicionar, segure para editar';

  @override
  String get tapToOpenLongPressToEdit => 'Toque para abrir, segure para editar';

  @override
  String get tapToRedetectEngine =>
      'Toque para detectar o motor de novo no disco';

  @override
  String taskLabelWith(Object task) {
    return 'Tarefa: $task';
  }

  @override
  String get taskOverview => 'Visão geral das tarefas';

  @override
  String get taskResetToPending => 'Tarefa voltou para pendente';

  @override
  String get tasks => 'Tarefas';

  @override
  String get techDebtScan => 'Busca de dívida técnica';

  @override
  String get techDebtScanSubtitle => 'Scripts gigantes, duplicados, TODOs';

  @override
  String get techDebtTaskCreated => 'Tarefa de dívida técnica criada';

  @override
  String get tellUsMore => 'Conte mais';

  @override
  String get test => 'Testar';

  @override
  String get testConnection => 'Testar conexão';

  @override
  String get testTaskCreated => 'Tarefa de teste criada';

  @override
  String get testing => 'Testando...';

  @override
  String get theme => 'Tema';

  @override
  String get thinking => 'Pensando...';

  @override
  String timeDaysAgo(Object days) {
    return 'há $days d';
  }

  @override
  String timeHoursAgo(Object hours) {
    return 'há $hours h';
  }

  @override
  String get timeJustNow => 'agora mesmo';

  @override
  String timeMinutesAgo(Object minutes) {
    return 'há $minutes min';
  }

  @override
  String timeMonthsAgo(Object months) {
    return 'há $months meses';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return 'há $seconds s';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return 'há $weeks sem.';
  }

  @override
  String get titleHint => 'Título';

  @override
  String get titleIsRequired => 'O título é obrigatório';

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
    return '$done de $total itens iniciados';
  }

  @override
  String get tryChangingFilters =>
      'Tente mudar o filtro de categoria ou status';

  @override
  String get type => 'Tipo';

  @override
  String get typeBug => 'Bug';

  @override
  String get typeFeature => 'Recurso';

  @override
  String typeFilterChip(Object value) {
    return 'Tipo: $value';
  }

  @override
  String get typeFix => 'Correção';

  @override
  String get typeIdea => 'Ideia';

  @override
  String get typeIssue => 'Problema';

  @override
  String get updateAvailable => 'Atualização disponível';

  @override
  String get updateAvailableBody =>
      'Há uma nova versão no GitHub.\nBaixe o código mais recente e recompile para atualizar.';

  @override
  String get updateFailed => 'Falha na atualização';

  @override
  String updatedAgo(Object time) {
    return 'atualizado $time';
  }

  @override
  String updatedNamed(Object label) {
    return '$label: atualizado';
  }

  @override
  String get uploadToGooglePlay => 'Enviar para o Google Play';

  @override
  String urgentCountLabel(Object count) {
    return '$count urgentes';
  }

  @override
  String get urgentLabel => 'urgente';

  @override
  String get userFallback => 'Usuário';

  @override
  String get version => 'Versão';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => 'Ver tarefas com falha';

  @override
  String get viewIssues => 'Ver problemas';

  @override
  String get viewOnGitHub => 'Ver no GitHub';

  @override
  String get warningPublishesToAll =>
      'Atenção: publica para todos os usuários!';

  @override
  String get webDeploy => 'Publicação web';

  @override
  String get webDeploySectionDesc =>
      'Compile e publique o app web pelo servidor.';

  @override
  String get website => 'Site';

  @override
  String get whatIsThis => 'O que é isto?';

  @override
  String get workOnAll => 'Trabalhar em tudo';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n($count item(ns) bloqueado(s) serão ignorados.)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return 'Executar a IA em todos os $count item(ns) pendentes?\nEles serão processados um após o outro.';
  }

  @override
  String get workOnAllPending => 'Trabalhar em tudo que está pendente';

  @override
  String get workOnThis => 'Trabalhar nisto';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return 'Executar $agent em:\n\"$title\"';
  }

  @override
  String get workerUrl => 'URL do Worker';

  @override
  String get workerUrlAutoDetected =>
      'Detectada em settings.json (somente leitura)';

  @override
  String get workerUrlCopied => 'URL do Worker copiada';

  @override
  String get workerUrlHelp =>
      'Pegue esta URL no app de desktop ou com o administrador do servidor';

  @override
  String get workerUrlSaved => 'URL do Worker salva';

  @override
  String get workerUrlSetHint =>
      'Defina cloudflare.worker_url em server/config/settings.json';

  @override
  String get youreAllSet => 'Tudo pronto!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet =>
      'Nenhum AGENTS.md ainda. Toque em Adicionar para definir as instruções do projeto para a IA.';

  @override
  String get cannotSaveEmptyAgentsMd =>
      'Não é possível salvar um AGENTS.md vazio';

  @override
  String get agentsMdSaved => 'AGENTS.md salvo';

  @override
  String get reportEmailLabel => 'E-mail (opcional)';

  @override
  String get reportEmailHint => 'seu e-mail, se quiser uma resposta';

  @override
  String get reportEmailNote =>
      'Usado só para responder a este relato. Deixe vazio para ficar anônimo.';

  @override
  String get reportEmailInvalid => 'Isto não parece um endereço de e-mail.';

  @override
  String get reportReply => 'Responder';

  @override
  String reportReplySubject(String app) {
    return 'Sobre seu relato do $app';
  }

  @override
  String get navDelivery => 'Entrega';

  @override
  String get navBuckets => 'Buckets';

  @override
  String get deliveryModeTooltip => 'Modo de entrega';

  @override
  String get apiKeyRefusedBanner =>
      'Chave de API recusada: toque para corrigir nas Configurações';

  @override
  String get errOffline => 'Servidor inacessível: verifique sua conexão';

  @override
  String get errTimeout =>
      'O servidor demorou demais para responder: tente de novo';

  @override
  String errGatewayTimeout(int status) {
    return 'O servidor não respondeu a tempo (timeout do gateway $status)';
  }

  @override
  String errGateway(int status) {
    return 'O servidor está inacessível atrás do gateway (erro $status): verifique se ele está rodando';
  }

  @override
  String errServer(int status) {
    return 'Erro do servidor ($status): tente mais tarde';
  }

  @override
  String errUnauthorized(int status) {
    return 'Não autorizado ($status): verifique a chave de API nas Configurações';
  }

  @override
  String errNotFound(int status) {
    return 'Não encontrado no servidor ($status)';
  }

  @override
  String errRateLimited(int status) {
    return 'Muitas solicitações ($status): espere um pouco e tente de novo';
  }

  @override
  String errTooLarge(int status) {
    return 'Grande demais para o servidor ($status)';
  }

  @override
  String errRejected(int status) {
    return 'O servidor recusou a solicitação ($status)';
  }

  @override
  String get errBadResponse =>
      'O servidor enviou uma resposta que o app não conseguiu ler';

  @override
  String get errUnknown => 'A solicitação falhou: tente de novo';

  @override
  String bucketsCounting(String bucket) {
    return 'Contando $bucket...';
  }

  @override
  String get bucketsTakedownTitle => 'Retirada (novo + legado)';

  @override
  String get bucketsDeleteForeverTitle => 'Excluir para sempre';

  @override
  String bucketsDeleteWarning(int count) {
    return '$count objetos serão excluídos. NÃO É POSSÍVEL DESFAZER.';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return '$count chaves não têm par no gêmeo legado: serão excluídas só deste bucket.';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return 'Digite o nome do bucket para confirmar: $bucket';
  }

  @override
  String get bucketsTakedown => 'Retirada';

  @override
  String bucketsDeleted(int count) {
    return '$count objetos excluídos';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return '$count objetos excluídos, $twin do gêmeo legado';
  }

  @override
  String bucketsCopySource(String path) {
    return 'Origem: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return 'Pasta de origem: $path';
  }

  @override
  String get bucketsWholeBucket => '(bucket inteiro)';

  @override
  String get bucketsCopyNote =>
      'A cópia roda dentro do serviço de armazenamento: nada passa pelo celular.';

  @override
  String get bucketsTargetKey => 'Chave de destino';

  @override
  String get bucketsTargetPrefix => 'Prefixo de destino';

  @override
  String bucketsCopyStarted(String op) {
    return 'Cópia iniciada ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => 'Corrigir cabeçalhos';

  @override
  String bucketsFixHeadersBody(String path) {
    return 'O cabeçalho Cache-Control dos objetos em $path é verificado; um objeto fora do padrão é regravado no lugar (Content-Type é mantido). Nada é baixado.\n\nPrefixos deixados mutáveis de propósito são ignorados.';
  }

  @override
  String bucketsFixStarted(String op) {
    return 'Correção de cabeçalhos iniciada ($op)';
  }

  @override
  String get bucketsOperations => 'Operações';

  @override
  String get bucketsNoOperations => 'Nenhuma operação ainda';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  ok $ok  ·  falhas $failed';
  }

  @override
  String get bucketsTwinDiffRunning => 'Calculando a diferença com o gêmeo...';

  @override
  String get bucketsLocalDiffRunning => 'Calculando a diferença local...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (gêmeo legado)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return 'Pasta local publicada <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => 'Faltando no gêmeo legado';

  @override
  String get bucketsMissingInBucket => 'Faltando no bucket';

  @override
  String get bucketsOnlyInLegacy => 'Só no gêmeo legado';

  @override
  String get bucketsOnlyInBucket => 'Só no bucket';

  @override
  String get bucketsSizeMismatch => 'Tamanho diferente';

  @override
  String get bucketsUnmapped => 'Sem correspondência (nenhuma regra)';

  @override
  String get bucketsDerived => 'Gerados no bucket (miniaturas)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => 'Corrigir cabeçalhos desta pasta';

  @override
  String get bucketsDiffs => 'Diferenças';

  @override
  String get bucketsTwinDiff => 'Diferença do gêmeo legado';

  @override
  String get bucketsLocalDiff => 'Diferença da pasta local';

  @override
  String get bucketsIntro =>
      'Um bucket é o armazém com o nome do seu conteúdo. As contagens são feitas sob demanda (só listagem, nada é baixado).';

  @override
  String get bucketsBadgeLegacy => 'LEGADO';

  @override
  String get bucketsBadgePrivate => 'privado';

  @override
  String get bucketsBadgeContent => 'conteúdo';

  @override
  String get bucketsNotCounted => 'não contado';

  @override
  String bucketsObjectCount(int count) {
    return '$count objetos';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return 'gêmeo: $twin';
  }

  @override
  String get bucketsCount => 'Contar';

  @override
  String get bucketsEmptyFolder => 'Esta pasta está vazia';

  @override
  String get bucketsTruncated => 'A lista foi cortada: abra uma pasta menor';

  @override
  String bucketsSelectedCount(int count) {
    return '$count selecionados';
  }

  @override
  String get bucketsClearSelection => 'Limpar seleção';

  @override
  String get bucketsTakedownTooltip =>
      'Retirada (excluir também do gêmeo legado)';

  @override
  String get bucketsSize => 'Tamanho';

  @override
  String get bucketsContentType => 'Tipo';

  @override
  String get bucketsModified => 'Modificado';

  @override
  String get bucketsNone => '(nenhum)';

  @override
  String get bucketsMutableOnPurpose =>
      'Mutável de propósito: nenhum padrão se aplica';

  @override
  String bucketsHeaderOk(String kind) {
    return 'Atende ao padrão de cache ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return 'Padrão: $expected';
  }

  @override
  String get bucketsLegacyTwin => 'Gêmeo legado';

  @override
  String get bucketsAddressCopied => 'Endereço copiado';

  @override
  String get bucketsCopyAddress => 'Copiar endereço';

  @override
  String get bucketsOpen => 'Abrir';

  @override
  String get bucketsPrivateNoAddress =>
      'Este bucket é privado: não tem endereço público';

  @override
  String get kindCard => 'Carta';

  @override
  String get assetCodeMode => 'Modo de código';

  @override
  String get deliveryPoolNeverRan => 'nunca rodou';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (simulação)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · $total imagens, $valid válidas, $tagged com tags, $failed com falha';
  }

  @override
  String get reportErrEmpty => 'Escreva uma mensagem primeiro.';

  @override
  String get reportErrTooLarge =>
      'Os anexos são grandes demais. Remova um e tente de novo.';

  @override
  String deliverySavedLive(Object time) {
    return 'Salvo e NO AR ($time): atualizando as contagens';
  }

  @override
  String get deliveryReindexTitle => 'Reler metadados';

  @override
  String get deliveryReindexBody =>
      'Para imagens cujo EXIF mudou no bucket. Digite os nomes dos arquivos separados por vírgulas (ex.: 12.jpg, 340.jpg); deixe vazio para reler TODO o Generic (~1500 arquivos, alguns minutos).';

  @override
  String get deliveryReindexNames => 'Nomes dos arquivos';

  @override
  String get deliveryReindexAction => 'Ler';

  @override
  String deliveryReindexed(Object count) {
    return '$count imagens relidas: manifestos atualizados';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return '$count imagens relidas, $missing não encontradas: manifestos atualizados';
  }

  @override
  String get deliveryDryRunStarted =>
      'Simulação iniciada: só gera um relatório';

  @override
  String get deliveryNormalizeStarted => 'Normalização iniciada';

  @override
  String get deliveryCancelRequested => 'Cancelamento solicitado';

  @override
  String get deliveryNeverSaved => 'nunca salvo';

  @override
  String get deliveryPoolJigsaw => 'Acervo Jigsaw';

  @override
  String get deliveryPoolCards => 'Cartas';

  @override
  String get deliveryPoolEvents => 'Eventos';

  @override
  String get deliveryEvent => 'Evento';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return 'Acervo $pool: $total imagens, $tagged com tags, $untagged sem tags';
  }

  @override
  String get deliverySaveBeforeSwitch =>
      'Salve suas alterações antes de trocar de acervo.';

  @override
  String get deliveryReindexTooltip => 'Reler metadados (se o EXIF mudou)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return 'Última regra: $time  ·  servidas por padrão: $served / $total';
  }

  @override
  String get deliveryIntro =>
      'Chave DESLIGADA = imagens com esse valor saem do manifesto. Salvar vale na hora e agora filtra TODAS as coleções / baralhos; um item que escapa das regras é fechado na lista de bloqueio.';

  @override
  String get deliveryNormalizeTitle => 'Normalizar: gerar as tags que faltam';

  @override
  String get deliveryDryRun => 'Simulação';

  @override
  String get deliveryNormalizeNoStatus =>
      'Status indisponível: o servidor não respondeu a /api/normalize/status';

  @override
  String deliveryIndex(Object index) {
    return 'Índice: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return 'Última execução: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => 'todos os apps (global)';

  @override
  String deliveryBlockTitle(Object scope) {
    return 'Bloqueio · $scope';
  }

  @override
  String get deliveryOpenList => 'Abrir a lista';

  @override
  String get deliveryBlockIntro =>
      'Um bloqueio global vale em TODOS os apps; selecione um app para bloquear só nele. Aplicado DEPOIS das regras.';

  @override
  String get deliveryBlockEmpty =>
      'Nada para bloquear neste acervo (o bucket está vazio).';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return '$count itens · $tagged/$count com tags';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return '$count itens · $tagged/$count com tags · TUDO BLOQUEADO';
  }

  @override
  String get deliveryAppsHint => 'Apps: toque para editar a regra do app';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return 'Padrão  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      'Regra padrão: versões antigas que não enviam ?app= e apps sem regra própria';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return 'Regra própria para $app';
  }

  @override
  String get deliveryCustomRuleOn => 'Desligue para voltar ao padrão';

  @override
  String get deliveryCustomRuleOff =>
      'Desligada: vale a regra padrão. Ao ligar, ela começa com uma cópia do padrão.';

  @override
  String get deliveryScopeTitle => 'Só as coleções selecionadas';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return '$selected/$total coleções: as recém-publicadas NÃO chegam a este app';
  }

  @override
  String get deliveryScopeOff =>
      'Desligado: toda nova coleção publicada também chega a este app';

  @override
  String get deliveryScopeNone =>
      'Nenhuma selecionada: uma lista vazia não é salva, a regra volta para \"todas\".';

  @override
  String get deliveryRulesEnabled => 'Regras ativadas';

  @override
  String get deliveryRulesEnabledHint =>
      'Desligado = este conjunto de regras não filtra nada';

  @override
  String get deliveryServeUntagged => 'Servir imagens sem tags';

  @override
  String deliveryUntaggedCount(Object count) {
    return '$count imagens não têm metadados';
  }

  @override
  String get deliveryQuick => 'Rápido:';

  @override
  String deliveryOffCount(Object count) {
    return '$count desligados';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · $count valores';
  }

  @override
  String get deliveryUnsaved => 'Há alterações não salvas';

  @override
  String get deliveryInSync => 'Igual ao servidor';

  @override
  String get deliverySavePublish => 'Salvar e publicar';

  @override
  String get notesTab => 'Notas';

  @override
  String get filterUnread => 'Não lidas';

  @override
  String get noNotices => 'Nenhuma nota ainda';

  @override
  String get noUnreadNotices => 'Nenhuma nota não lida';

  @override
  String get markUnread => 'Marcar como não lida';

  @override
  String get deleteNoticeTitle => 'Excluir nota?';

  @override
  String get deleteNoticeBody => 'Esta nota será removida para sempre.';

  @override
  String get usersTitle => 'Usuários';

  @override
  String get usersManage => 'Gerenciar usuários';

  @override
  String get usersManageSubtitle =>
      'Adicione um membro, dê uma nova chave, desative uma chave';

  @override
  String get agbAccountTitle => 'Conta no servidor';

  @override
  String signedInAs(Object name) {
    return 'Conectado como $name';
  }

  @override
  String get roleAdmin => 'Administrador';

  @override
  String get roleMember => 'Membro';

  @override
  String get usersAddMember => 'Adicionar membro';

  @override
  String get usersName => 'Nome';

  @override
  String get usersProjectsRoot => 'Pasta de projetos no servidor';

  @override
  String get usersProjectsRootHint =>
      'Os novos apps deste membro são criados nesta pasta';

  @override
  String get usersCreate => 'Criar';

  @override
  String get usersNameRequired => 'Digite um nome';

  @override
  String usersKeyTitle(Object name) {
    return 'Chave de $name';
  }

  @override
  String get usersKeyOnce =>
      'Esta chave é mostrada só uma vez. Copie agora e envie em particular.';

  @override
  String get usersCopyKey => 'Copiar chave';

  @override
  String get usersKeyCopied => 'Copiada';

  @override
  String get usersScanToPair =>
      'No celular do membro: Configurações > Ler QR para parear.';

  @override
  String usersAppCount(int count) {
    return 'Apps: $count';
  }

  @override
  String get usersInactive => 'Inativo';

  @override
  String get usersDeactivate => 'Desativar';

  @override
  String usersDeactivateTitle(Object name) {
    return 'Desativar $name?';
  }

  @override
  String get usersDeactivateBody =>
      'A chave dessa pessoa para de funcionar na hora. Os apps dela ficam no servidor.';

  @override
  String get usersRotateKey => 'Nova chave';

  @override
  String usersRotateTitle(Object name) {
    return 'Dar uma nova chave a $name?';
  }

  @override
  String get usersRotateBody => 'A chave atual para de funcionar na hora.';

  @override
  String get usersEmpty => 'Nenhum usuário ainda';

  @override
  String buildStartedBy(Object name) {
    return 'Iniciada por $name';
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
  String get storeNotOnStore => 'ainda não está na loja';

  @override
  String get storeNotChecked => 'ainda não verificado';

  @override
  String get trackProduction => 'Produção';

  @override
  String get trackLive => 'No ar';

  @override
  String get trackApproved => 'Aprovado, pronto para lançar';

  @override
  String get storeNotReleasedYet => 'Ainda não lançado';

  @override
  String get trackReview => 'Em análise';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => 'Em preparação';

  @override
  String get storeRefreshStatus => 'Atualizar status da loja';

  @override
  String storeLastChecked(Object time) {
    return 'Última verificação $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return 'A última verificação falhou: $error';
  }

  @override
  String get storeShowDetails => 'Mostrar detalhes da loja';

  @override
  String get storeHideDetails => 'Ocultar detalhes da loja';

  @override
  String get storeNoBuildAttached => 'nenhuma build anexada';

  @override
  String storeActionFailed(Object error) {
    return 'Falhou: $error';
  }

  @override
  String get promoteToProduction => 'Promover para produção';

  @override
  String get promoteChooseSource => 'Qual faixa vai para produção?';

  @override
  String promoteBody(Object version, Object track) {
    return 'A versão $version de $track vai para produção para todos os usuários. Nada é recompilado.';
  }

  @override
  String get promoteNoSource =>
      'Nenhuma faixa tem uma versão ativa para promover.';

  @override
  String get promoteConfirm => 'Promover';

  @override
  String promoteDone(Object version, Object track) {
    return 'A versão $version agora está em $track.';
  }

  @override
  String get submitForReview => 'Enviar para análise';

  @override
  String get submitReviewTitle => 'Enviar para a App Review?';

  @override
  String submitReviewBody(Object version) {
    return 'A versão $version é enviada à Apple para análise. Depois de aprovada, pode chegar a todos os usuários da App Store. Não é possível desfazer por este app.';
  }

  @override
  String get submitReviewConfirm => 'Sim, enviar';

  @override
  String submitReviewDone(Object version) {
    return 'A versão $version foi enviada para análise.';
  }

  @override
  String get tryDemo => 'Testar demo';

  @override
  String get tryDemoSubtitle =>
      'Explore todas as telas com dados de exemplo. Não precisa de servidor.';

  @override
  String get demoBanner => 'Demo: dados de exemplo, ações simuladas';

  @override
  String get exitDemo => 'Sair da demo';

  @override
  String get signInWithApple => 'Iniciar sessão com a Apple';

  @override
  String get continueWithoutAccount => 'Continuar sem conta';

  @override
  String get continueWithoutAccountHint =>
      'Tudo funciona. Sua lista de servidores fica neste aparelho; você pode entrar depois nas Configurações.';

  @override
  String get appleAccount => 'Conta Apple';

  @override
  String get appleAccountHint =>
      'Guarda sua lista de servidores no seu ID Apple, para um novo aparelho encontrá-los.';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteAccountTitle => 'Excluir sua conta?';

  @override
  String get deleteAccountBody =>
      'Sua lista de servidores salvos é removida do nosso servidor e o Iniciar sessão com a Apple é revogado para o AGB. Seu servidor AGB e seus projetos não são alterados.';

  @override
  String get accountDeleted => 'Conta excluída';

  @override
  String get storeNotAvailable => 'Loja indisponível';

  @override
  String get storesTitle => 'Lojas';

  @override
  String get storesHint =>
      'O AGB compila e envia só para as lojas ligadas. Desligada = recusado, seja quem for que peça.';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => 'Falha ao carregar os apps';

  @override
  String get savedServersUnavailable =>
      'Não foi possível ler seus servidores salvos. Digite o endereço ou tente mais tarde.';

  @override
  String get uploadToBothStores => 'Enviar para o Google Play e a App Store';

  @override
  String get uploadToAppStore => 'Enviar para o TestFlight / App Store';

  @override
  String get deployToBothStoresBody =>
      'O app é lançado direto em produção no Google Play e na App Store.';

  @override
  String get deployStatusUnreachable =>
      'O servidor não responde. Tentando de novo...';

  @override
  String get buildStarted => 'Build iniciada';

  @override
  String get serverResetDone => 'Servidor reiniciado';

  @override
  String get phaseQueued => 'Na fila';

  @override
  String get phaseWaiting => 'Aguardando';

  @override
  String get phasePreparing => 'Preparando';

  @override
  String get phaseBuilding => 'Compilando';

  @override
  String get phaseUploading => 'Enviando';

  @override
  String get phaseFixing => 'Corrigindo';

  @override
  String get appleAppId => 'ID do app na Apple';

  @override
  String get agentDefault => 'o agente padrão';

  @override
  String get priorityUrgent => 'Urgente';

  @override
  String get priorityHigh => 'Alta';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityLow => 'Baixa';

  @override
  String get levelError => 'Erro';

  @override
  String get levelWarning => 'Aviso';

  @override
  String get levelSuccess => 'Sucesso';

  @override
  String get levelInfo => 'Info';

  @override
  String get unknownApp => 'App desconhecido';

  @override
  String get updateRepoNotFound => 'A pasta do projeto não foi encontrada';

  @override
  String get updateAlreadyCurrent => 'Já está atualizado';

  @override
  String get openAppStoreConnect => 'Abrir App Store Connect';

  @override
  String get openGooglePlay => 'Abrir Google Play';

  @override
  String get themeNavy => 'Azul-marinho';

  @override
  String get themeLight => 'Claro';

  @override
  String get themePink => 'Rosa';
}

/// The translations for Portuguese, as used in Portugal (`pt_PT`).
class AppLocalizationsPtPt extends AppLocalizationsPt {
  AppLocalizationsPtPt() : super('pt_PT');

  @override
  String get about => 'Sobre';

  @override
  String get aboutApp => 'Aplicação';

  @override
  String actionTriggered(Object action) {
    return '$action acionado';
  }

  @override
  String get add => 'Adicionar';

  @override
  String agentLabelWith(Object agent) {
    return 'Agente: $agent';
  }

  @override
  String get agentLocal => 'Local';

  @override
  String get agentNone => 'Nenhum';

  @override
  String get agentRunsOnServer =>
      'O agente é executado no servidor com acesso ao nível do projeto';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return 'IA $agent acionada para \"$title\"';
  }

  @override
  String get aiAgent => 'Agente de IA';

  @override
  String get aiAgentUpdated => 'Agente de IA atualizado';

  @override
  String get aiResponse => 'Resposta da IA';

  @override
  String get allApps => 'Todas as Apps';

  @override
  String get allAppsCompletedOrPostponed =>
      'Todas as apps estão concluídas ou adiadas';

  @override
  String get allAppsHaveAutomations => 'Todas as apps já têm automações';

  @override
  String get allAppsHint => 'Todas as apps';

  @override
  String get allPendingBlocked =>
      'Todos os itens pendentes estão bloqueados por dependências';

  @override
  String get apiConnection => 'Ligação à API';

  @override
  String get apiUrlSaved => 'URL da API guardado';

  @override
  String get appCreated => 'App criada!';

  @override
  String get appDetail => 'Detalhe da App';

  @override
  String get appFallback => 'App';

  @override
  String get appNameHint => 'Nome da App (ex.: My Game)';

  @override
  String get appStatusBuilding => 'a compilar';

  @override
  String get appStatusDeploying => 'a implementar';

  @override
  String get appStatusError => 'erro';

  @override
  String get appStatusFixing => 'a corrigir';

  @override
  String get appStatusIdle => 'inativo';

  @override
  String get appStatusPublished => 'publicado';

  @override
  String get appStatusQueued => 'em fila';

  @override
  String get appStatusUploading => 'a carregar';

  @override
  String get appStatusWorking => 'a trabalhar';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc =>
      'App móvel/desktop com suporte de implementação no Google Play';

  @override
  String get appTypeGodotDesc =>
      'Projeto de jogo com destinos de exportação (Windows, Android, Web)';

  @override
  String get appTypePhaserDesc =>
      'Jogo Phaser 3 + TypeScript, empacotado como AAB Android via Capacitor';

  @override
  String get appTypePythonDesc =>
      'Projeto Python com executor de scripts e gestão de pip';

  @override
  String get appTypeWebDesc =>
      'App web com suporte de implementação em alojamento estático';

  @override
  String get apps => 'Apps';

  @override
  String get archivedLabel => 'arquivado';

  @override
  String get artAndAssets => 'Arte e Recursos';

  @override
  String get artBible => 'Art Bible';

  @override
  String get artBibleCardSubtitle => 'Documento âncora da identidade visual';

  @override
  String get artBibleHint =>
      'Declaração de identidade, paleta (hex), tipografia, proibições, especificações técnicas...';

  @override
  String get artBibleSaved => 'Art bible guardada';

  @override
  String get artBibleShort => 'Art bible';

  @override
  String get artBibleSubtitle =>
      'Âncora da identidade visual — paleta, tipografia, proibições de estilo. Todas as tarefas de recursos referenciam este documento.';

  @override
  String get artBibleTaskCreated => 'Tarefa de art bible criada';

  @override
  String artBibleTitle(Object app) {
    return 'Art Bible - $app';
  }

  @override
  String get askAQuestionHint => 'Faça uma pergunta...';

  @override
  String get askAgent => 'Perguntar ao Agente';

  @override
  String get askAnythingAboutYourApps =>
      'Pergunte o que quiser sobre as suas apps';

  @override
  String get assetAudit => 'Auditoria de Recursos';

  @override
  String get assetAuditSubtitle =>
      'Referências quebradas, órfãos, placeholders';

  @override
  String get assetAuditTaskCreated => 'Tarefa de auditoria de recursos criada';

  @override
  String get assetSpecTaskCreated =>
      'Tarefa de especificação de recursos criada';

  @override
  String get assetSpecs => 'Especificações de Recursos';

  @override
  String get assetSpecsSubtitle => 'Prompts por recurso a partir da bible';

  @override
  String get attachments => 'Anexos';

  @override
  String attachmentsCount(Object count) {
    return 'Anexos ($count)';
  }

  @override
  String get automationCreated => 'Automação criada';

  @override
  String get automationStateStarted => 'iniciada';

  @override
  String get automationStateStopped => 'parada';

  @override
  String automationToggled(Object app, Object state) {
    return '$app $state';
  }

  @override
  String get automationUpdated => 'Automação atualizada';

  @override
  String get back => 'Voltar';

  @override
  String get backend => 'Backend';

  @override
  String get balanceCheck => 'Verificação de Equilíbrio';

  @override
  String get balanceCheckSubtitle => 'Economia, progressão, recompensas';

  @override
  String get balanceCheckTaskCreated =>
      'Tarefa de verificação de equilíbrio criada';

  @override
  String batchRunError(Object error) {
    return 'Erro durante a execução em lote: $error';
  }

  @override
  String blockedByList(Object ids) {
    return 'bloqueado por $ids';
  }

  @override
  String blockedByTask(Object id) {
    return 'Bloqueado por #$id';
  }

  @override
  String blockedCountLabel(Object count) {
    return '$count bloqueado(s)';
  }

  @override
  String blockerNotInList(Object id) {
    return 'A tarefa #$id não está na lista atual (arquivada ou eliminada)';
  }

  @override
  String get brainstormAndCreate => 'Brainstorm e Criar';

  @override
  String get brainstormConceptHint =>
      'Ideia inicial (ex.: \"jogo idle de colónia de formigas\", \"puzzle com gravidade\")';

  @override
  String get brainstormCreated => 'Projeto criado com tarefa de brainstorm!';

  @override
  String get brainstormDesc =>
      'Cria um novo projeto com uma tarefa de brainstorm. Quando a tarefa é executada, a IA gera um GDD completo e as tarefas iniciais.';

  @override
  String get brainstormNameHint =>
      'Nome do projeto (opcional — a IA pode sugerir)';

  @override
  String get brainstormNewGame => 'Brainstorm de Novo Jogo';

  @override
  String get build => 'Compilar';

  @override
  String get buildAndDeploy => 'Compilar e Implementar';

  @override
  String get buildCancelled => 'Compilação cancelada';

  @override
  String get buildFailedLabel => 'compilação falhada';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => 'Destino de Compilação';

  @override
  String get builds => 'Compilações';

  @override
  String builtCount(Object count) {
    return 'Compilado(s) ($count)';
  }

  @override
  String get buyMeACoffee => 'Ofereça-me um café';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return 'Ofereça-me um café  $price';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get cannotReachServer => 'Não é possível alcançar o servidor';

  @override
  String cannotReachServerWith(Object error) {
    return 'Não é possível alcançar o servidor: $error';
  }

  @override
  String get cannotSaveEmptyArtBible =>
      'Não é possível guardar uma art bible vazia';

  @override
  String get cannotSaveEmptyClaudeMd =>
      'Não é possível guardar um CLAUDE.md vazio';

  @override
  String get cannotSaveEmptyDesignDoc =>
      'Não é possível guardar um documento de design vazio';

  @override
  String get catBugsCrashes => 'Bugs e Falhas';

  @override
  String get catCodeStyle => 'Estilo de Código';

  @override
  String get catDeadCode => 'Código Morto';

  @override
  String get catErrorHandling => 'Tratamento de Erros';

  @override
  String get catMemory => 'Memória';

  @override
  String get categoryAccessibility => 'Acessibilidade';

  @override
  String get categoryBug => 'Bug';

  @override
  String get categoryFeatures => 'Funcionalidades';

  @override
  String get categoryMonetization => 'Monetização';

  @override
  String get categoryOther => 'Outro';

  @override
  String get categoryGameRequest => 'Pedido de jogo';

  @override
  String get filterGameRequests => 'Jogos';

  @override
  String get gameRequestsEmpty => 'Ainda não há pedidos de jogos';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pedidos',
      one: '1 pedido',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => 'O que os jogadores escreveram';

  @override
  String get categoryPerformance => 'Desempenho';

  @override
  String get categorySecurity => 'Segurança';

  @override
  String get categorySuggestion => 'Sugestão';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return '$count caracteres';
  }

  @override
  String get chatHistory => 'Histórico de Conversas';

  @override
  String get chatLogs => 'Relatórios';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return '$count mensagens • $date';
  }

  @override
  String get checkBugsCrashes => 'Bugs e falhas';

  @override
  String get checkCodeStyle => 'Estilo de código';

  @override
  String get checkDeadCode => 'Código morto';

  @override
  String get checkErrorHandling => 'Tratamento de erros';

  @override
  String get checkMemoryLeaks => 'Fugas de memória';

  @override
  String get checkPerformanceIssues => 'Problemas de desempenho';

  @override
  String get checkSecurityVulnerabilities => 'Vulnerabilidades de segurança';

  @override
  String get checksToRun => 'Verificações a executar:';

  @override
  String get claudeMdHint =>
      'Convenções do projeto, comandos de compilação, regras...';

  @override
  String get claudeMdSaved => 'CLAUDE.md guardado';

  @override
  String get claudeMdSubtitle =>
      'Instruções do projeto para os agentes de IA que trabalham nesta app.';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => 'Limpar';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get clearMessages => 'Limpar Mensagens';

  @override
  String clearMessagesConfirm(Object count) {
    return 'Eliminar todas as $count mensagens nesta conversa?';
  }

  @override
  String get close => 'Fechar';

  @override
  String get codeCheck => 'Verificação de Código';

  @override
  String get codeCheckBody =>
      'Isto cria uma tarefa para o agente de IA rever o seu código e reportar os resultados como problemas.';

  @override
  String get codeCheckRequested => 'Verificação de código solicitada';

  @override
  String get codeCheckResults => 'Resultados da Verificação de Código';

  @override
  String get codeReview => 'Revisão de Código';

  @override
  String get codeReviewSubtitle => 'Bugs, falhas, qualidade de código';

  @override
  String get complete => 'Concluir';

  @override
  String completedCount(Object count) {
    return 'Concluído(s) ($count)';
  }

  @override
  String get connectToYourServer => 'Ligar ao Seu Servidor';

  @override
  String get connectYourPhone => 'Ligue o seu telemóvel';

  @override
  String get connectedSuccessfully => 'Ligado com sucesso';

  @override
  String connectedTo(Object server) {
    return 'Ligado a $server';
  }

  @override
  String get connecting => 'A ligar...';

  @override
  String get connectionFailed => 'Falha na ligação';

  @override
  String get connectionSuccessful => 'Ligação bem-sucedida!';

  @override
  String get connectionTimedOut => 'A ligação expirou';

  @override
  String get consistencyCheck => 'Verificação de Consistência';

  @override
  String get consistencyCheckSubtitle => 'Divergência GDD ↔ código ↔ dados';

  @override
  String get consistencyCheckTaskCreated =>
      'Tarefa de verificação de consistência criada';

  @override
  String get console => 'Consola';

  @override
  String get contentAudit => 'Auditoria de Conteúdo';

  @override
  String get contentAuditSubtitle => 'Níveis, personagens, itens, texto';

  @override
  String get contentAuditTaskCreated =>
      'Tarefa de auditoria de conteúdo criada';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get control => 'Controlo';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência';

  @override
  String copiedToClipboardNamed(Object label) {
    return '$label copiado para a área de transferência';
  }

  @override
  String get copy => 'Copiar';

  @override
  String get copyAiResponse => 'Copiar Resposta da IA';

  @override
  String get copyDescription => 'Copiar Descrição';

  @override
  String get copyTitle => 'Copiar Título';

  @override
  String get copyUrl => 'Copiar URL';

  @override
  String get couldNotDownloadPdf => 'Não foi possível transferir o PDF';

  @override
  String get couldNotLoadBuildTargets =>
      'Não foi possível carregar os destinos de compilação';

  @override
  String get couldNotLoadDirectives => 'Não foi possível carregar as diretivas';

  @override
  String get couldNotOpenLink => 'Não foi possível abrir o link';

  @override
  String couldNotOpenPdf(Object error) {
    return 'Não foi possível abrir o PDF: $error';
  }

  @override
  String get couldNotOpenPicker => 'Não foi possível abrir o seletor.';

  @override
  String get create => 'Criar';

  @override
  String get createApp => 'Criar App';

  @override
  String get createFirstApp => 'Crie a sua primeira app para começar';

  @override
  String get createIssue => 'Criar Problema';

  @override
  String createdAgo(Object time) {
    return 'criado $time';
  }

  @override
  String get creating => 'A criar...';

  @override
  String criticalCount(Object count) {
    return '$count crítico(s)';
  }

  @override
  String get customAutomationPromptHint =>
      'Prompt de automação personalizado...';

  @override
  String get customPrompt => 'Prompt personalizado';

  @override
  String get dashboard => 'Painel';

  @override
  String get delete => 'Eliminar';

  @override
  String get deleteAutomation => 'Eliminar Automação';

  @override
  String deleteAutomationConfirm(Object app) {
    return 'Remover automação de $app?';
  }

  @override
  String get deleteChat => 'Eliminar Conversa';

  @override
  String get deleteChatConfirm => 'Eliminar esta conversa?';

  @override
  String deleteConfirmTitled(Object title) {
    return 'Eliminar \"$title\"?\nEsta ação não pode ser anulada.';
  }

  @override
  String get deleteFailed => 'Falha ao eliminar';

  @override
  String get deleteReportBody =>
      'Isto remove permanentemente o relatório e as suas capturas de ecrã.';

  @override
  String get deleteReportTitle => 'Eliminar relatório?';

  @override
  String get deleted => 'Eliminado';

  @override
  String get dependsOn => 'Depende de';

  @override
  String get deploy => 'Implementar';

  @override
  String get deployToProduction => 'Implementar em Produção';

  @override
  String get deployToProductionBody =>
      'Isto irá compilar e publicar para TODOS os utilizadores no Google Play.\n\nCertifique-se de que testou primeiro em interno/beta.';

  @override
  String get deployToProductionTitle => 'Implementar em Produção?';

  @override
  String get descriptionHint => 'Descrição...';

  @override
  String get designDoc => 'Documento de Design';

  @override
  String get designDocHint =>
      'Descreva a visão, funcionalidades e objetivos da sua app...';

  @override
  String get designDocSaved => 'Documento de design guardado';

  @override
  String get designDocShort => 'Documento de design';

  @override
  String get designDocSubtitle =>
      'A IA usará isto como contexto para todo o trabalho nesta app.';

  @override
  String designDocTitle(Object app) {
    return 'Documento de Design - $app';
  }

  @override
  String get designDocument => 'Documento de Design';

  @override
  String get designReview => 'Revisão de Design';

  @override
  String get designReviewSubtitle => 'GDD, mecânicas, auditoria de UX';

  @override
  String get designReviewTaskCreated => 'Tarefa de revisão de design criada';

  @override
  String get details => 'Detalhes';

  @override
  String get detectingServer => 'A detetar servidor...';

  @override
  String get developer => 'Programador';

  @override
  String get directServerUrlLan => 'URL Direto do Servidor (LAN)';

  @override
  String get directiveHistory => 'Histórico de diretivas';

  @override
  String get dismiss => 'Dispensar';

  @override
  String get display => 'Ecrã';

  @override
  String get doIt => 'Fazer';

  @override
  String get done => 'Concluído';

  @override
  String doneOfTotal(Object done, Object total) {
    return '$done / $total concluído(s)';
  }

  @override
  String durationLabelWith(Object seconds) {
    return 'Duração: ${seconds}s';
  }

  @override
  String get edit => 'Editar';

  @override
  String editNamed(Object label) {
    return 'Editar $label';
  }

  @override
  String editTitleNamed(Object app) {
    return 'Editar: $app';
  }

  @override
  String get editWorkerUrl => 'Editar URL do Worker';

  @override
  String get engine => 'Motor';

  @override
  String engineChanged(Object previous, Object current) {
    return 'Motor alterado: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return 'Motor confirmado: $engine';
  }

  @override
  String get engineDetectionFailed => 'Falha na deteção do motor';

  @override
  String get enhance => 'Melhorar';

  @override
  String get enhanceConfirmBody =>
      'A IA irá reescrever o documento. Esta ação não pode ser anulada.';

  @override
  String enhanceConfirmTitle(Object label) {
    return 'Melhorar $label?';
  }

  @override
  String enhanceError(Object label, Object error) {
    return 'Erro ao melhorar $label: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return 'Melhoria de $label iniciada no servidor...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return '$label melhorado com sucesso';
  }

  @override
  String get enhancementFailed => 'Falha na melhoria';

  @override
  String get enterConceptOrName => 'Introduza um conceito ou nome de projeto';

  @override
  String get enterServerUrlDesc =>
      'Introduza o URL do seu servidor Auto Game Builder';

  @override
  String get enterUrlInPhoneApp =>
      'Introduza este URL na app do telemóvel para ligar remotamente';

  @override
  String get enterValidUrl =>
      'Introduza um URL válido (ex.: http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc =>
      'Introduza o URL do seu Worker para ligar remotamente';

  @override
  String errorWithMessage(Object error) {
    return 'Erro: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return 'A cada ${minutes}m';
  }

  @override
  String exitLabelWith(Object code) {
    return 'Saída: $code';
  }

  @override
  String get expandFoldersOrCreate =>
      'Expanda as pastas abaixo ou crie uma nova app';

  @override
  String get failed => 'Falhou';

  @override
  String failedCountLabel(Object count) {
    return '$count falhado(s)';
  }

  @override
  String get failedToBrainstorm => 'Falha no brainstorm';

  @override
  String get failedToCreateApp => 'Falha ao criar a app';

  @override
  String get failedToCreateItem => 'Falha ao criar o item';

  @override
  String get failedToCreateTestTask => 'Falha ao criar a tarefa de teste';

  @override
  String get failedToDelete => 'Falha ao eliminar';

  @override
  String get failedToLoadApp => 'Falha ao carregar a app';

  @override
  String get failedToLoadAutomations => 'Falha ao carregar as automações';

  @override
  String get failedToLoadLogs => 'Falha ao carregar os registos';

  @override
  String get failedToLoadTasks => 'Falha ao carregar as tarefas';

  @override
  String failedToLoadWithError(Object error) {
    return 'Falha ao carregar: $error';
  }

  @override
  String get failedToRefreshApp => 'Falha ao atualizar a app';

  @override
  String get failedToRequestCodeCheck =>
      'Falha ao solicitar a verificação de código';

  @override
  String get failedToRequestIdeas => 'Falha ao solicitar ideias';

  @override
  String get failedToReset => 'Falha ao repor';

  @override
  String get failedToRunTask => 'Falha ao executar a tarefa';

  @override
  String failedToSave(Object error) {
    return 'Falha ao guardar: $error';
  }

  @override
  String get failedToStartReupload => 'Falha ao iniciar o reenvio';

  @override
  String failedToStartServer(Object error) {
    return 'Falha ao iniciar o servidor: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return 'Falha ao iniciar: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return 'Falha ao acionar $action';
  }

  @override
  String get failedToTriggerRun => 'Falha ao acionar a execução';

  @override
  String get failedToUpdate => 'Falha ao atualizar';

  @override
  String get failedToUpdateAiAgent => 'Falha ao atualizar o agente de IA';

  @override
  String get failedToUpdateMcp => 'Falha ao atualizar o MCP';

  @override
  String get favoritesOnly => 'Apenas favoritos';

  @override
  String get feedback => 'Feedback';

  @override
  String fileTooLarge(Object max, Object files) {
    return 'Demasiado grande (máx $max MB): $files';
  }

  @override
  String get filterAll => 'Todos';

  @override
  String get filterClosed => 'Fechados';

  @override
  String get filterOpen => 'Abertos';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count achados',
      one: '1 achado',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return 'concluído $time';
  }

  @override
  String finishedFailedAgo(Object time) {
    return 'falhou $time';
  }

  @override
  String forceRefreshFailed(Object error) {
    return 'Falha ao forçar atualização: $error';
  }

  @override
  String get forceRefreshTooltip =>
      'Forçar atualização a partir do servidor (limpa a cache local)';

  @override
  String get fullAutoMode => 'Modo Totalmente Automático';

  @override
  String get fullAutoModeOn =>
      'A IA lê tarefas, corrige, gera novas ideias, repete';

  @override
  String get generate => 'Gerar';

  @override
  String get generateIdeas => 'Gerar Ideias';

  @override
  String get generateIdeasHint => 'ex.: \"Ideias para melhorar a UI\"';

  @override
  String get genre => 'Género';

  @override
  String get genreAction => 'Ação';

  @override
  String get genreAny => 'Qualquer';

  @override
  String get genreArcade => 'Arcade';

  @override
  String get genreCardGame => 'Jogo de Cartas';

  @override
  String get genreIdleClicker => 'Idle/Clicker';

  @override
  String get genrePuzzle => 'Puzzle';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => 'Simulação';

  @override
  String get genreStrategy => 'Estratégia';

  @override
  String get genreTowerDefense => 'Tower Defense';

  @override
  String get getStarted => 'Começar';

  @override
  String get googleAccount => 'Conta Google';

  @override
  String get hide => 'Ocultar';

  @override
  String highCount(Object count) {
    return '$count alto(s)';
  }

  @override
  String get ideaGenerationRequested => 'Geração de ideias solicitada';

  @override
  String get installed => 'instalado';

  @override
  String get intervalMinLabel => 'Intervalo (min): ';

  @override
  String get invalidQrData => 'Dados do código QR inválidos';

  @override
  String get issueCreated => 'Problema criado';

  @override
  String get issueTitleHint => 'Título do problema';

  @override
  String get issues => 'Problemas';

  @override
  String get itemCreated => 'Item criado';

  @override
  String get justNow => 'Agora mesmo';

  @override
  String get language => 'Idioma';

  @override
  String get later => 'Mais tarde';

  @override
  String get links => 'Links';

  @override
  String get loginTagline =>
      'Gira os seus projetos de jogos a partir de qualquer lugar';

  @override
  String get logs => 'Registos';

  @override
  String get maintenanceOnly => 'Apenas manutenção';

  @override
  String get markAsCompleted => 'Marcar como Concluído';

  @override
  String get markComplete => 'Marcar como Concluído';

  @override
  String markCompleteConfirm(Object title) {
    return 'Marcar \"$title\" como concluído?';
  }

  @override
  String get markedAsCompleted => 'Marcado como concluído';

  @override
  String maxMinutes(Object minutes) {
    return 'Máx ${minutes}m';
  }

  @override
  String get maxSessionMinLabel => 'Sessão máx (min): ';

  @override
  String get mcpConfiguredPerApp =>
      'Os servidores MCP são configurados por app na página de detalhe da app.';

  @override
  String get mcpServers => 'Servidores MCP';

  @override
  String mcpServersActive(Object count) {
    return 'Servidores MCP ($count ativos)';
  }

  @override
  String get mcpServersDesc =>
      'Servidores de ferramentas disponíveis para todas as execuções de IA nesta app';

  @override
  String mediumCount(Object count) {
    return '$count médio(s)';
  }

  @override
  String get moveBackToActive => 'Mover de volta para Ativo';

  @override
  String get moveToCompletedFolder => 'Mover para a pasta de concluídos';

  @override
  String get nameIsRequired => 'O nome é obrigatório';

  @override
  String get needHelpSettingUp => 'Precisa de ajuda com a configuração?';

  @override
  String get newApp => 'Nova App';

  @override
  String get newAutomation => 'Nova Automação';

  @override
  String get newChat => 'Nova Conversa';

  @override
  String get newItem => 'Novo Item';

  @override
  String get newPrompt => 'Novo prompt';

  @override
  String newReportsCount(Object count) {
    return '$count novo(s) relatório(s)';
  }

  @override
  String get nextRunIn => 'Próxima execução em';

  @override
  String get noApiKeyFound =>
      'Nenhuma chave de API encontrada — reinicie o servidor para gerar uma';

  @override
  String get noAppsMatch => 'Nenhuma app corresponde';

  @override
  String get noAppsYet => 'Ainda não há apps';

  @override
  String get noArtBibleYet =>
      'Ainda não há art bible. Toque em Adicionar para definir a identidade visual — paleta, tipografia, proibições.';

  @override
  String get noAutomationsMatchFilters =>
      'Nenhuma automação corresponde aos filtros';

  @override
  String get noAutomationsYet => 'Ainda não há automações';

  @override
  String noBuildTargetsFor(Object type) {
    return 'Sem destinos de compilação para projetos $type.';
  }

  @override
  String get noBuildsYet => 'Ainda não há compilações';

  @override
  String get noChatsYet => 'Ainda não há conversas';

  @override
  String get noClaudeMdYet =>
      'Ainda não há CLAUDE.md. Toque em Adicionar para definir as instruções do projeto para a IA.';

  @override
  String get noDesignDocYet =>
      'Ainda não há documento de design. Toque em Adicionar para descrever a visão da sua app.';

  @override
  String get noDirectivesYet => 'Ainda não foram enviadas diretivas.';

  @override
  String get noFavoritePrompts => 'Ainda não há prompts favoritos';

  @override
  String get noItemsFound => 'Nenhum item encontrado';

  @override
  String get noLogsFound => 'Nenhum registo encontrado';

  @override
  String get noNewReports => 'Sem novos relatórios';

  @override
  String get noOpenReports => 'Sem relatórios em aberto';

  @override
  String get noOpenTasksToDependOn => 'Não há tarefas abertas para depender';

  @override
  String get noPendingItems => 'Sem itens pendentes para trabalhar';

  @override
  String get noPromptHistory =>
      'Ainda não há histórico de prompts.\nGere ideias para criar histórico.';

  @override
  String get noReportsHere => 'Sem relatórios aqui';

  @override
  String get noWorkerUrlDetected =>
      'Nenhum URL de Worker detetado em settings.json.\nConfigure um Cloudflare Worker para ativar o acesso remoto.';

  @override
  String get notAvailableShort => 'N/A';

  @override
  String get notConfigured => 'Não configurado';

  @override
  String get notConnected => 'Não ligado';

  @override
  String get notInstalled => 'não instalado';

  @override
  String get notPaired => 'Não emparelhado';

  @override
  String get notSet => '(não definido)';

  @override
  String get notYetUploaded => 'ainda não carregado';

  @override
  String get onHold => 'Em espera';

  @override
  String get oneShotRunEndsIn => 'A execução única termina em';

  @override
  String oneTimeRunTriggered(Object app) {
    return 'Execução única de $app acionada';
  }

  @override
  String openCountLabel(Object count) {
    return '$count aberto(s)';
  }

  @override
  String get openPdf => 'Abrir PDF';

  @override
  String get openingPdf => 'A abrir PDF…';

  @override
  String get orSeparator => 'OU';

  @override
  String get output => 'Saída';

  @override
  String get packageName => 'Nome do Pacote';

  @override
  String get paired => 'Emparelhado';

  @override
  String get pairedSuccessfully => 'Emparelhado com sucesso!';

  @override
  String get perfProfileTaskCreated => 'Tarefa de perfil de desempenho criada';

  @override
  String get performanceProfile => 'Perfil de Desempenho';

  @override
  String get performanceProfileSubtitle =>
      'Quebras de frames, memória, tempo de carregamento';

  @override
  String get photo => 'Foto';

  @override
  String get postpone => 'Adiar';

  @override
  String postponedCount(Object count) {
    return 'Adiado(s) ($count)';
  }

  @override
  String get pressBackAgainToExit => 'Prima voltar novamente para sair';

  @override
  String get previousChat => 'Conversa Anterior';

  @override
  String get priority => 'Prioridade';

  @override
  String processingTasks(Object done, Object total) {
    return 'A processar $done de $total tarefas...';
  }

  @override
  String get projectPath => 'Caminho do Projeto';

  @override
  String get promptHistory => 'Histórico de Prompts';

  @override
  String get promptHistoryTooltip => 'Histórico de prompts';

  @override
  String get publish => 'Publicar';

  @override
  String get pullAndRebuild => 'Pull e Recompilar';

  @override
  String get pullFailed => 'Falha no pull';

  @override
  String get pullNow => 'Pull agora';

  @override
  String get pullOnly => 'Apenas Pull';

  @override
  String purchaseFailed(Object error) {
    return 'Falha na compra: $error';
  }

  @override
  String get putOnHoldForLater => 'Colocar em espera para mais tarde';

  @override
  String get pythonSectionDesc =>
      'Execute scripts e gira o projeto Python através do servidor.';

  @override
  String get quickIssue => 'Problema Rápido';

  @override
  String get rePairWithQr => 'Reemparelhar com Código QR';

  @override
  String get rebuild => 'Recompilar';

  @override
  String get rebuildBody => 'Iniciar uma nova compilação do zero?';

  @override
  String get rebuildTitle => 'Recompilar?';

  @override
  String get recentBuilds => 'Compilações Recentes';

  @override
  String get refresh => 'Atualizar';

  @override
  String refreshFailedShowingCached(Object message) {
    return 'Falha na atualização — a mostrar os últimos dados sincronizados. $message';
  }

  @override
  String get refreshedFromServer => 'Atualizado a partir do servidor';

  @override
  String get reload => 'Recarregar';

  @override
  String get reopen => 'Reabrir';

  @override
  String get reportBugOrSuggestion => 'Reportar um Bug / Sugestão';

  @override
  String get reportBugSubtitle => 'Diga-nos o que corrigir ou adicionar';

  @override
  String get shareUsageStats => 'Partilhar estatísticas de uso anónimas';

  @override
  String get shareUsageStatsDesc =>
      'Contagens anónimas de sessões e de ecrãs abertos. Sem nomes de projeto, sem texto de tarefas, sem caminhos.';

  @override
  String get reportConsent =>
      'Concordo em enviar este relatório com as informações do meu dispositivo (modelo, SO e versão da app) ao programador para ajudar a resolver problemas.';

  @override
  String get reportHint => 'O que aconteceu, ou o que gostaria de ver?';

  @override
  String get reportSentThanks => 'Obrigado! O seu relatório foi enviado.';

  @override
  String get reset => 'Repor';

  @override
  String get resetServer => 'Repor Servidor';

  @override
  String get resetServerBody => 'Isto irá reiniciar o servidor backend.';

  @override
  String resetServerRunningNote(Object count) {
    return '$count automação(ões) em execução será(ão) parada(s) primeiro para evitar o reinício automático.';
  }

  @override
  String get resumeActiveDevelopment => 'Retomar desenvolvimento ativo';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get retryUpload => 'Tentar Carregamento Novamente';

  @override
  String get reuploadStarted => 'Reenvio iniciado';

  @override
  String get run => 'Executar';

  @override
  String get runAgainBody =>
      'Já está em curso uma execução única, mas a IA pode ter parado prematuramente. Acionar outra execução?';

  @override
  String get runAgainTitle => 'Executar Novamente?';

  @override
  String get runAnyway => 'Executar Mesmo Assim';

  @override
  String get runCheck => 'Executar Verificação';

  @override
  String get runOnce => 'Executar Uma Vez';

  @override
  String get runOnceInProgress => 'Executar Uma Vez (em curso)';

  @override
  String get running => 'Em execução';

  @override
  String get save => 'Guardar';

  @override
  String get saveChanges => 'Guardar Alterações';

  @override
  String get saveEmptyGddBody => 'Isto irá apagar o documento de design atual.';

  @override
  String get saveEmptyGddTitle => 'Guardar GDD vazio?';

  @override
  String get saving => 'A guardar...';

  @override
  String scanError(Object error) {
    return 'Erro de digitalização: $error';
  }

  @override
  String get scanForProjects => 'Procurar projetos';

  @override
  String get scanPairingQrTitle => 'Digitalizar Código QR de Emparelhamento';

  @override
  String get scanQrToPair => 'Digitalizar Código QR para Emparelhar';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return '$found pastas digitalizadas: $imported importadas, $skipped ignoradas';
  }

  @override
  String get scanThisQr =>
      'Digitalize este código QR a partir do seu telemóvel';

  @override
  String get scanToInstall => 'Digitalize para instalar no seu telemóvel';

  @override
  String get scopeCheck => 'Verificação de Âmbito';

  @override
  String get scopeCheckSubtitle => 'Lista de cortes + análise de realismo';

  @override
  String get scopeCheckTaskCreated => 'Tarefa de verificação de âmbito criada';

  @override
  String get screenshotsOptional => 'Capturas de ecrã (opcional)';

  @override
  String get screenshotsTooLarge =>
      'As capturas de ecrã são grandes — pode ser necessário remover uma.';

  @override
  String get searchAppsHint => 'Pesquisar apps...';

  @override
  String searchFilterChip(Object query) {
    return 'Pesquisa: \"$query\"';
  }

  @override
  String get searchHint => 'Pesquisar...';

  @override
  String get sectionAiAgents => 'Agentes de IA';

  @override
  String get sectionGameEngines => 'Motores de Jogo';

  @override
  String get sectionPaths => 'Caminhos';

  @override
  String get sectionServices => 'Serviços';

  @override
  String get sectionSystemTools => 'Ferramentas do Sistema';

  @override
  String get selectAnApp => 'Selecione uma app';

  @override
  String get selectAnAppFirst => 'Selecione primeiro uma app';

  @override
  String get selectApp => 'Selecionar app';

  @override
  String get selectAppForContext =>
      'Selecione uma app para contexto, ou faça perguntas gerais';

  @override
  String get selectAppToViewItems => 'Selecione uma app para ver os itens';

  @override
  String get selectCategoriesOrPrompt =>
      'Selecione categorias ou escreva o seu próprio prompt.';

  @override
  String get sendReport => 'Enviar relatório';

  @override
  String get sending => 'A enviar…';

  @override
  String get server => 'Servidor';

  @override
  String get serverConfiguration => 'Configuração do Servidor';

  @override
  String get serverConnection => 'Ligação do Servidor';

  @override
  String serverReturnedStatus(Object status) {
    return 'O servidor devolveu o estado $status';
  }

  @override
  String get serverStarted => 'Servidor iniciado!';

  @override
  String get serverStartedHealthFailed =>
      'O servidor foi iniciado, mas a verificação de estado falhou';

  @override
  String get serverStopped => 'Servidor parado';

  @override
  String get serverUnreachable => 'Servidor inacessível';

  @override
  String get serverUrl => 'URL do Servidor';

  @override
  String get sessionEndsIn => 'A sessão termina em';

  @override
  String get sessionRefreshed =>
      'Sessão atualizada — contexto recente preservado';

  @override
  String get settings => 'Definições';

  @override
  String get settingsJsonNotFound => 'settings.json não encontrado';

  @override
  String get settingsJsonRestartNote =>
      'settings.json — reinicie o servidor após alterações';

  @override
  String get settingsSavedRestart =>
      'Definições guardadas — reinicie o servidor para aplicar';

  @override
  String get setupInstructions => 'Instruções de Configuração';

  @override
  String get setupServerFirst => 'Configure primeiro o servidor no seu PC';

  @override
  String get setupStepCloneRepo => 'Clone o repositório:';

  @override
  String get setupStepEnterUrl =>
      'Introduza o URL mostrado no terminal (ex.: http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => 'Instale as dependências:';

  @override
  String get setupStepInstallPython => 'Instale o Python 3.10+ no seu PC';

  @override
  String get setupStepRunWizard => 'Execute o assistente de configuração:';

  @override
  String get setupStepStartServer => 'Inicie o servidor:';

  @override
  String get show => 'Mostrar';

  @override
  String get showAll => 'Mostrar tudo';

  @override
  String get showAppIcons => 'Mostrar ícones das apps';

  @override
  String get showAppIconsDesc =>
      'Mostrar os ícones reais das apps no painel em vez de ícones de tipo genéricos';

  @override
  String get showPairingQr => 'Mostrar Código QR de Emparelhamento';

  @override
  String get signInCancelled => 'O início de sessão foi cancelado';

  @override
  String signInFailed(Object error) {
    return 'Falha no início de sessão: $error';
  }

  @override
  String get signInWithGoogle => 'Iniciar sessão com o Google';

  @override
  String get signOut => 'Terminar Sessão';

  @override
  String get signingIn => 'A iniciar sessão...';

  @override
  String get start => 'Iniciar';

  @override
  String get startBuildFromCardAbove =>
      'Inicie uma compilação a partir do cartão acima';

  @override
  String get startServer => 'Iniciar Servidor';

  @override
  String get startServerNotFound => 'start_server.py não encontrado';

  @override
  String get status => 'Estado';

  @override
  String get statusActive => 'Ativo';

  @override
  String get statusBuilt => 'Compilado';

  @override
  String get statusBuiltLower => 'Compilado';

  @override
  String get statusCompleted => 'Concluído';

  @override
  String get statusDivided => 'Dividido';

  @override
  String get statusDone => 'Concluído';

  @override
  String get statusFailedLower => 'Falhado';

  @override
  String statusFilterChip(Object value) {
    return 'Estado: $value';
  }

  @override
  String get statusInProgress => 'Em Curso';

  @override
  String get statusPending => 'Pendente';

  @override
  String get statusPendingLower => 'Pendente';

  @override
  String get statusPostponed => 'Adiado';

  @override
  String get stop => 'Parar';

  @override
  String get stopServer => 'Parar Servidor';

  @override
  String get stoppedLabel => 'Parado';

  @override
  String stuckSuffix(Object time) {
    return '$time BLOQUEADO';
  }

  @override
  String get studioReviews => 'Avaliações do Estúdio';

  @override
  String get submit => 'Submeter';

  @override
  String get submitting => 'A submeter...';

  @override
  String get suggestApiBackend => 'API e Backend';

  @override
  String get suggestFeatureIntegration => 'Integração de Funcionalidades';

  @override
  String get suggestFixFailures => 'Corrigir Falhas';

  @override
  String get suggestGddAligned => 'Alinhado com o GDD';

  @override
  String get suggestImproveCodebase => 'Melhorar o Código';

  @override
  String get suggestNextMilestone => 'Próximo Marco';

  @override
  String get suggestPerformanceBoost => 'Aumento de Desempenho';

  @override
  String get suggestRevenueIdeas => 'Ideias de Receita';

  @override
  String get suggestSecurityHardening => 'Reforço de Segurança';

  @override
  String get suggestTaskPrioritization => 'Priorização de Tarefas';

  @override
  String get suggestTestingQa => 'Testes e QA';

  @override
  String get suggestUserEngagement => 'Envolvimento do Utilizador';

  @override
  String get suggestUxPolish => 'Refinamento de UX';

  @override
  String get suggestedForYou => 'Sugerido para si';

  @override
  String get summary => 'Resumo';

  @override
  String get supportDevelopment => 'Apoiar o Desenvolvimento';

  @override
  String get supportDevelopmentDesc =>
      'Está a gostar da app? Considere apoiar o desenvolvimento!';

  @override
  String get syncFailed => 'Falha na sincronização';

  @override
  String syncedAgo(Object time) {
    return 'Sincronizado $time';
  }

  @override
  String get tapPlusToCreateAutomation =>
      'Toque em + para criar a sua primeira automação';

  @override
  String get tapPlusToStartConversation =>
      'Toque em + para iniciar uma conversa';

  @override
  String get tapToAddLongPressToEdit =>
      'Toque para adicionar, prima longamente para editar';

  @override
  String get tapToOpenLongPressToEdit =>
      'Toque para abrir, prima longamente para editar';

  @override
  String get tapToRedetectEngine =>
      'Toque para redetetar o motor a partir do disco';

  @override
  String taskLabelWith(Object task) {
    return 'Tarefa: $task';
  }

  @override
  String get taskOverview => 'Visão Geral das Tarefas';

  @override
  String get taskResetToPending => 'Tarefa reposta para pendente';

  @override
  String get tasks => 'Tarefas';

  @override
  String get techDebtScan => 'Análise de Dívida Técnica';

  @override
  String get techDebtScanSubtitle => 'Scripts monolíticos, duplicados, TODOs';

  @override
  String get techDebtTaskCreated =>
      'Tarefa de análise de dívida técnica criada';

  @override
  String get tellUsMore => 'Conte-nos mais';

  @override
  String get test => 'Testar';

  @override
  String get testConnection => 'Testar Ligação';

  @override
  String get testTaskCreated => 'Tarefa de teste criada';

  @override
  String get testing => 'A testar...';

  @override
  String get theme => 'Tema';

  @override
  String get thinking => 'A pensar...';

  @override
  String timeDaysAgo(Object days) {
    return 'há ${days}d';
  }

  @override
  String timeHoursAgo(Object hours) {
    return 'há ${hours}h';
  }

  @override
  String get timeJustNow => 'agora';

  @override
  String timeMinutesAgo(Object minutes) {
    return 'há ${minutes}m';
  }

  @override
  String timeMonthsAgo(Object months) {
    return 'há ${months}mês';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return 'há ${seconds}s';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return 'há ${weeks}sem';
  }

  @override
  String get titleHint => 'Título';

  @override
  String get titleIsRequired => 'O título é obrigatório';

  @override
  String get trackAlpha => 'Alpha';

  @override
  String get trackBeta => 'Beta';

  @override
  String get trackInternal => 'Internal';

  @override
  String get trackProd => 'Prod';

  @override
  String triggeredOfItems(Object done, Object total) {
    return 'Acionado(s) $done de $total itens';
  }

  @override
  String get tryChangingFilters =>
      'Tente alterar o filtro de categoria ou estado';

  @override
  String get type => 'Tipo';

  @override
  String get typeBug => 'Bug';

  @override
  String get typeFeature => 'Funcionalidade';

  @override
  String typeFilterChip(Object value) {
    return 'Tipo: $value';
  }

  @override
  String get typeFix => 'Correção';

  @override
  String get typeIdea => 'Ideia';

  @override
  String get typeIssue => 'Problema';

  @override
  String get updateAvailable => 'Atualização Disponível';

  @override
  String get updateAvailableBody =>
      'Está disponível uma nova versão no GitHub.\nFaça pull do código mais recente e recompile para atualizar.';

  @override
  String get updateFailed => 'Falha na atualização';

  @override
  String updatedAgo(Object time) {
    return 'atualizado $time';
  }

  @override
  String updatedNamed(Object label) {
    return '$label atualizado';
  }

  @override
  String get uploadToGooglePlay => 'Carregar para o Google Play';

  @override
  String urgentCountLabel(Object count) {
    return '$count urgente(s)';
  }

  @override
  String get urgentLabel => 'urgente';

  @override
  String get userFallback => 'Utilizador';

  @override
  String get version => 'Versão';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => 'Ver tarefas falhadas';

  @override
  String get viewIssues => 'Ver problemas';

  @override
  String get viewOnGitHub => 'Ver no GitHub';

  @override
  String get warningPublishesToAll =>
      'Aviso: Isto publica para todos os utilizadores!';

  @override
  String get webDeploy => 'Implementação Web';

  @override
  String get webDeploySectionDesc =>
      'Compile e implemente a app web através do servidor.';

  @override
  String get website => 'Website';

  @override
  String get whatIsThis => 'O que é isto?';

  @override
  String get workOnAll => 'Trabalhar em Tudo';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n($count item(ns) bloqueado(s) será(ão) ignorado(s).)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return 'Executar a IA em todos os $count item(ns) pendente(s)?\nSerão processados sequencialmente.';
  }

  @override
  String get workOnAllPending => 'Trabalhar em Todos os Pendentes';

  @override
  String get workOnThis => 'Trabalhar Nisto';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return 'Executar a IA $agent em:\n\"$title\"';
  }

  @override
  String get workerUrl => 'URL do Worker';

  @override
  String get workerUrlAutoDetected =>
      'Detetado automaticamente a partir de settings.json (só leitura)';

  @override
  String get workerUrlCopied => 'URL do Worker copiado';

  @override
  String get workerUrlHelp =>
      'Obtenha este URL na app de desktop ou junto do administrador do seu servidor';

  @override
  String get workerUrlSaved => 'URL do Worker guardado';

  @override
  String get workerUrlSetHint =>
      'Defina cloudflare.worker_url em server/config/settings.json';

  @override
  String get youreAllSet => 'Está Tudo Pronto!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet =>
      'Ainda não há AGENTS.md. Toque em Adicionar para definir as instruções do projeto para a IA.';

  @override
  String get cannotSaveEmptyAgentsMd =>
      'Não é possível guardar um AGENTS.md vazio';

  @override
  String get agentsMdSaved => 'AGENTS.md guardado';

  @override
  String get reportEmailLabel => 'E-mail (opcional)';

  @override
  String get reportEmailHint => 'seu e-mail, se quiser resposta';

  @override
  String get reportEmailNote =>
      'Usado apenas para responder a este relato. Deixe vazio para continuar anônimo.';

  @override
  String get reportEmailInvalid => 'Isso não parece um endereço de e-mail.';

  @override
  String get reportReply => 'Responder';

  @override
  String reportReplySubject(String app) {
    return 'Sobre o seu relato do $app';
  }

  @override
  String get navDelivery => 'Entrega';

  @override
  String get navBuckets => 'Buckets';

  @override
  String get deliveryModeTooltip => 'Modo de entrega';

  @override
  String get apiKeyRefusedBanner =>
      'Chave de API recusada - toque para corrigir nas Configurações';

  @override
  String get errOffline =>
      'Não foi possível contatar o servidor - verifique sua conexão';

  @override
  String get errTimeout =>
      'O servidor demorou demais para responder - tente novamente';

  @override
  String errGatewayTimeout(int status) {
    return 'O servidor não respondeu a tempo (tempo limite do gateway $status)';
  }

  @override
  String errGateway(int status) {
    return 'O servidor está inacessível atrás do gateway (erro de gateway $status) - verifique se ele está em execução';
  }

  @override
  String errServer(int status) {
    return 'Erro do servidor ($status) - tente mais tarde';
  }

  @override
  String errUnauthorized(int status) {
    return 'Não autorizado ($status) - verifique a chave de API nas Configurações';
  }

  @override
  String errNotFound(int status) {
    return 'Não encontrado no servidor ($status)';
  }

  @override
  String errRateLimited(int status) {
    return 'Muitas solicitações ($status) - aguarde um momento e tente novamente';
  }

  @override
  String errTooLarge(int status) {
    return 'Grande demais para o servidor ($status)';
  }

  @override
  String errRejected(int status) {
    return 'O servidor recusou a solicitação ($status)';
  }

  @override
  String get errBadResponse =>
      'O servidor enviou uma resposta que o app não conseguiu ler';

  @override
  String get errUnknown => 'A solicitação falhou - tente novamente';

  @override
  String bucketsCounting(String bucket) {
    return 'Contando $bucket...';
  }

  @override
  String get bucketsTakedownTitle => 'Remoção (novo + antigo)';

  @override
  String get bucketsDeleteForeverTitle => 'Excluir definitivamente';

  @override
  String bucketsDeleteWarning(int count) {
    return '$count objetos serão excluídos. ISSO NÃO PODE SER DESFEITO.';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return '$count chaves não têm correspondência no gêmeo antigo - são excluídas apenas deste bucket.';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return 'Digite o nome do bucket para confirmar: $bucket';
  }

  @override
  String get bucketsTakedown => 'Remover';

  @override
  String bucketsDeleted(int count) {
    return '$count objetos excluídos';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return '$count objetos excluídos, $twin do gêmeo antigo';
  }

  @override
  String bucketsCopySource(String path) {
    return 'Origem: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return 'Árvore de origem: $path';
  }

  @override
  String get bucketsWholeBucket => '(bucket inteiro)';

  @override
  String get bucketsCopyNote =>
      'A cópia é feita dentro do serviço de armazenamento - nenhum byte passa pelo telefone.';

  @override
  String get bucketsTargetKey => 'Chave de destino';

  @override
  String get bucketsTargetPrefix => 'Prefixo de destino';

  @override
  String bucketsCopyStarted(String op) {
    return 'Cópia iniciada ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => 'Corrigir cabeçalhos';

  @override
  String bucketsFixHeadersBody(String path) {
    return 'O cabeçalho Cache-Control dos objetos em $path é verificado; um objeto fora do padrão é regravado no lugar (Content-Type é mantido). Nenhum byte é baixado.\n\nPrefixos deixados mutáveis de propósito são ignorados.';
  }

  @override
  String bucketsFixStarted(String op) {
    return 'Reparo de cabeçalhos iniciado ($op)';
  }

  @override
  String get bucketsOperations => 'Operações';

  @override
  String get bucketsNoOperations => 'Nenhuma operação ainda';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  ok $ok  ·  falhas $failed';
  }

  @override
  String get bucketsTwinDiffRunning => 'Calculando a diferença com o gêmeo...';

  @override
  String get bucketsLocalDiffRunning => 'Calculando a diferença local...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (gêmeo antigo)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return 'Pasta local enviada <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => 'Ausente no gêmeo antigo';

  @override
  String get bucketsMissingInBucket => 'Ausente no bucket';

  @override
  String get bucketsOnlyInLegacy => 'Somente no gêmeo antigo';

  @override
  String get bucketsOnlyInBucket => 'Somente no bucket';

  @override
  String get bucketsSizeMismatch => 'Tamanho diferente';

  @override
  String get bucketsUnmapped => 'Sem correspondência (sem regra)';

  @override
  String get bucketsDerived => 'Gerado no bucket (miniaturas)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => 'Corrigir os cabeçalhos desta pasta';

  @override
  String get bucketsDiffs => 'Diferenças';

  @override
  String get bucketsTwinDiff => 'Diferença com o gêmeo antigo';

  @override
  String get bucketsLocalDiff => 'Diferença com a pasta local enviada';

  @override
  String get bucketsIntro =>
      'Um bucket é o depósito que leva o nome do seu conteúdo. As contagens são calculadas sob demanda (apenas listagem, nenhum byte é baixado).';

  @override
  String get bucketsBadgeLegacy => 'ANTIGO';

  @override
  String get bucketsBadgePrivate => 'privado';

  @override
  String get bucketsBadgeContent => 'conteúdo';

  @override
  String get bucketsNotCounted => 'não contado';

  @override
  String bucketsObjectCount(int count) {
    return '$count objetos';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return 'gêmeo: $twin';
  }

  @override
  String get bucketsCount => 'Contar';

  @override
  String get bucketsEmptyFolder => 'Esta pasta está vazia';

  @override
  String get bucketsTruncated =>
      'A lista foi cortada - abra uma pasta mais específica';

  @override
  String bucketsSelectedCount(int count) {
    return '$count selecionados';
  }

  @override
  String get bucketsClearSelection => 'Limpar seleção';

  @override
  String get bucketsTakedownTooltip =>
      'Remoção (excluir também do gêmeo antigo)';

  @override
  String get bucketsSize => 'Tamanho';

  @override
  String get bucketsContentType => 'Tipo';

  @override
  String get bucketsModified => 'Modificado';

  @override
  String get bucketsNone => '(nenhum)';

  @override
  String get bucketsMutableOnPurpose =>
      'Mutável de propósito - nenhum padrão se aplica';

  @override
  String bucketsHeaderOk(String kind) {
    return 'Atende ao padrão de cache ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return 'Padrão: $expected';
  }

  @override
  String get bucketsLegacyTwin => 'Gêmeo antigo';

  @override
  String get bucketsAddressCopied => 'Endereço copiado';

  @override
  String get bucketsCopyAddress => 'Copiar endereço';

  @override
  String get bucketsOpen => 'Abrir';

  @override
  String get bucketsPrivateNoAddress =>
      'Este bucket é privado - não tem endereço público';

  @override
  String get kindCard => 'Carta';

  @override
  String get assetCodeMode => 'Modo de código';

  @override
  String get deliveryPoolNeverRan => 'nunca executado';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (simulação)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · $total imagens, $valid válidas, $tagged etiquetadas, $failed falhadas';
  }

  @override
  String get reportErrEmpty => 'Escreva primeiro uma mensagem.';

  @override
  String get reportErrTooLarge =>
      'Os anexos são demasiado grandes. Remova um e tente novamente.';

  @override
  String deliverySavedLive(Object time) {
    return 'Guardado e ATIVO ($time) - a atualizar as contagens';
  }

  @override
  String get deliveryReindexTitle => 'Reler os metadados';

  @override
  String get deliveryReindexBody =>
      'Para imagens cujo EXIF mudou no bucket. Escreva os nomes dos ficheiros separados por vírgulas (ex.: 12.jpg, 340.jpg); deixe vazio para reler TODO o Generic (~1500 ficheiros, alguns minutos).';

  @override
  String get deliveryReindexNames => 'Nomes dos ficheiros';

  @override
  String get deliveryReindexAction => 'Ler';

  @override
  String deliveryReindexed(Object count) {
    return '$count imagens relidas - manifestos atualizados';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return '$count imagens relidas, $missing não encontradas - manifestos atualizados';
  }

  @override
  String get deliveryDryRunStarted =>
      'Simulação iniciada - só produz um relatório';

  @override
  String get deliveryNormalizeStarted => 'Normalização iniciada';

  @override
  String get deliveryCancelRequested => 'Cancelamento pedido';

  @override
  String get deliveryNeverSaved => 'nunca guardado';

  @override
  String get deliveryPoolJigsaw => 'Grupo Jigsaw';

  @override
  String get deliveryPoolCards => 'Cartas';

  @override
  String get deliveryPoolEvents => 'Eventos';

  @override
  String get deliveryEvent => 'Evento';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return 'Grupo $pool: $total imagens, $tagged etiquetadas, $untagged sem etiqueta';
  }

  @override
  String get deliverySaveBeforeSwitch =>
      'Guarde as alterações antes de mudar de grupo.';

  @override
  String get deliveryReindexTooltip => 'Reler os metadados (se o EXIF mudou)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return 'Última regra: $time  ·  servidas por omissão: $served / $total';
  }

  @override
  String get deliveryIntro =>
      'Interruptor DESLIGADO = as imagens com esse valor saem do manifesto. Guardar fica ativo de imediato e agora filtra TODAS as coleções / baralhos; um item isolado que escape às regras fecha-se com a lista de bloqueio.';

  @override
  String get deliveryNormalizeTitle =>
      'Normalizar - gerar as etiquetas em falta';

  @override
  String get deliveryDryRun => 'Simulação';

  @override
  String get deliveryNormalizeNoStatus =>
      'Estado indisponível - o servidor não respondeu a /api/normalize/status';

  @override
  String deliveryIndex(Object index) {
    return 'Índice: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return 'Última execução: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => 'todas as apps (global)';

  @override
  String deliveryBlockTitle(Object scope) {
    return 'Bloquear · $scope';
  }

  @override
  String get deliveryOpenList => 'Abrir a lista';

  @override
  String get deliveryBlockIntro =>
      'Um bloqueio global vale em TODAS as apps; selecione uma app para bloquear só nessa app. É aplicado DEPOIS das regras.';

  @override
  String get deliveryBlockEmpty =>
      'Não há nada para bloquear neste grupo (o bucket está vazio).';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return '$count itens · $tagged/$count etiquetados';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return '$count itens · $tagged/$count etiquetados · TUDO BLOQUEADO';
  }

  @override
  String get deliveryAppsHint => 'Apps - toque para editar a regra dessa app';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return 'Predefinição  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      'Regra predefinida - versões antigas que não enviam ?app= e apps sem regra própria';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return 'Regra própria para $app';
  }

  @override
  String get deliveryCustomRuleOn => 'Desligue para voltar à predefinição';

  @override
  String get deliveryCustomRuleOff =>
      'Desligado: aplica-se a regra predefinida. Ao ligar, começa com uma cópia dela.';

  @override
  String get deliveryScopeTitle => 'Só as coleções selecionadas';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return '$selected/$total coleções - as recém-publicadas NÃO chegam a esta app';
  }

  @override
  String get deliveryScopeOff =>
      'Desligado: cada coleção recém-publicada também chega a esta app';

  @override
  String get deliveryScopeNone =>
      'Nenhuma selecionada - uma lista vazia não é guardada, a regra volta a \"todas\".';

  @override
  String get deliveryRulesEnabled => 'Regras ativas';

  @override
  String get deliveryRulesEnabledHint =>
      'Desligado = este conjunto de regras não filtra nada';

  @override
  String get deliveryServeUntagged => 'Servir imagens sem etiqueta';

  @override
  String deliveryUntaggedCount(Object count) {
    return '$count imagens não têm metadados';
  }

  @override
  String get deliveryQuick => 'Rápido:';

  @override
  String deliveryOffCount(Object count) {
    return '$count desligados';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · $count valores';
  }

  @override
  String get deliveryUnsaved => 'Há alterações por guardar';

  @override
  String get deliveryInSync => 'Igual ao servidor';

  @override
  String get deliverySavePublish => 'Guardar e publicar';

  @override
  String get notesTab => 'Notas';

  @override
  String get filterUnread => 'Não lidas';

  @override
  String get noNotices => 'Nenhuma nota ainda';

  @override
  String get noUnreadNotices => 'Nenhuma nota não lida';

  @override
  String get markUnread => 'Marcar como não lida';

  @override
  String get deleteNoticeTitle => 'Excluir nota?';

  @override
  String get deleteNoticeBody => 'Esta nota será removida definitivamente.';

  @override
  String get usersTitle => 'Usuários';

  @override
  String get usersManage => 'Gerenciar usuários';

  @override
  String get usersManageSubtitle =>
      'Adicionar um membro, dar uma chave nova, desativar uma chave';

  @override
  String get agbAccountTitle => 'Conta do servidor';

  @override
  String signedInAs(Object name) {
    return 'Conectado como $name';
  }

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleMember => 'Membro';

  @override
  String get usersAddMember => 'Adicionar membro';

  @override
  String get usersName => 'Nome';

  @override
  String get usersProjectsRoot => 'Pasta de projetos no servidor';

  @override
  String get usersProjectsRootHint =>
      'Os apps novos deste membro são criados dentro desta pasta';

  @override
  String get usersCreate => 'Criar';

  @override
  String get usersNameRequired => 'Digite um nome';

  @override
  String usersKeyTitle(Object name) {
    return 'Chave de $name';
  }

  @override
  String get usersKeyOnce =>
      'Esta chave aparece só uma vez. Copie agora e envie em particular.';

  @override
  String get usersCopyKey => 'Copiar chave';

  @override
  String get usersKeyCopied => 'Copiada';

  @override
  String get usersScanToPair =>
      'No celular do membro: Configurações > Ler QR para parear.';

  @override
  String usersAppCount(int count) {
    return 'Apps: $count';
  }

  @override
  String get usersInactive => 'Inativo';

  @override
  String get usersDeactivate => 'Desativar';

  @override
  String usersDeactivateTitle(Object name) {
    return 'Desativar $name?';
  }

  @override
  String get usersDeactivateBody =>
      'A chave para de funcionar na hora. Os apps ficam no servidor.';

  @override
  String get usersRotateKey => 'Nova chave';

  @override
  String usersRotateTitle(Object name) {
    return 'Dar uma nova chave a $name?';
  }

  @override
  String get usersRotateBody => 'A chave atual para de funcionar na hora.';

  @override
  String get usersEmpty => 'Ainda não há usuários';

  @override
  String buildStartedBy(Object name) {
    return 'Iniciado por $name';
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
  String get storeNotOnStore => 'ainda não está na loja';

  @override
  String get storeNotChecked => 'ainda não verificado';

  @override
  String get trackProduction => 'Produção';

  @override
  String get trackLive => 'Publicada';

  @override
  String get trackApproved => 'Aprovada, pronta para lançar';

  @override
  String get storeNotReleasedYet => 'Ainda não lançada';

  @override
  String get trackReview => 'Em análise';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => 'Em preparação';

  @override
  String get storeRefreshStatus => 'Atualizar estado das lojas';

  @override
  String storeLastChecked(Object time) {
    return 'Última verificação $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return 'A última verificação falhou: $error';
  }

  @override
  String get storeShowDetails => 'Mostrar detalhes das lojas';

  @override
  String get storeHideDetails => 'Ocultar detalhes das lojas';

  @override
  String get storeNoBuildAttached => 'nenhuma build anexada';

  @override
  String storeActionFailed(Object error) {
    return 'Falhou: $error';
  }

  @override
  String get promoteToProduction => 'Promover para produção';

  @override
  String get promoteChooseSource => 'Qual faixa vai para produção?';

  @override
  String promoteBody(Object version, Object track) {
    return 'A versão $version de $track vai para produção para todos os usuários. Nada é recompilado.';
  }

  @override
  String get promoteNoSource =>
      'Nenhuma faixa tem uma versão publicada para promover.';

  @override
  String get promoteConfirm => 'Promover';

  @override
  String promoteDone(Object version, Object track) {
    return 'A versão $version agora está em $track.';
  }

  @override
  String get submitForReview => 'Enviar para análise';

  @override
  String get submitReviewTitle => 'Enviar para o App Review?';

  @override
  String submitReviewBody(Object version) {
    return 'A versão $version é enviada à Apple para análise. Depois de aprovada, pode ser publicada para todos os usuários da App Store. Não é possível desfazer por este app.';
  }

  @override
  String get submitReviewConfirm => 'Sim, enviar';

  @override
  String submitReviewDone(Object version) {
    return 'A versão $version foi enviada para análise.';
  }

  @override
  String get tryDemo => 'Experimentar a demo';

  @override
  String get tryDemoSubtitle =>
      'Explore todas as telas com dados de exemplo. Não precisa de servidor.';

  @override
  String get demoBanner => 'Demo: dados de exemplo, ações simuladas';

  @override
  String get exitDemo => 'Sair da demo';

  @override
  String get signInWithApple => 'Iniciar sessão com a Apple';

  @override
  String get continueWithoutAccount => 'Continuar sem conta';

  @override
  String get continueWithoutAccountHint =>
      'Tudo funciona. A sua lista de servidores fica neste dispositivo; pode iniciar sessão mais tarde nas Definições.';

  @override
  String get appleAccount => 'Conta Apple';

  @override
  String get appleAccountHint =>
      'Guarda a sua lista de servidores no seu ID Apple, para que um novo dispositivo os volte a encontrar.';

  @override
  String get deleteAccount => 'Eliminar conta';

  @override
  String get deleteAccountTitle => 'Eliminar a sua conta?';

  @override
  String get deleteAccountBody =>
      'A sua lista de servidores guardada é removida do nosso servidor e o início de sessão com a Apple é revogado para a AGB. O seu servidor AGB e os seus projetos não são afetados.';

  @override
  String get accountDeleted => 'Conta eliminada';

  @override
  String get storeNotAvailable => 'Loja indisponível';

  @override
  String get storesTitle => 'Lojas';

  @override
  String get storesHint =>
      'O AGB só compila e envia para as lojas ligadas. Desligada = recusado, seja quem for que peça.';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => 'Falha ao carregar as apps';

  @override
  String get savedServersUnavailable =>
      'Não foi possível ler os servidores guardados. Introduza o endereço ou tente mais tarde.';

  @override
  String get uploadToBothStores => 'Enviar para o Google Play e a App Store';

  @override
  String get uploadToAppStore => 'Enviar para o TestFlight / App Store';

  @override
  String get deployToBothStoresBody =>
      'Isto publica a app diretamente em produção no Google Play e na App Store.';

  @override
  String get deployStatusUnreachable =>
      'O servidor não responde. A tentar novamente...';

  @override
  String get buildStarted => 'Compilação iniciada';

  @override
  String get serverResetDone => 'Servidor reiniciado';

  @override
  String get phaseQueued => 'Em fila';

  @override
  String get phaseWaiting => 'Em espera';

  @override
  String get phasePreparing => 'A preparar';

  @override
  String get phaseBuilding => 'A compilar';

  @override
  String get phaseUploading => 'A enviar';

  @override
  String get phaseFixing => 'A corrigir';

  @override
  String get appleAppId => 'ID da app Apple';

  @override
  String get agentDefault => 'o agente predefinido';

  @override
  String get priorityUrgent => 'Urgente';

  @override
  String get priorityHigh => 'Alta';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityLow => 'Baixa';

  @override
  String get levelError => 'Erro';

  @override
  String get levelWarning => 'Aviso';

  @override
  String get levelSuccess => 'Sucesso';

  @override
  String get levelInfo => 'Informação';

  @override
  String get unknownApp => 'App desconhecida';

  @override
  String get updateRepoNotFound => 'A pasta do projeto não foi encontrada';

  @override
  String get updateAlreadyCurrent => 'Já está atualizado';

  @override
  String get openAppStoreConnect => 'Abrir o App Store Connect';

  @override
  String get openGooglePlay => 'Abrir o Google Play';

  @override
  String get themeNavy => 'Azul-marinho';

  @override
  String get themeLight => 'Claro';

  @override
  String get themePink => 'Rosa';
}
