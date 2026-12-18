import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config.dart';
import '../models/app_model.dart';
import '../services/api_service.dart';
import '../services/app_state.dart';
import '../services/installed_apps_service.dart';
import '../theme.dart';
import '../widgets/sync_status_chip.dart';
import '../widgets/cached_app_icon.dart';
import '../widgets/store_status_view.dart';
import '../widgets/dashboard/brainstorm_sheet.dart';
import '../widgets/dashboard/create_app_sheet.dart';
import 'app_detail_screen.dart';
import '../l10n/app_localizations.dart';
import '../utils/l10n_labels.dart';
import '../services/mode_service.dart';
import '../services/user_session.dart';
import '../widgets/app_toast.dart';
import '../utils/store_policy.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  Map<String, String?> _installedVersions = {};
  Timer? _pollTimer;
  bool _appInForeground = true;
  static const _myTabIndex = 0;
  static const _completedAppsKey = 'completed_app_ids';
  static const _postponedAppsKey = 'postponed_app_ids';
  static const _completedExpandedKey = 'dashboard_completed_expanded';
  static const _postponedExpandedKey = 'dashboard_postponed_expanded';

  /// App ids whose card shows the store details (remembered on this phone).
  Set<int> _storeExpandedIds = {};
  DateTime? _lastSyncedAt;
  bool _syncFailed = false;

  /// Bumped when only the "Synced ..." label changes, so a poll redraws the
  /// chip instead of the whole dashboard.
  final ValueNotifier<int> _chipTick = ValueNotifier<int>(0);
  DateTime? _installedCheckedAt;

  Set<int> _completedAppIds = {};
  Set<int> _postponedAppIds = {};
  bool _completedExpanded = false;
  bool _postponedExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadCompletedApps();
    _loadPostponedApps();
    _loadStoreExpanded();
    // main.dart already kicks off loadApps() via the provider factory.
    // That means cached apps have typically already painted by the time we get here.
    // We only need to: (1) trigger the device-local installed-version scan, and
    // (2) await any in-flight sync to update the "synced Xm ago" label.
    Future.microtask(() async {
      if (!mounted) return;
      final state = context.read<AppState>();
      _loadInstalledVersions();
      await state.loadApps();
      if (!mounted) return;
      setState(() {
        _syncFailed = state.error != null;
        if (!_syncFailed) _lastSyncedAt = DateTime.now();
      });
    });
    _startPolling();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _chipTick.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appInForeground = state == AppLifecycleState.resumed;
    // Back from installing a build: re-check installed versions next poll.
    if (_appInForeground) _installedCheckedAt = null;
  }

  Future<void> _loadCompletedApps() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_completedAppsKey) ?? [];
    final expanded = prefs.getBool(_completedExpandedKey) ?? false;
    if (mounted) {
      setState(() {
        _completedAppIds =
            ids.map((e) => int.tryParse(e) ?? 0).where((e) => e > 0).toSet();
        _completedExpanded = expanded;
      });
    }
  }

  Future<void> _saveCompletedApps() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _completedAppsKey,
      _completedAppIds.map((e) => e.toString()).toList(),
    );
  }

  Future<void> _toggleAppCompleted(int appId) async {
    setState(() {
      if (_completedAppIds.contains(appId)) {
        _completedAppIds.remove(appId);
      } else {
        _completedAppIds.add(appId);
        _postponedAppIds.remove(appId);
      }
    });
    await _saveCompletedApps();
    await _savePostponedApps();
  }

  Future<void> _loadStoreExpanded() async {
    final ids = await StoreCardMemory.load();
    if (mounted) setState(() => _storeExpandedIds = ids);
  }

  Future<void> _toggleStoreExpanded(int appId) async {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_storeExpandedIds.remove(appId)) _storeExpandedIds.add(appId);
    });
    await StoreCardMemory.save(_storeExpandedIds);
  }

  /// Pull-to-refresh also asks the server to re-read Google Play / App Store
  /// (it skips apps it checked minutes ago); the answers arrive with the
  /// next syncs.
  Future<void> _pullRefresh() async {
    await ApiService.refreshAllStoreStatus();
    await _refresh();
  }

  Future<void> _loadPostponedApps() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_postponedAppsKey) ?? [];
    final expanded = prefs.getBool(_postponedExpandedKey) ?? false;
    if (mounted) {
      setState(() {
        _postponedAppIds =
            ids.map((e) => int.tryParse(e) ?? 0).where((e) => e > 0).toSet();
        _postponedExpanded = expanded;
      });
    }
  }

  Future<void> _savePostponedApps() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _postponedAppsKey,
      _postponedAppIds.map((e) => e.toString()).toList(),
    );
  }

  Future<void> _toggleAppPostponed(int appId) async {
    setState(() {
      if (_postponedAppIds.contains(appId)) {
        _postponedAppIds.remove(appId);
      } else {
        _postponedAppIds.add(appId);
        _completedAppIds.remove(appId);
      }
    });
    await _savePostponedApps();
    await _saveCompletedApps();
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_appInForeground) return;
      if (context.read<AppState>().activeTabIndex != _myTabIndex) return;
      _refresh();
    });
  }

  Future<void> _refresh({bool force = false}) async {
    final state = context.read<AppState>();
    await state.loadApps(force: force);
    await _loadInstalledVersions(force: force);
    if (mounted) {
      final hasError = state.error != null;
      if (hasError != _syncFailed) {
        setState(() {
          _syncFailed = hasError;
          if (!hasError) _lastSyncedAt = DateTime.now();
        });
      } else {
        if (!hasError) _lastSyncedAt = DateTime.now();
        _chipTick.value++;
      }
      if (force && !hasError) {
        AppToast.of(context).show(l10n.refreshedFromServer);
      } else if (force) {
        final retry = await showDialog<bool>(
          context: context,
          builder:
              (dialogContext) => AlertDialog(
                content: Text(l10n.forceRefreshFailed('${state.error}')),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: Text(
                      MaterialLocalizations.of(dialogContext).closeButtonLabel,
                    ),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
        );
        if (retry == true && mounted) await _refresh(force: true);
      }
    }
  }

  Future<void> _forceRefresh() async {
    HapticFeedback.mediumImpact();
    await _refresh(force: true);
  }

  Future<void> _scanProjects() async {
    HapticFeedback.lightImpact();
    try {
      final resp = await http
          .post(
            Uri.parse('${ApiService.baseUrl}/api/apps/scan'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 30));
      if (!mounted) return;
      if (resp.statusCode != 200) {
        AppToast.of(
          context,
        ).show(l10n.scanFailedStatus(resp.statusCode), error: true);
        return;
      }
      final data = jsonDecode(resp.body);
      final imported = data['imported'] ?? 0;
      final found = data['found'] ?? 0;
      final skipped = data['skipped'] ?? 0;
      AppToast.of(context).show(l10n.scanResult(found, imported, skipped));
      if (imported > 0) await _refresh();
    } catch (e) {
      if (mounted) {
        AppToast.of(context).show(l10n.scanError(e), error: true);
      }
    }
  }

  void _showCreateAppSheet() =>
      CreateAppSheet.show(context, onCreated: _refresh);

  void _showBrainstormSheet() =>
      BrainstormSheet.show(context, onCreated: _refresh);

  /// Asks the phone which of our apps are installed (one platform call for
  /// every package). Once a minute, on resume and on a pull-to-refresh is
  /// plenty; running it on every 5 s poll was part of the stutter.
  Future<void> _loadInstalledVersions({bool force = false}) async {
    final now = DateTime.now();
    if (!force &&
        _installedCheckedAt != null &&
        now.difference(_installedCheckedAt!) < const Duration(seconds: 60)) {
      return;
    }
    final apps = context.read<AppState>().apps;
    final packageNames =
        apps.map((a) => a.packageName).where((p) => p.isNotEmpty).toList();
    if (packageNames.isEmpty) return;
    _installedCheckedAt = now;
    final versions = await InstalledAppsService.getInstalledVersions(
      packageNames,
    );
    if (mounted && !mapEquals(versions, _installedVersions)) {
      setState(() => _installedVersions = versions);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.dashboard),
            ValueListenableBuilder<int>(
              valueListenable: _chipTick,
              builder: (_, __, ___) => SyncStatusChip(
                lastSyncedAt: _lastSyncedAt,
                failed: _syncFailed,
              ),
            ),
          ],
        ),
        actions: [
          // Delivery mode and the project scan are server-wide tools:
          // hidden for member keys (the server refuses them too).
          // #363: Delivery Mod - sunum kurallari (strike kill switch)
          AdminOnly(
            child: IconButton(
              icon: const Icon(Icons.local_shipping_outlined),
              tooltip: l10n.deliveryModeTooltip,
              onPressed: () => ModeService.setMode(ModeService.delivery),
            ),
          ),
          AdminOnly(
            child: IconButton(
              icon: const Icon(Icons.radar),
              tooltip: l10n.scanForProjects,
              onPressed: _scanProjects,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.cloud_sync),
            tooltip: l10n.forceRefreshTooltip,
            onPressed: _forceRefresh,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: () {
              HapticFeedback.lightImpact();
              _refresh();
            },
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Brainstorm makes a project under the server's own projects root:
          // an admin tool (a member creates apps with the + button).
          AdminOnly(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _AnimatedFab(
                  heroTag: 'brainstorm',
                  small: true,
                  backgroundColor: Colors.amber.shade700,
                  onPressed: _showBrainstormSheet,
                  child: const Icon(Icons.lightbulb, size: 20),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          _AnimatedFab(
            heroTag: 'create',
            onPressed: _showCreateAppSheet,
            child: const Icon(Icons.add),
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          if (state.loading && state.apps.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null && state.apps.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off, size: 64, color: Colors.red.shade400),
                  const SizedBox(height: 16),
                  Text(
                    l10n.cannotReachServer,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      state.error!,
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          final activeApps =
              state.apps
                  .where(
                    (a) =>
                        !_completedAppIds.contains(a.id) &&
                        !_postponedAppIds.contains(a.id),
                  )
                  .toList();
          final completedApps =
              state.apps.where((a) => _completedAppIds.contains(a.id)).toList();
          final postponedApps =
              state.apps
                  .where(
                    (a) =>
                        _postponedAppIds.contains(a.id) &&
                        !_completedAppIds.contains(a.id),
                  )
                  .toList();

          final showCreateEmpty = state.apps.isEmpty;
          final showAllCategorized =
              !showCreateEmpty &&
              activeApps.isEmpty &&
              (completedApps.isNotEmpty || postponedApps.isNotEmpty);

          return RefreshIndicator(
            color: AppColors.accent,
            onRefresh: _pullRefresh,
            child:
                showCreateEmpty
                    ? ListView(
                      children: [
                        const SizedBox(height: 120),
                        Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.rocket_launch,
                                size: 64,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.noAppsYet,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.createFirstApp,
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 24),
                              FilledButton.icon(
                                onPressed: () => _showCreateAppSheet(),
                                icon: const Icon(Icons.add),
                                label: Text(l10n.createApp),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                    : ListView(
                      // Extra bottom padding clears the stacked FABs
                      // (lightbulb + plus = ~56+16+56) plus a small
                      // breathing margin so the last app card never
                      // sits behind them.
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 160),
                      children: [
                        _TaskSummaryCard(
                          apps: state.apps,
                          totalBuilds: state.totalBuilds,
                        ),
                        if (showAllCategorized)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    size: 48,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    l10n.allAppsCompletedOrPostponed,
                                    style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.expandFoldersOrCreate,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ...activeApps.map(
                          (app) => AppCard(
                            app: app,
                            taskStatus: app.taskStatus,
                            installedVersion:
                                app.packageName.isNotEmpty
                                    ? _installedVersions[app.packageName]
                                    : null,
                            hasPackageName: app.packageName.isNotEmpty,
                            appStatus: AppCardStatus.active,
                            storeExpanded: _storeExpandedIds.contains(app.id),
                            onToggleStore: () => _toggleStoreExpanded(app.id),
                            onStoreChanged: _refresh,
                            onToggleCompleted:
                                () => _toggleAppCompleted(app.id),
                            onTogglePostponed:
                                () => _toggleAppPostponed(app.id),
                            onIconTap:
                                () => context
                                    .read<AppState>()
                                    .requestIssuesForApp(app.id),
                            onAttentionTap:
                                () => context
                                    .read<AppState>()
                                    .requestIssuesForApp(
                                      app.id,
                                      statusFilter: 'failed',
                                    ),
                          ),
                        ),
                        if (postponedApps.isNotEmpty)
                          Card(
                            margin: const EdgeInsets.only(top: 4, bottom: 10),
                            clipBehavior: Clip.antiAlias,
                            child: ExpansionTile(
                              key: PageStorageKey('postponed_folder'),
                              initiallyExpanded: _postponedExpanded,
                              onExpansionChanged: (expanded) async {
                                setState(() => _postponedExpanded = expanded);
                                final prefs =
                                    await SharedPreferences.getInstance();
                                await prefs.setBool(
                                  _postponedExpandedKey,
                                  expanded,
                                );
                              },
                              leading: Icon(
                                _postponedExpanded
                                    ? Icons.folder_open
                                    : Icons.folder,
                                color: AppColors.warning,
                              ),
                              title: Text(
                                l10n.postponedCount(postponedApps.length),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              subtitle: Text(
                                l10n.onHold,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              tilePadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              childrenPadding: const EdgeInsets.only(
                                left: 8,
                                right: 8,
                                bottom: 8,
                              ),
                              children:
                                  postponedApps
                                      .map(
                                        (app) => AppCard(
                                          app: app,
                                          taskStatus: app.taskStatus,
                                          installedVersion:
                                              app.packageName.isNotEmpty
                                                  ? _installedVersions[app
                                                      .packageName]
                                                  : null,
                                          hasPackageName:
                                              app.packageName.isNotEmpty,
                                          appStatus: AppCardStatus.postponed,
                                          storeExpanded: _storeExpandedIds
                                              .contains(app.id),
                                          onToggleStore:
                                              () =>
                                                  _toggleStoreExpanded(app.id),
                                          onStoreChanged: _refresh,
                                          onToggleCompleted:
                                              () => _toggleAppCompleted(app.id),
                                          onTogglePostponed:
                                              () => _toggleAppPostponed(app.id),
                                          onIconTap:
                                              () => context
                                                  .read<AppState>()
                                                  .requestIssuesForApp(app.id),
                                          onAttentionTap:
                                              () => context
                                                  .read<AppState>()
                                                  .requestIssuesForApp(
                                                    app.id,
                                                    statusFilter: 'failed',
                                                  ),
                                        ),
                                      )
                                      .toList(),
                            ),
                          ),
                        if (completedApps.isNotEmpty)
                          Card(
                            margin: const EdgeInsets.only(top: 4, bottom: 10),
                            clipBehavior: Clip.antiAlias,
                            child: ExpansionTile(
                              key: PageStorageKey('completed_folder'),
                              initiallyExpanded: _completedExpanded,
                              onExpansionChanged: (expanded) async {
                                setState(() => _completedExpanded = expanded);
                                final prefs =
                                    await SharedPreferences.getInstance();
                                await prefs.setBool(
                                  _completedExpandedKey,
                                  expanded,
                                );
                              },
                              leading: Icon(
                                _completedExpanded
                                    ? Icons.folder_open
                                    : Icons.folder,
                                color: AppColors.success,
                              ),
                              title: Text(
                                l10n.completedCount(completedApps.length),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              subtitle: Text(
                                l10n.maintenanceOnly,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              tilePadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              childrenPadding: const EdgeInsets.only(
                                left: 8,
                                right: 8,
                                bottom: 8,
                              ),
                              children:
                                  completedApps
                                      .map(
                                        (app) => AppCard(
                                          app: app,
                                          taskStatus: app.taskStatus,
                                          installedVersion:
                                              app.packageName.isNotEmpty
                                                  ? _installedVersions[app
                                                      .packageName]
                                                  : null,
                                          hasPackageName:
                                              app.packageName.isNotEmpty,
                                          appStatus: AppCardStatus.completed,
                                          storeExpanded: _storeExpandedIds
                                              .contains(app.id),
                                          onToggleStore:
                                              () =>
                                                  _toggleStoreExpanded(app.id),
                                          onStoreChanged: _refresh,
                                          onToggleCompleted:
                                              () => _toggleAppCompleted(app.id),
                                          onTogglePostponed:
                                              () => _toggleAppPostponed(app.id),
                                          onIconTap:
                                              () => context
                                                  .read<AppState>()
                                                  .requestIssuesForApp(app.id),
                                          onAttentionTap:
                                              () => context
                                                  .read<AppState>()
                                                  .requestIssuesForApp(
                                                    app.id,
                                                    statusFilter: 'failed',
                                                  ),
                                        ),
                                      )
                                      .toList(),
                            ),
                          ),
                      ],
                    ),
          );
        },
      ),
    );
  }
}

class _AnimatedFab extends StatefulWidget {
  final VoidCallback onPressed;
  final String heroTag;
  final Widget child;
  final Color? backgroundColor;
  final bool small;

  const _AnimatedFab({
    required this.onPressed,
    required this.heroTag,
    required this.child,
    this.backgroundColor,
    this.small = false,
  });

  @override
  State<_AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<_AnimatedFab> {
  static const _pressDuration = Duration(milliseconds: 90);
  double _scale = 1.0;

  void _handlePress() {
    HapticFeedback.lightImpact();
    setState(() => _scale = 0.92);
    Future.delayed(_pressDuration, () {
      if (mounted) setState(() => _scale = 1.0);
    });
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final fab =
        widget.small
            ? FloatingActionButton.small(
              heroTag: widget.heroTag,
              backgroundColor: widget.backgroundColor,
              onPressed: _handlePress,
              child: widget.child,
            )
            : FloatingActionButton(
              heroTag: widget.heroTag,
              backgroundColor: widget.backgroundColor,
              onPressed: _handlePress,
              child: widget.child,
            );
    return AnimatedScale(
      scale: _scale,
      duration: _pressDuration,
      curve: Curves.easeOutBack,
      child: fab,
    );
  }
}

enum AppCardStatus { active, completed, postponed }

class AppCard extends StatelessWidget {
  final AppModel app;
  final Map<String, int> taskStatus;
  final String? installedVersion;
  final bool hasPackageName;
  final AppCardStatus appStatus;
  final VoidCallback onToggleCompleted;
  final VoidCallback onTogglePostponed;
  final VoidCallback? onIconTap;

  /// Fired when the red needs-attention chip is tapped (opens Issues
  /// filtered to failed tasks for this app).
  final VoidCallback? onAttentionTap;

  /// Store details (all tracks + promote / attach / submit) are shown.
  final bool storeExpanded;
  final VoidCallback? onToggleStore;
  final VoidCallback? onStoreChanged;

  const AppCard({
    super.key,
    required this.app,
    required this.taskStatus,
    this.installedVersion,
    this.hasPackageName = false,
    required this.appStatus,
    required this.onToggleCompleted,
    required this.onTogglePostponed,
    this.onIconTap,
    this.onAttentionTap,
    this.storeExpanded = false,
    this.onToggleStore,
    this.onStoreChanged,
  });

  bool get isCompleted => appStatus == AppCardStatus.completed;
  bool get isPostponed => appStatus == AppCardStatus.postponed;

  void _openExternalUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pendingTasks = taskStatus['pending'] ?? 0;
    final inProgressTasks = taskStatus['in_progress'] ?? 0;
    final completedTasks = taskStatus['completed'] ?? 0;
    final failedTasks = taskStatus['failed'] ?? 0;
    final urgentTasks = taskStatus['urgent'] ?? 0;
    final blockedTasks = taskStatus['blocked'] ?? 0;
    final lastBuildFailed = app.lastBuildStatus.toLowerCase() == 'failed';
    final needsAttention =
        failedTasks > 0 ||
        urgentTasks > 0 ||
        blockedTasks > 0 ||
        lastBuildFailed;
    final unshipped = pendingTasks + inProgressTasks;
    final totalUnbuilt = pendingTasks + inProgressTasks + completedTasks;

    // Derive the display status: when a persisted state like building/
    // uploading/error is set on the server, surface that. Otherwise if the
    // app is sitting "idle" but a task is actually running, the card should
    // read 'working' so the user can see that something is happening right
    // now without waiting for app.status to flip.
    final serverStatus = app.status.toLowerCase();
    final displayStatus =
        (serverStatus == 'idle' && inProgressTasks > 0)
            ? 'working'
            : serverStatus;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder:
                  (context, animation, secondaryAnimation) =>
                      AppDetailScreen(appId: app.id),
              transitionsBuilder: (
                context,
                animation,
                secondaryAnimation,
                child,
              ) {
                final offsetAnimation = Tween<Offset>(
                  begin: const Offset(0, 0.15),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );
                return SlideTransition(
                  position: offsetAnimation,
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              transitionDuration: const Duration(milliseconds: 300),
              reverseTransitionDuration: const Duration(milliseconds: 250),
            ),
          );
        },
        onLongPress: () {
          HapticFeedback.mediumImpact();
          showModalBottomSheet(
            context: context,
            backgroundColor: AppColors.bgCard,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            builder:
                (ctx) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (appStatus != AppCardStatus.active)
                        ListTile(
                          leading: Icon(Icons.replay, color: AppColors.info),
                          title: Text(l10n.moveBackToActive),
                          subtitle: Text(l10n.resumeActiveDevelopment),
                          onTap: () {
                            Navigator.pop(ctx);
                            if (isCompleted) {
                              onToggleCompleted();
                            } else {
                              onTogglePostponed();
                            }
                          },
                        ),
                      if (!isCompleted)
                        ListTile(
                          leading: Icon(
                            Icons.check_circle_outline,
                            color: AppColors.success,
                          ),
                          title: Text(l10n.markAsCompleted),
                          subtitle: Text(l10n.moveToCompletedFolder),
                          onTap: () {
                            Navigator.pop(ctx);
                            onToggleCompleted();
                          },
                        ),
                      if (!isPostponed)
                        ListTile(
                          leading: Icon(
                            Icons.pause_circle_outline,
                            color: AppColors.warning,
                          ),
                          title: Text(l10n.postpone),
                          subtitle: Text(l10n.putOnHoldForLater),
                          onTap: () {
                            Navigator.pop(ctx);
                            onTogglePostponed();
                          },
                        ),
                    ],
                  ),
                ),
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Row(
                children: [
                  // App icon — tappable to navigate to issues
                  GestureDetector(
                    onTap:
                        onIconTap != null
                            ? () {
                              HapticFeedback.lightImpact();
                              onIconTap!();
                            }
                            : null,
                    child: Tooltip(
                      message: l10n.viewIssues,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _AppIconWidget(
                            app: app,
                            dimmed: isCompleted || isPostponed,
                          ),
                          Positioned(
                            right: -3,
                            bottom: -3,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: AppColors.bgCard,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.bgDark,
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.bug_report,
                                size: 12,
                                color: AppColors.info,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // App info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color:
                                (isCompleted || isPostponed)
                                    ? Colors.grey.shade400
                                    : null,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                l10n.versionWithNumber(app.currentVersion),
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (hasPackageName) ...[
                              const SizedBox(width: 6),
                              _installedBadge(context),
                            ],
                            const SizedBox(width: 6),
                            Text(
                              app.appType,
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            if (app.storeStatus.play != null)
                              StoreStatusChip(
                                store: 'play',
                                info: app.storeStatus.play!,
                                onTap: onToggleStore,
                              )
                            else
                              _UploadTrackChip(
                                platform: 'play',
                                track: app.lastUploadTrack,
                                onTap:
                                    StorePolicy.showPlayStoreLinks &&
                                            (app.playStoreUrl.isNotEmpty ||
                                                app.packageName.isNotEmpty)
                                        ? () => _openExternalUrl(
                                          app.playStoreUrl.isNotEmpty
                                              ? app.playStoreUrl
                                              : 'https://play.google.com/store/apps/details?id=${app.packageName}',
                                        )
                                        : null,
                              ),
                            if (app.storeStatus.apple != null)
                              StoreStatusChip(
                                store: 'apple',
                                info: app.storeStatus.apple!,
                                onTap: onToggleStore,
                              )
                            else if (app.appType == 'flutter' ||
                                app.appleAppId.isNotEmpty)
                              _UploadTrackChip(
                                platform: 'ios',
                                track: app.lastIosUploadTrack,
                                onTap:
                                    (app.appStoreUrl.isNotEmpty ||
                                            app.appleAppId.isNotEmpty)
                                        ? () => _openExternalUrl(
                                          app.appStoreUrl.isNotEmpty
                                              ? app.appStoreUrl
                                              : (app.lastIosUploadTrack
                                                          .contains('flight') ||
                                                      app.lastIosUploadTrack ==
                                                          'internal'
                                                  ? 'https://appstoreconnect.apple.com/apps/${app.appleAppId}/testflight/ios'
                                                  : 'https://apps.apple.com/app/id${app.appleAppId}'),
                                        )
                                        : null,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Status, issues, and tasks
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Status dot + label
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.statusColor(displayStatus),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                appStatusLabel(l10n, displayStatus),
                                style: TextStyle(
                                  color: AppColors.statusColor(displayStatus),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // Needs-attention chip: failed / urgent / blocked tasks and
                        // a failed last build, so "which app broke?" is visible
                        // without opening every app.
                        if (needsAttention) ...[
                          const SizedBox(height: 4),
                          _AttentionChip(
                            failed: failedTasks,
                            urgent: urgentTasks,
                            blocked: blockedTasks,
                            buildFailed: lastBuildFailed,
                            onTap: onAttentionTap,
                          ),
                        ],
                        // Task count badge
                        if (totalUnbuilt > 0) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  unshipped > 0
                                      ? AppColors.warning.withValues(alpha: 0.2)
                                      : AppColors.success.withValues(
                                        alpha: 0.2,
                                      ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$completedTasks/$totalUnbuilt',
                              style: TextStyle(
                                color:
                                    unshipped > 0
                                        ? AppColors.warning
                                        : AppColors.success,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        if (onToggleStore != null)
                          IconButton(
                            tooltip:
                                storeExpanded
                                    ? l10n.storeHideDetails
                                    : l10n.storeShowDetails,
                            onPressed: onToggleStore,
                            icon: Icon(
                              storeExpanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child:
                  storeExpanded
                      ? StoreStatusPanel(
                        appId: app.id,
                        status: app.storeStatus,
                        onChanged: onStoreChanged,
                      )
                      : const SizedBox(width: double.infinity),
            ),
            if (serverStatus == 'building' ||
                serverStatus == 'uploading' ||
                displayStatus == 'working')
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(12),
                ),
                child: LinearProgressIndicator(
                  minHeight: 3,
                  color: AppColors.statusColor(displayStatus),
                  backgroundColor: AppColors.bgDark,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _installedBadge(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (installedVersion == null) {
      // Not installed on this device - yellow
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          l10n.notInstalled,
          style: TextStyle(
            fontSize: 10,
            color: AppColors.warning,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    // Compare version without build number (e.g. "1.2.25+37" -> "1.2.25")
    final currentBase = app.currentVersion.split('+').first;
    final installedBase = (installedVersion ?? '').split('+').first;
    final isUpToDate = installedBase == currentBase;
    // Green if same version, red if older
    final color = isUpToDate ? AppColors.success : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUpToDate ? Icons.check_circle : Icons.update,
            size: 11,
            color: color,
          ),
          const SizedBox(width: 3),
          Text(
            isUpToDate
                ? l10n.installed
                : l10n.versionWithNumber('$installedVersion'),
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskSummaryCard extends StatelessWidget {
  final List<AppModel> apps;
  final int totalBuilds;

  const _TaskSummaryCard({required this.apps, required this.totalBuilds});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    int total = 0,
        pending = 0,
        inProgress = 0,
        completed = 0,
        built = 0,
        failed = 0;
    for (final app in apps) {
      final counts = app.taskStatus;
      total += counts['total'] ?? 0;
      pending += counts['pending'] ?? 0;
      inProgress += counts['in_progress'] ?? 0;
      completed += counts['completed'] ?? 0;
      built += counts['built'] ?? 0;
      failed += counts['failed'] ?? 0;
    }

    if (total == 0) return const SizedBox.shrink();

    final done = completed + built;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics_outlined,
                  size: 18,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.taskOverview,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const Spacer(),
                Text(
                  l10n.doneOfTotal(done, total),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 6,
                child:
                    total > 0
                        ? Row(
                          children: [
                            if (built > 0)
                              Expanded(
                                flex: built,
                                child: Container(
                                  color: const Color(0xFF9B59B6),
                                ),
                              ),
                            if (completed > 0)
                              Expanded(
                                flex: completed,
                                child: Container(color: AppColors.success),
                              ),
                            if (inProgress > 0)
                              Expanded(
                                flex: inProgress,
                                child: Container(color: AppColors.info),
                              ),
                            if (pending > 0)
                              Expanded(
                                flex: pending,
                                child: Container(color: AppColors.warning),
                              ),
                            if (failed > 0)
                              Expanded(
                                flex: failed,
                                child: Container(color: AppColors.error),
                              ),
                          ],
                        )
                        : Container(color: Colors.grey.shade800),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _stat(context, l10n.statusPending, pending, AppColors.warning),
                _stat(context, l10n.statusActive, inProgress, AppColors.info),
                _stat(
                  context,
                  l10n.statusCompleted,
                  completed,
                  AppColors.success,
                ),
                _stat(
                  context,
                  l10n.statusBuilt,
                  built,
                  const Color(0xFF9B59B6),
                ),
                if (failed > 0)
                  _stat(
                    context,
                    l10n.failed,
                    failed,
                    AppColors.error,
                    onTap: () => _openFailedIssues(context),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Jump to the Issues tab filtered to failed tasks. The Issues tab is
  /// scoped to one app, so open the first app that actually has failures.
  void _openFailedIssues(BuildContext context) {
    final target =
        apps.where((a) => (a.taskStatus['failed'] ?? 0) > 0).firstOrNull;
    if (target == null) return;
    HapticFeedback.lightImpact();
    context.read<AppState>().requestIssuesForApp(
      target.id,
      statusFilter: 'failed',
    );
  }

  Widget _stat(
    BuildContext context,
    String label,
    int count,
    Color color, {
    VoidCallback? onTap,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
      ],
    );
    if (onTap == null) return column;
    return Tooltip(
      message: l10n.viewFailedTasks,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: column,
          ),
        ),
      ),
    );
  }
}

/// Red chip summarising why an app needs attention: failed/urgent/blocked
/// task counts plus a failed last build. Tapping opens Issues filtered to
/// failed tasks for the app.
class _AttentionChip extends StatelessWidget {
  final int failed;
  final int urgent;
  final int blocked;
  final bool buildFailed;
  final VoidCallback? onTap;

  const _AttentionChip({
    required this.failed,
    required this.urgent,
    required this.blocked,
    required this.buildFailed,
    this.onTap,
  });

  String _label(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final parts = <String>[
      if (failed > 0) l10n.failedCountLabel(failed),
      if (urgent > 0) l10n.urgentCountLabel(urgent),
      if (blocked > 0) l10n.blockedCountLabel(blocked),
      if (buildFailed) l10n.buildFailedLabel,
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color =
        (failed > 0 || buildFailed) ? AppColors.error : AppColors.warning;
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            buildFailed ? Icons.build_circle_outlined : Icons.error_outline,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              _label(context),
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return chip;
    return Tooltip(
      message: l10n.viewFailedTasks,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap!();
        },
        borderRadius: BorderRadius.circular(12),
        child: chip,
      ),
    );
  }
}

class _AppIconWidget extends StatelessWidget {
  final AppModel app;
  final bool dimmed;

  const _AppIconWidget({required this.app, this.dimmed = false});

  @override
  Widget build(BuildContext context) {
    // Always attempt the icon fetch when the user has the toggle on:
    // CachedAppIcon caches a "no icon" sentinel for 404s so it does not
    // refetch on every paint, and we still fall back to the type icon
    // for apps the server has no icon for. Gating on iconPath.isNotEmpty
    // would silently drop apps that the server *would* serve an icon for
    // but had not populated the icon_path field for yet.
    final showReal = AppConfig.showAppIcons;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.bgDark,
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child:
          showReal
              ? Opacity(
                opacity: dimmed ? 0.5 : 1.0,
                child: CachedAppIcon(
                  // One state per app: a reordered list must not hand this
                  // app's slot the picture another app was showing.
                  key: ValueKey('app-icon-${app.id}'),
                  appId: app.id,
                  iconPath: app.iconPath,
                  size: 48,
                  errorBuilder:
                      (_) => AppLetterAvatar(name: app.name, size: 48),
                ),
              )
              : Icon(
                AppColors.appTypeIcon(app.appType),
                color: dimmed ? Colors.grey : AppColors.accent,
                size: 26,
              ),
    );
  }
}

/// Shows which Google Play track the app was last uploaded to, or
/// "not yet uploaded" when no successful upload has been recorded.
class _UploadTrackChip extends StatelessWidget {
  final String platform;
  final String track;
  final VoidCallback? onTap;

  const _UploadTrackChip({
    this.platform = 'play',
    required this.track,
    this.onTap,
  });

  static const Set<String> _knownTracks = {
    'internal',
    'alpha',
    'beta',
    'production',
    'testflight_internal',
    'testflight_external',
    'appstore',
  };

  static Color _trackColor(String track) {
    switch (track) {
      case 'production':
      case 'appstore':
        return AppColors.success;
      case 'alpha':
      case 'beta':
      case 'testflight_external':
        return AppColors.warning;
      default:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final key = track.toLowerCase();
    final uploaded = _knownTracks.contains(key);
    final prefix = platform == 'ios' ? 'iOS: ' : 'Play: ';
    final label = uploaded ? '$prefix$key' : '$prefix${l10n.notYetUploaded}';
    final color = uploaded ? _trackColor(key) : Colors.grey.shade500;
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: uploaded ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            uploaded ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.open_in_new,
              size: 10,
              color: color.withValues(alpha: 0.8),
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return chip;
    return Tooltip(
      message:
          platform == 'ios'
              ? 'Open App Store Connect / TestFlight'
              : 'Open Google Play',
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap!();
        },
        borderRadius: BorderRadius.circular(6),
        child: chip,
      ),
    );
  }
}
