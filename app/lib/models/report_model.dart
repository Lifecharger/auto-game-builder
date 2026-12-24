import '../services/app_l10n.dart';
/// An in-game bug report / suggestion pulled from the game-reports worker.
class ReportModel {
  final String id;
  final int? appId;
  final String appName;
  final String package;
  final String category; // bug | suggestion | other | game_request
  final String message;
  final String appVersion;
  final String platform;
  final String installId;
  final int shotCount;
  final String status; // open | closed
  final String receivedAt; // epoch ms as text, from the worker
  final String pulledAt;
  final String closedAt;
  final Map<String, dynamic> meta; // device brand/model, os version, sdk, ...
  final String _contactEmail;

  /// Sent by Google's automatic pre-launch test, not by a person.
  final bool isRobot;

  /// The version was only on test tracks when the report was sent.
  final bool isTestBuild;

  const ReportModel({
    required this.id,
    this.appId,
    this.appName = '',
    this.package = '',
    this.category = 'other',
    this.message = '',
    this.appVersion = '',
    this.platform = '',
    this.installId = '',
    this.shotCount = 0,
    this.status = 'open',
    this.receivedAt = '',
    this.pulledAt = '',
    this.closedAt = '',
    this.meta = const {},
    String contactEmail = '',
    this.isRobot = false,
    this.isTestBuild = false,
  }) : _contactEmail = contactEmail;

  bool get isOpen => status != 'closed';

  /// Best-effort display name for the source app.
  String get appLabel => appName.isNotEmpty ? appName : (package.isNotEmpty ? package : appL10n.unknownApp);

  String _metaStr(String key) {
    final v = meta[key];
    return v == null ? '' : v.toString();
  }

  /// e.g. "Samsung SM-G991B" — brand/manufacturer + model, de-duplicated.
  String get deviceLabel {
    final brand = _metaStr('brand').isNotEmpty ? _metaStr('brand') : _metaStr('manufacturer');
    final model = _metaStr('model');
    final parts = <String>[];
    if (brand.isNotEmpty) parts.add(_cap(brand));
    if (model.isNotEmpty && model.toLowerCase() != brand.toLowerCase()) parts.add(model);
    return parts.join(' ');
  }

  /// e.g. "Android 14 (API 34)" or "iOS 17.2".
  String get osLabel {
    final os = _metaStr('os_version');
    final sdk = _metaStr('sdk_int');
    if (os.isEmpty) return '';
    final base = platform == 'ios' ? 'iOS $os' : 'Android $os';
    return sdk.isNotEmpty ? '$base (API $sdk)' : base;
  }

  /// The reply address the reporter typed (optional on the form), or ''.
  /// The server sends it top-level; older servers only carry it in meta.
  String get contactEmail =>
      _contactEmail.isNotEmpty ? _contactEmail : _metaStr('contact_email');

  /// A "which game should we add?" vote from a game-collection app (2026-12-18).
  bool get isGameRequest => category == 'game_request';

  Map<String, dynamic> get _gameRequest {
    final v = meta['game_request'];
    return v is Map ? Map<String, dynamic>.from(v) : const {};
  }

  /// The picked game ids, e.g. ['mahjong', 'gin_rummy'].
  List<String> get requestedGames {
    final v = _gameRequest['picks'];
    if (v is! List) return const [];
    return v.map((e) => '$e'.trim()).where((e) => e.isNotEmpty).toList();
  }

  /// What the player typed under "Something else", or ''.
  String get requestNote => '${_gameRequest['text'] ?? ''}'.trim();

  static String _cap(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  static int _asInt(dynamic v) {
    if (v is int) return v;
    return int.tryParse('$v') ?? 0;
  }

  factory ReportModel.fromJson(Map<String, dynamic> j) => ReportModel(
        id: (j['id'] ?? '').toString(),
        appId: j['app_id'] is int ? j['app_id'] as int : null,
        appName: (j['app_name'] ?? '').toString(),
        package: (j['package'] ?? '').toString(),
        category: (j['category'] ?? 'other').toString(),
        message: (j['message'] ?? '').toString(),
        appVersion: (j['app_version'] ?? '').toString(),
        platform: (j['platform'] ?? '').toString(),
        installId: (j['install_id'] ?? '').toString(),
        shotCount: _asInt(j['shot_count']),
        status: (j['status'] ?? 'open').toString(),
        receivedAt: (j['received_at'] ?? '').toString(),
        pulledAt: (j['pulled_at'] ?? '').toString(),
        closedAt: (j['closed_at'] ?? '').toString(),
        meta: (j['meta'] is Map) ? Map<String, dynamic>.from(j['meta'] as Map) : const {},
        contactEmail: (j['contact_email'] ?? '').toString(),
        isRobot: j['robot'] == true,
        isTestBuild: j['test_build'] == true,
      );
}

/// One app's game requests: votes per picked game (most first) and the notes.
class GameRequestTally {
  final String app;
  final int senders;
  final List<MapEntry<String, int>> votes;
  final List<String> notes; // newest first
  const GameRequestTally(this.app, this.senders, this.votes, this.notes);
}

/// "gin_rummy" -> "Gin Rummy".
String gameIdLabel(String id) => id
    .split(RegExp(r'[_\s]+'))
    .where((w) => w.isNotEmpty)
    .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');

/// Groups the game requests of real players by app, the app with the most
/// requests first.
List<GameRequestTally> tallyGameRequests(List<ReportModel> reports) {
  final byApp = <String, List<ReportModel>>{};
  for (final r in reports.where((r) => r.isGameRequest && !r.isRobot)) {
    byApp.putIfAbsent(r.appLabel, () => []).add(r);
  }
  final out = <GameRequestTally>[];
  byApp.forEach((app, rs) {
    final counts = <String, int>{};
    for (final r in rs) {
      for (final g in r.requestedGames.toSet()) {
        counts[g] = (counts[g] ?? 0) + 1;
      }
    }
    final votes = counts.entries.toList()
      ..sort((a, b) =>
          b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key));
    final newest = [...rs]
      ..sort((a, b) => (int.tryParse(b.receivedAt) ?? 0)
          .compareTo(int.tryParse(a.receivedAt) ?? 0));
    final notes = newest
        .map((r) => r.requestNote.isNotEmpty
            ? r.requestNote
            : (r.requestedGames.isEmpty ? r.message.trim() : ''))
        .where((n) => n.isNotEmpty)
        .toList();
    out.add(GameRequestTally(app, rs.length, votes, notes));
  });
  out.sort((a, b) =>
      b.senders != a.senders ? b.senders.compareTo(a.senders) : a.app.compareTo(b.app));
  return out;
}
