import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';
import '../config.dart';
import '../services/auth_service.dart';
import '../services/apple_auth_service.dart';
import '../services/drive_service.dart';
import '../services/server_sync.dart';
import '../services/usage_events.dart';
import 'onboarding_screen.dart';
import '../widgets/app_toast.dart';
import '../widgets/demo_entry_button.dart';
import '../main.dart';
import '../l10n/app_localizations.dart';
import '../utils/store_policy.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // On platforms without Google Sign-In (Windows, Linux), skip to onboarding
    if (!AuthService.instance.isSupported) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateTo(const OnboardingScreen());
      });
    } else {
      // Where sign-in is unsupported this screen is replaced before anyone
      // sees it, so it only counts as shown on the other platforms.
      Usage.screen('login');
    }
  }

  void _navigateTo(Widget screen) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => screen),
      (_) => false,
    );
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // No short limit here: choosing an account, typing a password and the
      // second factor easily take longer than a few seconds.
      final account = await AuthService.instance.signIn();
      if (!mounted) return;
      if (account == null) {
        setState(() {
          _loading = false;
          _error = l10n.signInCancelled;
        });
        return;
      }

      Usage.used('google_sign_in');
      await _openSavedServer(DriveService.instance.loadServers);
    } catch (e) {
      Usage.fail('google_sign_in', Usage.causeOf(e));
      if (mounted) {
        setState(() {
          _loading = false;
          _error = l10n.signInFailed(e);
        });
      }
    }
  }

  /// After a sign-in: straight into the most recently used saved server, or
  /// the server setup when the account has none yet.
  /// When the saved list can't be read the sign-in still counts: say so and
  /// let the user enter the address.
  Future<void> _openSavedServer(
    Future<List<ServerConnection>> Function() load,
  ) async {
    var servers = <ServerConnection>[];
    try {
      servers = await load();
    } catch (e) {
      debugPrint('Saved servers could not be read: $e');
      if (mounted) {
        AppToast.of(context).show(l10n.savedServersUnavailable, error: true);
      }
    }
    if (!mounted) return;
    if (servers.isEmpty) {
      _navigateTo(const OnboardingScreen());
      return;
    }
    servers = [...servers]..sort((a, b) => b.lastConnected.compareTo(a.lastConnected));
    await AppConfig.setBaseUrl(servers.first.url);
    if (!mounted) return;
    _navigateTo(const MainShell());
  }

  Future<void> _signInWithApple() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final ok = await AppleAuthService.instance.signIn();
      if (!mounted) return;
      if (!ok) {
        setState(() {
          _loading = false;
          _error = l10n.signInCancelled;
        });
        return;
      }
      Usage.used('apple_sign_in');
      await _openSavedServer(ServerSync.loadServers);
    } catch (e) {
      Usage.fail('apple_sign_in', Usage.causeOf(e));
      if (mounted) {
        setState(() {
          _loading = false;
          _error = l10n.signInFailed(e);
        });
      }
    }
  }

  /// No account at all: AGB works the same, the server list just stays on
  /// this device.
  void _continueWithoutAccount() {
    Usage.used('no_account');
    _navigateTo(const OnboardingScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          // gorev #289: yatay modda / kisa ekranlarda sabit Column tasiyordu
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(
                      Icons.sports_esports,
                      size: 48,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // App name
                  Text(
                    l10n.appTitle,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Subtitle
                  Text(
                    l10n.loginTagline,
                    style: TextStyle(fontSize: 15, color: Colors.grey.shade400),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),

                  // Error message
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: AppColors.error,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: AppColors.error,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Sign in button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _loading ? null : _signInWithGoogle,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      icon:
                          _loading
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black54,
                                ),
                              )
                              : Image.network(
                                'https://developers.google.com/identity/images/g-logo.png',
                                width: 20,
                                height: 20,
                                errorBuilder:
                                    (_, __, ___) => const Icon(
                                      Icons.g_mobiledata,
                                      size: 24,
                                      color: Colors.blue,
                                    ),
                              ),
                      label: Text(
                        _loading ? l10n.signingIn : l10n.signInWithGoogle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  if (AppleAuthService.instance.isSupported) ...[
                    const SizedBox(height: 12),
                    // Sign in with Apple, as prominent as Google's (App Store 4.8)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        key: const ValueKey('sign-in-apple'),
                        onPressed: _loading ? null : _signInWithApple,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade700),
                          ),
                          elevation: 2,
                        ),
                        icon: const Icon(Icons.apple, size: 24),
                        label: Text(
                          l10n.signInWithApple,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  // No account: the full app, the server list stays on this device
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      key: const ValueKey('continue-without-account'),
                      onPressed: _loading ? null : _continueWithoutAccount,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.grey.shade600),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.person_off_outlined, size: 20),
                      label: Text(
                        l10n.continueWithoutAccount,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.continueWithoutAccountHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  const DemoEntryButton(),

                  const SizedBox(height: 32),

                  // GitHub link (not on iOS: the repo page has a sponsor button)
                  if (StorePolicy.showGitHubLink)
                    TextButton.icon(
                      onPressed:
                          () => launchUrl(
                            Uri.parse(
                              'https://github.com/Lifecharger/auto-game-builder',
                            ),
                            mode: LaunchMode.externalApplication,
                          ),
                      icon: const Icon(Icons.code, size: 18),
                      label: Text(l10n.viewOnGitHub),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey.shade500,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
