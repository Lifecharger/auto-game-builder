import 'dart:async';
import 'package:flutter/material.dart';
import '../config.dart';
import '../models/app_model.dart';
import '../models/issue_model.dart';
import 'api_service.dart';
import 'app_l10n.dart';
import 'auth_service.dart';
import 'cache_service.dart';
import 'event_service.dart';
import 'sync_service.dart';
import 'usage_events.dart';
import 'user_session.dart';

class AppState extends ChangeNotifier {
  List<AppModel> _apps = [];
  List<IssueModel> _issues = [];
  bool _loading = false;
  String? _error;
  int _activeTabIndex = 0;
  bool? _connected;
  Timer? _healthTimer;
  int _pendingTaskCount = 0;
  int _consecutiveFailures = 0;
  int? _issuesRequestedAppId;
  String? _issuesRequestedStatus;
  Future<void>? _appsInFlight;
  Future<void>? _issuesInFlight;
  EventService? _eventService;

  List<AppModel> get apps => _apps;
  List<IssueModel> get issues => _issues;
  bool get loading => _loading;
  String? get error => _error;
  int get activeTabIndex => _activeTabIndex;
  bool? get connected => _connected;
  int get pendingTaskCount => _pendingTaskCount;
  int? get issuesRequestedAppId => _issuesRequestedAppId;
  /// Task status filter the Issues tab should apply when honouring the
  /// request (null = leave the current filter alone).
  String? get issuesRequestedStatus => _issuesRequestedStatus;

  /// Total cached builds across all apps — sourced from Hive, no network.
  /// Stays in sync automatically because SyncService writes the builds box
  /// and loadApps() calls notifyListeners() after each sync.
  int get totalBuilds => CacheService.instance.buildCount;
  /// True when consecutive health checks have failed at or beyond the
  /// configured offline-banner threshold.
  bool get showOfflineBanner => _healthBanner || keyRefused;

  /// The health check has failed often enough in a row to say so.
  bool get _healthBanner =>
      _consecutiveFailures >= AppConfig.offlineBannerFailureThreshold;

  /// The server is there but refuses this app's API key: the banner then
  /// says so and leads to Settings instead of calling the server unreachable.
  bool get keyRefused => ApiService.keyRefused.value;

  bool _disposed = false;

  /// Goes up each time the app turns out to talk to another server (or with
  /// another key). Screens use it to start over instead of keeping what they
  /// had loaded from the previous one.
  int _serverEpoch = 0;
  int get serverEpoch => _serverEpoch;

  AppState() {
    ApiService.keyRefused.addListener(notifyListeners);
  }

  /// A load that ends after this state was replaced (demo mode starting or
  /// ending) must not redraw or throw.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  /// Whether the user is signed in via Google.
  bool get isSignedIn => AuthService.instance.isSignedIn;

  /// The signed-in user's email, or null.
  String? get userEmail => AuthService.instance.userEmail;

  void requestIssuesForApp(int appId, {String? statusFilter}) {
    _issuesRequestedAppId = appId;
    _issuesRequestedStatus = statusFilter;
    notifyListeners();
  }

  void clearIssuesRequest() {
    _issuesRequestedAppId = null;
    _issuesRequestedStatus = null;
  }

  /// Bind the EventService so force-refresh can stop/restart it.
  void bindEventService(EventService es) => _eventService = es;

  void updatePendingCount(int count) {
    if (_pendingTaskCount != count) {
      _pendingTaskCount = count;
      notifyListeners();
    }
  }

  /// Starts the event stream after the first load, unless this state has been
  /// replaced meanwhile.
  void startEvents() {
    if (!_disposed) _eventService?.start();
  }

  void startHealthCheck() {
    if (_disposed) return;
    _healthTimer?.cancel();
    unawaited(_healthLoop());
  }

  /// Checks now, then again after a minute - or after a few seconds while the
  /// server cannot be reached, so the app notices quickly when it is back.
  Future<void> _healthLoop() async {
    await _checkHealth();
    if (_disposed) return;
    _healthTimer?.cancel();
    _healthTimer = Timer(
      Duration(
        seconds:
            _connected == false
                ? AppConfig.healthRetryIntervalSeconds
                : AppConfig.healthCheckIntervalSeconds,
      ),
      () => unawaited(_healthLoop()),
    );
  }

  /// The app came back to the front: the phone may have cut the connection
  /// while it slept, so check and catch up at once instead of waiting.
  void onAppResumed() {
    if (_disposed || AppConfig.baseUrl.isEmpty) return;
    startHealthCheck();
    _eventService?.reconnectNow();
    unawaited(loadApps());
  }

  Future<void> _checkHealth() async {
    final ok = await ApiService.healthCheck();
    if (_disposed) return;
    final prevBanner = _healthBanner;
    if (ok) {
      if (_connected == false) unawaited(loadApps());
      _consecutiveFailures = 0;
      unawaited(Usage.milestone('server_connected'));
      // Role (admin / member) decides which tools are shown; ask once per
      // app session, and again after a re-pairing cleared it.
      if (!UserSession.instance.fetched) unawaited(UserSession.instance.refresh());
      // While the key is refused nothing else may be asking the server:
      // ask again here, so the banner clears soon after the key is fixed.
      if (keyRefused) unawaited(loadApps());
    } else {
      _consecutiveFailures++;
    }
    // One event per outage, at the moment the offline banner comes up - not
    // one per failed poll.
    if (_healthBanner && !prevBanner) {
      Usage.fail('connection', ApiService.lastHealthFailure ?? 'error');
    }
    if (_connected != ok || _healthBanner != prevBanner) {
      _connected = ok;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    ApiService.keyRefused.removeListener(notifyListeners);
    _healthTimer?.cancel();
    // A new AppState replaces this one when demo mode starts or ends; its
    // event stream must not keep reconnecting to the old server.
    _eventService?.stop();
    super.dispose();
  }

  void setActiveTab(int index) {
    if (_activeTabIndex != index) {
      _activeTabIndex = index;
      notifyListeners();
    }
  }

  Future<void> loadApps({bool force = false}) {
    if (_appsInFlight != null) return _appsInFlight!;
    _appsInFlight =
        _doLoadApps(force: force).whenComplete(() => _appsInFlight = null);
    return _appsInFlight!;
  }

  /// Re-read the apps cache and notify listeners. Called by EventService
  /// after it applies a server-pushed delta (app_updated, app_status_changed,
  /// etc.) — skips the network round trip and the loading spinner because
  /// we know the cache just got fresh data.
  void refreshFromCache() {
    _apps = CacheService.instance.getApps();
    _error = null;
    notifyListeners();
  }

  /// Drops everything remembered from another server: its projects, its event
  /// cursor and who the key belonged to. Without this the old projects stay on
  /// screen and only changes newer than the old server's clock are fetched.
  Future<void> _leaveOldServer() async {
    final changed = await CacheService.instance.adoptServer(
      AppConfig.serverIdentity,
    );
    if (!changed || _disposed) return;
    _eventService?.stop();
    _apps = [];
    _issues = [];
    _error = null;
    _pendingTaskCount = 0;
    _serverEpoch++;
    await UserSession.instance.clear();
    unawaited(UserSession.instance.refresh());
    startEvents();
    notifyListeners();
  }

  Future<void> _doLoadApps({bool force = false}) async {
    await _leaveOldServer();
    if (_disposed) return;
    // 1. Paint from cache immediately — zero-latency startup. Skip the
    // optimistic paint on a forced refresh because the user explicitly
    // asked us to throw the cache away.
    // Only when nothing is on screen yet: repainting the same apps on every
    // 5 s poll made the dashboard stutter (2026-12-18).
    final firstPaint = _apps.isEmpty;
    final cached =
        (force || !firstPaint) ? <AppModel>[] : CacheService.instance.getApps();
    if (cached.isNotEmpty) {
      _apps = cached;
      _loading = false;
      notifyListeners();
    } else if (firstPaint || force) {
      _loading = true;
      notifyListeners();
    }

    // On force refresh, stop EventService so replayed old events can't
    // overwrite the fresh data we're about to fetch. It reconnects after
    // sync completes with the updated last_seq cursor.
    if (force) _eventService?.stop();

    // 2. Sync delta in the background and refresh from cache when it lands.
    final synced = await SyncService.instance.sync(force: force);
    if (_disposed) return;
    if (force) _eventService?.start();
    if (synced) {
      final changed = force || firstPaint || SyncService.instance.lastChanged;
      if (!changed && _error == null && !_loading) {
        return; // idle poll: nothing new, nothing to redraw
      }
      if (changed) _apps = CacheService.instance.getApps();
      _error = null;
    } else if (_apps.isEmpty) {
      // No cache AND sync failed — fall back to the plain list endpoint so
      // first-run users see something instead of an empty screen.
      final result = await ApiService.getApps();
      if (result.ok) {
        _apps = result.data!;
        _error = null;
      } else {
        _error = result.error ?? SyncService.instance.lastError ?? appL10n.failedToLoadApps;
      }
    } else {
      // Sync failed but we have cached data — surface the failure so the
      // dashboard's "Synced Xm ago" label flips to "Sync failed" instead of
      // pretending the data is fresh. Cached apps stay on screen.
      _error = SyncService.instance.lastError ?? appL10n.syncFailed;
    }
    _loading = false;
    if (_error == null && _apps.isNotEmpty) {
      unawaited(Usage.milestone('first_project_listed'));
    }
    notifyListeners();
  }

  Future<void> loadIssues({String? status}) {
    if (_issuesInFlight != null) return _issuesInFlight!;
    _issuesInFlight = _doLoadIssues(status: status).whenComplete(() => _issuesInFlight = null);
    return _issuesInFlight!;
  }

  Future<void> _doLoadIssues({String? status}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    final cached = CacheService.instance.getIssues(status: status);
    if (cached.isNotEmpty) {
      _issues = cached;
      _loading = false;
      notifyListeners();
    }

    final result = await ApiService.getIssues(status: status);
    if (result.ok) {
      _issues = result.data!;
    } else if (cached.isEmpty) {
      _error = result.error ?? appL10n.failedToLoadTasks;
    }
    _loading = false;
    notifyListeners();
  }

  String getAppName(int appId) {
    final app = _apps.where((a) => a.id == appId).firstOrNull;
    return app?.name ?? '${appL10n.appFallback} #$appId';
  }
}
