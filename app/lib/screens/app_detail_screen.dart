import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';
import '../utils/l10n_labels.dart';
import '../models/app_model.dart';
import '../models/build_model.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../services/usage_events.dart';
import '../theme.dart';
import '../widgets/app_build_card.dart';
import '../widgets/app_detail/mcp_servers_section.dart';
import '../widgets/sync_status_chip.dart';
import '../widgets/app_toast.dart';
import '../utils/store_policy.dart';

class AppDetailScreen extends StatefulWidget {
  final int appId;

  const AppDetailScreen({super.key, required this.appId});

  @override
  State<AppDetailScreen> createState() => _AppDetailScreenState();
}

class _AppDetailScreenState extends State<AppDetailScreen> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  AppModel? _app;
  List<BuildModel> _builds = [];
  bool _loading = true;
  String? _loadError;
  DateTime? _lastSyncedAt;
  String _selectedStrategy = '';
  String? _gddContent;
  bool _gddLoading = true;
  String? _gddError;
  String? _claudeMdContent;
  bool _claudeMdLoading = true;
  String? _claudeMdError;
  String? _agentsMdContent;
  bool _agentsMdLoading = true;
  String? _agentsMdError;
  bool _agentsMdEnhancing = false;
  String? _artBibleContent;
  bool _artBibleLoading = true;
  String? _artBibleError;
  bool _gddEnhancing = false;
  bool _claudeMdEnhancing = false;
  bool _artBibleEnhancing = false;
  Timer? _enhanceTimer;
  Map<String, dynamic>? _deployStatus;

  // MCP
  List<dynamic> _mcpPresets = [];
  Set<String> _appMcpServers = {};
  bool _mcpLoading = true;

  static const List<String> _aiAgents = [
    '',
    'claude',
    'gemini',
    'codex',
    'local',
  ];
  Map<String, String> get _aiLabels => {
    '': l10n.agentNone,
    'claude': 'Claude',
    'gemini': 'Gemini',
    'codex': 'Codex',
    'local': l10n.agentLocal,
  };

  @override
  void initState() {
    super.initState();
    // Always a pushed route, so building it means it is on screen.
    Usage.screen('app_detail');
    unawaited(Usage.milestone('first_project_opened'));
    _loadData();
  }

  @override
  void dispose() {
    _enhanceTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    // Cache-first: hydrate from local Hive before any network call so the
    // screen never blanks out on cold open. Anything the cache doesn't have
    // (deploy/MCP state, fresh app row, tasks) still waits on the network,
    // but the user sees the docs + builds + app info instantly.
    final cache = CacheService.instance;
    final cachedApp =
        cache.getApps().where((a) => a.id == widget.appId).firstOrNull;
    final cachedBuilds = cache.getBuilds(appId: widget.appId);
    final cachedGdd = cache.getGdd(widget.appId);
    final cachedClaudeMd = cache.getClaudeMd(widget.appId);
    final cachedAgentsMd = cache.getAgentsMd(widget.appId);
    final cachedArtBible = cache.getArtBible(widget.appId);

    setState(() {
      _loadError = null;
      if (cachedApp != null) {
        _app = cachedApp;
        _selectedStrategy = cachedApp.fixStrategy;
      }
      if (cachedBuilds.isNotEmpty) {
        _builds = cachedBuilds;
      }
      if (cachedGdd != null) {
        _gddContent = cachedGdd;
        _gddLoading = false;
      }
      if (cachedClaudeMd != null) {
        _claudeMdContent = cachedClaudeMd;
        _claudeMdLoading = false;
      }
      if (cachedAgentsMd != null) {
        _agentsMdContent = cachedAgentsMd;
        _agentsMdLoading = false;
      }
      if (cachedArtBible != null) {
        _artBibleContent = cachedArtBible;
        _artBibleLoading = false;
      }
      // Only block the whole screen on the spinner when there's literally
      // nothing to show; otherwise let the cached render stand while the
      // network fills in the rest.
      _loading = _app == null;
    });

    final results = await Future.wait([
      ApiService.getApp(widget.appId),
      ApiService.getBuilds(appId: widget.appId),
      ApiService.getGdd(widget.appId),
      ApiService.getDeployStatus(widget.appId),
      ApiService.getMcpPresets(),
      ApiService.getAppMcp(widget.appId),
      ApiService.getClaudeMd(widget.appId),
      ApiService.getArtBible(widget.appId),
      ApiService.getAgentsMd(widget.appId),
    ]);

    final appResult = results[0] as ApiResult<AppModel>;
    final buildsResult = results[1] as ApiResult<List<BuildModel>>;
    final gddResult = results[2] as ApiResult<String>;
    final deployResult = results[3] as ApiResult<Map<String, dynamic>>;
    final presetsResult = results[4] as ApiResult<List<dynamic>>;
    final appMcpResult = results[5] as ApiResult<List<String>>;
    final claudeMdResult = results[6] as ApiResult<String>;
    final artBibleResult = results[7] as ApiResult<String>;
    final agentsMdResult = results[8] as ApiResult<String>;

    if (!mounted) return;

    // Fatal only if the main app request failed AND we had nothing cached
    // to fall back to. With a cached app, a transient network blip should
    // leave the previous render intact.
    if (!appResult.ok && cachedApp == null) {
      setState(() {
        _loadError = appResult.error ?? l10n.failedToLoadApp;
        _loading = false;
      });
      return;
    }

    final freshBuilds = buildsResult.data;
    if (freshBuilds != null) {
      await cache.saveBuilds(freshBuilds.map((b) => b.toJson()).toList());
    }
    if (gddResult.ok) {
      await cache.setGdd(widget.appId, gddResult.data ?? '');
    }
    if (claudeMdResult.ok) {
      await cache.setClaudeMd(widget.appId, claudeMdResult.data ?? '');
    }
    if (agentsMdResult.ok) {
      await cache.setAgentsMd(widget.appId, agentsMdResult.data ?? '');
    }
    if (artBibleResult.ok) {
      await cache.setArtBible(widget.appId, artBibleResult.data ?? '');
    }

    if (!mounted) return;
    setState(() {
      final app = appResult.data ?? cachedApp;
      _app = app;
      if (appResult.ok) {
        _lastSyncedAt = DateTime.now();
        _loadError = null;
      } else {
        // Cached app stays on screen; surface the refresh failure inline.
        _loadError = appResult.error ?? l10n.failedToRefreshApp;
      }
      if (freshBuilds != null) {
        _builds = freshBuilds;
      }
      if (gddResult.ok) {
        _gddContent = gddResult.data;
        _gddError = null;
      } else if (_gddContent == null) {
        _gddError = gddResult.error;
      }
      _gddLoading = false;
      if (claudeMdResult.ok) {
        _claudeMdContent = claudeMdResult.data;
        _claudeMdError = null;
      } else if (_claudeMdContent == null) {
        _claudeMdError = claudeMdResult.error;
      }
      _claudeMdLoading = false;
      if (agentsMdResult.ok) {
        _agentsMdContent = agentsMdResult.data;
        _agentsMdError = null;
      } else if (_agentsMdContent == null) {
        _agentsMdError = agentsMdResult.error;
      }
      _agentsMdLoading = false;
      if (artBibleResult.ok) {
        _artBibleContent = artBibleResult.data;
        _artBibleError = null;
      } else if (_artBibleContent == null) {
        _artBibleError = artBibleResult.error;
      }
      _artBibleLoading = false;
      _loading = false;
      if (app != null) {
        _selectedStrategy = app.fixStrategy;
      }
      _deployStatus = deployResult.data;
      _mcpPresets = presetsResult.data ?? [];
      _appMcpServers = Set<String>.from(appMcpResult.data ?? []);
      _mcpLoading = false;
    });
  }

  Future<void> _saveStrategy(String strategy) async {
    if (_app == null) return;
    final result = await ApiService.updateApp(_app!.id, {
      'fix_strategy': strategy,
    });
    if (mounted) {
      if (result.ok) {
        setState(() => _selectedStrategy = strategy);
        AppToast.of(context).show(l10n.aiAgentUpdated);
      } else {
        AppToast.of(
          context,
        ).show(result.error ?? l10n.failedToUpdateAiAgent, error: true);
      }
    }
  }

  void _showQuickIssueSheet() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    bool submitting = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      // gorev #289: tam ekrana buyuyen sayfa durum cubugunun altina girmesin
      useSafeArea: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final mq = MediaQuery.of(ctx);
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: mq.viewInsets.bottom + mq.padding.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.quickIssue,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleController,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: l10n.issueTitleHint,
                        prefixIcon: Icon(Icons.title),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      maxLines: 3,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: l10n.descriptionHint,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        onPressed:
                            submitting
                                ? null
                                : () async {
                                  final title = titleController.text.trim();
                                  if (title.isEmpty) return;
                                  setSheetState(() => submitting = true);
                                  final result = await ApiService.createAppTask(
                                    appId: widget.appId,
                                    title: title,
                                    description: descController.text.trim(),
                                  );
                                  if (ctx.mounted) {
                                  if (result.ok) {
                                    Navigator.pop(ctx);
                                  } else {
                                    setSheetState(() => submitting = false);
                                  }
                                }
                                  if (mounted) {
                                    if (result.ok) HapticFeedback.lightImpact();
                                    AppToast.of(context).show(
                                      result.ok
                                          ? l10n.issueCreated
                                          : result.error ?? l10n.failed,
                                      error: !result.ok,
                                    );
                                    if (result.ok) _loadData();
                                  }
                                },
                        icon:
                            submitting
                                ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                : const Icon(Icons.send),
                        label: Text(
                          submitting ? l10n.creating : l10n.createIssue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      titleController.dispose();
      descController.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_app?.name ?? l10n.appDetail),
            SyncStatusChip(
              lastSyncedAt: _lastSyncedAt,
              failed: _loadError != null,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showQuickIssueSheet(),
        child: const Icon(Icons.add),
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _app == null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_off,
                      size: 64,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _loadError ?? l10n.failedToLoadApp,
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _loadData,
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.retry),
                    ),
                  ],
                ),
              )
              : RefreshIndicator(
                color: AppColors.accent,
                onRefresh: _loadData,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_loadError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SyncErrorBanner(
                          message: _loadError!,
                          onRetry: _loadData,
                          onDismiss: () => setState(() => _loadError = null),
                        ),
                      ),
                    _buildInfoCard(),
                    const SizedBox(height: 16),
                    if (_app!.appType.toLowerCase() == 'flutter' ||
                        _app!.appType.toLowerCase() == 'godot' ||
                        _app!.appType.toLowerCase() == 'unity' ||
                        _app!.appType.toLowerCase() == 'phaser')
                      AppBuildCard(
                        appId: widget.appId,
                        appType: _app!.appType,
                        initialDeployStatus: _deployStatus,
                        onDataReload: _loadData,
                      ),
                    if (_app!.appType.toLowerCase() == 'python')
                      _buildPythonCard(),
                    if (_app!.appType.toLowerCase() == 'web')
                      _buildWebDeployCard(),
                    const SizedBox(height: 16),
                    _buildAiAgentCard(),
                    const SizedBox(height: 16),
                    McpServersSection(
                      appId: widget.appId,
                      initialEnabled: _appMcpServers,
                      initialPresets: _mcpLoading ? null : _mcpPresets,
                      onChanged: (enabled) {
                        setState(() => _appMcpServers = enabled);
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildInstructionCard(),
                    const SizedBox(height: 16),
                    _buildInstructionCard(agents: true),
                    const SizedBox(height: 16),
                    _buildGddCard(),
                    const SizedBox(height: 16),
                    _buildArtBibleCard(),
                    const SizedBox(height: 16),
                    _buildBuildsSection(),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
    );
  }

  Widget _buildPythonCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.terminal, color: AppColors.accent),
                    SizedBox(width: 8),
                    Text(
                      'Python',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: l10n.directiveHistory,
                      onPressed: _showDirectiveHistory,
                      icon: const Icon(Icons.history),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _triggerServerAction('run'),
                      icon: const Icon(Icons.play_arrow, size: 18),
                      label: Text(l10n.run),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.pythonSectionDesc,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebDeployCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.web, color: AppColors.accent),
                    SizedBox(width: 8),
                    Text(
                      l10n.webDeploy,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: l10n.directiveHistory,
                      onPressed: _showDirectiveHistory,
                      icon: const Icon(Icons.history),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _triggerServerAction('deploy'),
                      icon: const Icon(Icons.cloud_upload, size: 18),
                      label: Text(l10n.deploy),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.webDeploySectionDesc,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }

  bool _detecting = false;

  Future<void> _redetectEngine() async {
    HapticFeedback.selectionClick();
    setState(() => _detecting = true);
    final result = await ApiService.detectEngine(widget.appId);
    if (!mounted) return;
    setState(() => _detecting = false);
    final data = result.data;
    final String message;
    if (!result.ok || data == null) {
      message = result.error ?? l10n.engineDetectionFailed;
    } else if (data['changed'] == true) {
      message = l10n.engineChanged(
        '${data['previous']}',
        '${data['app_type']}',
      );
    } else {
      message = l10n.engineConfirmed('${data['app_type']}');
    }
    AppToast.of(context).show(message, error: !result.ok);
    if (result.ok && data?['changed'] == true) _loadData();
  }

  Future<void> _showDirectiveHistory() async {
    HapticFeedback.selectionClick();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => const _DirectiveHistorySheet(),
    );
  }

  Future<void> _triggerServerAction(String action) async {
    final result = await ApiService.sendDeathpinDirective(action, 'normal');
    if (mounted) {
      AppToast.of(context).show(
        result.ok
            ? l10n.actionTriggered(
              action == 'run' ? l10n.run : l10n.deploy,
            )
            : result.error ?? l10n.failedToTrigger(action),
        error: !result.ok,
      );
    }
  }

  Widget _buildInfoCard() {
    if (_app == null) return const SizedBox.shrink();
    final app = _app!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  AppColors.appTypeIcon(app.appType),
                  color: AppColors.accent,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        app.slug,
                        style: TextStyle(color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _infoChip(
                  l10n.version,
                  l10n.versionWithNumber(app.currentVersion),
                  AppColors.info,
                ),
                Tooltip(
                  message: l10n.tapToRedetectEngine,
                  child: InkWell(
                    onTap: _detecting ? null : _redetectEngine,
                    borderRadius: BorderRadius.circular(8),
                    child: _infoChip(
                      l10n.type,
                      _detecting ? '...' : app.appType,
                      Colors.grey,
                    ),
                  ),
                ),
                _infoChip(
                  l10n.status,
                  appStatusLabel(l10n, app.status),
                  AppColors.statusColor(app.status),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (app.appType.toLowerCase() == 'flutter')
                  _infoChip(
                    l10n.publish,
                    app.publishStatus.isNotEmpty
                        ? appStatusLabel(l10n, app.publishStatus)
                        : l10n.notAvailableShort,
                    app.publishStatus == 'published'
                        ? AppColors.success
                        : Colors.grey,
                  ),
                Builder(
                  builder: (_) {
                    final counts = app.taskStatus;
                    final openCount =
                        (counts['pending'] ?? 0) + (counts['in_progress'] ?? 0);
                    return _infoChip(
                      l10n.issues,
                      l10n.openCountLabel(openCount),
                      openCount > 0 ? AppColors.accent : AppColors.success,
                    );
                  },
                ),
              ],
            ),
            const Divider(height: 24),
            _editableField(
              icon: Icons.inventory_2_outlined,
              label: l10n.packageName,
              value: app.packageName,
              field: 'package_name',
              hint: 'com.example.app',
            ),
            const SizedBox(height: 8),
            _editableField(
              icon: Icons.folder_outlined,
              label: l10n.projectPath,
              value: app.projectPath,
              field: 'project_path',
              hint: 'C:/MyProject',
            ),
            if (app.appType == 'flutter' || app.appleAppId.isNotEmpty) ...[
              const SizedBox(height: 8),
              _editableField(
                icon: Icons.apple,
                label: l10n.appleAppId,
                value: app.appleAppId,
                field: 'apple_app_id',
                hint: '6837796130',
              ),
            ],
            const Divider(height: 24),
            _buildLinksRow(app),
          ],
        ),
      ),
    );
  }

  Widget _buildLinksRow(AppModel app) {
    // Auto-generate Play Store & Console URLs from package_name if not set
    final pkg = app.packageName;
    final playStore =
        app.playStoreUrl.isNotEmpty
            ? app.playStoreUrl
            : (pkg.isNotEmpty
                ? 'https://play.google.com/store/apps/details?id=$pkg'
                : '');
    final console = app.consoleUrl.isNotEmpty ? app.consoleUrl : '';
    final appleId = app.appleAppId;
    final appStore =
        app.appStoreUrl.isNotEmpty
            ? app.appStoreUrl
            : (appleId.isNotEmpty
                ? 'https://apps.apple.com/app/id$appleId'
                : '');
    final testFlight =
        appleId.isNotEmpty
            ? 'https://appstoreconnect.apple.com/apps/$appleId/testflight/ios'
            : '';

    final links = <_LinkInfo>[
      _LinkInfo(
        Icons.code,
        'GitHub',
        app.githubUrl,
        'github_url',
        'https://github.com/user/repo',
      ),
      if (StorePolicy.showPlayStoreLinks) ...[
        _LinkInfo(
          Icons.store,
          'Play Store',
          playStore,
          'play_store_url',
          'https://play.google.com/store/apps/details?id=...',
        ),
        _LinkInfo(
          Icons.admin_panel_settings,
          l10n.console,
          console,
          'console_url',
          'https://play.google.com/console/...',
        ),
      ],
      if (app.appType == 'flutter' || appleId.isNotEmpty) ...[
        _LinkInfo(
          Icons.apple,
          'App Store',
          appStore,
          'app_store_url',
          'https://apps.apple.com/app/id...',
        ),
        _LinkInfo(
          Icons.flight_takeoff,
          'TestFlight',
          testFlight,
          'apple_app_id',
          '6837796130',
        ),
      ],
      _LinkInfo(
        Icons.language,
        l10n.website,
        app.websiteUrl,
        'website_url',
        'https://example.com',
      ),
    ];

    final hasAnyLink = links.any((l) => l.value.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.link, size: 16, color: Colors.grey.shade500),
            const SizedBox(width: 6),
            Flexible(child: Text(
              l10n.links,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade400,
              ),
            )),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              links.map((link) {
                final hasUrl = link.value.isNotEmpty;
                return Material(
                  color:
                      hasUrl
                          ? AppColors.accent.withValues(alpha: 0.15)
                          : AppColors.bgDark,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap:
                        hasUrl
                            ? () => _openUrl(link.value)
                            : () => _showEditFieldSheet(
                              link.label,
                              link.value,
                              link.field,
                              link.hint,
                            ),
                    onLongPress:
                        () => _showEditFieldSheet(
                          link.label,
                          link.value,
                          link.field,
                          link.hint,
                        ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              hasUrl
                                  ? AppColors.accent.withValues(alpha: 0.4)
                                  : Colors.grey.shade700,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            link.icon,
                            size: 16,
                            color:
                                hasUrl
                                    ? AppColors.accent
                                    : Colors.grey.shade600,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              link.label,
                              style: TextStyle(
                                fontSize: 13,
                                color:
                                    hasUrl
                                        ? AppColors.accent
                                        : Colors.grey.shade600,
                              ),
                            ),
                          ),
                          if (!hasUrl) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.add,
                              size: 14,
                              color: Colors.grey.shade600,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
        ),
        if (!hasAnyLink)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.tapToAddLongPressToEdit,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.tapToOpenLongPressToEdit,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ),
      ],
    );
  }

  Future<void> _openUrl(String url) async {
    var uri = Uri.tryParse(url);
    if (uri == null) return;
    if (!uri.hasScheme) {
      uri = Uri.parse('https://$url');
    }
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        AppToast.of(context).show(l10n.couldNotOpenLink, error: true);
      }
    } catch (e) {
      debugPrint('Failed to launch URL: $e');
      if (mounted) {
        AppToast.of(context).show(l10n.couldNotOpenLink, error: true);
      }
    }
  }

  Widget _editableField({
    required IconData icon,
    required String label,
    required String value,
    required String field,
    String hint = '',
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _showEditFieldSheet(label, value, field, hint),
      onLongPress:
          value.isNotEmpty
              ? () {
                Clipboard.setData(ClipboardData(text: value));
                AppToast.of(context).show(l10n.copiedToClipboardNamed(label));
                HapticFeedback.lightImpact();
              }
              : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 18, color: Colors.grey.shade500),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                ),
                child: Text(
                  '$label: ',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                ),
              ),
              Expanded(
                child: Text(
                  value.isNotEmpty ? value : l10n.notSet,
                  style: TextStyle(
                    fontSize: 13,
                    color:
                        value.isNotEmpty
                            ? Colors.grey.shade200
                            : Colors.grey.shade600,
                    fontStyle:
                        value.isEmpty ? FontStyle.italic : FontStyle.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.edit, size: 14, color: Colors.grey.shade600),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditFieldSheet(
    String label,
    String currentValue,
    String field,
    String hint,
  ) {
    final controller = TextEditingController(text: currentValue);
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final mq = MediaQuery.of(ctx);
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: mq.viewInsets.bottom + mq.padding.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.editNamed(label),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: InputDecoration(hintText: hint),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed:
                          saving
                              ? null
                              : () async {
                                final newValue = controller.text.trim();
                                if (newValue == currentValue) {
                                  Navigator.pop(ctx);
                                  return;
                                }
                                setSheetState(() => saving = true);
                                final result = await ApiService.updateApp(
                                  widget.appId,
                                  {field: newValue},
                                );
                                if (ctx.mounted) {
                                  if (result.ok) {
                                    Navigator.pop(ctx);
                                  } else {
                                    setSheetState(() => saving = false);
                                  }
                                }
                                if (mounted) {
                                  if (result.ok) _loadData();
                                  AppToast.of(context).show(
                                    result.ok
                                        ? l10n.updatedNamed(label)
                                        : result.error ?? l10n.failedToUpdate,
                                    error: !result.ok,
                                  );
                                }
                              },
                      child: Text(
                        saving ? l10n.saving : AppLocalizations.of(ctx)!.save,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() => controller.dispose());
  }

  Widget _infoChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiAgentCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.smart_toy, color: AppColors.accent),
                const SizedBox(width: 8),
                Flexible(child: Text(
                  l10n.aiAgent,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                )),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments:
                  _aiAgents.map((agent) {
                    return ButtonSegment<String>(
                      value: agent,
                      label: Text(
                        _aiLabels[agent] ?? agent,
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: const TextStyle(fontSize: 12),
                      ),
                    );
                  }).toList(),
              selected: {_selectedStrategy},
              onSelectionChanged: (set) => _saveStrategy(set.first),
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                ),
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return AppColors.accent.withValues(alpha: 0.3);
                  }
                  return AppColors.bgDark;
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _retryClaudeMd() async {
    setState(() {
      _claudeMdLoading = true;
      _claudeMdError = null;
    });
    final result = await ApiService.getClaudeMd(widget.appId);
    if (result.ok) {
      await CacheService.instance.setClaudeMd(widget.appId, result.data ?? '');
    }
    if (mounted) {
      setState(() {
        _claudeMdLoading = false;
        if (result.ok) {
          _claudeMdContent = result.data;
          _claudeMdError = null;
        } else {
          _claudeMdError = result.error;
        }
      });
    }
  }

  Future<void> _retryAgentsMd() async {
    setState(() {
      _agentsMdLoading = true;
      _agentsMdError = null;
    });
    final result = await ApiService.getAgentsMd(widget.appId);
    if (result.ok) {
      await CacheService.instance.setAgentsMd(widget.appId, result.data ?? '');
    }
    if (mounted) {
      setState(() {
        _agentsMdLoading = false;
        if (result.ok) {
          _agentsMdContent = result.data;
          _agentsMdError = null;
        } else {
          _agentsMdError = result.error;
        }
      });
    }
  }

  Future<void> _retryGdd() async {
    setState(() {
      _gddLoading = true;
      _gddError = null;
    });
    final result = await ApiService.getGdd(widget.appId);
    if (result.ok) {
      await CacheService.instance.setGdd(widget.appId, result.data ?? '');
    }
    if (mounted) {
      setState(() {
        _gddLoading = false;
        if (result.ok) {
          _gddContent = result.data;
          _gddError = null;
        } else {
          _gddError = result.error;
        }
      });
    }
  }

  Future<void> _retryArtBible() async {
    setState(() {
      _artBibleLoading = true;
      _artBibleError = null;
    });
    final result = await ApiService.getArtBible(widget.appId);
    if (result.ok) {
      await CacheService.instance.setArtBible(widget.appId, result.data ?? '');
    }
    if (mounted) {
      setState(() {
        _artBibleLoading = false;
        if (result.ok) {
          _artBibleContent = result.data;
          _artBibleError = null;
        } else {
          _artBibleError = result.error;
        }
      });
    }
  }

  Widget _buildInstructionCard({bool agents = false}) {
    final filename = agents ? 'AGENTS.md' : 'CLAUDE.md';
    final content = agents ? _agentsMdContent : _claudeMdContent;
    final error = agents ? _agentsMdError : _claudeMdError;
    final loading = agents ? _agentsMdLoading : _claudeMdLoading;
    final enhancing = agents ? _agentsMdEnhancing : _claudeMdEnhancing;
    final hasContent = content != null && content.trim().isNotEmpty;
    final hasError = error != null;
    return Card(
      key: ValueKey(filename),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.terminal, color: AppColors.info),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    filename,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                if (enhancing)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                if (!hasError && hasContent && !enhancing)
                  IconButton(
                    tooltip: l10n.enhance,
                    onPressed:
                        () => _fireAndForgetEnhance(
                          type: agents ? 'agents-md' : 'claude-md',
                        ),
                    icon: const Icon(Icons.auto_awesome, size: 20),
                  ),
                if (!hasError)
                  IconButton(
                    tooltip: hasContent ? l10n.edit : l10n.add,
                    onPressed:
                        loading || enhancing
                            ? null
                            : () => _showInstructionSheet(agents: agents),
                    icon: Icon(hasContent ? Icons.edit : Icons.add, size: 20),
                  ),
                if (hasError)
                  IconButton(
                    tooltip: l10n.retry,
                    onPressed: agents ? _retryAgentsMd : _retryClaudeMd,
                    icon: const Icon(Icons.refresh, size: 20),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (loading)
              const Center(child: CircularProgressIndicator())
            else if (hasError)
              Text(
                l10n.failedToLoadWithError(error),
                style: TextStyle(fontSize: 13, color: AppColors.error),
              )
            else if (hasContent)
              Text(
                content.trim(),
                maxLines: 8,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade300),
              )
            else
              Text(
                agents ? l10n.noAgentsMdYet : l10n.noClaudeMdYet,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
          ],
        ),
      ),
    );
  }

  void _showInstructionSheet({bool agents = false}) {
    final content = agents ? _agentsMdContent : _claudeMdContent;
    final controller = TextEditingController(text: content ?? '');
    bool saving = false;
    ModalRoute<dynamic>? sheetRoute;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // gorev #289: tam ekrana buyuyen sayfa durum cubugunun altina girmesin
      useSafeArea: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        sheetRoute = ModalRoute.of(ctx);
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final mq = MediaQuery.of(ctx);
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: mq.viewInsets.bottom + mq.padding.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    agents
                        ? l10n.agentsMdTitle(_app?.name ?? l10n.appFallback)
                        : l10n.claudeMdTitle(_app?.name ?? l10n.appFallback),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.claudeMdSubtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    maxLines: 10,
                    decoration: InputDecoration(
                      hintText: l10n.claudeMdHint,
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed:
                          saving
                              ? null
                              : () async {
                                final text = controller.text.trim();
                                if (text.isEmpty) {
                                  AppToast.of(ctx).show(
                                    agents
                                        ? l10n.cannotSaveEmptyAgentsMd
                                        : l10n.cannotSaveEmptyClaudeMd,
                                    error: true,
                                  );
                                  return;
                                }
                                setSheetState(() => saving = true);
                                final savedText = controller.text;
                                final result =
                                    agents
                                        ? await ApiService.updateAgentsMd(
                                          widget.appId,
                                          savedText,
                                        )
                                        : await ApiService.updateClaudeMd(
                                          widget.appId,
                                          savedText,
                                        );
                                if (result.ok) {
                                  if (agents) {
                                    await CacheService.instance.setAgentsMd(
                                      widget.appId,
                                      savedText,
                                    );
                                  } else {
                                    await CacheService.instance.setClaudeMd(
                                      widget.appId,
                                      savedText,
                                    );
                                  }
                                }
                                if (ctx.mounted) {
                                  if (result.ok) {
                                    Navigator.pop(ctx);
                                  } else {
                                    setSheetState(() => saving = false);
                                  }
                                }
                                if (mounted) {
                                  AppToast.of(context).show(
                                    result.ok
                                        ? (agents
                                            ? l10n.agentsMdSaved
                                            : l10n.claudeMdSaved)
                                        : result.error ?? l10n.failed,
                                    error: !result.ok,
                                  );
                                  if (result.ok) {
                                    setState(() {
                                      if (agents) {
                                        _agentsMdContent = savedText;
                                      } else {
                                        _claudeMdContent = savedText;
                                      }
                                    });
                                  }
                                }
                              },
                      icon:
                          saving
                              ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : const Icon(Icons.save),
                      label: Text(saving ? l10n.saving : l10n.save),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() async {
      // The pop result arrives before the closing animation removes TextField.
      await sheetRoute?.completed;
      controller.dispose();
    });
  }

  Widget _buildGddCard() {
    final hasContent = _gddContent != null && _gddContent!.trim().isNotEmpty;
    final hasError = _gddError != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description_outlined, color: AppColors.info),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.designDocument,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                if (_gddEnhancing)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                if (!hasError && hasContent && !_gddEnhancing)
                  IconButton(
                    tooltip: l10n.enhance,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _fireAndForgetEnhance(type: 'gdd'),
                    icon: const Icon(Icons.auto_awesome, size: 20),
                  ),
                if (!hasError)
                  IconButton(
                    tooltip: hasContent ? l10n.edit : l10n.add,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _showGddSheet(),
                    icon: Icon(hasContent ? Icons.edit : Icons.add, size: 20),
                  ),
                if (hasError)
                  IconButton(
                    tooltip: l10n.retry,
                    visualDensity: VisualDensity.compact,
                    onPressed: _retryGdd,
                    icon: const Icon(Icons.refresh, size: 20),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (_gddLoading)
              const Center(child: CircularProgressIndicator())
            else if (hasError)
              Text(
                l10n.failedToLoadWithError('$_gddError'),
                style: TextStyle(fontSize: 13, color: AppColors.error),
              )
            else if (hasContent)
              Text(
                _gddContent!.trim(),
                maxLines: 8,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade300),
              )
            else
              Text(
                l10n.noDesignDocYet,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
          ],
        ),
      ),
    );
  }

  void _showGddSheet() {
    final gddController = TextEditingController(
      text: _gddContent?.trim() ?? '',
    );
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // gorev #289: tam ekrana buyuyen sayfa durum cubugunun altina girmesin
      useSafeArea: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final mq = MediaQuery.of(ctx);
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: mq.viewInsets.bottom + mq.padding.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.designDocTitle(_app?.name ?? l10n.appFallback),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.designDocSubtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: gddController,
                    maxLines: 10,
                    decoration: InputDecoration(
                      hintText: l10n.designDocHint,
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed:
                          saving
                              ? null
                              : () async {
                                final text = gddController.text.trim();
                                if (text.isEmpty) {
                                  AppToast.of(ctx).show(
                                    l10n.cannotSaveEmptyDesignDoc,
                                    error: true,
                                  );
                                  return;
                                }
                                setSheetState(() => saving = true);
                                final result = await ApiService.updateGdd(
                                  widget.appId,
                                  gddController.text,
                                );
                                if (result.ok) {
                                  await CacheService.instance.setGdd(
                                    widget.appId,
                                    gddController.text,
                                  );
                                }
                                if (ctx.mounted) {
                                  if (result.ok) {
                                    Navigator.pop(ctx);
                                  } else {
                                    setSheetState(() => saving = false);
                                  }
                                }
                                if (mounted) {
                                  AppToast.of(context).show(
                                    result.ok
                                        ? l10n.designDocSaved
                                        : result.error ?? l10n.failed,
                                    error: !result.ok,
                                  );
                                  if (result.ok) {
                                    setState(
                                      () => _gddContent = gddController.text,
                                    );
                                  }
                                }
                              },
                      icon:
                          saving
                              ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : const Icon(Icons.save),
                      label: Text(saving ? l10n.saving : l10n.save),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() => gddController.dispose());
  }

  Widget _buildArtBibleCard() {
    final hasContent =
        _artBibleContent != null && _artBibleContent!.trim().isNotEmpty;
    final hasError = _artBibleError != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_stories, color: AppColors.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.artBible,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                if (_artBibleEnhancing)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                if (!hasError && hasContent && !_artBibleEnhancing)
                  IconButton(
                    tooltip: l10n.enhance,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _fireAndForgetEnhance(type: 'art-bible'),
                    icon: const Icon(Icons.auto_awesome, size: 20),
                  ),
                if (!hasError)
                  IconButton(
                    tooltip: hasContent ? l10n.edit : l10n.add,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _showArtBibleSheet(),
                    icon: Icon(hasContent ? Icons.edit : Icons.add, size: 20),
                  ),
                if (hasError)
                  IconButton(
                    tooltip: l10n.retry,
                    visualDensity: VisualDensity.compact,
                    onPressed: _retryArtBible,
                    icon: const Icon(Icons.refresh, size: 20),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (_artBibleLoading)
              const Center(child: CircularProgressIndicator())
            else if (hasError)
              Text(
                l10n.failedToLoadWithError('$_artBibleError'),
                style: TextStyle(fontSize: 13, color: AppColors.error),
              )
            else if (hasContent)
              Text(
                _artBibleContent!.trim(),
                maxLines: 8,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade300),
              )
            else
              Text(
                l10n.noArtBibleYet,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
          ],
        ),
      ),
    );
  }

  void _showArtBibleSheet() {
    final controller = TextEditingController(
      text: _artBibleContent?.trim() ?? '',
    );
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // gorev #289: tam ekrana buyuyen sayfa durum cubugunun altina girmesin
      useSafeArea: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final mq = MediaQuery.of(ctx);
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: mq.viewInsets.bottom + mq.padding.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.artBibleTitle(_app?.name ?? l10n.appFallback),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.artBibleSubtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    maxLines: 10,
                    decoration: InputDecoration(
                      hintText: l10n.artBibleHint,
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed:
                          saving
                              ? null
                              : () async {
                                final text = controller.text.trim();
                                if (text.isEmpty) {
                                  AppToast.of(ctx).show(
                                    l10n.cannotSaveEmptyArtBible,
                                    error: true,
                                  );
                                  return;
                                }
                                setSheetState(() => saving = true);
                                final result = await ApiService.updateArtBible(
                                  widget.appId,
                                  controller.text,
                                );
                                if (result.ok) {
                                  await CacheService.instance.setArtBible(
                                    widget.appId,
                                    controller.text,
                                  );
                                }
                                if (ctx.mounted) {
                                  if (result.ok) {
                                    Navigator.pop(ctx);
                                  } else {
                                    setSheetState(() => saving = false);
                                  }
                                }
                                if (mounted) {
                                  AppToast.of(context).show(
                                    result.ok
                                        ? l10n.artBibleSaved
                                        : result.error ?? l10n.failed,
                                    error: !result.ok,
                                  );
                                  if (result.ok) {
                                    setState(
                                      () => _artBibleContent = controller.text,
                                    );
                                  }
                                }
                              },
                      icon:
                          saving
                              ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : const Icon(Icons.save),
                      label: Text(saving ? l10n.saving : l10n.save),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() => controller.dispose());
  }

  /// Fire-and-forget enhance for GDD, CLAUDE.md, AGENTS.md, and Art Bible.
  /// Triggers background enhance on server, polls for completion.
  void _fireAndForgetEnhance({required String type}) async {
    String? content;
    String label;
    switch (type) {
      case 'gdd':
        content = _gddContent;
        label = l10n.designDocShort;
        break;
      case 'agents-md':
        content = _agentsMdContent;
        label = 'AGENTS.md';
        break;
      case 'claude-md':
        content = _claudeMdContent;
        label = 'CLAUDE.md';
        break;
      case 'art-bible':
        content = _artBibleContent;
        label = l10n.artBibleShort;
        break;
      default:
        return;
    }

    if (content == null || content.trim().isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (d) => AlertDialog(
            icon: const Icon(Icons.auto_awesome, color: Colors.amber),
            title: Text(l10n.enhanceConfirmTitle(label)),
            content: Text(l10n.enhanceConfirmBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: Text(AppLocalizations.of(d)!.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(d, true),
                child: Text(l10n.enhance),
              ),
            ],
          ),
    );
    if (confirm != true || !mounted) return;

    setState(() {
      switch (type) {
        case 'gdd':
          _gddEnhancing = true;
          break;
        case 'agents-md':
          _agentsMdEnhancing = true;
          break;
        case 'claude-md':
          _claudeMdEnhancing = true;
          break;
        case 'art-bible':
          _artBibleEnhancing = true;
          break;
      }
    });

    AppToast.of(context).show(l10n.enhanceStarted(label));

    final Future<ApiResult<bool>> future;
    switch (type) {
      case 'gdd':
        future = ApiService.enhanceGdd(widget.appId, content);
        break;
      case 'agents-md':
        future = ApiService.enhanceAgentsMd(widget.appId, content);
        break;
      case 'claude-md':
        future = ApiService.enhanceClaudeMd(widget.appId, content);
        break;
      case 'art-bible':
        future = ApiService.enhanceArtBible(widget.appId, content);
        break;
      default:
        return;
    }

    future
        .then((result) {
          if (!mounted) return;
          if (!result.ok) {
            setState(() {
              _clearEnhancingFlag(type);
            });
            AppToast.of(
              context,
            ).show(l10n.failedToStartWithError('${result.error}'), error: true);
            return;
          }
          _pollEnhanceStatus(type, label);
        })
        .catchError((e) {
          if (!mounted) return;
          setState(() {
            _clearEnhancingFlag(type);
          });
          AppToast.of(context).show(l10n.enhanceError(label, e), error: true);
        });
  }

  void _clearEnhancingFlag(String type) {
    switch (type) {
      case 'gdd':
        _gddEnhancing = false;
        break;
      case 'agents-md':
        _agentsMdEnhancing = false;
        break;
      case 'claude-md':
        _claudeMdEnhancing = false;
        break;
      case 'art-bible':
        _artBibleEnhancing = false;
        break;
    }
  }

  void _pollEnhanceStatus(String type, String label) {
    _enhanceTimer?.cancel();
    var failures = 0;
    var asking = false;
    _enhanceTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (asking) return;
      asking = true;
      if (!mounted) {
        timer.cancel();
        return;
      }
      final result = await ApiService.getEnhanceStatus(widget.appId);
      asking = false;
      if (!mounted || !timer.isActive) {
        timer.cancel();
        return;
      }
      if (!result.ok) {
        // A minute without an answer: stop waiting instead of spinning on.
        if (++failures < 6) return;
        timer.cancel();
        setState(() => _clearEnhancingFlag(type));
        AppToast.of(
          context,
        ).show(result.error ?? l10n.enhancementFailed, error: true);
        return;
      }
      failures = 0;
      final status = result.data!['status'] as String? ?? 'idle';
      if (status == 'running') return;
      timer.cancel();
      if (status == 'done') {
        final ApiResult<String> refreshed;
        switch (type) {
          case 'gdd':
            refreshed = await ApiService.getGdd(widget.appId);
            if (refreshed.ok) {
              await CacheService.instance.setGdd(
                widget.appId,
                refreshed.data ?? '',
              );
            }
            break;
          case 'agents-md':
            refreshed = await ApiService.getAgentsMd(widget.appId);
            if (refreshed.ok) {
              await CacheService.instance.setAgentsMd(
                widget.appId,
                refreshed.data ?? '',
              );
            }
            break;
          case 'claude-md':
            refreshed = await ApiService.getClaudeMd(widget.appId);
            if (refreshed.ok) {
              await CacheService.instance.setClaudeMd(
                widget.appId,
                refreshed.data ?? '',
              );
            }
            break;
          case 'art-bible':
            refreshed = await ApiService.getArtBible(widget.appId);
            if (refreshed.ok) {
              await CacheService.instance.setArtBible(
                widget.appId,
                refreshed.data ?? '',
              );
            }
            break;
          default:
            return;
        }
        if (!mounted) return;
        setState(() {
          _clearEnhancingFlag(type);
          if (refreshed.ok) {
            switch (type) {
              case 'gdd':
                _gddContent = refreshed.data;
                break;
              case 'agents-md':
                _agentsMdContent = refreshed.data;
                break;
              case 'claude-md':
                _claudeMdContent = refreshed.data;
                break;
              case 'art-bible':
                _artBibleContent = refreshed.data;
                break;
            }
          }
        });
        AppToast.of(context).show(
          refreshed.ok
              ? l10n.enhanceSucceeded(label)
              : l10n.failedToLoadWithError('${refreshed.error}'),
          error: !refreshed.ok,
        );
      } else {
        final error =
            result.data?['error'] as String? ?? l10n.enhancementFailed;
        if (!mounted) return;
        setState(() {
          _clearEnhancingFlag(type);
        });
        AppToast.of(context).show(error, error: true);
      }
    });
  }

  Widget _buildBuildsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.recentBuilds,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (_builds.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.build_circle_outlined,
                      size: 32,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.noBuildsYet,
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.startBuildFromCardAbove,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ..._builds
              .take(5)
              .map(
                (build) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      build.status == 'success'
                          ? Icons.check_circle
                          : build.status == 'failed'
                          ? Icons.error
                          : Icons.hourglass_top,
                      color:
                          build.status == 'success'
                              ? AppColors.success
                              : build.status == 'failed'
                              ? AppColors.error
                              : AppColors.warning,
                    ),
                    title: Text(
                      l10n.buildListTitle(build.version, build.buildType),
                    ),
                    subtitle: Text(
                      build.startedBy.isEmpty
                          ? build.startedAt
                          : '${build.startedAt}\n${l10n.buildStartedBy(build.startedBy)}',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
      ],
    );
  }
}

class _LinkInfo {
  final IconData icon;
  final String label;
  final String value;
  final String field;
  final String hint;

  _LinkInfo(this.icon, this.label, this.value, this.field, this.hint);
}

/// Read-back of the directives the app has sent to the server
/// (`GET /api/deathpin/directives`), newest first.
class _DirectiveHistorySheet extends StatefulWidget {
  const _DirectiveHistorySheet();

  @override
  State<_DirectiveHistorySheet> createState() => _DirectiveHistorySheetState();
}

class _DirectiveHistorySheetState extends State<_DirectiveHistorySheet> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  static const int _maxShown = 50;
  static const int _timestampLength = 19; // "YYYY-MM-DD HH:MM:SS"
  late Future<ApiResult<List<dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.getDeathpinDirectives();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.directiveHistory,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: FutureBuilder<ApiResult<List<dynamic>>>(
                future: _future,
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final result = snap.data!;
                  if (!result.ok) {
                    return Center(
                      child: Text(
                        result.error ?? l10n.couldNotLoadDirectives,
                        style: TextStyle(color: AppColors.error),
                      ),
                    );
                  }
                  final items =
                      (result.data ?? const [])
                          .whereType<Map>()
                          .toList()
                          .reversed
                          .take(_maxShown)
                          .toList();
                  if (items.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.noDirectivesYet,
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: items.length,
                    separatorBuilder:
                        (_, _) =>
                            Divider(height: 1, color: Colors.grey.shade800),
                    itemBuilder: (context, i) {
                      final d = items[i];
                      final read = d['read'] == true;
                      final target = (d['target_app'] ?? '').toString();
                      var when = (d['created_at'] ?? '')
                          .toString()
                          .replaceFirst('T', ' ');
                      if (when.length > _timestampLength)
                        when = when.substring(0, _timestampLength);
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          read ? Icons.done_all : Icons.schedule,
                          size: 20,
                          color:
                              read ? AppColors.success : Colors.grey.shade500,
                        ),
                        title: Text((d['message'] ?? '').toString()),
                        subtitle: Text(
                          [
                            if (when.isNotEmpty) when,
                            (d['priority'] ?? 'normal').toString(),
                            if (target.isNotEmpty) target,
                          ].join(' / '),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
