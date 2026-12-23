import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../config.dart';
import '../l10n/app_localizations.dart';
import '../models/app_model.dart';
import '../models/issue_model.dart';
import '../models/build_model.dart';
import '../models/automation_model.dart';
import 'app_l10n.dart';
import 'cache_service.dart';
import 'locale_service.dart';
import 'usage_events.dart';
import 'user_session.dart';

class ApiResult<T> {
  final T? data;

  /// Why it failed. Next to [data] it means the server did not answer and
  /// [data] is the copy kept from the last time.
  final String? error;

  /// The server answered 304: [data] is the cached copy and nothing changed,
  /// so a polling screen can skip its redraw.
  final bool notModified;
  bool get ok => data != null;
  const ApiResult({this.data, this.error, this.notModified = false});
  const ApiResult.success(T this.data, {this.notModified = false}) : error = null;
  const ApiResult.failure(String this.error) : data = null, notModified = false;
}

/// Big response bodies (a task list runs to 200+ KB, a first sync to 2 MB) are
/// decoded on a background isolate so the UI thread never freezes on them.
Future<dynamic> decodeJsonOffThread(String body) =>
    body.length < 50000 ? Future.value(jsonDecode(body)) : compute(_decodeJson, body);

dynamic _decodeJson(String body) => jsonDecode(body);

class ApiService {
  /// The message shown for a thrown error. A call the user started names its
  /// [action] so the failure is also reported by cause (never by its text);
  /// [background] calls that repeat on a timer report one outage once.
  static String _friendlyError(Object e,
      {String? action, bool background = false}) {
    if (action != null) {
      Usage.fail(action, Usage.causeOf(e), oncePerSession: background);
    }
    return messageForCause(Usage.causeOf(e));
  }

  /// What went wrong, in plain words and in the app's language, for a coarse
  /// cause from [Usage.causeOf] / [Usage.causeOfStatus]. [status] is the HTTP
  /// status when the server (or the gateway in front of it) answered.
  ///
  /// One wording per cause for every call, so a gateway error page, a refused
  /// key and a dead connection each read as what they are.
  static String messageForCause(String cause, {int? status}) {
    final l10n = lookupAppLocalizations(LocaleService.instance.currentLocale);
    switch (cause) {
      case 'offline':
        return l10n.errOffline;
      case 'timeout':
        return status == null ? l10n.errTimeout : l10n.errGatewayTimeout(status);
      case 'unauthorized':
        return l10n.errUnauthorized(status ?? 401);
      case 'not_found':
        return l10n.errNotFound(status ?? 404);
      case 'rate_limited':
        return l10n.errRateLimited(status ?? 429);
      case 'too_large':
        return l10n.errTooLarge(status ?? 413);
      case 'server_error':
        // 502 / 503 come from the gateway in front of the server, not from
        // the server itself: it is down or cannot be reached.
        if (status == 502 || status == 503) return l10n.errGateway(status!);
        return l10n.errServer(status ?? 500);
      case 'rejected':
      case 'unexpected_status':
        return status == null ? l10n.errUnknown : l10n.errRejected(status);
      case 'bad_response':
        return l10n.errBadResponse;
      default:
        return l10n.errUnknown;
    }
  }

  /// True while the server answers but refuses this app's API key (401 / 403
  /// on a read). Cleared by the next read the server accepts.
  ///
  /// For a member key a 403 is not a refused key: it is a server-wide route
  /// that only the admin may call, so it does not raise the banner.
  static final ValueNotifier<bool> keyRefused = ValueNotifier<bool>(false);

  static void _noteAuth(int statusCode) {
    if (statusCode == 401 ||
        (statusCode == 403 && !UserSession.instance.isMember)) {
      keyRefused.value = true;
    } else if (statusCode < 400) {
      keyRefused.value = false;
    }
  }

  /// A tracked action that went through: reported as used, plus the step of
  /// the first-use ladder it stands for.
  static ApiResult<T> _done<T>(String action, ApiResult<T> result,
      {String? milestone}) {
    Usage.used(action);
    if (milestone != null) unawaited(Usage.milestone(milestone));
    return result;
  }

  static String _httpError(int statusCode,
      {String? action, bool background = false}) {
    if (action != null) {
      Usage.fail(action, Usage.causeOfStatus(statusCode),
          oncePerSession: background);
    }
    return messageForCause(Usage.causeOfStatus(statusCode), status: statusCode);
  }

  /// FastAPI reports refusals as `{"detail": "..."}`. Prefer that message over
  /// a generic status-code string so the user learns what to fix.
  static String _detailOrHttpError(http.Response response, {String? action}) {
    if (action != null) {
      Usage.fail(action, Usage.causeOfStatus(response.statusCode));
    }
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) {
        final detail = decoded['detail'];
        if (detail is String && detail.trim().isNotEmpty) return detail;
      }
    } on FormatException {
      // Non-JSON error body — fall through to the generic message.
    }
    return _httpError(response.statusCode);
  }

  static String get _base => AppConfig.baseUrl;
  static String get baseUrl => _base;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        // dart:io HttpClient (which IOClient wraps) auto-decompresses gzip
        // responses; this header makes the negotiation explicit so the
        // server's GZipMiddleware always kicks in even on platforms where
        // the underlying client doesn't advertise gzip by default.
        'Accept-Encoding': 'gzip',
        if (AppConfig.apiKey.isNotEmpty) 'X-API-Key': AppConfig.apiKey,
      };

  /// Auth-only headers for non-JSON requests (e.g. image loading).
  static Map<String, String> get authHeaders => {
        if (AppConfig.apiKey.isNotEmpty) 'X-API-Key': AppConfig.apiKey,
      };

  /// GET with automatic retry + exponential backoff (1s, 2s, 4s).
  /// Retries on network errors, 5xx responses, and 429 (rate-limit).
  static Future<http.Response> _getWithRetry(
    Uri uri, {
    Duration timeout = const Duration(seconds: 10),
    int maxRetries = 3,
    Map<String, String>? extraHeaders,
  }) async {
    final mergedHeaders = extraHeaders == null
        ? _headers
        : (Map<String, String>.from(_headers)..addAll(extraHeaders));
    late Object lastError;
    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final response = await http
            .get(uri, headers: mergedHeaders)
            .timeout(timeout);
        // Retry on 429 rate-limit
        if (response.statusCode == 429) {
          if (attempt == maxRetries) return response;
          final retryAfter = int.tryParse(response.headers['retry-after'] ?? '');
          await Future.delayed(Duration(seconds: retryAfter ?? (1 << attempt)));
          continue;
        }
        _noteAuth(response.statusCode);
        // Don't retry on success or other client errors (4xx) — 304 is
        // also a non-error "use your cache" signal, not something to retry.
        if (response.statusCode < 500) return response;
        // Retry on server errors
        if (attempt == maxRetries) return response;
      } catch (e) {
        lastError = e;
        if (attempt == maxRetries) rethrow;
      }
      // Exponential backoff: 1s, 2s, 4s
      await Future.delayed(Duration(seconds: 1 << attempt));
    }
    throw lastError; // unreachable, but satisfies analyzer
  }

  /// Coarse cause of the most recent failed [healthCheck] (offline, timeout,
  /// unauthorized, server_error ...), or null after one that passed.
  static String? lastHealthFailure;

  // Health check
  static Future<bool> healthCheck() async {
    try {
      final response = await http
          .get(Uri.parse('$_base/api/health'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      final ok = response.statusCode == 200;
      lastHealthFailure = ok ? null : Usage.causeOfStatus(response.statusCode);
      // The health route is open on the server, so passing it says nothing
      // about the key; a gateway that checks the key answers 401 / 403 here.
      if (lastHealthFailure == 'unauthorized') keyRefused.value = true;
      return ok;
    } catch (e) {
      lastHealthFailure = Usage.causeOf(e);
      return false;
    }
  }

  /// Whether an AGB server answers at [url] (Settings, before saving it).
  static Future<bool> canReach(String url) async {
    var base = url.trim();
    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    if (base.isEmpty) return false;
    try {
      final response = await http
          .get(Uri.parse('$base/api/health'), headers: _headers)
          .timeout(const Duration(seconds: 8));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('canReach failed: $e');
      return false;
    }
  }

  // ── Users (multi-user AGB) ───────────────────────────────

  /// Who this app's key belongs to. A server without users has no `/api/me`
  /// and answers 404: its single key is the admin, as it always was.
  static Future<ApiResult<CurrentUser>> getMe() async {
    try {
      final response =
          await _getWithRetry(Uri.parse('$_base/api/me'), maxRetries: 1);
      if (response.statusCode == 200) {
        return ApiResult.success(CurrentUser.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>));
      }
      if (response.statusCode == 404) {
        return const ApiResult.success(
            CurrentUser(id: 1, name: '', role: 'admin'));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  /// Which stores AGB may build for and upload to (owner 12-08: settings.json platforms). Missing = on.
  static Future<ApiResult<Map<String, bool>>> getPlatforms() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/settings/platforms'), maxRetries: 1);
      if (response.statusCode == 200) {
        final j = jsonDecode(response.body) as Map<String, dynamic>;
        return ApiResult.success({for (final e in j.entries) e.key: e.value == true});
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  /// Admin only: switch a store on or off. Off = every build, upload and store action for it is refused.
  static Future<ApiResult<Map<String, bool>>> setPlatforms({bool? android, bool? apple}) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_base/api/settings/platforms'),
            headers: {..._headers, 'Content-Type': 'application/json'},
            body: jsonEncode({if (android != null) 'android': android, if (apple != null) 'apple': apple}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final j = jsonDecode(response.body) as Map<String, dynamic>;
        return _done('platforms_set', ApiResult.success({for (final e in j.entries) e.key: e.value == true}));
      }
      return ApiResult.failure(_detailOrHttpError(response, action: 'platforms_set'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'platforms_set'));
    }
  }

  /// Admin only: every user, never with keys.
  static Future<ApiResult<List<Map<String, dynamic>>>> getUsers() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/users'));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return ApiResult.success(data.cast<Map<String, dynamic>>());
      }
      return ApiResult.failure(_detailOrHttpError(response));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  /// Admin only: creates a user. The answer carries its API key once
  /// (`{"user": {...}, "api_key": "..."}`); the server keeps only a hash.
  static Future<ApiResult<Map<String, dynamic>>> createUser({
    required String name,
    String role = 'member',
    String projectsRoot = '',
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_base/api/users'),
            headers: _headers,
            body: jsonEncode(
                {'name': name, 'role': role, 'projects_root': projectsRoot}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return _done('user_create',
            ApiResult.success(jsonDecode(response.body) as Map<String, dynamic>));
      }
      return ApiResult.failure(
          _detailOrHttpError(response, action: 'user_create'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'user_create'));
    }
  }

  /// Admin only: the user's key stops working at once.
  static Future<ApiResult<bool>> deactivateUser(int id) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/users/$id/deactivate'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return _done('user_deactivate', const ApiResult.success(true));
      }
      return ApiResult.failure(
          _detailOrHttpError(response, action: 'user_deactivate'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'user_deactivate'));
    }
  }

  /// Admin only: a fresh key for a user, returned once; the old key dies.
  static Future<ApiResult<Map<String, dynamic>>> rotateUserKey(int id) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/users/$id/rotate-key'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return _done('user_rotate_key',
            ApiResult.success(jsonDecode(response.body) as Map<String, dynamic>));
      }
      return ApiResult.failure(
          _detailOrHttpError(response, action: 'user_rotate_key'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'user_rotate_key'));
    }
  }

  // ── Store status + promote without rebuild ──────────────

  /// Refresh one app's store status now (Play tracks, TestFlight, App Store).
  static Future<ApiResult<Map<String, dynamic>>> refreshStoreStatus(int appId) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/apps/$appId/store-status/refresh'), headers: _headers)
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) {
        return _done('store_status_refresh',
            ApiResult.success(jsonDecode(response.body) as Map<String, dynamic>));
      }
      return ApiResult.failure(_detailOrHttpError(response, action: 'store_status_refresh'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'store_status_refresh'));
    }
  }

  /// Pull-to-refresh: the server refreshes every app in the background
  /// (apps refreshed in the last minutes are skipped).
  static Future<ApiResult<int>> refreshAllStoreStatus() async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/store-status/refresh'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return ApiResult.success(decoded is Map && decoded['queued'] is int ? decoded['queued'] as int : 0);
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  /// Play: copy the live release of [fromTrack] to [toTrack] (no rebuild).
  /// Apple: attach a processed TestFlight build ([buildId] or the highest) to
  /// the App Store version. Never submits for review.
  static Future<ApiResult<Map<String, dynamic>>> promote(
    int appId, {
    required String store,
    String fromTrack = 'internal',
    String toTrack = 'production',
    String? buildId,
  }) async {
    final action = store == 'apple' ? 'appstore_attach' : 'play_promote';
    try {
      final response = await http
          .post(
            Uri.parse('$_base/api/apps/$appId/promote'),
            headers: _headers,
            body: jsonEncode({
              'store': store,
              'from': fromTrack,
              'to': toTrack,
              if (buildId != null) 'build_id': buildId,
            }),
          )
          .timeout(const Duration(seconds: 90));
      if (response.statusCode == 200) {
        return _done(action, ApiResult.success(jsonDecode(response.body) as Map<String, dynamic>));
      }
      return ApiResult.failure(_detailOrHttpError(response, action: action));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: action));
    }
  }

  /// Apple: submit the App Store version for review. Only ever called after
  /// the owner confirmed it in a dialog.
  static Future<ApiResult<Map<String, dynamic>>> submitForReview(int appId) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_base/api/apps/$appId/submit-for-review'),
            headers: _headers,
            body: jsonEncode({'confirm': true}),
          )
          .timeout(const Duration(seconds: 90));
      if (response.statusCode == 200) {
        return _done('appstore_submit',
            ApiResult.success(jsonDecode(response.body) as Map<String, dynamic>));
      }
      return ApiResult.failure(_detailOrHttpError(response, action: 'appstore_submit'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'appstore_submit'));
    }
  }

  // Delta Sync
  static Future<ApiResult<Map<String, dynamic>>> getSync({String? since}) async {
    try {
      final uri = since != null && since.isNotEmpty
          ? Uri.parse('$_base/api/sync?since=${Uri.encodeQueryComponent(since)}')
          : Uri.parse('$_base/api/sync');
      final response = await _getWithRetry(uri, timeout: const Duration(seconds: 30));
      if (response.statusCode == 200) {
        return ApiResult.success(
            await decodeJsonOffThread(response.body) as Map<String, dynamic>);
      }
      return ApiResult.failure(
          _httpError(response.statusCode, action: 'sync', background: true));
    } catch (e) {
      return ApiResult.failure(
          _friendlyError(e, action: 'sync', background: true));
    }
  }

  // Dashboard
  static Future<ApiResult<Map<String, dynamic>>> getDashboard() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/dashboard'));
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  // Apps
  static Future<ApiResult<List<AppModel>>> getApps() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/apps'));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return ApiResult.success(data.map((json) => AppModel.fromJson(json)).toList());
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<AppModel>> getApp(int id) async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/apps/$id'));
      if (response.statusCode == 200) {
        return ApiResult.success(AppModel.fromJson(jsonDecode(response.body)));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> updateApp(
      int id, Map<String, dynamic> updates) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$_base/api/apps/$id'),
            headers: _headers,
            body: jsonEncode(updates),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return _done('project_update', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'project_update'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'project_update'));
    }
  }

  // Issues
  static Future<ApiResult<List<IssueModel>>> getIssues({int? appId, String? status}) async {
    try {
      final params = <String, String>{};
      if (appId != null) params['app_id'] = appId.toString();
      if (status != null && status != 'all') params['status'] = status;
      final uri = Uri.parse('$_base/api/issues').replace(queryParameters: params.isNotEmpty ? params : null);
      final response = await _getWithRetry(uri);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return ApiResult.success(data.map((json) => IssueModel.fromJson(json)).toList());
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> createIssue(Map<String, dynamic> issue) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_base/api/issues'),
            headers: _headers,
            body: jsonEncode(issue),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 201) return const ApiResult.success(true);
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> updateIssue(
      int id, Map<String, dynamic> updates) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$_base/api/issues/$id'),
            headers: _headers,
            body: jsonEncode(updates),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return const ApiResult.success(true);
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> deleteIssue(int id) async {
    try {
      final response = await http
          .delete(Uri.parse('$_base/api/issues/$id'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 204) return const ApiResult.success(true);
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  // Builds
  static Future<ApiResult<List<BuildModel>>> getBuilds({int? appId}) async {
    try {
      final params = <String, String>{};
      if (appId != null) params['app_id'] = appId.toString();
      final uri = Uri.parse('$_base/api/builds').replace(queryParameters: params.isNotEmpty ? params : null);
      final response = await _getWithRetry(uri);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return ApiResult.success(data.map((json) => BuildModel.fromJson(json)).toList());
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  // Sessions
  static Future<ApiResult<List<dynamic>>> getSessions() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/sessions'));
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  // Deathpin
  static Future<ApiResult<Map<String, dynamic>>> getDeathpinStatus() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/deathpin/status'));
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<List<dynamic>>> getDeathpinTasks() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/deathpin/tasks'));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) return ApiResult.success(decoded);
        return const ApiResult.success([]);
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<List<dynamic>>> getDeathpinLog() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/deathpin/log'));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) return ApiResult.success((decoded['lines'] as List?) ?? []);
        if (decoded is List) return ApiResult.success(decoded);
        return const ApiResult.success([]);
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  /// Directives previously sent via [sendDeathpinDirective], oldest first.
  static Future<ApiResult<List<dynamic>>> getDeathpinDirectives() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/deathpin/directives'));
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body) as List<dynamic>);
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> sendDeathpinDirective(
      String directive, String priority) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_base/api/deathpin/directive'),
            headers: _headers,
            body: jsonEncode({
              'message': directive,
              'priority': priority,
              'target_app': '',
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 201) return const ApiResult.success(true);
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  // Automations
  static Future<ApiResult<List<AutomationModel>>> getAutomations() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/automations'));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return ApiResult.success(data.map((j) => AutomationModel.fromJson(j)).toList());
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> createAutomation({
    required int appId,
    required String aiAgent,
    required int intervalMinutes,
    required int maxSessionMinutes,
    required String prompt,
  }) async {
    try {
      final body = {
        'app_id': appId,
        'ai_agent': aiAgent,
        'interval_minutes': intervalMinutes,
        'max_session_minutes': maxSessionMinutes,
        'prompt': prompt,
      };
      final response = await http
          .post(
            Uri.parse('$_base/api/automations'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 201) return _done('automation_create', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'automation_create'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'automation_create'));
    }
  }

  static Future<ApiResult<bool>> updateAutomation({
    required int appId,
    String? aiAgent,
    int? intervalMinutes,
    int? maxSessionMinutes,
    String? prompt,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (aiAgent != null) body['ai_agent'] = aiAgent;
      if (intervalMinutes != null) body['interval_minutes'] = intervalMinutes;
      if (maxSessionMinutes != null) body['max_session_minutes'] = maxSessionMinutes;
      if (prompt != null) body['prompt'] = prompt;
      final response = await http
          .patch(
            Uri.parse('$_base/api/automations/$appId'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return _done('automation_update', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'automation_update'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'automation_update'));
    }
  }

  static Future<ApiResult<bool>> autoSetupMcpPresets() async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/mcp/presets/auto-setup'), headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) return const ApiResult.success(true);
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> runOnceAutomation(int appId) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/automations/$appId/run-once'),
              headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return _done('automation_run_once', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'automation_run_once'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'automation_run_once'));
    }
  }

  static Future<ApiResult<bool>> runTask(int appId, int taskId, {String? aiAgent}) async {
    try {
      final body = <String, dynamic>{};
      if (aiAgent != null && aiAgent.isNotEmpty) body['ai_agent'] = aiAgent;
      final response = await http
          .post(Uri.parse('$_base/api/apps/$appId/tasks/$taskId/run'),
              headers: _headers,
              body: body.isNotEmpty ? jsonEncode(body) : null)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return _done('task_run', const ApiResult.success(true), milestone: 'first_task_run');
      return ApiResult.failure(_httpError(response.statusCode, action: 'task_run'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'task_run'));
    }
  }

  // Per-App MCP
  static Future<ApiResult<List<String>>> getAppMcp(int appId) async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/apps/$appId/mcp'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResult.success(List<String>.from(data['mcp_servers'] ?? []));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> setAppMcp(int appId, List<String> mcpServers) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_base/api/apps/$appId/mcp'),
            headers: _headers,
            body: jsonEncode({'mcp_servers': mcpServers}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return _done('mcp_update', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'mcp_update'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'mcp_update'));
    }
  }

  static Future<ApiResult<bool>> startAutomation(int appId) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/automations/$appId/start'),
              headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return _done('automation_start', const ApiResult.success(true), milestone: 'first_automation_started');
      return ApiResult.failure(_httpError(response.statusCode, action: 'automation_start'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'automation_start'));
    }
  }

  static Future<ApiResult<bool>> stopAutomation(int appId) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/automations/$appId/stop'),
              headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return _done('automation_stop', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'automation_stop'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'automation_stop'));
    }
  }

  static Future<ApiResult<bool>> deleteAutomation(int appId) async {
    try {
      final response = await http
          .delete(Uri.parse('$_base/api/automations/$appId'),
              headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 204) return _done('automation_delete', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'automation_delete'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'automation_delete'));
    }
  }

  // App Tasks (tasklist.json)
  //
  // Cache-aware: we keep the last server response in Hive (CacheService.tasks)
  // along with its Last-Modified header. On every fetch we send
  // If-Modified-Since; the server returns 304 with no body when the file
  // hasn't moved, and we resolve from cache. On network failure we also
  // serve cached data so the screen renders instead of showing a spinner.
  //
  // Caching is keyed by appId only — we skip cache writes when a status
  // filter is in play so a filtered subset never overwrites the full list.
  static Future<ApiResult<List<dynamic>>> getAppTasks(int appId, {String? status}) async {
    final cache = CacheService.instance;
    final cacheable = status == null;
    try {
      final params = <String, String>{};
      if (status != null) params['status'] = status;
      final uri = Uri.parse('$_base/api/apps/$appId/tasks')
          .replace(queryParameters: params.isNotEmpty ? params : null);

      final extra = <String, String>{};
      if (cacheable) {
        final lm = cache.getTasksLastModified(appId);
        if (lm != null && lm.isNotEmpty) extra['If-Modified-Since'] = lm;
      }

      final response = await _getWithRetry(uri, extraHeaders: extra);

      if (response.statusCode == 304 && cacheable) {
        return ApiResult.success(cache.getTasks(appId), notModified: true);
      }
      if (response.statusCode == 200) {
        final decoded = await decodeJsonOffThread(response.body);
        final list = decoded is List ? decoded : const [];
        if (cacheable) {
          final lm = response.headers['last-modified'] ?? '';
          await cache.saveTasks(appId, list, lm);
        }
        return ApiResult.success(list);
      }
      // Hard failure — fall back to cache if we have one rather than
      // leaving the screen empty.
      if (cacheable) {
        final cached = cache.getTasks(appId);
        if (cached.isNotEmpty) {
          return ApiResult(
              data: cached, error: _httpError(response.statusCode));
        }
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      // Network/timeout error: serve cached if available.
      if (cacheable) {
        final cached = cache.getTasks(appId);
        if (cached.isNotEmpty) {
          return ApiResult(data: cached, error: _friendlyError(e));
        }
      }
      return ApiResult.failure(_friendlyError(e));
    }
  }

  /// Server-side keyword search across active AND archived tasks
  /// (title, description and response fields).
  static Future<ApiResult<List<dynamic>>> searchAppTasks(int appId, String query) async {
    try {
      final uri = Uri.parse('$_base/api/apps/$appId/tasks/search')
          .replace(queryParameters: {'q': query});
      final response = await _getWithRetry(uri);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return ApiResult.success(decoded is List ? decoded : const []);
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  /// Absolute URL for a task attachment served by the API.
  static String taskAttachmentUrl(int appId, int taskId, int index) =>
      '$_base/api/apps/$appId/tasks/$taskId/attachments/$index';

  /// Download an attachment into the app cache and return the local path.
  /// The attachment endpoint requires the API key header, so an external
  /// viewer cannot fetch the URL itself — the bytes have to come through here.
  static Future<ApiResult<String>> downloadAttachment(
    String url, {
    required String filename,
  }) async {
    try {
      final uri = Uri.parse(url.startsWith('http') ? url : '$_base$url');
      final response = await http
          .get(uri, headers: authHeaders)
          .timeout(const Duration(seconds: 60));
      if (response.statusCode != 200) {
        return ApiResult.failure(_httpError(response.statusCode));
      }
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/attachments/$filename');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(response.bodyBytes);
      return ApiResult.success(file.path);
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<Map<String, dynamic>>> getAppTasksStatus(int appId) async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/apps/$appId/tasks/status'));
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> createAppTask({
    required int appId,
    required String title,
    String? description,
    String taskType = 'issue',
    String priority = 'normal',
    List<String>? attachments,
    List<int>? dependsOn,
  }) async {
    try {
      final body = <String, dynamic>{
        'title': title,
        'task_type': taskType,
        'priority': priority,
      };
      if (description != null && description.isNotEmpty) {
        body['description'] = description;
      }
      if (attachments != null && attachments.isNotEmpty) {
        body['attachments'] = attachments;
      }
      if (dependsOn != null && dependsOn.isNotEmpty) {
        body['depends_on'] = dependsOn;
      }
      final response = await http
          .post(
            Uri.parse('$_base/api/apps/$appId/tasks'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(Duration(seconds: attachments != null && attachments.isNotEmpty ? 120 : 10));
      if (response.statusCode == 200 || response.statusCode == 201) return _done('task_create', const ApiResult.success(true), milestone: 'first_task_created');
      // A rejected attachment (unsupported type, too large) comes back as a
      // 400 with a human-readable detail — show it instead of a bare code.
      if (response.statusCode == 400) {
        return ApiResult.failure(_detailOrHttpError(response, action: 'task_create'));
      }
      return ApiResult.failure(_httpError(response.statusCode, action: 'task_create'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'task_create'));
    }
  }

  static Future<ApiResult<bool>> updateAppTask(int appId, int taskId, Map<String, dynamic> updates) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$_base/api/apps/$appId/tasks/$taskId'),
            headers: _headers,
            body: jsonEncode(updates),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return const ApiResult.success(true);
      return ApiResult.failure(_httpError(response.statusCode, action: 'task_update'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'task_update'));
    }
  }

  static Future<ApiResult<bool>> deleteAppTask(int appId, int taskId) async {
    try {
      final response = await http
          .delete(Uri.parse('$_base/api/apps/$appId/tasks/$taskId'),
              headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 204) return _done('task_delete', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'task_delete'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'task_delete'));
    }
  }

  // ── Reports (in-game bug reports / suggestions) ──────────

  static Future<ApiResult<List<dynamic>>> getReports({String? status}) async {
    try {
      final params = <String, String>{};
      if (status != null && status.isNotEmpty) params['status'] = status;
      final uri = Uri.parse('$_base/api/reports')
          .replace(queryParameters: params.isNotEmpty ? params : null);
      final response = await _getWithRetry(uri);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return ApiResult.success(decoded is List ? decoded : const []);
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> updateReport(
      String reportId, Map<String, dynamic> updates) async {
    try {
      final response = await http
          .patch(Uri.parse('$_base/api/reports/$reportId'),
              headers: _headers, body: jsonEncode(updates))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return _done('report_update', const ApiResult.success(true), milestone: 'first_report_handled');
      return ApiResult.failure(_httpError(response.statusCode, action: 'report_update'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'report_update'));
    }
  }

  static Future<ApiResult<bool>> deleteReport(String reportId) async {
    try {
      final response = await http
          .delete(Uri.parse('$_base/api/reports/$reportId'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 204) {
        return _done('report_delete', const ApiResult.success(true));
      }
      return ApiResult.failure(_httpError(response.statusCode, action: 'report_delete'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'report_delete'));
    }
  }

  /// Force an immediate pull from the game-reports worker. Returns how many new
  /// reports landed.
  static Future<ApiResult<int>> pullReportsNow() async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/reports/pull'), headers: _headers)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final n = (decoded is Map && decoded['new'] is int) ? decoded['new'] as int : 0;
        return _done('reports_pull', ApiResult.success(n));
      }
      return ApiResult.failure(_detailOrHttpError(response, action: 'reports_pull'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'reports_pull'));
    }
  }

  // ── Notices (notes for the owner from automations) ───────

  static Future<ApiResult<List<dynamic>>> getNotices({bool unreadOnly = false}) async {
    try {
      final uri = Uri.parse('$_base/api/notices')
          .replace(queryParameters: unreadOnly ? {'unread': 'true'} : null);
      final response = await _getWithRetry(uri);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return ApiResult.success(decoded is List ? decoded : const []);
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> setNoticeRead(int noticeId, bool read) async {
    try {
      final response = await http
          .patch(Uri.parse('$_base/api/notices/$noticeId'),
              headers: _headers, body: jsonEncode({'read': read}))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return _done('notice_read', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'notice_read'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'notice_read'));
    }
  }

  static Future<ApiResult<bool>> deleteNotice(int noticeId) async {
    try {
      final response = await http
          .delete(Uri.parse('$_base/api/notices/$noticeId'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 204) {
        return _done('notice_delete', const ApiResult.success(true));
      }
      return ApiResult.failure(_httpError(response.statusCode, action: 'notice_delete'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'notice_delete'));
    }
  }

  /// Absolute URL for a report screenshot served by the API (needs authHeaders).
  static String reportShotUrl(String reportId, int index) =>
      '$_base/api/reports/$reportId/shot/$index';

  // Ideas
  static Future<ApiResult<List<dynamic>>> getIdeas({int? appId}) async {
    try {
      final params = <String, String>{};
      if (appId != null) params['app_id'] = appId.toString();
      final uri = Uri.parse('$_base/api/ideas')
          .replace(queryParameters: params.isNotEmpty ? params : null);
      final response = await _getWithRetry(uri);
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  /// [appId] matters: every project numbers its ideas from 1.
  static Future<ApiResult<bool>> deleteIdea(int ideaId, {required int appId}) async {
    try {
      final response = await http
          .delete(Uri.parse('$_base/api/ideas/$ideaId?app_id=$appId'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 204) return _done('idea_delete', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'idea_delete'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'idea_delete'));
    }
  }

  // Logs
  static Future<ApiResult<List<dynamic>>> getLogs({int? appId, int limit = 50}) async {
    try {
      final params = <String, String>{'limit': limit.toString()};
      if (appId != null) params['app_id'] = appId.toString();
      final uri = Uri.parse('$_base/api/logs')
          .replace(queryParameters: params);
      final response = await _getWithRetry(uri);
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<Map<String, dynamic>>> getAutomationStatus(int appId) async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/automations/$appId/status'));
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  // Create App
  static Future<ApiResult<Map<String, dynamic>>> createApp({
    required String name,
    String appType = 'flutter',
    String fixStrategy = 'claude',
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_base/api/apps'),
            headers: _headers,
            body: jsonEncode({
              'name': name,
              'app_type': appType,
              'fix_strategy': fixStrategy,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 201) {
        return _done('project_create', ApiResult.success(jsonDecode(response.body)), milestone: 'first_project_created');
      }
      return ApiResult.failure(_httpError(response.statusCode, action: 'project_create'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'project_create'));
    }
  }

  // GDD
  static Future<ApiResult<String>> getGdd(int appId) async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/apps/$appId/gdd'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResult.success((data['content'] as String?) ?? '');
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> updateGdd(int appId, String content) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_base/api/apps/$appId/gdd'),
            headers: _headers,
            body: jsonEncode({'content': content}),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) return _done('doc_save', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'doc_save'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'doc_save'));
    }
  }

  /// Fire-and-forget GDD enhance: triggers background enhance on server.
  static Future<ApiResult<bool>> enhanceGdd(int appId, String currentContent) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/apps/$appId/enhance'),
              headers: _headers,
              body: jsonEncode({'type': 'gdd'}))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) return _done('doc_enhance', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'doc_enhance'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'doc_enhance'));
    }
  }

  // Claude.md
  static Future<ApiResult<String>> getClaudeMd(int appId) async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/apps/$appId/claude-md'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResult.success((data['content'] as String?) ?? '');
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> updateClaudeMd(int appId, String content) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_base/api/apps/$appId/claude-md'),
            headers: _headers,
            body: jsonEncode({'content': content}),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) return _done('doc_save', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'doc_save'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'doc_save'));
    }
  }

  static Future<ApiResult<bool>> enhanceClaudeMd(int appId, String currentContent) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/apps/$appId/enhance'),
              headers: _headers,
              body: jsonEncode({'type': 'claude-md'}))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) return _done('doc_enhance', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'doc_enhance'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'doc_enhance'));
    }
  }

  // Agents.md
  static Future<ApiResult<String>> getAgentsMd(int appId) async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/apps/$appId/agents-md'));
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return ApiResult.success((data['content'] as String?) ?? '');
      }
      return ApiResult.failure(_detailOrHttpError(response));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> updateAgentsMd(int appId, String content) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_base/api/apps/$appId/agents-md'),
            headers: _headers,
            body: jsonEncode({'content': content}),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) return _done('doc_save', const ApiResult.success(true));
      return ApiResult.failure(_detailOrHttpError(response, action: 'doc_save'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'doc_save'));
    }
  }

  static Future<ApiResult<bool>> enhanceAgentsMd(int appId, String currentContent) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/apps/$appId/enhance'),
              headers: _headers,
              body: jsonEncode({'type': 'agents-md'}))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) return _done('doc_enhance', const ApiResult.success(true));
      return ApiResult.failure(_detailOrHttpError(response, action: 'doc_enhance'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'doc_enhance'));
    }
  }

  // Art Bible
  static Future<ApiResult<String>> getArtBible(int appId) async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/apps/$appId/art-bible'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResult.success((data['content'] as String?) ?? '');
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> updateArtBible(int appId, String content) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_base/api/apps/$appId/art-bible'),
            headers: _headers,
            body: jsonEncode({'content': content}),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) return _done('doc_save', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'doc_save'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'doc_save'));
    }
  }

  static Future<ApiResult<bool>> enhanceArtBible(int appId, String currentContent) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/apps/$appId/enhance'),
              headers: _headers,
              body: jsonEncode({'type': 'art-bible'}))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) return _done('doc_enhance', const ApiResult.success(true));
      return ApiResult.failure(_httpError(response.statusCode, action: 'doc_enhance'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'doc_enhance'));
    }
  }

  static Future<ApiResult<Map<String, dynamic>>> getEnhanceStatus(int appId) async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/apps/$appId/enhance/status'));
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body) as Map<String, dynamic>);
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  // Deploy / Build
  static Future<ApiResult<String>> deployApp(
    int appId, {
    String track = 'internal',
    String buildTarget = 'aab',
    bool upload = false,
  }) async {
    // Only that a build was accepted by the server, or why it was not - never
    // which app, which track, or any other detail of the work.
    try {
      final response = await http
          .post(
            Uri.parse('$_base/api/apps/$appId/deploy'),
            headers: _headers,
            body: jsonEncode({
              'track': track,
              'build_target': buildTarget,
              'upload': upload,
            }),
          )
          .timeout(const Duration(minutes: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return _done(
            'deploy',
            ApiResult.success(data['message']?.toString() ?? appL10n.buildStarted),
            milestone: 'first_build_queued');
      }
      // The server's own reason when it sent one; otherwise the cause in
      // plain words. A gateway error page is not JSON and never decoded as
      // an "invalid response".
      return ApiResult.failure(_detailOrHttpError(response, action: 'deploy'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'deploy'));
    }
  }

  /// Build targets the server can produce for this app's engine:
  /// `{app_type, targets: {key: label}}`.
  static Future<ApiResult<Map<String, dynamic>>> getBuildTargets(int appId) async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/apps/$appId/build-targets'));
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  /// Re-read the app's engine from disk: `{app_type, previous, changed}`.
  static Future<ApiResult<Map<String, dynamic>>> detectEngine(int appId) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/apps/$appId/detect-engine'), headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        return _done('engine_detect', ApiResult.success(jsonDecode(response.body)));
      }
      return ApiResult.failure(_detailOrHttpError(response, action: 'engine_detect'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'engine_detect'));
    }
  }

  static Future<ApiResult<Map<String, dynamic>>> getDeployStatus(int appId) async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/apps/$appId/deploy/status'));
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  /// Sends the last built bundle again, without a new build.
  static Future<ApiResult<bool>> retryUpload(int appId, String track) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_base/api/apps/$appId/deploy/retry-upload'),
            headers: _headers,
            body: jsonEncode({'track': track}),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) {
        return _done('upload_retry', const ApiResult.success(true));
      }
      return ApiResult.failure(
          _detailOrHttpError(response, action: 'upload_retry'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'upload_retry'));
    }
  }

  /// Looks for projects on the server's disk that AGB does not know yet.
  static Future<ApiResult<Map<String, dynamic>>> scanProjects() async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/apps/scan'), headers: _headers)
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) {
        return _done('projects_scan',
            ApiResult.success(jsonDecode(response.body) as Map<String, dynamic>));
      }
      return ApiResult.failure(
          _detailOrHttpError(response, action: 'projects_scan'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'projects_scan'));
    }
  }

  static Future<ApiResult<String>> cancelDeploy(int appId) async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/apps/$appId/deploy/cancel'), headers: _headers)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return _done('deploy_cancel', ApiResult.success(data['message']?.toString() ?? appL10n.buildCancelled));
      }
      return ApiResult.failure(_httpError(response.statusCode, action: 'deploy_cancel'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'deploy_cancel'));
    }
  }

  // Server Reset
  static Future<ApiResult<String>> resetServer() async {
    try {
      final response = await http
          .post(Uri.parse('$_base/api/reset'), headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return _done('server_reset', ApiResult.success(data['message']?.toString() ?? appL10n.serverResetDone));
      }
      return ApiResult.failure(_httpError(response.statusCode, action: 'server_reset'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'server_reset'));
    }
  }

  // Agent Chat
  static Future<ApiResult<Map<String, dynamic>>> askAgent({
    required String question,
    int? appId,
    String agent = 'claude',
    String? sessionId,
    List<Map<String, String>>? history,
    String? appContext,
    String? model,
    int? timeoutSeconds,
  }) async {
    try {
      final body = <String, dynamic>{
        'question': question,
        'agent': agent,
      };
      if (appId != null) body['app_id'] = appId;
      if (sessionId != null) body['session_id'] = sessionId;
      if (history != null && history.isNotEmpty) body['history'] = history;
      if (appContext != null) body['context'] = appContext;
      if (model != null) body['model'] = model;
      if (timeoutSeconds != null) body['timeout'] = timeoutSeconds;
      final response = await http
          .post(
            Uri.parse('$_base/api/chat'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(Duration(seconds: timeoutSeconds ?? 120));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return _done(
            'agent_chat',
            ApiResult.success(<String, dynamic>{
              'response': data['response']?.toString() ?? '',
              'session_id': data['session_id']?.toString(),
            }));
      }
      return ApiResult.failure(
          _httpError(response.statusCode, action: 'agent_chat'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'agent_chat'));
    }
  }

  // MCP Presets
  static Future<ApiResult<List<dynamic>>> getMcpPresets() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/mcp/presets'));
      if (response.statusCode == 200) {
        return ApiResult.success(jsonDecode(response.body));
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> enableMcpPreset(String name, {String? apiKey}) async {
    try {
      final body = <String, dynamic>{};
      if (apiKey != null && apiKey.isNotEmpty) body['api_key'] = apiKey;
      final response = await http
          .post(
            Uri.parse('$_base/api/mcp/presets/$name/enable'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return const ApiResult.success(true);
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  static Future<ApiResult<bool>> disableMcpPreset(String name) async {
    try {
      final response = await http
          .delete(Uri.parse('$_base/api/mcp/presets/$name'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return const ApiResult.success(true);
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

  // (Pipeline methods removed — moved to Pixel Guy project)
  // MARKER_DELETE_START

  // ── Game Studio Endpoints ──────────────────────────────────

  /// Create a Game Studio specialist task (design-review, code-review, balance-check)
  static Future<ApiResult<Map<String, dynamic>>> studioAction(int appId, String action) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_base/api/apps/$appId/studio/$action'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return _done('studio_review', ApiResult.success(jsonDecode(response.body)));
      }
      return ApiResult.failure(_httpError(response.statusCode, action: 'studio_review'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'studio_review'));
    }
  }

  /// Create a new project via Game Studio brainstorm
  static Future<ApiResult<Map<String, dynamic>>> studioBrainstorm({
    String concept = '',
    String genre = '',
    String platform = 'mobile',
    String appType = 'godot',
    String name = '',
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_base/api/studio/brainstorm'),
            headers: _headers,
            body: jsonEncode({
              'concept': concept,
              'genre': genre,
              'platform': platform,
              'app_type': appType,
              'name': name,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        return _done('project_brainstorm', ApiResult.success(jsonDecode(response.body)), milestone: 'first_project_created');
      }
      return ApiResult.failure(_httpError(response.statusCode, action: 'project_brainstorm'));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e, action: 'project_brainstorm'));
    }
  }

  /// List available Game Studio knowledge files
  static Future<ApiResult<List<dynamic>>> getStudioKnowledge() async {
    try {
      final response = await _getWithRetry(Uri.parse('$_base/api/studio/knowledge'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResult.success(data['files'] ?? []);
      }
      return ApiResult.failure(_httpError(response.statusCode));
    } catch (e) {
      return ApiResult.failure(_friendlyError(e));
    }
  }

}
