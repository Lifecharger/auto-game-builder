// The start intro: the shared part (timing, skip, short version, reduced
// motion, sound, places) with this game's look, and the launch screens in the
// look's colour.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_manager_mobile/services/lifecharger_intro.dart';
import 'package:app_manager_mobile/services/lifecharger_intro_look.dart';
import 'package:app_manager_mobile/theme.dart';
import 'package:app_manager_mobile/theme/palette.dart';
import 'package:app_manager_mobile/widgets/system_bars.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/electric_intro_look.dart';
import 'helpers/fake_audio.dart';

/// This game's look, noting what the shared part asks of it.
class SpyLook extends AssemblyIntroLook {
  int hits = 0, disposed = 0;
  double charge = 0;
  Size size = Size.zero;
  Rect mark = Rect.zero;
  final letters = <int, Rect>{};

  @override
  void hit(IntroFrame f) {
    hits++;
    super.hit(f);
  }

  @override
  void paintRing(Canvas canvas, IntroFrame f) {
    charge = f.charge;
    size = f.size;
    mark = Rect.fromCircle(
        center: f.center, radius: IntroMark.units / 2 * f.scale);
    super.paintRing(canvas, f);
  }

  @override
  void paintLetter(Canvas canvas, IntroFrame f, IntroLetter letter) {
    letters[letter.index] = letter.rect;
    super.paintLetter(canvas, f, letter);
  }

  @override
  void dispose() {
    disposed++;
    super.dispose();
  }
}

String today() {
  final now = DateTime.now();
  return '${now.year}-${now.month}-${now.day}';
}

Future<LifechargerIntroController> controller({bool full = true}) {
  SharedPreferences.setMockInitialValues(
      {if (!full) 'lc_intro_last_full_day': today()});
  return LifechargerIntroController.create();
}

const tick = Duration(milliseconds: 16);

/// Pumps until the intro is gone; how long that took.
Future<Duration> untilGone(
    WidgetTester tester, LifechargerIntroController intro) async {
  var time = Duration.zero;
  while (!intro.finished && time < const Duration(seconds: 10)) {
    await tester.pump(tick);
    time += tick;
  }
  await tester.pump();
  return time;
}

Future<void> pumpFor(WidgetTester tester, int milliseconds) async {
  for (var t = 0; t < milliseconds; t += tick.inMilliseconds) {
    await tester.pump(tick);
  }
}

void main() {
  late FakeAudio audio;
  setUp(() => audio = FakeAudio.install());

  /// The strike player is let go 2 s after the intro.
  void introTest(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        await body(tester);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
        // Letting a player go waits on a stream outside the test's clock.
        for (var i = 0; i < 20 && audio.alive.isNotEmpty; i++) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 5)));
          await tester.pump();
        }
        expect(audio.alive, isEmpty);
      });

  introTest('strikes into the attached app and removes itself', (tester) async {
    final intro = await controller();
    final look = SpyLook();
    expect(intro.full, isTrue);
    await tester.pumpWidget(LifechargerIntroHost(controller: intro, look: look));
    await pumpFor(tester, 320);
    expect(intro.finished, isFalse);
    expect(find.bySemanticsLabel('LifeCharger'), findsOneWidget);

    intro.attachApp(const Text('game'));
    await untilGone(tester, intro);
    expect(intro.finished, isTrue);
    expect(find.text('game'), findsOneWidget);
    expect(find.bySemanticsLabel('LifeCharger'), findsNothing);
    expect((look.hits, look.disposed), (1, 1));
  });

  test('the second launch of the day plays the short intro', () async {
    await controller();
    expect((await LifechargerIntroController.create()).full, isFalse);
  });

  introTest('is never longer than before, whatever the look', (tester) async {
    for (final look in [AssemblyIntroLook.new, ElectricIntroLook.new]) {
      for (final (full, most) in [(true, 3600), (false, 1900)]) {
        final intro = await controller(full: full);
        await tester.pumpWidget(LifechargerIntroHost(
            key: UniqueKey(), controller: intro, look: look()));
        intro.attachApp(const SizedBox());
        final time = await untilGone(tester, intro);
        expect(time.inMilliseconds, lessThan(most), reason: 'full: $full');
      }
    }
  });

  introTest('the ring shows real progress and waits for the app',
      (tester) async {
    final intro = await controller();
    final look = SpyLook();
    await tester.pumpWidget(LifechargerIntroHost(controller: intro, look: look));
    intro.progress = .45;
    await pumpFor(tester, 5000);
    expect(look.charge, closeTo(.45, .01));
    expect(look.hits, 0);
  });

  introTest('a tap skips it, but only once the app is ready', (tester) async {
    final intro = await controller();
    final look = SpyLook();
    await tester.pumpWidget(LifechargerIntroHost(controller: intro, look: look));
    await pumpFor(tester, 200);
    await tester.tapAt(const Offset(100, 100));
    await tester.pump(tick);
    expect(look.hits, 0);

    intro.attachApp(const SizedBox());
    await tester.pump(tick);
    await tester.tapAt(const Offset(100, 100));
    expect((await untilGone(tester, intro)).inMilliseconds, lessThan(700));
    expect(look.hits, 1);
  });

  introTest('reduced motion: one still picture, no sound, soon gone',
      (tester) async {
    final intro = await controller();
    final look = SpyLook();
    await tester.pumpWidget(MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: LifechargerIntroHost(controller: intro, look: look)));
    intro.soundEnabled = true;
    await pumpFor(tester, 100);
    expect(look.charge, 1);
    intro.attachApp(const SizedBox());
    expect((await untilGone(tester, intro)).inMilliseconds, lessThan(700));
    expect((look.hits, audio.starts), (0, 0));
  });

  introTest('sound follows the sound setting', (tester) async {
    for (final (on, starts) in [(false, 0), (true, 2)]) {
      audio.starts = 0;
      final intro = await controller();
      await tester.pumpWidget(LifechargerIntroHost(
          key: UniqueKey(), controller: intro, look: SpyLook()));
      intro.soundEnabled = on;
      await pumpFor(tester, 200);
      intro.attachApp(const SizedBox());
      await untilGone(tester, intro);
      expect(audio.starts, starts, reason: 'sound on: $on');
    }
  });

  for (final size in const [Size(320, 480), Size(360, 640), Size(412, 960)]) {
    for (final text in [1.0, 2.0]) {
      introTest(
          'clear of the system bars on ${size.width.toInt()}x'
          '${size.height.toInt()}, text $text', (tester) async {
        tester.view
          ..devicePixelRatio = 3
          ..physicalSize = size * 3
          ..viewPadding = const FakeViewPadding(top: 40 * 3, bottom: 48 * 3)
          ..padding = const FakeViewPadding(top: 40 * 3, bottom: 48 * 3);
        tester.platformDispatcher.textScaleFactorTestValue = text;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final look = SpyLook();
        await tester.pumpWidget(LifechargerIntroHost(
            controller: await controller(), look: look));
        await pumpFor(tester, 100);
        expect(look.size, size);
        final clear = Rect.fromLTRB(0, 40, size.width, size.height - 48);
        expect(look.letters, hasLength(11));
        for (final r in [look.mark, ...look.letters.values]) {
          expect(clear.contains(r.topLeft), isTrue, reason: '$r');
          expect(clear.contains(r.bottomRight), isTrue, reason: '$r');
        }
      });
    }
  }

  introTest('gives the system bars back to the app', (tester) async {
    const app = SystemUiOverlayStyle(statusBarIconBrightness: Brightness.dark);
    final intro = await controller(full: false);
    await tester.pumpWidget(LifechargerIntroHost(
        controller: intro, look: ElectricIntroLook(), appBars: app));
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
    intro.attachApp(const SizedBox());
    await untilGone(tester, intro);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
  });

  introTest('bar icons stay readable on the intro in a light theme',
      (tester) async {
    AppColors.applyPalette(AppPalette.light);
    addTearDown(() => AppColors.applyPalette(AppPalette.navy));
    final intro = await controller(full: false);
    final look = AssemblyIntroLook();
    await tester.pumpWidget(SystemBars(
        intro: intro,
        introColor: look.background,
        child: LifechargerIntroHost(controller: intro, look: look)));
    SystemUiOverlayStyle bars() => tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find.byType(AnnotatedRegion<SystemUiOverlayStyle>))
        .value;
    expect(bars().statusBarIconBrightness, Brightness.light);
    expect(bars().systemNavigationBarIconBrightness, Brightness.light);
    expect(bars().systemNavigationBarColor, look.background);
    intro.attachApp(const SizedBox());
    await untilGone(tester, intro);
    expect(bars().statusBarIconBrightness, Brightness.dark);
    expect(bars().systemNavigationBarColor, AppColors.bgSidebar);
  });

  test('the launch screens have the colour of the look', () {
    final paper = AssemblyIntroLook().background;
    final hex = paper.toARGB32().toRadixString(16).toUpperCase();
    const res = 'android/app/src/main/res';
    expect(File('$res/values/colors.xml').readAsStringSync(),
        contains('<color name="splash_background">#$hex</color>'));
    for (final v in ['values-v31', 'values-night-v31']) {
      expect(
          File('$res/$v/styles.xml').readAsStringSync(),
          contains('<item name="android:windowSplashScreenBackground">'
              '@color/splash_background</item>'));
    }
    final ios = RegExp(r'key="backgroundColor" red="([\d.]+)" green="([\d.]+)"'
            r' blue="([\d.]+)"')
        .firstMatch(File('ios/Runner/Base.lproj/LaunchScreen.storyboard')
            .readAsStringSync())!;
    expect(double.parse(ios[1]!), closeTo(paper.r, .002));
    expect(double.parse(ios[2]!), closeTo(paper.g, .002));
    expect(double.parse(ios[3]!), closeTo(paper.b, .002));
  });

  test('its two sounds are in the app', () {
    final look = AssemblyIntroLook();
    for (final sound in [look.chargeSound, look.strikeSound]) {
      expect(File('assets/$sound').lengthSync(), greaterThan(10000));
    }
  });
}
