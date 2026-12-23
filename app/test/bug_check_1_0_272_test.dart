import 'dart:convert';
import 'dart:io';

import 'package:app_manager_mobile/config.dart';
import 'package:app_manager_mobile/l10n/app_localizations.dart';
import 'package:app_manager_mobile/screens/onboarding_screen.dart';
import 'package:app_manager_mobile/services/api_service.dart';
import 'package:app_manager_mobile/services/cache_service.dart';
import 'package:app_manager_mobile/services/drive_service.dart';
import 'package:app_manager_mobile/services/sync_service.dart';
import 'package:app_manager_mobile/widgets/app_build_card.dart';
import 'package:app_manager_mobile/widgets/settings/server_config_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bugs found in the check before 1.0.272. Each test failed before its fix.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('bug_check_test');
    Hive.init(dir.path);
    await CacheService.instance.openBoxes();
  });
  tearDownAll(() async {
    await Hive.close();
    dir.deleteSync(recursive: true);
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppConfig.setBaseUrl('http://agb.test');
  });

  Future<T> withServer<T>(
    Future<http.Response> Function(http.Request) answer,
    Future<T> Function() body,
  ) => http.runWithClient(body, () => MockClient(answer));

  Widget page(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  test('a Drive read that fails never overwrites the saved servers', () async {
    DriveService.headersForTest = {'Authorization': 'test'};
    addTearDown(() => DriveService.headersForTest = null);
    final writes = <String>[];
    await withServer((request) async {
      if (request.method != 'GET') writes.add(request.method);
      return http.Response('{}', request.method == 'GET' ? 503 : 200);
    }, () async {
      await expectLater(
        DriveService.instance.saveServer(
          ServerConnection(name: 'a', url: 'http://a', lastConnected: ''),
        ),
        throwsStateError,
      );
    });
    expect(writes, isEmpty);
  });

  test('a full refresh without a server keeps the saved copy', () async {
    await CacheService.instance.saveApps([
      {'id': 1, 'name': 'Kept'},
    ]);
    final ok = await withServer(
      (_) async => http.Response('', 503),
      () => SyncService.instance.sync(force: true),
    );
    expect(ok, isFalse);
    expect(CacheService.instance.getApps(), hasLength(1));
  });

  test('another server never shows the data of the one before', () async {
    await CacheService.instance.adoptServer('first');
    await CacheService.instance.saveApps([
      {'id': 1, 'name': 'Old server'},
    ]);
    expect(await CacheService.instance.adoptServer('first'), isFalse);
    expect(CacheService.instance.getApps(), hasLength(1));
    expect(await CacheService.instance.adoptServer('second'), isTrue);
    expect(CacheService.instance.getApps(), isEmpty);
  });

  test('deleting an idea names its app', () async {
    Uri? asked;
    await withServer((request) async {
      asked = request.url;
      return http.Response('{}', 200);
    }, () => ApiService.deleteIdea(3, appId: 7));
    expect(asked!.path, '/api/ideas/3');
    expect(asked!.queryParameters['app_id'], '7');
  });

  testWidgets('a lost connection does not turn a running build into a failed '
      'one, and a double tap starts one build', (tester) async {
    var starts = 0;
    var online = true;
    await withServer((request) async {
      final path = request.url.path;
      if (path.endsWith('/build-targets')) {
        return http.Response('{"targets": {"aab": "Android AAB"}}', 200);
      }
      if (path.endsWith('/deploy') && request.method == 'POST') {
        starts++;
        await Future<void>.delayed(const Duration(milliseconds: 300));
        return http.Response('{"ok": true}', 200);
      }
      if (!online) return http.Response('', 502);
      return http.Response(
        '{"phase": "building", "message": "Building"}',
        200,
      );
    }, () async {
      await tester.pumpWidget(
        page(AppBuildCard(appId: 1, appType: 'flutter', onDataReload: () {})),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      final l10n = AppLocalizations.of(
        tester.element(find.byType(AppBuildCard)),
      )!;
      final build = find.byIcon(Icons.rocket_launch);
      await tester.tap(build);
      await tester.pump(const Duration(milliseconds: 20));
      await tester.tap(build, warnIfMissed: false);
      await tester.pump(const Duration(seconds: 1));
      expect(starts, 1);

      online = false;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.textContaining(l10n.deployStatusUnreachable), findsOneWidget);
      expect(find.textContaining(l10n.failed), findsNothing);

      online = true;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.textContaining(l10n.deployStatusUnreachable), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 2));
    });
  });

  testWidgets('saving the server settings keeps nested values and what the '
      'server wrote meanwhile', (tester) async {
    final file = File('${dir.path}/settings.json');
    final opened = <String, dynamic>{
      'paths': {
        'tools_dir': 'old',
        'play_accounts': {'second': 'key.json'},
      },
    };
    // The server added a value after the card was opened.
    file.writeAsStringSync(
      jsonEncode({
        ...opened,
        'security': {'added': 'later'},
      }),
    );
    await tester.pumpWidget(
      page(
        ServerConfigSection(
          serverSettings: opened,
          settingsPath: file.path,
          onReload: () {},
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.edit));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'new');
    await tester.runAsync(() async {
      await tester.tap(find.byIcon(Icons.save));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump(const Duration(seconds: 5));
    final saved = jsonDecode(file.readAsStringSync()) as Map;
    expect(saved['paths'], {
      'tools_dir': 'new',
      'play_accounts': {'second': 'key.json'},
    });
    expect(saved['security'], {'added': 'later'});
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('back on a later setup page goes one page back', (tester) async {
    await AppConfig.setBaseUrl('');
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingScreen(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    PopScope<Object?> scope() =>
        tester.widget(find.byWidgetPredicate((w) => w is PopScope).first);
    expect(scope().canPop, isTrue);
    tester.widget<PageView>(find.byType(PageView)).controller!.jumpToPage(1);
    await tester.pump();
    expect(scope().canPop, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(scope().canPop, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
