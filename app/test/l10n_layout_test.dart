import 'dart:io';

import 'package:app_manager_mobile/l10n/app_localizations.dart';
import 'package:app_manager_mobile/screens/app_detail_screen.dart';
import 'package:app_manager_mobile/screens/chat_logs_screen.dart';
import 'package:app_manager_mobile/screens/chat_screen.dart';
import 'package:app_manager_mobile/screens/control_screen.dart';
import 'package:app_manager_mobile/screens/dashboard_screen.dart';
import 'package:app_manager_mobile/screens/issues_screen.dart';
import 'package:app_manager_mobile/screens/login_screen.dart';
import 'package:app_manager_mobile/screens/logs_screen.dart';
import 'package:app_manager_mobile/screens/notices_screen.dart';
import 'package:app_manager_mobile/screens/onboarding_screen.dart';
import 'package:app_manager_mobile/screens/report_screen.dart';
import 'package:app_manager_mobile/screens/settings_screen.dart';
import 'package:app_manager_mobile/screens/users_screen.dart';
import 'package:app_manager_mobile/services/app_state.dart';
import 'package:app_manager_mobile/services/cache_service.dart';
import 'package:app_manager_mobile/services/demo/demo_mode.dart';
import 'package:app_manager_mobile/services/locale_service.dart';
import 'package:app_manager_mobile/widgets/create_task_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every screen, on sample data, in the languages with the longest words and
/// in the right-to-left one: a small and a tall phone, 30% larger text and
/// real system bars. Nothing may run over its edge.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory cacheDir;

  setUpAll(() async {
    cacheDir = Directory.systemTemp.createTempSync('l10n_layout_test');
    Hive.init(cacheDir.path);
    await CacheService.instance.openBoxes();
    PackageInfo.setMockInitialValues(
      appName: 'Auto Game Builder',
      packageName: 'com.lifecharger.appmanager',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  // Not closed: a write the last screen started in the test's own clock would
  // never finish, and closing waits for it.
  tearDownAll(() => cacheDir.deleteSync(recursive: true));

  final languages = LocaleService.supportedLocales;
  const phones = {'small': Size(360, 640), 'tall': Size(412, 915)};

  final screens = <String, Widget Function()>{
    'login': () => const LoginScreen(),
    'onboarding': () => const OnboardingScreen(),
    'dashboard': () => const DashboardScreen(),
    'issues': () => const IssuesScreen(),
    'reports': () => const ChatLogsScreen(),
    'notices': () => const Scaffold(body: SafeArea(child: NoticesScreen())),
    'logs': () => const LogsScreen(),
    'control': () => const ControlScreen(),
    'chat': () => const ChatScreen(),
    'settings': () => const SettingsScreen(),
    'app detail': () => const AppDetailScreen(appId: 2),
    'app detail, not building': () => const AppDetailScreen(appId: 1),
    'report form': () => const ReportScreen(),
    'users': () => const UsersScreen(),
    'new task': () => const _TaskSheetHost(),
  };

  testWidgets('no screen runs over its edge', (tester) async {
    final all = <String>{};
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final state = AppState();
    // Once, before any screen: a cache write started in the test's own clock
    // blocks the cache for real-time work that comes after it.
    await http.runWithClient(
      () => tester.runAsync(() async {
        await DemoMode.enter();
        await state.loadApps();
      }),
      DemoMode.clientFactory,
    );
    for (final locale in languages) {
      for (final phone in phones.entries) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = phone.value;
        tester.view.padding = const FakeViewPadding(top: 32, bottom: 48);
        tester.view.viewPadding = const FakeViewPadding(top: 32, bottom: 48);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final at = '$locale ${phone.key}';

        final problems = <String>{};
        var screen = '';
        final previous = FlutterError.onError;
        FlutterError.onError = (details) {
          final text = details.toString();
          final where = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch(text);
          problems.add(
            '$at $screen: ${details.exceptionAsString().split('\n').first} '
            '${where?.group(0) ?? ''}',
          );
        };

        await http.runWithClient(() async {
          await tester.runAsync(() async {
            await LocaleService.instance.setLocale(locale);
          });
          for (final entry in screens.entries) {
            screen = entry.key;
            await tester.pumpWidget(
              ChangeNotifierProvider.value(
                key: ValueKey(screen),
                value: state,
                child: MaterialApp(
                  locale: locale,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: LocaleService.supportedLocales,
                  home: entry.value(),
                ),
              ),
            );
            for (var i = 0; i < 6; i++) {
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 5)),
              );
              await tester.pump(const Duration(milliseconds: 200));
            }
            final lists = find.byWidgetPredicate(
              (w) =>
                  w is Scrollable &&
                  axisDirectionToAxis(w.axisDirection) == Axis.vertical,
            );
            for (var i = 0; i < 14 && lists.evaluate().isNotEmpty; i++) {
              final position =
                  tester.state<ScrollableState>(lists.last).position;
              if (position.pixels >= position.maxScrollExtent) break;
              position.jumpTo(
                (position.pixels + 350).clamp(0, position.maxScrollExtent),
              );
              await tester.pump(const Duration(milliseconds: 50));
            }
          }
          await tester.pumpWidget(const SizedBox());
        }, DemoMode.clientFactory);
        FlutterError.onError = previous;
        all.addAll(problems);
      }
    }
    state.dispose();
    await tester.pump(const Duration(minutes: 2));
    expect(all, isEmpty, reason: all.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 12)));
}

class _TaskSheetHost extends StatefulWidget {
  const _TaskSheetHost();

  @override
  State<_TaskSheetHost> createState() => _TaskSheetHostState();
}

class _TaskSheetHostState extends State<_TaskSheetHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      CreateTaskSheet.show(context: context, appId: 1, onCreated: () {});
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
