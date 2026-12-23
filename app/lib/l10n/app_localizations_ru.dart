// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get about => 'О приложении';

  @override
  String get aboutApp => 'Приложение';

  @override
  String actionTriggered(Object action) {
    return 'Запущено: $action';
  }

  @override
  String get add => 'Добавить';

  @override
  String agentLabelWith(Object agent) {
    return 'Агент: $agent';
  }

  @override
  String get agentLocal => 'Локальный';

  @override
  String get agentNone => 'Нет';

  @override
  String get agentRunsOnServer =>
      'Агент работает на сервере и имеет доступ к проекту';

  @override
  String agentTriggeredFor(Object agent, Object title) {
    return '$agent: запуск для \"$title\"';
  }

  @override
  String get aiAgent => 'ИИ-агент';

  @override
  String get aiAgentUpdated => 'ИИ-агент обновлён';

  @override
  String get aiResponse => 'Ответ ИИ';

  @override
  String get allApps => 'Все приложения';

  @override
  String get allAppsCompletedOrPostponed =>
      'Все приложения завершены или отложены';

  @override
  String get allAppsHaveAutomations =>
      'У всех приложений уже есть автоматизация';

  @override
  String get allAppsHint => 'Все приложения';

  @override
  String get allPendingBlocked =>
      'Все ожидающие элементы заблокированы зависимостями';

  @override
  String get apiConnection => 'Подключение к API';

  @override
  String get apiUrlSaved => 'Адрес API сохранён';

  @override
  String get appCreated => 'Приложение создано!';

  @override
  String get appDetail => 'О приложении';

  @override
  String get appFallback => 'Приложение';

  @override
  String get appNameHint => 'Название приложения (напр. My Game)';

  @override
  String get appStatusBuilding => 'сборка';

  @override
  String get appStatusDeploying => 'публикация';

  @override
  String get appStatusError => 'ошибка';

  @override
  String get appStatusFixing => 'исправление';

  @override
  String get appStatusIdle => 'простаивает';

  @override
  String get appStatusPublished => 'опубликовано';

  @override
  String get appStatusQueued => 'в очереди';

  @override
  String get appStatusUploading => 'загрузка';

  @override
  String get appStatusWorking => 'работает';

  @override
  String get appTitle => 'Auto Game Builder';

  @override
  String get appTypeFlutterDesc =>
      'Мобильное/настольное приложение с публикацией в Google Play';

  @override
  String get appTypeGodotDesc =>
      'Игровой проект с целями экспорта (Windows, Android, Web)';

  @override
  String get appTypePhaserDesc =>
      'Игра на Phaser 3 + TypeScript, упакованная в Android AAB через Capacitor';

  @override
  String get appTypePythonDesc =>
      'Проект на Python с запуском скриптов и управлением pip';

  @override
  String get appTypeWebDesc =>
      'Веб-приложение с публикацией на статическом хостинге';

  @override
  String get apps => 'Приложения';

  @override
  String get archivedLabel => 'в архиве';

  @override
  String get artAndAssets => 'Графика и ресурсы';

  @override
  String get artBible => 'Арт-библия';

  @override
  String get artBibleCardSubtitle => 'Основной документ визуального стиля';

  @override
  String get artBibleHint =>
      'Образ, палитра (hex), типографика, запреты, технические требования...';

  @override
  String get artBibleSaved => 'Арт-библия сохранена';

  @override
  String get artBibleShort => 'Арт-библия';

  @override
  String get artBibleSubtitle =>
      'Основа визуального стиля: палитра, типографика, запреты. На неё опирается каждая задача по ресурсам.';

  @override
  String get artBibleTaskCreated => 'Задача по арт-библии создана';

  @override
  String artBibleTitle(Object app) {
    return 'Арт-библия - $app';
  }

  @override
  String get askAQuestionHint => 'Задайте вопрос...';

  @override
  String get askAgent => 'Спросить агента';

  @override
  String get askAnythingAboutYourApps =>
      'Спросите что угодно о своих приложениях';

  @override
  String get assetAudit => 'Проверка ресурсов';

  @override
  String get assetAuditSubtitle => 'Битые ссылки, лишние файлы, заглушки';

  @override
  String get assetAuditTaskCreated => 'Задача проверки ресурсов создана';

  @override
  String get assetSpecTaskCreated => 'Задача по описанию ресурсов создана';

  @override
  String get assetSpecs => 'Описания ресурсов';

  @override
  String get assetSpecsSubtitle => 'Промпты для ресурсов из арт-библии';

  @override
  String get attachments => 'Вложения';

  @override
  String attachmentsCount(Object count) {
    return 'Вложения ($count)';
  }

  @override
  String get automationCreated => 'Автоматизация создана';

  @override
  String get automationStateStarted => 'запущено';

  @override
  String get automationStateStopped => 'остановлено';

  @override
  String automationToggled(Object app, Object state) {
    return '$app: $state';
  }

  @override
  String get automationUpdated => 'Автоматизация обновлена';

  @override
  String get back => 'Назад';

  @override
  String get backend => 'Бэкенд';

  @override
  String get balanceCheck => 'Проверка баланса';

  @override
  String get balanceCheckSubtitle => 'Экономика, прогресс, награды';

  @override
  String get balanceCheckTaskCreated => 'Задача проверки баланса создана';

  @override
  String batchRunError(Object error) {
    return 'Ошибка при пакетном запуске: $error';
  }

  @override
  String blockedByList(Object ids) {
    return 'блокируют $ids';
  }

  @override
  String blockedByTask(Object id) {
    return 'Блокирует #$id';
  }

  @override
  String blockedCountLabel(Object count) {
    return 'заблокировано: $count';
  }

  @override
  String blockerNotInList(Object id) {
    return 'Задачи #$id нет в текущем списке (в архиве или удалена)';
  }

  @override
  String get brainstormAndCreate => 'Придумать и создать';

  @override
  String get brainstormConceptHint =>
      'Идея для начала (напр. \"idle-игра про муравьёв\", \"головоломка с гравитацией\")';

  @override
  String get brainstormCreated => 'Проект создан с задачей мозгового штурма!';

  @override
  String get brainstormDesc =>
      'Создаёт новый проект с задачей мозгового штурма. При её запуске ИИ напишет полный GDD и первые задачи.';

  @override
  String get brainstormNameHint =>
      'Название проекта (необязательно, ИИ может предложить)';

  @override
  String get brainstormNewGame => 'Придумать новую игру';

  @override
  String get build => 'Сборка';

  @override
  String get buildAndDeploy => 'Собрать и опубликовать';

  @override
  String get buildCancelled => 'Сборка отменена';

  @override
  String get buildFailedLabel => 'сборка не удалась';

  @override
  String buildListTitle(Object version, Object buildType) {
    return 'v$version - $buildType';
  }

  @override
  String get buildTarget => 'Тип сборки';

  @override
  String get builds => 'Сборки';

  @override
  String builtCount(Object count) {
    return 'Собрано ($count)';
  }

  @override
  String get buyMeACoffee => 'Угостить кофе';

  @override
  String buyMeACoffeeWithPrice(Object price) {
    return 'Угостить кофе  $price';
  }

  @override
  String get cancel => 'Отмена';

  @override
  String get cannotReachServer => 'Сервер недоступен';

  @override
  String cannotReachServerWith(Object error) {
    return 'Сервер недоступен: $error';
  }

  @override
  String get cannotSaveEmptyArtBible => 'Нельзя сохранить пустую арт-библию';

  @override
  String get cannotSaveEmptyClaudeMd => 'Нельзя сохранить пустой CLAUDE.md';

  @override
  String get cannotSaveEmptyDesignDoc =>
      'Нельзя сохранить пустой дизайн-документ';

  @override
  String get catBugsCrashes => 'Ошибки и сбои';

  @override
  String get catCodeStyle => 'Стиль кода';

  @override
  String get catDeadCode => 'Мёртвый код';

  @override
  String get catErrorHandling => 'Обработка ошибок';

  @override
  String get catMemory => 'Память';

  @override
  String get categoryAccessibility => 'Доступность';

  @override
  String get categoryBug => 'Ошибка';

  @override
  String get categoryFeatures => 'Функции';

  @override
  String get categoryMonetization => 'Монетизация';

  @override
  String get categoryOther => 'Другое';

  @override
  String get categoryGameRequest => 'Запрос игры';

  @override
  String get filterGameRequests => 'Игры';

  @override
  String get gameRequestsEmpty => 'Запросов игр пока нет';

  @override
  String gameRequestsSenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count запроса',
      many: '$count запросов',
      few: '$count запроса',
      one: '$count запрос',
    );
    return '$_temp0';
  }

  @override
  String get gameRequestsNotes => 'Что написали игроки';

  @override
  String get categoryPerformance => 'Производительность';

  @override
  String get categorySecurity => 'Безопасность';

  @override
  String get categorySuggestion => 'Предложение';

  @override
  String get categoryUiUx => 'UI/UX';

  @override
  String charactersCount(Object count) {
    return 'Символов: $count';
  }

  @override
  String get chatHistory => 'История чатов';

  @override
  String get chatLogs => 'Сообщения';

  @override
  String chatSessionSubtitle(Object count, Object date) {
    return 'Сообщений: $count • $date';
  }

  @override
  String get checkBugsCrashes => 'Ошибки и сбои';

  @override
  String get checkCodeStyle => 'Стиль кода';

  @override
  String get checkDeadCode => 'Мёртвый код';

  @override
  String get checkErrorHandling => 'Обработка ошибок';

  @override
  String get checkMemoryLeaks => 'Утечки памяти';

  @override
  String get checkPerformanceIssues => 'Проблемы производительности';

  @override
  String get checkSecurityVulnerabilities => 'Уязвимости безопасности';

  @override
  String get checksToRun => 'Какие проверки выполнить:';

  @override
  String get claudeMdHint => 'Правила проекта, команды сборки, ограничения...';

  @override
  String get claudeMdSaved => 'CLAUDE.md сохранён';

  @override
  String get claudeMdSubtitle =>
      'Инструкции проекта для ИИ-агентов, работающих над этим приложением.';

  @override
  String claudeMdTitle(Object app) {
    return 'CLAUDE.md - $app';
  }

  @override
  String get clear => 'Очистить';

  @override
  String get clearFilters => 'Сбросить фильтры';

  @override
  String get clearMessages => 'Очистить сообщения';

  @override
  String clearMessagesConfirm(Object count) {
    return 'Удалить все сообщения этого чата ($count)?';
  }

  @override
  String get close => 'Закрыть';

  @override
  String get codeCheck => 'Проверка кода';

  @override
  String get codeCheckBody =>
      'Будет создана задача: ИИ-агент просмотрит код и добавит найденное в список проблем.';

  @override
  String get codeCheckRequested => 'Проверка кода запрошена';

  @override
  String get codeCheckResults => 'Результаты проверки кода';

  @override
  String get codeReview => 'Ревью кода';

  @override
  String get codeReviewSubtitle => 'Ошибки, сбои, качество кода';

  @override
  String get complete => 'Завершить';

  @override
  String completedCount(Object count) {
    return 'Завершено ($count)';
  }

  @override
  String get connectToYourServer => 'Подключитесь к своему серверу';

  @override
  String get connectYourPhone => 'Подключите телефон';

  @override
  String get connectedSuccessfully => 'Подключено';

  @override
  String connectedTo(Object server) {
    return 'Подключено к $server';
  }

  @override
  String get connecting => 'Подключение...';

  @override
  String get connectionFailed => 'Не удалось подключиться';

  @override
  String get connectionSuccessful => 'Подключение установлено!';

  @override
  String get connectionTimedOut => 'Время подключения истекло';

  @override
  String get consistencyCheck => 'Проверка согласованности';

  @override
  String get consistencyCheckSubtitle => 'Расхождения GDD, кода и данных';

  @override
  String get consistencyCheckTaskCreated =>
      'Задача проверки согласованности создана';

  @override
  String get console => 'Консоль';

  @override
  String get contentAudit => 'Проверка контента';

  @override
  String get contentAuditSubtitle => 'Уровни, персонажи, предметы, тексты';

  @override
  String get contentAuditTaskCreated => 'Задача проверки контента создана';

  @override
  String get continueLabel => 'Продолжить';

  @override
  String get control => 'Управление';

  @override
  String get copiedToClipboard => 'Скопировано';

  @override
  String copiedToClipboardNamed(Object label) {
    return 'Скопировано: $label';
  }

  @override
  String get copy => 'Копировать';

  @override
  String get copyAiResponse => 'Копировать ответ ИИ';

  @override
  String get copyDescription => 'Копировать описание';

  @override
  String get copyTitle => 'Копировать заголовок';

  @override
  String get copyUrl => 'Копировать URL';

  @override
  String get couldNotDownloadPdf => 'Не удалось скачать PDF';

  @override
  String get couldNotLoadBuildTargets => 'Не удалось загрузить типы сборки';

  @override
  String get couldNotLoadDirectives => 'Не удалось загрузить указания';

  @override
  String get couldNotOpenLink => 'Не удалось открыть ссылку';

  @override
  String couldNotOpenPdf(Object error) {
    return 'Не удалось открыть PDF: $error';
  }

  @override
  String get couldNotOpenPicker => 'Не удалось открыть окно выбора.';

  @override
  String get create => 'Создать';

  @override
  String get createApp => 'Создать приложение';

  @override
  String get createFirstApp => 'Создайте первое приложение, чтобы начать';

  @override
  String get createIssue => 'Создать проблему';

  @override
  String createdAgo(Object time) {
    return 'создано $time';
  }

  @override
  String get creating => 'Создание...';

  @override
  String criticalCount(Object count) {
    return 'критических: $count';
  }

  @override
  String get customAutomationPromptHint => 'Свой промпт для автоматизации...';

  @override
  String get customPrompt => 'Свой промпт';

  @override
  String get dashboard => 'Обзор';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteAutomation => 'Удалить автоматизацию';

  @override
  String deleteAutomationConfirm(Object app) {
    return 'Удалить автоматизацию для $app?';
  }

  @override
  String get deleteChat => 'Удалить чат';

  @override
  String get deleteChatConfirm => 'Удалить этот разговор?';

  @override
  String deleteConfirmTitled(Object title) {
    return 'Удалить \"$title\"?\nЭто нельзя отменить.';
  }

  @override
  String get deleteFailed => 'Не удалось удалить';

  @override
  String get deleteReportBody =>
      'Сообщение и его скриншоты будут удалены навсегда.';

  @override
  String get deleteReportTitle => 'Удалить сообщение?';

  @override
  String get deleted => 'Удалено';

  @override
  String get dependsOn => 'Зависит от';

  @override
  String get deploy => 'Опубликовать';

  @override
  String get deployToProduction => 'Опубликовать в рабочей версии';

  @override
  String get deployToProductionBody =>
      'Приложение будет собрано и опубликовано для ВСЕХ пользователей Google Play.\n\nСначала проверьте его в internal/beta.';

  @override
  String get deployToProductionTitle => 'Опубликовать в рабочей версии?';

  @override
  String get descriptionHint => 'Описание...';

  @override
  String get designDoc => 'Дизайн-док';

  @override
  String get designDocHint => 'Опишите идею, функции и цели приложения...';

  @override
  String get designDocSaved => 'Дизайн-документ сохранён';

  @override
  String get designDocShort => 'Дизайн-документ';

  @override
  String get designDocSubtitle =>
      'ИИ будет опираться на это во всей работе над приложением.';

  @override
  String designDocTitle(Object app) {
    return 'Дизайн-документ - $app';
  }

  @override
  String get designDocument => 'Дизайн-документ';

  @override
  String get designReview => 'Ревью дизайна';

  @override
  String get designReviewSubtitle => 'Разбор GDD, механик и UX';

  @override
  String get designReviewTaskCreated => 'Задача ревью дизайна создана';

  @override
  String get details => 'Подробности';

  @override
  String get detectingServer => 'Поиск сервера...';

  @override
  String get developer => 'Разработчик';

  @override
  String get directServerUrlLan => 'Прямой адрес сервера (LAN)';

  @override
  String get directiveHistory => 'История указаний';

  @override
  String get dismiss => 'Скрыть';

  @override
  String get display => 'Экран';

  @override
  String get doIt => 'Сделать';

  @override
  String get done => 'Готово';

  @override
  String doneOfTotal(Object done, Object total) {
    return 'Готово: $done / $total';
  }

  @override
  String durationLabelWith(Object seconds) {
    return 'Длительность: $seconds с';
  }

  @override
  String get edit => 'Изменить';

  @override
  String editNamed(Object label) {
    return 'Изменить: $label';
  }

  @override
  String editTitleNamed(Object app) {
    return 'Изменить: $app';
  }

  @override
  String get editWorkerUrl => 'Изменить адрес Worker';

  @override
  String get engine => 'Движок';

  @override
  String engineChanged(Object previous, Object current) {
    return 'Движок изменён: $previous -> $current';
  }

  @override
  String engineConfirmed(Object engine) {
    return 'Движок подтверждён: $engine';
  }

  @override
  String get engineDetectionFailed => 'Не удалось определить движок';

  @override
  String get enhance => 'Улучшить';

  @override
  String get enhanceConfirmBody =>
      'ИИ перепишет документ. Это нельзя отменить.';

  @override
  String enhanceConfirmTitle(Object label) {
    return 'Улучшить: $label?';
  }

  @override
  String enhanceError(Object label, Object error) {
    return '$label: ошибка улучшения: $error';
  }

  @override
  String enhanceStarted(Object label) {
    return '$label: улучшение запущено на сервере...';
  }

  @override
  String enhanceSucceeded(Object label) {
    return '$label: улучшено';
  }

  @override
  String get enhancementFailed => 'Не удалось улучшить';

  @override
  String get enterConceptOrName => 'Введите идею или название проекта';

  @override
  String get enterServerUrlDesc =>
      'Введите адрес своего сервера Auto Game Builder';

  @override
  String get enterUrlInPhoneApp =>
      'Введите этот адрес в приложении на телефоне для удалённого подключения';

  @override
  String get enterValidUrl =>
      'Введите правильный URL (напр. http://192.168.1.100:8000)';

  @override
  String get enterWorkerUrlDesc =>
      'Введите адрес своего Worker для удалённого подключения';

  @override
  String errorWithMessage(Object error) {
    return 'Ошибка: $error';
  }

  @override
  String everyMinutes(Object minutes) {
    return 'Каждые $minutes мин';
  }

  @override
  String exitLabelWith(Object code) {
    return 'Код выхода: $code';
  }

  @override
  String get expandFoldersOrCreate =>
      'Откройте папки ниже или создайте новое приложение';

  @override
  String get failed => 'Не удалось';

  @override
  String failedCountLabel(Object count) {
    return 'не удалось: $count';
  }

  @override
  String get failedToBrainstorm => 'Мозговой штурм не удался';

  @override
  String get failedToCreateApp => 'Не удалось создать приложение';

  @override
  String get failedToCreateItem => 'Не удалось создать элемент';

  @override
  String get failedToCreateTestTask => 'Не удалось создать тестовую задачу';

  @override
  String get failedToDelete => 'Не удалось удалить';

  @override
  String get failedToLoadApp => 'Не удалось загрузить приложение';

  @override
  String get failedToLoadAutomations => 'Не удалось загрузить автоматизации';

  @override
  String get failedToLoadLogs => 'Не удалось загрузить журнал';

  @override
  String get failedToLoadTasks => 'Не удалось загрузить задачи';

  @override
  String failedToLoadWithError(Object error) {
    return 'Не удалось загрузить: $error';
  }

  @override
  String get failedToRefreshApp => 'Не удалось обновить приложение';

  @override
  String get failedToRequestCodeCheck => 'Не удалось запросить проверку кода';

  @override
  String get failedToRequestIdeas => 'Не удалось запросить идеи';

  @override
  String get failedToReset => 'Не удалось перезапустить';

  @override
  String get failedToRunTask => 'Не удалось запустить задачу';

  @override
  String failedToSave(Object error) {
    return 'Не удалось сохранить: $error';
  }

  @override
  String get failedToStartReupload => 'Не удалось начать повторную загрузку';

  @override
  String failedToStartServer(Object error) {
    return 'Не удалось запустить сервер: $error';
  }

  @override
  String failedToStartWithError(Object error) {
    return 'Не удалось запустить: $error';
  }

  @override
  String failedToTrigger(Object action) {
    return 'Не удалось запустить: $action';
  }

  @override
  String get failedToTriggerRun => 'Не удалось начать запуск';

  @override
  String get failedToUpdate => 'Не удалось обновить';

  @override
  String get failedToUpdateAiAgent => 'Не удалось обновить ИИ-агента';

  @override
  String get failedToUpdateMcp => 'Не удалось обновить MCP';

  @override
  String get favoritesOnly => 'Только избранное';

  @override
  String get feedback => 'Отзывы';

  @override
  String fileTooLarge(Object max, Object files) {
    return 'Слишком большой размер (макс. $max МБ): $files';
  }

  @override
  String get filterAll => 'Все';

  @override
  String get filterClosed => 'Закрытые';

  @override
  String get filterOpen => 'Открытые';

  @override
  String findingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count находки',
      many: '$count находок',
      few: '$count находки',
      one: '$count находка',
    );
    return '$_temp0';
  }

  @override
  String finishedDoneAgo(Object time) {
    return 'готово $time';
  }

  @override
  String finishedFailedAgo(Object time) {
    return 'сбой $time';
  }

  @override
  String forceRefreshFailed(Object error) {
    return 'Полное обновление не удалось: $error';
  }

  @override
  String get forceRefreshTooltip =>
      'Обновить всё с сервера (очищает локальный кэш)';

  @override
  String get fullAutoMode => 'Полностью автоматический режим';

  @override
  String get fullAutoModeOn =>
      'ИИ читает задачи, исправляет, придумывает новое и повторяет';

  @override
  String get generate => 'Создать';

  @override
  String get generateIdeas => 'Придумать идеи';

  @override
  String get generateIdeasHint => 'напр. \"Идеи по улучшению интерфейса\"';

  @override
  String get genre => 'Жанр';

  @override
  String get genreAction => 'Экшен';

  @override
  String get genreAny => 'Любой';

  @override
  String get genreArcade => 'Аркада';

  @override
  String get genreCardGame => 'Карточная игра';

  @override
  String get genreIdleClicker => 'Idle/Clicker';

  @override
  String get genrePuzzle => 'Головоломка';

  @override
  String get genreRpg => 'RPG';

  @override
  String get genreSimulation => 'Симулятор';

  @override
  String get genreStrategy => 'Стратегия';

  @override
  String get genreTowerDefense => 'Tower defense';

  @override
  String get getStarted => 'Начать';

  @override
  String get googleAccount => 'Аккаунт Google';

  @override
  String get hide => 'Скрыть';

  @override
  String highCount(Object count) {
    return 'высоких: $count';
  }

  @override
  String get ideaGenerationRequested => 'Генерация идей запрошена';

  @override
  String get installed => 'установлено';

  @override
  String get intervalMinLabel => 'Интервал (мин): ';

  @override
  String get invalidQrData => 'Неверные данные QR-кода';

  @override
  String get issueCreated => 'Проблема создана';

  @override
  String get issueTitleHint => 'Название проблемы';

  @override
  String get issues => 'Проблемы';

  @override
  String get itemCreated => 'Элемент создан';

  @override
  String get justNow => 'Только что';

  @override
  String get language => 'Язык';

  @override
  String get later => 'Позже';

  @override
  String get links => 'Ссылки';

  @override
  String get loginTagline => 'Управляйте игровыми проектами откуда угодно';

  @override
  String get logs => 'Журнал';

  @override
  String get maintenanceOnly => 'Только поддержка';

  @override
  String get markAsCompleted => 'Отметить завершённым';

  @override
  String get markComplete => 'Отметить завершённой';

  @override
  String markCompleteConfirm(Object title) {
    return 'Отметить \"$title\" как завершённую?';
  }

  @override
  String get markedAsCompleted => 'Отмечено как завершённое';

  @override
  String maxMinutes(Object minutes) {
    return 'Макс. $minutes мин';
  }

  @override
  String get maxSessionMinLabel => 'Макс. сеанс (мин): ';

  @override
  String get mcpConfiguredPerApp =>
      'Серверы MCP настраиваются для каждого приложения на его странице.';

  @override
  String get mcpServers => 'Серверы MCP';

  @override
  String mcpServersActive(Object count) {
    return 'Серверы MCP (активно: $count)';
  }

  @override
  String get mcpServersDesc =>
      'Серверы инструментов для всех запусков ИИ в этом приложении';

  @override
  String mediumCount(Object count) {
    return 'средних: $count';
  }

  @override
  String get moveBackToActive => 'Вернуть в активные';

  @override
  String get moveToCompletedFolder => 'Переместить в папку завершённых';

  @override
  String get nameIsRequired => 'Нужно указать название';

  @override
  String get needHelpSettingUp => 'Нужна помощь с настройкой?';

  @override
  String get newApp => 'Новое приложение';

  @override
  String get newAutomation => 'Новая автоматизация';

  @override
  String get newChat => 'Новый чат';

  @override
  String get newItem => 'Новый элемент';

  @override
  String get newPrompt => 'Новый промпт';

  @override
  String newReportsCount(Object count) {
    return 'Новых сообщений: $count';
  }

  @override
  String get nextRunIn => 'Следующий запуск через';

  @override
  String get noApiKeyFound =>
      'Ключ API не найден: перезапустите сервер, чтобы создать его';

  @override
  String get noAppsMatch => 'Нет подходящих приложений';

  @override
  String get noAppsYet => 'Приложений пока нет';

  @override
  String get noArtBibleYet =>
      'Арт-библии пока нет. Нажмите \"Добавить\", чтобы описать стиль: палитру, типографику, запреты.';

  @override
  String get noAutomationsMatchFilters => 'Нет автоматизаций для этих фильтров';

  @override
  String get noAutomationsYet => 'Автоматизаций пока нет';

  @override
  String noBuildTargetsFor(Object type) {
    return 'Нет типов сборки для проектов $type.';
  }

  @override
  String get noBuildsYet => 'Сборок пока нет';

  @override
  String get noChatsYet => 'Чатов пока нет';

  @override
  String get noClaudeMdYet =>
      'CLAUDE.md пока нет. Нажмите \"Добавить\", чтобы написать инструкции проекта для ИИ.';

  @override
  String get noDesignDocYet =>
      'Дизайн-документа пока нет. Нажмите \"Добавить\", чтобы описать идею приложения.';

  @override
  String get noDirectivesYet => 'Указаний пока не было.';

  @override
  String get noFavoritePrompts => 'Избранных промптов пока нет';

  @override
  String get noItemsFound => 'Ничего не найдено';

  @override
  String get noLogsFound => 'Записей не найдено';

  @override
  String get noNewReports => 'Новых сообщений нет';

  @override
  String get noOpenReports => 'Открытых сообщений нет';

  @override
  String get noOpenTasksToDependOn => 'Нет открытых задач для зависимости';

  @override
  String get noPendingItems => 'Нет ожидающих элементов';

  @override
  String get noPromptHistory =>
      'Истории промптов пока нет.\nПридумайте идеи, чтобы она появилась.';

  @override
  String get noReportsHere => 'Здесь нет сообщений';

  @override
  String get noWorkerUrlDetected =>
      'Адрес Worker не найден в settings.json.\nНастройте Cloudflare Worker для удалённого доступа.';

  @override
  String get notAvailableShort => 'Н/Д';

  @override
  String get notConfigured => 'Не настроено';

  @override
  String get notConnected => 'Не подключено';

  @override
  String get notInstalled => 'не установлено';

  @override
  String get notPaired => 'Не сопряжено';

  @override
  String get notSet => '(не задано)';

  @override
  String get notYetUploaded => 'ещё не загружено';

  @override
  String get onHold => 'На паузе';

  @override
  String get oneShotRunEndsIn => 'Разовый запуск закончится через';

  @override
  String oneTimeRunTriggered(Object app) {
    return '$app: разовый запуск начат';
  }

  @override
  String openCountLabel(Object count) {
    return 'открыто: $count';
  }

  @override
  String get openPdf => 'Открыть PDF';

  @override
  String get openingPdf => 'Открываю PDF…';

  @override
  String get orSeparator => 'ИЛИ';

  @override
  String get output => 'Вывод';

  @override
  String get packageName => 'Имя пакета';

  @override
  String get paired => 'Сопряжено';

  @override
  String get pairedSuccessfully => 'Сопряжение выполнено!';

  @override
  String get perfProfileTaskCreated =>
      'Задача анализа производительности создана';

  @override
  String get performanceProfile => 'Анализ производительности';

  @override
  String get performanceProfileSubtitle =>
      'Просадки кадров, память, время загрузки';

  @override
  String get photo => 'Фото';

  @override
  String get postpone => 'Отложить';

  @override
  String postponedCount(Object count) {
    return 'Отложено ($count)';
  }

  @override
  String get pressBackAgainToExit => 'Нажмите \"Назад\" ещё раз, чтобы выйти';

  @override
  String get previousChat => 'Предыдущий чат';

  @override
  String get priority => 'Приоритет';

  @override
  String processingTasks(Object done, Object total) {
    return 'Обработка задач: $done из $total...';
  }

  @override
  String get projectPath => 'Путь к проекту';

  @override
  String get promptHistory => 'История промптов';

  @override
  String get promptHistoryTooltip => 'История промптов';

  @override
  String get publish => 'Опубликовать';

  @override
  String get pullAndRebuild => 'Скачать и пересобрать';

  @override
  String get pullFailed => 'Не удалось скачать код';

  @override
  String get pullNow => 'Скачать сейчас';

  @override
  String get pullOnly => 'Только скачать';

  @override
  String purchaseFailed(Object error) {
    return 'Покупка не удалась: $error';
  }

  @override
  String get putOnHoldForLater => 'Отложить на потом';

  @override
  String get pythonSectionDesc =>
      'Запускайте скрипты и управляйте проектом Python через сервер.';

  @override
  String get quickIssue => 'Быстрая проблема';

  @override
  String get rePairWithQr => 'Повторить сопряжение по QR-коду';

  @override
  String get rebuild => 'Пересобрать';

  @override
  String get rebuildBody => 'Начать новую сборку с нуля?';

  @override
  String get rebuildTitle => 'Пересобрать?';

  @override
  String get recentBuilds => 'Последние сборки';

  @override
  String get refresh => 'Обновить';

  @override
  String refreshFailedShowingCached(Object message) {
    return 'Не удалось обновить: показаны последние полученные данные. $message';
  }

  @override
  String get refreshedFromServer => 'Обновлено с сервера';

  @override
  String get reload => 'Перезагрузить';

  @override
  String get reopen => 'Открыть снова';

  @override
  String get reportBugOrSuggestion => 'Сообщить об ошибке / предложить';

  @override
  String get reportBugSubtitle => 'Напишите, что исправить или добавить';

  @override
  String get shareUsageStats => 'Отправлять анонимную статистику';

  @override
  String get shareUsageStatsDesc =>
      'Анонимное число сеансов и открытых экранов. Без названий проектов, текста задач и путей.';

  @override
  String get reportConsent =>
      'Я согласен отправить это сообщение с данными устройства (модель, ОС и версия приложения) разработчику, чтобы помочь исправить проблемы.';

  @override
  String get reportHint => 'Что произошло или чего вам не хватает?';

  @override
  String get reportSentThanks => 'Спасибо! Ваше сообщение отправлено.';

  @override
  String get reset => 'Перезапустить';

  @override
  String get resetServer => 'Перезапустить сервер';

  @override
  String get resetServerBody => 'Сервер будет перезапущен.';

  @override
  String resetServerRunningNote(Object count) {
    return 'Сначала будут остановлены работающие автоматизации ($count), чтобы они не запустились сами.';
  }

  @override
  String get resumeActiveDevelopment => 'Вернуть в активную разработку';

  @override
  String get retry => 'Повторить';

  @override
  String get retryUpload => 'Повторить загрузку';

  @override
  String get reuploadStarted => 'Повторная загрузка начата';

  @override
  String get run => 'Запустить';

  @override
  String get runAgainBody =>
      'Разовый запуск уже идёт, но ИИ мог закончить раньше. Начать ещё один?';

  @override
  String get runAgainTitle => 'Запустить снова?';

  @override
  String get runAnyway => 'Всё равно запустить';

  @override
  String get runCheck => 'Запустить проверку';

  @override
  String get runOnce => 'Запустить один раз';

  @override
  String get runOnceInProgress => 'Запустить один раз (идёт)';

  @override
  String get running => 'Работает';

  @override
  String get save => 'Сохранить';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String get saveEmptyGddBody => 'Текущий дизайн-документ будет стёрт.';

  @override
  String get saveEmptyGddTitle => 'Сохранить пустой GDD?';

  @override
  String get saving => 'Сохранение...';

  @override
  String scanError(Object error) {
    return 'Ошибка поиска: $error';
  }

  @override
  String get scanForProjects => 'Найти проекты';

  @override
  String get scanPairingQrTitle => 'Сканировать QR-код сопряжения';

  @override
  String get scanQrToPair => 'Сканируйте QR-код для сопряжения';

  @override
  String scanResult(Object found, Object imported, Object skipped) {
    return 'Проверено папок: $found, добавлено: $imported, пропущено: $skipped';
  }

  @override
  String get scanThisQr => 'Отсканируйте этот QR-код телефоном';

  @override
  String get scanToInstall => 'Отсканируйте, чтобы установить на телефон';

  @override
  String get scopeCheck => 'Проверка объёма';

  @override
  String get scopeCheckSubtitle => 'Что убрать и насколько это реально';

  @override
  String get scopeCheckTaskCreated => 'Задача проверки объёма создана';

  @override
  String get screenshotsOptional => 'Скриншоты (необязательно)';

  @override
  String get screenshotsTooLarge =>
      'Скриншоты большие: возможно, один придётся убрать.';

  @override
  String get searchAppsHint => 'Поиск приложений...';

  @override
  String searchFilterChip(Object query) {
    return 'Поиск: \"$query\"';
  }

  @override
  String get searchHint => 'Поиск...';

  @override
  String get sectionAiAgents => 'ИИ-агенты';

  @override
  String get sectionGameEngines => 'Игровые движки';

  @override
  String get sectionPaths => 'Пути';

  @override
  String get sectionServices => 'Сервисы';

  @override
  String get sectionSystemTools => 'Системные инструменты';

  @override
  String get selectAnApp => 'Выберите приложение';

  @override
  String get selectAnAppFirst => 'Сначала выберите приложение';

  @override
  String get selectApp => 'Выбрать приложение';

  @override
  String get selectAppForContext =>
      'Выберите приложение для контекста или задавайте общие вопросы';

  @override
  String get selectAppToViewItems =>
      'Выберите приложение, чтобы увидеть элементы';

  @override
  String get selectCategoriesOrPrompt =>
      'Выберите категории или напишите свой промпт.';

  @override
  String get sendReport => 'Отправить сообщение';

  @override
  String get sending => 'Отправка…';

  @override
  String get server => 'Сервер';

  @override
  String get serverConfiguration => 'Настройки сервера';

  @override
  String get serverConnection => 'Подключение к серверу';

  @override
  String serverReturnedStatus(Object status) {
    return 'Сервер вернул статус $status';
  }

  @override
  String get serverStarted => 'Сервер запущен!';

  @override
  String get serverStartedHealthFailed =>
      'Сервер запущен, но проверка работы не прошла';

  @override
  String get serverStopped => 'Сервер остановлен';

  @override
  String get serverUnreachable => 'Сервер недоступен';

  @override
  String get serverUrl => 'Адрес сервера';

  @override
  String get sessionEndsIn => 'Сеанс закончится через';

  @override
  String get sessionRefreshed => 'Сеанс обновлён: недавний контекст сохранён';

  @override
  String get settings => 'Настройки';

  @override
  String get settingsJsonNotFound => 'settings.json не найден';

  @override
  String get settingsJsonRestartNote =>
      'settings.json: после изменений перезапустите сервер';

  @override
  String get settingsSavedRestart =>
      'Настройки сохранены: перезапустите сервер, чтобы применить';

  @override
  String get setupInstructions => 'Инструкция по настройке';

  @override
  String get setupServerFirst => 'Сначала настройте сервер на компьютере';

  @override
  String get setupStepCloneRepo => 'Клонируйте репозиторий:';

  @override
  String get setupStepEnterUrl =>
      'Введите адрес из терминала (напр. http://192.168.1.100:8000):';

  @override
  String get setupStepInstallDeps => 'Установите зависимости:';

  @override
  String get setupStepInstallPython => 'Установите Python 3.10+ на компьютер';

  @override
  String get setupStepRunWizard => 'Запустите мастер настройки:';

  @override
  String get setupStepStartServer => 'Запустите сервер:';

  @override
  String get show => 'Показать';

  @override
  String get showAll => 'Показать всё';

  @override
  String get showAppIcons => 'Показывать значки приложений';

  @override
  String get showAppIconsDesc =>
      'Показывать в обзоре настоящие значки приложений вместо общих';

  @override
  String get showPairingQr => 'Показать QR-код сопряжения';

  @override
  String get signInCancelled => 'Вход отменён';

  @override
  String signInFailed(Object error) {
    return 'Не удалось войти: $error';
  }

  @override
  String get signInWithGoogle => 'Войти через Google';

  @override
  String get signOut => 'Выйти';

  @override
  String get signingIn => 'Вход...';

  @override
  String get start => 'Запустить';

  @override
  String get startBuildFromCardAbove => 'Запустите сборку на карточке выше';

  @override
  String get startServer => 'Запустить сервер';

  @override
  String get startServerNotFound => 'start_server.py не найден';

  @override
  String get status => 'Статус';

  @override
  String get statusActive => 'Активные';

  @override
  String get statusBuilt => 'Собрано';

  @override
  String get statusBuiltLower => 'Собрано';

  @override
  String get statusCompleted => 'Завершено';

  @override
  String get statusDivided => 'Разделено';

  @override
  String get statusDone => 'Готово';

  @override
  String get statusFailedLower => 'Не удалось';

  @override
  String statusFilterChip(Object value) {
    return 'Статус: $value';
  }

  @override
  String get statusInProgress => 'В работе';

  @override
  String get statusPending => 'Ожидают';

  @override
  String get statusPendingLower => 'Ожидает';

  @override
  String get statusPostponed => 'Отложено';

  @override
  String get stop => 'Остановить';

  @override
  String get stopServer => 'Остановить сервер';

  @override
  String get stoppedLabel => 'Остановлено';

  @override
  String stuckSuffix(Object time) {
    return '$time ЗАВИСЛО';
  }

  @override
  String get studioReviews => 'Ревью студии';

  @override
  String get submit => 'Отправить';

  @override
  String get submitting => 'Отправка...';

  @override
  String get suggestApiBackend => 'API и бэкенд';

  @override
  String get suggestFeatureIntegration => 'Интеграция функций';

  @override
  String get suggestFixFailures => 'Исправить сбои';

  @override
  String get suggestGddAligned => 'По GDD';

  @override
  String get suggestImproveCodebase => 'Улучшить код';

  @override
  String get suggestNextMilestone => 'Следующий этап';

  @override
  String get suggestPerformanceBoost => 'Ускорение';

  @override
  String get suggestRevenueIdeas => 'Идеи дохода';

  @override
  String get suggestSecurityHardening => 'Усиление защиты';

  @override
  String get suggestTaskPrioritization => 'Приоритеты задач';

  @override
  String get suggestTestingQa => 'Тесты и качество';

  @override
  String get suggestUserEngagement => 'Вовлечение пользователей';

  @override
  String get suggestUxPolish => 'Доработка UX';

  @override
  String get suggestedForYou => 'Предложения для вас';

  @override
  String get summary => 'Итог';

  @override
  String get supportDevelopment => 'Поддержать разработку';

  @override
  String get supportDevelopmentDesc =>
      'Нравится приложение? Поддержите разработку!';

  @override
  String get syncFailed => 'Не удалось синхронизировать';

  @override
  String syncedAgo(Object time) {
    return 'Синхронизировано $time';
  }

  @override
  String get tapPlusToCreateAutomation =>
      'Нажмите +, чтобы создать первую автоматизацию';

  @override
  String get tapPlusToStartConversation => 'Нажмите +, чтобы начать разговор';

  @override
  String get tapToAddLongPressToEdit =>
      'Нажмите, чтобы добавить; удерживайте, чтобы изменить';

  @override
  String get tapToOpenLongPressToEdit =>
      'Нажмите, чтобы открыть; удерживайте, чтобы изменить';

  @override
  String get tapToRedetectEngine =>
      'Нажмите, чтобы заново определить движок с диска';

  @override
  String taskLabelWith(Object task) {
    return 'Задача: $task';
  }

  @override
  String get taskOverview => 'Обзор задач';

  @override
  String get taskResetToPending => 'Задача снова ожидает';

  @override
  String get tasks => 'Задачи';

  @override
  String get techDebtScan => 'Поиск техдолга';

  @override
  String get techDebtScanSubtitle => 'Огромные скрипты, дубли, TODO';

  @override
  String get techDebtTaskCreated => 'Задача по техдолгу создана';

  @override
  String get tellUsMore => 'Расскажите подробнее';

  @override
  String get test => 'Тест';

  @override
  String get testConnection => 'Проверить подключение';

  @override
  String get testTaskCreated => 'Тестовая задача создана';

  @override
  String get testing => 'Проверка...';

  @override
  String get theme => 'Тема';

  @override
  String get thinking => 'Думаю...';

  @override
  String timeDaysAgo(Object days) {
    return '$days дн. назад';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours ч назад';
  }

  @override
  String get timeJustNow => 'только что';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes мин назад';
  }

  @override
  String timeMonthsAgo(Object months) {
    return '$months мес. назад';
  }

  @override
  String timeSecondsAgo(Object seconds) {
    return '$seconds с назад';
  }

  @override
  String timeWeeksAgo(Object weeks) {
    return '$weeks нед. назад';
  }

  @override
  String get titleHint => 'Заголовок';

  @override
  String get titleIsRequired => 'Нужен заголовок';

  @override
  String get trackAlpha => 'Alpha';

  @override
  String get trackBeta => 'Beta';

  @override
  String get trackInternal => 'Внутр.';

  @override
  String get trackProd => 'Прод.';

  @override
  String triggeredOfItems(Object done, Object total) {
    return 'Запущено элементов: $done из $total';
  }

  @override
  String get tryChangingFilters =>
      'Попробуйте другой фильтр категории или статуса';

  @override
  String get type => 'Тип';

  @override
  String get typeBug => 'Ошибка';

  @override
  String get typeFeature => 'Функция';

  @override
  String typeFilterChip(Object value) {
    return 'Тип: $value';
  }

  @override
  String get typeFix => 'Исправление';

  @override
  String get typeIdea => 'Идея';

  @override
  String get typeIssue => 'Проблема';

  @override
  String get updateAvailable => 'Доступно обновление';

  @override
  String get updateAvailableBody =>
      'На GitHub есть новая версия.\nСкачайте свежий код и пересоберите, чтобы обновиться.';

  @override
  String get updateFailed => 'Не удалось обновить';

  @override
  String updatedAgo(Object time) {
    return 'обновлено $time';
  }

  @override
  String updatedNamed(Object label) {
    return 'Обновлено: $label';
  }

  @override
  String get uploadToGooglePlay => 'Загрузить в Google Play';

  @override
  String urgentCountLabel(Object count) {
    return 'срочных: $count';
  }

  @override
  String get urgentLabel => 'срочно';

  @override
  String get userFallback => 'Пользователь';

  @override
  String get version => 'Версия';

  @override
  String versionWithNumber(Object version) {
    return 'v$version';
  }

  @override
  String get viewFailedTasks => 'Показать неудачные задачи';

  @override
  String get viewIssues => 'Показать проблемы';

  @override
  String get viewOnGitHub => 'Открыть на GitHub';

  @override
  String get warningPublishesToAll =>
      'Внимание: публикация для всех пользователей!';

  @override
  String get webDeploy => 'Публикация веб-версии';

  @override
  String get webDeploySectionDesc =>
      'Соберите и опубликуйте веб-приложение через сервер.';

  @override
  String get website => 'Сайт';

  @override
  String get whatIsThis => 'Что это?';

  @override
  String get workOnAll => 'Работать над всем';

  @override
  String workOnAllBlockedNote(Object count) {
    return '\n(Заблокированные элементы будут пропущены: $count.)';
  }

  @override
  String workOnAllConfirm(Object count) {
    return 'Запустить ИИ для всех ожидающих элементов ($count)?\nОни будут обработаны по очереди.';
  }

  @override
  String get workOnAllPending => 'Работать над всеми ожидающими';

  @override
  String get workOnThis => 'Работать над этим';

  @override
  String workOnThisConfirm(Object agent, Object title) {
    return 'Запустить $agent:\n\"$title\"';
  }

  @override
  String get workerUrl => 'Адрес Worker';

  @override
  String get workerUrlAutoDetected => 'Взято из settings.json (только чтение)';

  @override
  String get workerUrlCopied => 'Адрес Worker скопирован';

  @override
  String get workerUrlHelp =>
      'Этот адрес есть в приложении для компьютера или у администратора сервера';

  @override
  String get workerUrlSaved => 'Адрес Worker сохранён';

  @override
  String get workerUrlSetHint =>
      'Укажите cloudflare.worker_url в server/config/settings.json';

  @override
  String get youreAllSet => 'Всё готово!';

  @override
  String agentsMdTitle(Object app) {
    return 'AGENTS.md - $app';
  }

  @override
  String get noAgentsMdYet =>
      'AGENTS.md пока нет. Нажмите \"Добавить\", чтобы написать инструкции проекта для ИИ.';

  @override
  String get cannotSaveEmptyAgentsMd => 'Нельзя сохранить пустой AGENTS.md';

  @override
  String get agentsMdSaved => 'AGENTS.md сохранён';

  @override
  String get reportEmailLabel => 'E-mail (необязательно)';

  @override
  String get reportEmailHint => 'ваш e-mail, если нужен ответ';

  @override
  String get reportEmailNote =>
      'Нужен только для ответа на это сообщение. Оставьте пустым, чтобы остаться анонимным.';

  @override
  String get reportEmailInvalid => 'Это не похоже на адрес e-mail.';

  @override
  String get reportReply => 'Ответить';

  @override
  String reportReplySubject(String app) {
    return 'О вашем сообщении про $app';
  }

  @override
  String get navDelivery => 'Доставка';

  @override
  String get navBuckets => 'Хранилища';

  @override
  String get deliveryModeTooltip => 'Режим доставки';

  @override
  String get apiKeyRefusedBanner =>
      'Ключ API отклонён: нажмите, чтобы исправить в настройках';

  @override
  String get errOffline => 'Сервер недоступен: проверьте подключение';

  @override
  String get errTimeout => 'Сервер отвечал слишком долго: попробуйте снова';

  @override
  String errGatewayTimeout(int status) {
    return 'Сервер не ответил вовремя (тайм-аут шлюза $status)';
  }

  @override
  String errGateway(int status) {
    return 'Сервер недоступен за шлюзом (ошибка $status): проверьте, что он работает';
  }

  @override
  String errServer(int status) {
    return 'Ошибка сервера ($status): попробуйте позже';
  }

  @override
  String errUnauthorized(int status) {
    return 'Нет доступа ($status): проверьте ключ API в настройках';
  }

  @override
  String errNotFound(int status) {
    return 'Не найдено на сервере ($status)';
  }

  @override
  String errRateLimited(int status) {
    return 'Слишком много запросов ($status): подождите и попробуйте снова';
  }

  @override
  String errTooLarge(int status) {
    return 'Слишком большой размер для сервера ($status)';
  }

  @override
  String errRejected(int status) {
    return 'Сервер отклонил запрос ($status)';
  }

  @override
  String get errBadResponse =>
      'Сервер прислал ответ, который приложение не смогло прочитать';

  @override
  String get errUnknown => 'Запрос не удался: попробуйте снова';

  @override
  String bucketsCounting(String bucket) {
    return 'Подсчёт: $bucket...';
  }

  @override
  String get bucketsTakedownTitle => 'Изъятие (новое + старое)';

  @override
  String get bucketsDeleteForeverTitle => 'Удалить навсегда';

  @override
  String bucketsDeleteWarning(int count) {
    return 'Будет удалено объектов: $count. ЭТО НЕЛЬЗЯ ОТМЕНИТЬ.';
  }

  @override
  String bucketsUnmappedNote(int count) {
    return 'Ключей без пары в старом двойнике: $count. Они удаляются только из этого хранилища.';
  }

  @override
  String bucketsTypeNameToConfirm(String bucket) {
    return 'Введите имя хранилища для подтверждения: $bucket';
  }

  @override
  String get bucketsTakedown => 'Изъятие';

  @override
  String bucketsDeleted(int count) {
    return 'Удалено объектов: $count';
  }

  @override
  String bucketsDeletedWithTwin(int count, int twin) {
    return 'Удалено объектов: $count, из старого двойника: $twin';
  }

  @override
  String bucketsCopySource(String path) {
    return 'Источник: $path';
  }

  @override
  String bucketsCopySourceTree(String path) {
    return 'Исходная папка: $path';
  }

  @override
  String get bucketsWholeBucket => '(всё хранилище)';

  @override
  String get bucketsCopyNote =>
      'Копирование идёт внутри сервиса хранения: через телефон ничего не проходит.';

  @override
  String get bucketsTargetKey => 'Ключ назначения';

  @override
  String get bucketsTargetPrefix => 'Префикс назначения';

  @override
  String bucketsCopyStarted(String op) {
    return 'Копирование начато ($op)';
  }

  @override
  String get bucketsFixHeadersTitle => 'Исправить заголовки';

  @override
  String bucketsFixHeadersBody(String path) {
    return 'Проверяется заголовок Cache-Control объектов в $path; объект с отклонением от стандарта перезаписывается на месте (Content-Type сохраняется). Ничего не скачивается.\n\nПрефиксы, намеренно оставленные изменяемыми, пропускаются.';
  }

  @override
  String bucketsFixStarted(String op) {
    return 'Исправление заголовков начато ($op)';
  }

  @override
  String get bucketsOperations => 'Операции';

  @override
  String get bucketsNoOperations => 'Операций пока нет';

  @override
  String bucketsOpStatus(String status, int ok, int failed) {
    return '$status  ·  ок $ok  ·  сбоев $failed';
  }

  @override
  String get bucketsTwinDiffRunning => 'Сравнение с двойником...';

  @override
  String get bucketsLocalDiffRunning => 'Сравнение с локальной папкой...';

  @override
  String bucketsTwinDiffTitle(String bucket, String twin) {
    return '$bucket <-> $twin (старый двойник)';
  }

  @override
  String bucketsLocalDiffTitle(String bucket) {
    return 'Локальная опубликованная папка <-> $bucket';
  }

  @override
  String get bucketsMissingInLegacy => 'Нет в старом двойнике';

  @override
  String get bucketsMissingInBucket => 'Нет в хранилище';

  @override
  String get bucketsOnlyInLegacy => 'Только в старом двойнике';

  @override
  String get bucketsOnlyInBucket => 'Только в хранилище';

  @override
  String get bucketsSizeMismatch => 'Размер отличается';

  @override
  String get bucketsUnmapped => 'Без пары (нет правила)';

  @override
  String get bucketsDerived => 'Создано в хранилище (миниатюры)';

  @override
  String bucketsDiffCount(String title, int count) {
    return '$title: $count';
  }

  @override
  String get bucketsFixFolderHeaders => 'Исправить заголовки этой папки';

  @override
  String get bucketsDiffs => 'Различия';

  @override
  String get bucketsTwinDiff => 'Различия со старым двойником';

  @override
  String get bucketsLocalDiff => 'Различия с локальной папкой';

  @override
  String get bucketsIntro =>
      'Хранилище названо по своему содержимому. Подсчёт идёт по запросу (только список, ничего не скачивается).';

  @override
  String get bucketsBadgeLegacy => 'СТАРОЕ';

  @override
  String get bucketsBadgePrivate => 'закрытое';

  @override
  String get bucketsBadgeContent => 'контент';

  @override
  String get bucketsNotCounted => 'не подсчитано';

  @override
  String bucketsObjectCount(int count) {
    return 'Объектов: $count';
  }

  @override
  String bucketsTwinLabel(String twin) {
    return 'двойник: $twin';
  }

  @override
  String get bucketsCount => 'Посчитать';

  @override
  String get bucketsEmptyFolder => 'Эта папка пуста';

  @override
  String get bucketsTruncated => 'Список обрезан: откройте папку поменьше';

  @override
  String bucketsSelectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get bucketsClearSelection => 'Снять выбор';

  @override
  String get bucketsTakedownTooltip =>
      'Изъятие (удалить и из старого двойника)';

  @override
  String get bucketsSize => 'Размер';

  @override
  String get bucketsContentType => 'Тип';

  @override
  String get bucketsModified => 'Изменено';

  @override
  String get bucketsNone => '(нет)';

  @override
  String get bucketsMutableOnPurpose =>
      'Намеренно изменяемое: стандарт не применяется';

  @override
  String bucketsHeaderOk(String kind) {
    return 'Соответствует стандарту кэша ($kind)';
  }

  @override
  String bucketsHeaderExpected(String expected) {
    return 'Стандарт: $expected';
  }

  @override
  String get bucketsLegacyTwin => 'Старый двойник';

  @override
  String get bucketsAddressCopied => 'Адрес скопирован';

  @override
  String get bucketsCopyAddress => 'Копировать адрес';

  @override
  String get bucketsOpen => 'Открыть';

  @override
  String get bucketsPrivateNoAddress =>
      'Это закрытое хранилище: у него нет публичного адреса';

  @override
  String get kindCard => 'Карта';

  @override
  String get assetCodeMode => 'Режим кода';

  @override
  String get deliveryPoolNeverRan => 'не запускалось';

  @override
  String deliveryPoolDryRun(Object status) {
    return '$status (пробный запуск)';
  }

  @override
  String deliveryPoolSummary(
    Object status,
    Object total,
    Object valid,
    Object tagged,
    Object failed,
  ) {
    return '$status · изображений: $total, верных: $valid, с тегами: $tagged, сбоев: $failed';
  }

  @override
  String get reportErrEmpty => 'Сначала напишите сообщение.';

  @override
  String get reportErrTooLarge =>
      'Вложения слишком большие. Уберите одно и попробуйте снова.';

  @override
  String deliverySavedLive(Object time) {
    return 'Сохранено и РАБОТАЕТ ($time): обновляю числа';
  }

  @override
  String get deliveryReindexTitle => 'Перечитать метаданные';

  @override
  String get deliveryReindexBody =>
      'Для изображений, у которых в хранилище изменился EXIF. Введите имена файлов через запятую (напр. 12.jpg, 340.jpg); оставьте пустым, чтобы перечитать ВЕСЬ Generic (~1500 файлов, несколько минут).';

  @override
  String get deliveryReindexNames => 'Имена файлов';

  @override
  String get deliveryReindexAction => 'Прочитать';

  @override
  String deliveryReindexed(Object count) {
    return 'Перечитано изображений: $count, манифесты обновлены';
  }

  @override
  String deliveryReindexedMissing(Object count, Object missing) {
    return 'Перечитано изображений: $count, не найдено: $missing, манифесты обновлены';
  }

  @override
  String get deliveryDryRunStarted =>
      'Пробный запуск начат: будет только отчёт';

  @override
  String get deliveryNormalizeStarted => 'Нормализация начата';

  @override
  String get deliveryCancelRequested => 'Отмена запрошена';

  @override
  String get deliveryNeverSaved => 'не сохранялось';

  @override
  String get deliveryPoolJigsaw => 'Набор Jigsaw';

  @override
  String get deliveryPoolCards => 'Карты';

  @override
  String get deliveryPoolEvents => 'События';

  @override
  String get deliveryEvent => 'Событие';

  @override
  String deliverySummaryLine(
    Object pool,
    Object total,
    Object tagged,
    Object untagged,
  ) {
    return 'Набор $pool: изображений $total, с тегами $tagged, без тегов $untagged';
  }

  @override
  String get deliverySaveBeforeSwitch =>
      'Сохраните изменения перед сменой набора.';

  @override
  String get deliveryReindexTooltip =>
      'Перечитать метаданные (если EXIF изменился)';

  @override
  String deliveryLastRule(Object time, Object served, Object total) {
    return 'Последнее правило: $time  ·  выдаётся по умолчанию: $served / $total';
  }

  @override
  String get deliveryIntro =>
      'Переключатель ВЫКЛ = изображения с этим значением уходят из манифеста. Сохранение действует сразу и теперь фильтрует КАЖДУЮ коллекцию / колоду; то, что правила пропустили, закрывается списком блокировки.';

  @override
  String get deliveryNormalizeTitle => 'Нормализация: создать недостающие теги';

  @override
  String get deliveryDryRun => 'Пробный запуск';

  @override
  String get deliveryNormalizeNoStatus =>
      'Статус недоступен: сервер не ответил на /api/normalize/status';

  @override
  String deliveryIndex(Object index) {
    return 'Индекс: $index';
  }

  @override
  String deliveryLastRun(Object summary) {
    return 'Последний запуск: $summary';
  }

  @override
  String get deliveryBlockScopeGlobal => 'все приложения (общее)';

  @override
  String deliveryBlockTitle(Object scope) {
    return 'Блокировка · $scope';
  }

  @override
  String get deliveryOpenList => 'Открыть список';

  @override
  String get deliveryBlockIntro =>
      'Общая блокировка действует в КАЖДОМ приложении; выберите приложение, чтобы блокировать только в нём. Применяется ПОСЛЕ правил.';

  @override
  String get deliveryBlockEmpty =>
      'В этом наборе нечего блокировать (хранилище пусто).';

  @override
  String deliveryGroupSubtitle(Object count, Object tagged) {
    return 'Элементов: $count · с тегами $tagged/$count';
  }

  @override
  String deliveryGroupSubtitleBlocked(Object count, Object tagged) {
    return 'Элементов: $count · с тегами $tagged/$count · ВСЁ ЗАБЛОКИРОВАНО';
  }

  @override
  String get deliveryAppsHint => 'Приложения: нажмите, чтобы изменить правило';

  @override
  String deliveryDefaultChip(Object served, Object total) {
    return 'По умолчанию  $served/$total';
  }

  @override
  String get deliveryDefaultRuleTitle =>
      'Правило по умолчанию: старые версии без ?app= и приложения без своего правила';

  @override
  String deliveryCustomRuleTitle(Object app) {
    return 'Своё правило для $app';
  }

  @override
  String get deliveryCustomRuleOn =>
      'Выключите, чтобы вернуться к правилу по умолчанию';

  @override
  String get deliveryCustomRuleOff =>
      'Выкл.: действует правило по умолчанию. При включении берётся его копия.';

  @override
  String get deliveryScopeTitle => 'Только выбранные коллекции';

  @override
  String deliveryScopeOn(Object selected, Object total) {
    return 'Коллекций: $selected/$total; новые НЕ попадают в это приложение';
  }

  @override
  String get deliveryScopeOff =>
      'Выкл.: каждая новая коллекция попадает и в это приложение';

  @override
  String get deliveryScopeNone =>
      'Ничего не выбрано: пустой список не сохраняется, правило вернётся к \"все\".';

  @override
  String get deliveryRulesEnabled => 'Правила включены';

  @override
  String get deliveryRulesEnabledHint =>
      'Выкл. = этот набор правил ничего не фильтрует';

  @override
  String get deliveryServeUntagged => 'Выдавать изображения без тегов';

  @override
  String deliveryUntaggedCount(Object count) {
    return 'Изображений без метаданных: $count';
  }

  @override
  String get deliveryQuick => 'Быстро:';

  @override
  String deliveryOffCount(Object count) {
    return 'выключено: $count';
  }

  @override
  String deliveryFieldSubtitle(Object field, Object count) {
    return '$field · значений: $count';
  }

  @override
  String get deliveryUnsaved => 'Есть несохранённые изменения';

  @override
  String get deliveryInSync => 'Совпадает с сервером';

  @override
  String get deliverySavePublish => 'Сохранить и опубликовать';

  @override
  String get notesTab => 'Заметки';

  @override
  String get filterUnread => 'Непрочитанные';

  @override
  String get noNotices => 'Заметок пока нет';

  @override
  String get noUnreadNotices => 'Непрочитанных заметок нет';

  @override
  String get markUnread => 'Отметить непрочитанной';

  @override
  String get deleteNoticeTitle => 'Удалить заметку?';

  @override
  String get deleteNoticeBody => 'Эта заметка будет удалена навсегда.';

  @override
  String get usersTitle => 'Пользователи';

  @override
  String get usersManage => 'Управление пользователями';

  @override
  String get usersManageSubtitle =>
      'Добавить участника, выдать новый ключ, отключить ключ';

  @override
  String get agbAccountTitle => 'Аккаунт на сервере';

  @override
  String signedInAs(Object name) {
    return 'Вы вошли как $name';
  }

  @override
  String get roleAdmin => 'Администратор';

  @override
  String get roleMember => 'Участник';

  @override
  String get usersAddMember => 'Добавить участника';

  @override
  String get usersName => 'Имя';

  @override
  String get usersProjectsRoot => 'Папка проектов на сервере';

  @override
  String get usersProjectsRootHint =>
      'Новые приложения участника создаются в этой папке';

  @override
  String get usersCreate => 'Создать';

  @override
  String get usersNameRequired => 'Введите имя';

  @override
  String usersKeyTitle(Object name) {
    return 'Ключ для $name';
  }

  @override
  String get usersKeyOnce =>
      'Этот ключ показывается только один раз. Скопируйте его сейчас и отправьте лично.';

  @override
  String get usersCopyKey => 'Копировать ключ';

  @override
  String get usersKeyCopied => 'Скопировано';

  @override
  String get usersScanToPair =>
      'На телефоне участника: Настройки > Сканировать QR для сопряжения.';

  @override
  String usersAppCount(int count) {
    return 'Приложений: $count';
  }

  @override
  String get usersInactive => 'Неактивен';

  @override
  String get usersDeactivate => 'Отключить';

  @override
  String usersDeactivateTitle(Object name) {
    return 'Отключить $name?';
  }

  @override
  String get usersDeactivateBody =>
      'Ключ сразу перестанет работать. Приложения останутся на сервере.';

  @override
  String get usersRotateKey => 'Новый ключ';

  @override
  String usersRotateTitle(Object name) {
    return 'Выдать новый ключ для $name?';
  }

  @override
  String get usersRotateBody => 'Текущий ключ сразу перестанет работать.';

  @override
  String get usersEmpty => 'Пользователей пока нет';

  @override
  String buildStartedBy(Object name) {
    return 'Кто запустил: $name';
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
  String get storeNotOnStore => 'ещё нет в магазине';

  @override
  String get storeNotChecked => 'ещё не проверено';

  @override
  String get trackProduction => 'Рабочая версия';

  @override
  String get trackLive => 'В магазине';

  @override
  String get trackApproved => 'Одобрено, готово к выпуску';

  @override
  String get storeNotReleasedYet => 'Ещё не выпущено';

  @override
  String get trackReview => 'На проверке';

  @override
  String get trackTestflight => 'TestFlight';

  @override
  String get trackPrepare => 'Готовится';

  @override
  String get storeRefreshStatus => 'Обновить статус магазина';

  @override
  String storeLastChecked(Object time) {
    return 'Последняя проверка $time';
  }

  @override
  String storeCheckFailed(Object error) {
    return 'Последняя проверка не удалась: $error';
  }

  @override
  String get storeShowDetails => 'Показать данные магазина';

  @override
  String get storeHideDetails => 'Скрыть данные магазина';

  @override
  String get storeNoBuildAttached => 'сборка не прикреплена';

  @override
  String storeActionFailed(Object error) {
    return 'Не удалось: $error';
  }

  @override
  String get promoteToProduction => 'Перевести в рабочую версию';

  @override
  String get promoteChooseSource => 'Какой канал перевести в рабочую версию?';

  @override
  String promoteBody(Object version, Object track) {
    return 'Версия $version из канала $track станет рабочей для всех пользователей. Ничего не пересобирается.';
  }

  @override
  String get promoteNoSource => 'Ни в одном канале нет выпуска для перевода.';

  @override
  String get promoteConfirm => 'Перевести';

  @override
  String promoteDone(Object version, Object track) {
    return 'Версия $version теперь в канале $track.';
  }

  @override
  String get submitForReview => 'Отправить на проверку';

  @override
  String get submitReviewTitle => 'Отправить в App Review?';

  @override
  String submitReviewBody(Object version) {
    return 'Версия $version отправляется в Apple на проверку. После одобрения она может стать доступна всем пользователям App Store. Из этого приложения это не отменить.';
  }

  @override
  String get submitReviewConfirm => 'Да, отправить';

  @override
  String submitReviewDone(Object version) {
    return 'Версия $version отправлена на проверку.';
  }

  @override
  String get tryDemo => 'Попробовать демо';

  @override
  String get tryDemoSubtitle =>
      'Посмотрите все экраны на примерах данных. Сервер не нужен.';

  @override
  String get demoBanner => 'Демо: примеры данных, действия имитируются';

  @override
  String get exitDemo => 'Выйти из демо';

  @override
  String get signInWithApple => 'Вход с Apple';

  @override
  String get continueWithoutAccount => 'Продолжить без аккаунта';

  @override
  String get continueWithoutAccountHint =>
      'Всё работает. Список серверов хранится на этом устройстве; войти можно позже в настройках.';

  @override
  String get appleAccount => 'Аккаунт Apple';

  @override
  String get appleAccountHint =>
      'Хранит список серверов в вашем Apple ID, чтобы новое устройство их нашло.';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountTitle => 'Удалить ваш аккаунт?';

  @override
  String get deleteAccountBody =>
      'Список сохранённых серверов удаляется с нашего сервера, а вход с Apple для AGB отзывается. Ваш сервер AGB и проекты не затрагиваются.';

  @override
  String get accountDeleted => 'Аккаунт удалён';

  @override
  String get storeNotAvailable => 'Магазин недоступен';

  @override
  String get storesTitle => 'Магазины';

  @override
  String get storesHint =>
      'AGB собирает и загружает только для включённых магазинов. Выключено = отказ, кто бы ни просил.';

  @override
  String get storeAndroid => 'Android (Google Play)';

  @override
  String get storeApple => 'Apple (App Store)';

  @override
  String get failedToLoadApps => 'Не удалось загрузить приложения';

  @override
  String get savedServersUnavailable =>
      'Не удалось прочитать сохранённые серверы. Введите адрес сами или попробуйте позже.';

  @override
  String get uploadToBothStores => 'Загрузить в Google Play и App Store';

  @override
  String get uploadToAppStore => 'Загрузить в TestFlight / App Store';

  @override
  String get deployToBothStoresBody =>
      'Приложение сразу выйдет в рабочую версию в Google Play и App Store.';

  @override
  String get deployStatusUnreachable =>
      'Сервер не отвечает. Повторяю попытку...';

  @override
  String get buildStarted => 'Сборка начата';

  @override
  String get serverResetDone => 'Сервер перезапущен';

  @override
  String get phaseQueued => 'В очереди';

  @override
  String get phaseWaiting => 'Ожидание';

  @override
  String get phasePreparing => 'Подготовка';

  @override
  String get phaseBuilding => 'Сборка';

  @override
  String get phaseUploading => 'Загрузка';

  @override
  String get phaseFixing => 'Исправление';

  @override
  String get appleAppId => 'ID приложения Apple';

  @override
  String get agentDefault => 'агента по умолчанию';

  @override
  String get priorityUrgent => 'Срочный';

  @override
  String get priorityHigh => 'Высокий';

  @override
  String get priorityNormal => 'Обычный';

  @override
  String get priorityLow => 'Низкий';

  @override
  String get levelError => 'Ошибка';

  @override
  String get levelWarning => 'Предупреждение';

  @override
  String get levelSuccess => 'Успешно';

  @override
  String get levelInfo => 'Сведения';

  @override
  String get unknownApp => 'Неизвестное приложение';

  @override
  String get updateRepoNotFound => 'Папка проекта не найдена';

  @override
  String get updateAlreadyCurrent => 'Уже последняя версия';

  @override
  String get openAppStoreConnect => 'Открыть App Store Connect';

  @override
  String get openGooglePlay => 'Открыть Google Play';

  @override
  String get themeNavy => 'Тёмно-синяя';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themePink => 'Розовая';
}
