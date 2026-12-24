import 'dart:convert';

import 'package:app_manager_mobile/l10n/app_localizations.dart';
import 'package:app_manager_mobile/models/report_model.dart';
import 'package:app_manager_mobile/screens/reports_screen.dart';
import 'package:app_manager_mobile/services/app_state.dart';
import 'package:app_manager_mobile/theme.dart';
import 'package:app_manager_mobile/theme/palette.dart';
import 'package:app_manager_mobile/widgets/system_bars.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('robots do not vote for games; older servers send no marks', () {
    ReportModel request(bool robot) => ReportModel.fromJson({
          'id': '$robot', 'app_name': 'A', 'category': 'game_request', 'robot': robot,
          'meta': {'game_request': {'picks': ['chess']}},
        });
    expect(tallyGameRequests([request(true), request(false)]).single.senders, 1);
    final old = ReportModel.fromJson({'id': 'x'});
    expect([old.isRobot, old.isTestBuild], [false, false]);
  });

  testWidgets('the robot is only under Robots, with its tags', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final asked = <String?>[];
    await http.runWithClient(() async {
      final state = AppState();
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ReportsScreen()),
        ),
      ));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('dark theme'), findsOneWidget);
      expect(find.text('More game modes'), findsNothing);

      await tester.tap(find.byKey(const Key('reports_filter_robots')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('More game modes'), findsOneWidget);
      expect(find.text('Test robot'), findsOneWidget);
      expect(find.text('Test build'), findsOneWidget);
      expect(find.textContaining('dark theme'), findsNothing);

      await tester.tap(find.text('Open'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('More game modes'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      state.dispose();
      expect(asked, ['open', 'robots', 'open']);
    }, () => MockClient((request) async {
      final status = request.url.queryParameters['status'];
      asked.add(status);
      return http.Response(jsonEncode([
        if (status == 'robots')
          {'id': 'r', 'app_name': 'Game', 'category': 'suggestion', 'message': 'More game modes',
            'status': 'open', 'robot': true, 'test_build': true}
        else
          {'id': 'p', 'app_name': 'Game', 'category': 'suggestion', 'message': 'A dark theme please',
            'status': 'open'},
      ]), 200);
    }));
  });

  for (final palette in AppPalette.all) {
    testWidgets('navigation bar follows the theme ${palette.key}, also under an app bar and on a second page',
        (tester) async {
      AppColors.applyPalette(palette);
      addTearDown(() => AppColors.applyPalette(AppPalette.navy));
      final dark = palette.brightness == Brightness.dark;
      void check() {
        final s = SystemChrome.latestStyle!;
        expect(s.systemNavigationBarColor, palette.bgSidebar);
        expect(s.systemNavigationBarIconBrightness, dark ? Brightness.light : Brightness.dark);
        expect(s.systemNavigationBarContrastEnforced, isFalse);
        expect(s.statusBarIconBrightness, dark ? Brightness.light : Brightness.dark);
      }

      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(SystemBars(
        child: MaterialApp(
          navigatorKey: nav,
          theme: buildAppTheme(),
          home: Scaffold(appBar: AppBar(title: const Text('a')), body: const SizedBox()),
        ),
      ));
      await tester.pumpAndSettle();
      check();
      nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('b'))));
      await tester.pumpAndSettle();
      check();
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }
}
