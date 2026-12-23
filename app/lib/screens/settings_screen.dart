import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../services/apple_auth_service.dart';
import '../config.dart';
import '../services/api_service.dart';
import '../services/app_state.dart';
import '../services/auth_service.dart';
import '../services/billing_service.dart';
import '../services/locale_service.dart';
import '../services/theme_service.dart';
import '../theme.dart';
import 'report_screen.dart';
import '../theme/palette.dart';
import '../services/lifecharger_analytics.dart';
import '../services/usage_events.dart';
import '../services/user_session.dart';
import 'users_screen.dart';
import '../widgets/settings/server_config_section.dart';
import '../l10n/app_localizations.dart';
import '../utils/l10n_labels.dart';
import '../widgets/app_toast.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  final _urlController = TextEditingController();
  final _workerUrlController = TextEditingController();
  bool _testing = false;
  bool? _connectionResult;
  String _version = '';
  bool _editingWorkerUrl = false;

  bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  final AuthService _auth = AuthService.instance;
  final BillingService _billing = BillingService.instance;
  bool _billingReady = false;
  bool _serverRunning = false;
  Process? _serverProcess;
  Map<String, dynamic>? _serverSettings;
  String? _serverSettingsPath;

  /// Store switches from the server (null while loading or when it could not be read).
  Map<String, bool>? _platforms;
  String? _platformsError;

  Future<void> _loadPlatforms() async {
    final r = await ApiService.getPlatforms();
    if (!mounted) return;
    setState(() {
      _platforms = r.ok ? r.data : null;
      _platformsError = r.ok ? null : r.error;
    });
  }

  Future<void> _setPlatform(String name, bool on) async {
    final before = _platforms;
    setState(() => _platforms = {...?_platforms, name: on});
    final r = name == 'apple' ? await ApiService.setPlatforms(apple: on) : await ApiService.setPlatforms(android: on);
    if (!mounted) return;
    setState(() {
      _platforms = r.ok ? r.data : before;
      _platformsError = r.ok ? null : r.error;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadPlatforms();
    _urlController.text = AppConfig.baseUrl;
    _workerUrlController.text = AppConfig.workerUrl;
    PackageInfo.fromPlatform().then((info) {
      if (mounted) {
        setState(() {
          _version = '${info.version}+${info.buildNumber}';
        });
      }
    });
    _auth.silentSignIn().then((_) {
      if (mounted) setState(() {});
    });
    if (_isDesktop) _loadServerSettings();
    _billing.initialize().then((_) {
      if (mounted) {
        setState(() => _billingReady = true);
      }
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    _workerUrlController.dispose();
    super.dispose();
  }

  String? _findSettingsPath() {
    final exeDir = File(Platform.resolvedExecutable).parent;
    final sep = Platform.pathSeparator;
    final rel = '${sep}server${sep}config${sep}settings.json';
    // Walk up to 8 levels from exe dir to find the project root
    Directory dir = exeDir;
    for (int i = 0; i < 8; i++) {
      final p = '${dir.path}$rel';
      if (File(p).existsSync()) return p;
      final parent = dir.parent;
      if (parent.path == dir.path) break; // reached filesystem root
      dir = parent;
    }
    return null;
  }

  Future<void> _loadServerSettings() async {
    final path = _findSettingsPath();
    if (path == null) return;
    try {
      final content = await File(path).readAsString();
      final json = jsonDecode(content) as Map<String, dynamic>;

      // Sync worker URL and server URL from settings.json into AppConfig
      // Always update from settings.json on desktop (settings.json is the source of truth)
      final workerUrl =
          (json['cloudflare'] as Map<String, dynamic>?)?['worker_url']
              as String? ??
          '';
      if (workerUrl.isNotEmpty) {
        await AppConfig.setWorkerUrl(workerUrl);
        await AppConfig.setBaseUrl(workerUrl);
        _workerUrlController.text = workerUrl;
        _urlController.text = workerUrl;
      }
      // Also sync API key from settings.json on desktop
      final apiKey =
          (json['security'] as Map<String, dynamic>?)?['api_key'] as String? ??
          '';
      if (apiKey.isNotEmpty) {
        await AppConfig.setApiKey(apiKey);
      }
      final host =
          (json['server'] as Map<String, dynamic>?)?['host'] as String? ??
          '0.0.0.0';
      final port = (json['server'] as Map<String, dynamic>?)?['port'] ?? 8000;
      final connectHost = (host == '0.0.0.0') ? 'localhost' : host;
      final serverUrl = 'http://$connectHost:$port';
      if (AppConfig.baseUrl.isEmpty) {
        await AppConfig.setBaseUrl(serverUrl);
        _urlController.text = serverUrl;
      }

      if (mounted) {
        setState(() {
          _serverSettings = json;
          _serverSettingsPath = path;
        });
      }
    } catch (e) {
      debugPrint('Failed to load server settings: $e');
    }
  }

  /// The app now talks to another server or with another key: fetch its data
  /// and the settings shown on this page.
  void _onServerChanged() {
    unawaited(context.read<AppState>().loadApps());
    unawaited(_loadPlatforms());
  }

  Future<void> _refreshPage() async {
    unawaited(UserSession.instance.refresh());
    await _loadPlatforms();
  }

  Future<void> _saveUrl() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;
    if (url == AppConfig.baseUrl) {
      AppToast.of(context).show(l10n.apiUrlSaved);
      return;
    }
    await AppConfig.setBaseUrl(url);
    if (mounted) {
      _onServerChanged();
      setState(() => _connectionResult = null);
      AppToast.of(context).show(l10n.apiUrlSaved);
    }
  }

  Future<void> _testConnection() async {
    HapticFeedback.lightImpact();
    setState(() {
      _testing = true;
      _connectionResult = null;
    });
    // The address in the field, saved or not: that is what the button is for.
    final result = await ApiService.canReach(_urlController.text);
    if (mounted) {
      setState(() {
        _testing = false;
        _connectionResult = result;
      });
      AppToast.of(context).show(
        result ? l10n.connectedSuccessfully : l10n.connectionFailed,
        error: !result,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: RefreshIndicator(
        color: AppColors.accent,
        onRefresh: _refreshPage,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomPadding),
          children: [
            _ThemePickerSection(),
            const SizedBox(height: 12),
            _LanguagePickerSection(),
            const SizedBox(height: 12),
            // Google Account card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.account_circle, color: AppColors.info),
                        SizedBox(width: 8),
                        Flexible(child: Text(
                          l10n.googleAccount,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        )),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_auth.isSignedIn) ...[
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundImage:
                                _auth.userPhoto != null
                                    ? NetworkImage(_auth.userPhoto!)
                                    : null,
                            child:
                                _auth.userPhoto == null
                                    ? const Icon(Icons.person, size: 28)
                                    : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _auth.userName ?? l10n.userFallback,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                if (_auth.userEmail != null)
                                  Text(
                                    _auth.userEmail!,
                                    style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 13,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await _auth.signOut();
                            if (mounted) setState(() {});
                          },
                          icon: const Icon(Icons.logout),
                          label: Text(l10n.signOut),
                        ),
                      ),
                    ] else ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () async {
                            try {
                              await _auth.signIn();
                            } catch (e) {
                              if (mounted) {
                                AppToast.of(
                                  context,
                                ).show(l10n.signInFailed(e), error: true);
                              }
                            }
                            if (mounted) setState(() {});
                          },
                          icon: const Icon(Icons.login),
                          label: Text(l10n.signInWithGoogle),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (AppleAuthService.instance.isSupported) ...[
              const SizedBox(height: 16),
              const _AppleAccountCard(),
            ],
            const SizedBox(height: 16),

            // API URL card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.cloud, color: AppColors.info),
                        SizedBox(width: 8),
                        Flexible(child: Text(
                          l10n.apiConnection,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        )),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _urlController,
                      decoration: InputDecoration(
                        hintText: 'http://localhost:8000',
                        prefixIcon: const Icon(Icons.link),
                        suffixIcon:
                            _connectionResult != null
                                ? Icon(
                                  _connectionResult!
                                      ? Icons.check_circle
                                      : Icons.error,
                                  color:
                                      _connectionResult!
                                          ? AppColors.success
                                          : AppColors.error,
                                )
                                : null,
                      ),
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _testing ? null : _testConnection,
                            icon:
                                _testing
                                    ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                    : const Icon(Icons.wifi_find),
                            label: Text(l10n.test),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _saveUrl,
                            icon: const Icon(Icons.save),
                            label: Text(l10n.save),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Server account: who this key is; admins manage users here.
            _buildAccountCard(),
            const SizedBox(height: 16),

            // Server Control (desktop only, admin)
            if (_isDesktop) AdminOnly(child: _buildServerControlCard()),

            // Server Configuration (all paths, desktop only, admin)
            if (_isDesktop)
              AdminOnly(
                child: Column(
                  children: [
                    ServerConfigSection(
                      serverSettings: _serverSettings,
                      settingsPath: _serverSettingsPath,
                      onReload: _loadServerSettings,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

            // Server Connection (Worker URL) card
            _buildServerConnectionCard(),
            const SizedBox(height: 16),

            // Donate card (mobile). Pays only through the store's in-app
            // purchase; while billing isn't ready the button is disabled and
            // never opens a link (owner 2026-12-03, both platforms).
            if (!_isDesktop)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.favorite, color: AppColors.accent),
                          SizedBox(width: 8),
                          Flexible(child: Text(
                            l10n.supportDevelopment,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          )),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.supportDevelopmentDesc,
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed:
                              (_billingReady && _billing.isAvailable)
                                  ? () async {
                                    HapticFeedback.lightImpact();
                                    try {
                                      await _billing.donate();
                                    } catch (e) {
                                      if (mounted) {
                                        AppToast.of(context).show(
                                          l10n.purchaseFailed(e),
                                          error: true,
                                        );
                                      }
                                    }
                                  }
                                  : null,
                          icon: const Icon(Icons.coffee),
                          label: Text(
                            (_billingReady && _billing.isAvailable)
                                ? l10n.buyMeACoffeeWithPrice(
                                  _billing.donatePrice ?? '',
                                )
                                : l10n.buyMeACoffee,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.warning,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      if (!(_billingReady && _billing.isAvailable)) ...[
                        const SizedBox(height: 6),
                        Text(
                          l10n.storeNotAvailable,
                          key: const Key('donate_store_unavailable'),
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            if (!_isDesktop) const SizedBox(height: 16),

            // Stores card (owner 12-08): which stores AGB builds for and uploads to.
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.storefront, color: AppColors.accent),
                        const SizedBox(width: 8),
                        Flexible(child: Text(l10n.storesTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(l10n.storesHint, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                    for (final (name, label, icon) in [
                      ('android', l10n.storeAndroid, Icons.android),
                      ('apple', l10n.storeApple, Icons.apple),
                    ])
                      SwitchListTile(
                        key: ValueKey('platform-$name'),
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(icon),
                        title: Text(label),
                        value: _platforms?[name] ?? true,
                        activeTrackColor: AppColors.accent,
                        onChanged: _platforms == null ? null : (v) => _setPlatform(name, v),
                      ),
                    if (_platformsError != null)
                      Text(_platformsError!, style: TextStyle(fontSize: 12, color: Colors.red.shade300)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Display preferences card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.palette, color: AppColors.accent),
                        SizedBox(width: 8),
                        Flexible(child: Text(
                          l10n.display,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        )),
                      ],
                    ),
                    const SizedBox(height: 4),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.showAppIcons),
                      subtitle: Text(
                        l10n.showAppIconsDesc,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      value: AppConfig.showAppIcons,
                      activeTrackColor: AppColors.accent,
                      onChanged: (value) async {
                        await AppConfig.setShowAppIcons(value);
                        if (mounted) setState(() {});
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Feedback card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.feedback_outlined, color: AppColors.accent),
                        const SizedBox(width: 8),
                        Flexible(child: Text(
                          l10n.feedback,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        )),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Anonymous usage reporting. The switch is owned by the
                    // analytics client: it persists the choice itself and
                    // drops its queue the moment it is switched off.
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.shareUsageStats),
                      subtitle: Text(
                        l10n.shareUsageStatsDesc,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      value: Analytics.instance.enabled,
                      activeTrackColor: AppColors.accent,
                      onChanged: (value) async {
                        await Analytics.setEnabled(value);
                        if (mounted) setState(() {});
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.bug_report_outlined),
                      title: Text(l10n.reportBugOrSuggestion),
                      subtitle: Text(
                        l10n.reportBugSubtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Usage.screen('report_form');
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ReportScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // About card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: AppColors.accent),
                        SizedBox(width: 8),
                        Flexible(child: Text(
                          l10n.about,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        )),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _aboutItem(l10n.aboutApp, 'AppManager Mobile'),
                    _aboutItem(
                      l10n.version,
                      _version.isEmpty ? '...' : _version,
                    ),
                    _aboutItem(l10n.backend, 'FastAPI'),
                    _aboutItem(l10n.developer, 'LifeCharger'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleServer() async {
    if (_serverRunning && _serverProcess != null) {
      _serverProcess!.kill();
      _serverProcess = null;
      setState(() => _serverRunning = false);
      if (mounted) {
        AppToast.of(context).show(l10n.serverStopped);
      }
      return;
    }

    // Find start_server.py relative to exe
    final exeDir = File(Platform.resolvedExecutable).parent;
    final sep = Platform.pathSeparator;
    final candidates = [
      '${exeDir.path}${sep}start_server.py',
      '${exeDir.parent.path}${sep}start_server.py',
      '${exeDir.parent.parent.path}${sep}start_server.py',
    ];

    String? scriptPath;
    for (final c in candidates) {
      if (File(c).existsSync()) {
        scriptPath = c;
        break;
      }
    }

    if (scriptPath == null) {
      if (mounted) {
        AppToast.of(context).show(l10n.startServerNotFound, error: true);
      }
      return;
    }

    try {
      _serverProcess = await Process.start('python', [
        scriptPath,
      ], mode: ProcessStartMode.detached);
      setState(() => _serverRunning = true);

      // Wait a moment then test connection
      await Future.delayed(const Duration(seconds: 3));
      final ok = await ApiService.healthCheck();
      if (mounted) {
        setState(() => _serverRunning = ok);
        AppToast.of(
          context,
        ).show(ok ? l10n.serverStarted : l10n.serverStartedHealthFailed);
      }
    } catch (e) {
      if (mounted) {
        AppToast.of(context).show(l10n.failedToStartServer(e), error: true);
      }
    }
  }

  /// Who this app is signed in to the server as; admins get "Manage users".
  Widget _buildAccountCard() {
    return ValueListenableBuilder<CurrentUser?>(
      valueListenable: UserSession.instance.user,
      builder: (context, user, _) {
        final isAdmin = user?.isAdmin ?? true;
        final role = isAdmin ? l10n.roleAdmin : l10n.roleMember;
        final name = (user?.name.isNotEmpty ?? false) ? user!.name : role;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isAdmin ? Icons.admin_panel_settings : Icons.person,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 8),
                    Flexible(child: Text(
                      l10n.agbAccountTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    )),
                  ],
                ),
                const SizedBox(height: 8),
                Text(l10n.signedInAs(name)),
                const SizedBox(height: 2),
                Text(
                  role,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
                if (isAdmin) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    key: const ValueKey('settings-manage-users'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.group),
                    title: Text(l10n.usersManage),
                    subtitle: Text(l10n.usersManageSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap:
                        () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const UsersScreen(),
                          ),
                        ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildServerControlCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _serverRunning ? Icons.dns : Icons.dns_outlined,
                  color: _serverRunning ? AppColors.success : Colors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  l10n.server,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                )),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color:
                        _serverRunning
                            ? AppColors.success.withAlpha(30)
                            : Colors.grey.withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _serverRunning ? l10n.running : l10n.stoppedLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _serverRunning ? AppColors.success : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _toggleServer,
                icon: Icon(_serverRunning ? Icons.stop : Icons.play_arrow),
                label: Text(
                  _serverRunning ? l10n.stopServer : l10n.startServer,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _serverRunning ? AppColors.error : AppColors.success,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServerConnectionCard() {
    final workerUrl = AppConfig.workerUrl;
    final hasWorkerUrl = workerUrl.isNotEmpty;

    if (_isDesktop) {
      // Windows/desktop: read-only display
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.cloud_sync, color: AppColors.info),
                  SizedBox(width: 8),
                  Flexible(child: Text(
                    l10n.serverConnection,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  )),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.workerUrl,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgDark,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade700),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        hasWorkerUrl ? workerUrl : l10n.notConfigured,
                        style: TextStyle(
                          fontFamily: hasWorkerUrl ? 'monospace' : null,
                          fontSize: 13,
                          color:
                              hasWorkerUrl
                                  ? Colors.white
                                  : Colors.grey.shade600,
                        ),
                      ),
                    ),
                    if (hasWorkerUrl)
                      IconButton(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: workerUrl));
                          AppToast.of(context).show(l10n.workerUrlCopied);
                        },
                        icon: const Icon(Icons.copy, size: 18),
                        color: Colors.grey.shade400,
                        tooltip: l10n.copy,
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(4),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hasWorkerUrl
                    ? l10n.workerUrlAutoDetected
                    : l10n.workerUrlSetHint,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),
              // Pairing QR code button (desktop only)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _showPairingQr,
                  icon: const Icon(Icons.qr_code, size: 20),
                  label: Text(l10n.showPairingQr),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.serverUrl,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgDark,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade700),
                ),
                child: Text(
                  AppConfig.baseUrl.isNotEmpty
                      ? AppConfig.baseUrl
                      : l10n.notConnected,
                  style: TextStyle(
                    fontFamily:
                        AppConfig.baseUrl.isNotEmpty ? 'monospace' : null,
                    fontSize: 13,
                    color:
                        AppConfig.baseUrl.isNotEmpty
                            ? Colors.white
                            : Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Android/mobile: editable worker URL
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cloud_sync, color: AppColors.info),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.serverConnection,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                // Pairing status badge
                Flexible(child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color:
                        AppConfig.isPaired
                            ? AppColors.success.withValues(alpha: 0.15)
                            : AppColors.warning.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AppConfig.isPaired ? Icons.lock : Icons.lock_open,
                        size: 14,
                        color:
                            AppConfig.isPaired
                                ? AppColors.success
                                : AppColors.warning,
                      ),
                      const SizedBox(width: 4),
                      Flexible(child: Text(
                        AppConfig.isPaired ? l10n.paired : l10n.notPaired,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color:
                              AppConfig.isPaired
                                  ? AppColors.success
                                  : AppColors.warning,
                        ),
                      )),
                    ],
                  ),
                )),
              ],
            ),
            const SizedBox(height: 12),
            // QR Scan pairing button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _scanQrToPair,
                icon: const Icon(Icons.qr_code_scanner, size: 20),
                label: Text(
                  AppConfig.isPaired ? l10n.rePairWithQr : l10n.scanQrToPair,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      AppConfig.isPaired
                          ? Colors.grey.shade700
                          : AppColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (!_editingWorkerUrl && hasWorkerUrl) ...[
              // Show current worker URL with Edit button
              Text(
                l10n.workerUrl,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgDark,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade700),
                ),
                child: Text(
                  workerUrl,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    _workerUrlController.text = workerUrl;
                    setState(() => _editingWorkerUrl = true);
                  },
                  icon: const Icon(Icons.edit, size: 18),
                  label: Text(l10n.editWorkerUrl),
                ),
              ),
            ] else ...[
              // Edit mode or no URL set
              TextField(
                controller: _workerUrlController,
                decoration: InputDecoration(
                  hintText: 'https://auto-game-builder.you.workers.dev',
                  prefixIcon: Icon(Icons.cloud),
                  labelText: l10n.workerUrl,
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.workerUrlHelp,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (_editingWorkerUrl)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => _editingWorkerUrl = false);
                        },
                        child: Text(l10n.cancel),
                      ),
                    ),
                  if (_editingWorkerUrl) const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _saveWorkerUrl,
                      icon: const Icon(Icons.save, size: 18),
                      label: Text(l10n.save),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.serverUrl,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.bgDark,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade700),
              ),
              child: Text(
                AppConfig.baseUrl.isNotEmpty
                    ? AppConfig.baseUrl
                    : l10n.notConnected,
                style: TextStyle(
                  fontFamily: AppConfig.baseUrl.isNotEmpty ? 'monospace' : null,
                  fontSize: 13,
                  color:
                      AppConfig.baseUrl.isNotEmpty
                          ? Colors.white
                          : Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPairingQr() {
    // Read API key from server settings.json (desktop only)
    final apiKey =
        (_serverSettings?['security'] as Map<String, dynamic>?)?['api_key']
            as String? ??
        '';
    final workerUrl =
        (_serverSettings?['cloudflare'] as Map<String, dynamic>?)?['worker_url']
            as String? ??
        '';

    if (apiKey.isEmpty) {
      AppToast.of(context).show(l10n.noApiKeyFound, error: true);
      return;
    }

    final pairData = base64Encode(
      utf8.encode(jsonEncode({'api_key': apiKey, 'worker_url': workerUrl})),
    );

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l10n.scanThisQr),
            content: SizedBox(
              width: 280,
              height: 280,
              child: Center(
                child: QrImageView(
                  data: pairData,
                  version: QrVersions.auto,
                  size: 260,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l10n.done),
              ),
            ],
          ),
    );
  }

  Future<void> _scanQrToPair() async {
    final result = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const _QrScanScreen()));
    if (result == null || !mounted) return;
    final ok = await AppConfig.applyPairingData(result);
    if (!mounted) return;
    if (ok) {
      Usage.used('pair_qr');
      // A new key may belong to another user: forget the old role and ask.
      await UserSession.instance.clear();
      unawaited(UserSession.instance.refresh());
      if (!mounted) return;
      _workerUrlController.text = AppConfig.workerUrl;
      _urlController.text = AppConfig.baseUrl;
      setState(() => _editingWorkerUrl = false);
      _onServerChanged();
      AppToast.of(context).show(l10n.pairedSuccessfully);
    } else {
      AppToast.of(context).show(l10n.invalidQrData, error: true);
    }
  }

  Future<void> _saveWorkerUrl() async {
    final url = _workerUrlController.text.trim();
    if (url.isEmpty) return;
    await AppConfig.setWorkerUrl(url);
    // On a phone this address is the connection itself; saving it alone
    // changed nothing.
    if (!_isDesktop) await AppConfig.setBaseUrl(url);
    if (mounted) {
      if (!_isDesktop) {
        _urlController.text = AppConfig.baseUrl;
        _onServerChanged();
      }
      setState(() => _editingWorkerUrl = false);
      AppToast.of(context).show(l10n.workerUrlSaved);
    }
  }

  Widget _aboutItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade400)),
          Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _ThemePickerSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.palette, color: AppColors.accent),
                const SizedBox(width: 8),
                Flexible(child: Text(
                  l10n.theme,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                )),
              ],
            ),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: ThemeService.instance,
              builder: (context, _) {
                final activeKey = ThemeService.instance.currentKey;
                return SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: AppPalette.all.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final p = AppPalette.all[i];
                      final selected = p.key == activeKey;
                      return _ThemePickerTile(
                        palette: p,
                        selected: selected,
                        onTap: () => ThemeService.instance.setTheme(p.key),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemePickerTile extends StatelessWidget {
  const _ThemePickerTile({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? palette.accent : Colors.white24;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 96,
        height: 120,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: palette.bgSidebar,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: selected ? 2 : 1),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _swatch(palette.bgDark),
                    const SizedBox(width: 4),
                    _swatch(palette.bgCard),
                    const SizedBox(width: 4),
                    _swatch(palette.accent),
                  ],
                ),
                const Spacer(),
                Text(
                  themeName(
                    AppLocalizations.of(context)!,
                    palette.key,
                    palette.displayName,
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color:
                        palette.brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            if (selected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: palette.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 14, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _swatch(Color color) {
    final borderColor =
        palette.brightness == Brightness.light
            ? Colors.black26
            : Colors.white24;
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor, width: 1),
      ),
    );
  }
}

class _LanguagePickerSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.language, color: AppColors.info),
                const SizedBox(width: 8),
                Flexible(child: Text(
                  l10n.language,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                )),
              ],
            ),
            const SizedBox(height: 8),
            ListenableBuilder(
              listenable: LocaleService.instance,
              builder: (context, _) {
                final active = LocaleService.instance.currentLocale;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final locale in LocaleService.supportedLocales)
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: ChoiceChip(
                          label: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 4,
                            ),
                            child: Text(
                              LocaleService.nameOf(locale),
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                          selected: locale == active,
                          onSelected:
                              (_) => LocaleService.instance.setLocale(locale),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen QR scanner for pairing.
class _QrScanScreen extends StatefulWidget {
  const _QrScanScreen();

  @override
  State<_QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<_QrScanScreen> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  bool _scanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanPairingQrTitle)),
      body: MobileScanner(
        onDetect: (capture) {
          if (_scanned) return;
          final barcode = capture.barcodes.firstOrNull;
          if (barcode?.rawValue == null) return;
          _scanned = true;
          Navigator.of(context).pop(barcode!.rawValue);
        },
      ),
    );
  }
}

/// Sign in with Apple in Settings (iPhone / Mac): sign in, sign out, and the
/// in-app account deletion App Store 5.1.1(v) asks for.
class _AppleAccountCard extends StatefulWidget {
  const _AppleAccountCard();

  @override
  State<_AppleAccountCard> createState() => _AppleAccountCardState();
}

class _AppleAccountCardState extends State<_AppleAccountCard> {
  final AppleAuthService _apple = AppleAuthService.instance;
  bool _busy = false;

  Future<void> _run(Future<void> Function() body) async {
    setState(() => _busy = true);
    try {
      await body();
    } catch (e) {
      if (mounted) {
        AppToast.of(
          context,
        ).show(AppLocalizations.of(context)!.signInFailed(e), error: true);
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l10n.deleteAccountTitle),
            content: Text(l10n.deleteAccountBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.error),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.deleteAccount),
              ),
            ],
          ),
    );
    if (ok != true || !mounted) return;
    await _run(() async {
      final deleted = await _apple.deleteAccount();
      if (deleted && mounted) AppToast.of(context).show(l10n.accountDeleted);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _apple,
      builder:
          (context, _) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.apple),
                      const SizedBox(width: 8),
                      Flexible(child: Text(
                        l10n.appleAccount,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      )),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.appleAccountHint,
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  if (_apple.isSignedIn) ...[
                    if (_apple.email != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _apple.email!,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : () => _run(_apple.signOut),
                        icon: const Icon(Icons.logout),
                        label: Text(l10n.signOut),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        key: const ValueKey('delete-apple-account'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                        ),
                        onPressed: _busy ? null : _delete,
                        icon: const Icon(Icons.delete_forever_outlined),
                        label: Text(l10n.deleteAccount),
                      ),
                    ),
                  ] else
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                        ),
                        onPressed:
                            _busy
                                ? null
                                : () => _run(() async => _apple.signIn()),
                        icon: const Icon(Icons.apple),
                        label: Text(l10n.signInWithApple),
                      ),
                    ),
                ],
              ),
            ),
          ),
    );
  }
}
