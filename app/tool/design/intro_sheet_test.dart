// ignore_for_file: invalid_use_of_visible_for_testing_member
// Renders the start intro at seven moments side by side, to look at it with a
// hard eye before it ships.
//
//   flutter test tool/design/intro_sheet_test.dart
//   sips -s format jpeg ../design/intro/sheet.png --out ../design/intro/sheet.jpg
//
// Also writes sheet_short.png (later launches of the day) and sheet_still.png
// (reduced motion, a small and a tall phone).
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_manager_mobile/services/lifecharger_intro.dart';
import 'package:app_manager_mobile/services/lifecharger_intro_look.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/helpers/fake_audio.dart';

LifechargerIntroLook makeLook() => AssemblyIntroLook();
const app = ColoredBox(color: Color(0xFF1A1A2E)); // what lies under the fade

const ratio = 1.5;
const phone = Size(360, 780);

/// The intro at each of [times] (seconds), as pictures. The app is ready from
/// the start, so the hit comes as early as it can.
Future<List<ui.Image>> frames(WidgetTester tester, List<double> times,
    {Size size = phone, bool full = true, bool still = false}) async {
  tester.view
    ..devicePixelRatio = ratio
    ..physicalSize = size * ratio;
  final now = DateTime.now();
  SharedPreferences.setMockInitialValues({
    if (!full) 'lc_intro_last_full_day': '${now.year}-${now.month}-${now.day}',
  });
  final intro = await LifechargerIntroController.create();
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(
    key: key,
    child: MediaQuery(
      data: MediaQueryData(
          size: size, devicePixelRatio: ratio, disableAnimations: still),
      child: LifechargerIntroHost(
          controller: intro, look: makeLook(), random: math.Random(7)),
    ),
  ));
  intro.attachApp(app);
  final shots = <ui.Image>[];
  var t = 0.0;
  const tick = 1 / 60;
  for (final at in times) {
    while (t < at) {
      await tester.pump(const Duration(microseconds: 16667));
      t += tick;
    }
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    shots.add((await tester.runAsync(() => box.toImage(pixelRatio: ratio)))!);
  }
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
  return shots;
}

Future<void> save(
    WidgetTester tester, String name, List<ui.Image> shots) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  var x = 0.0, height = 0;
  for (final s in shots) {
    canvas.drawImage(s, Offset(x, 0), Paint());
    x += s.width + 6;
    height = math.max(height, s.height);
  }
  final picture = recorder.endRecording();
  await tester.runAsync(() async {
    final image = await picture.toImage(x.round() - 6, height);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('../design/intro/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUp(FakeAudio.install);
  setUpAll(() async {
    final font = File('assets/lifecharger_intro/BigShouldersDisplay-Black.ttf')
        .readAsBytesSync();
    await (FontLoader('BigShouldersDisplay')
          ..addFont(Future.value(ByteData.sublistView(font))))
        .load();
  });

  testWidgets('full', (tester) async {
    addTearDown(tester.view.reset);
    // The intro starts to fade at about 3.1 s.
    await save(tester, 'sheet',
        await frames(tester, const [.5, 1.27, 1.87, 2.0, 2.27, 2.83, 3.1]));
  });

  testWidgets('short', (tester) async {
    addTearDown(tester.view.reset);
    await save(tester, 'sheet_short',
        await frames(tester, const [.2, .5, .7, .8, .95, 1.1, 1.2], full: false));
  });

  testWidgets('still', (tester) async {
    addTearDown(tester.view.reset);
    await save(tester, 'sheet_still', [
      ...await frames(tester, const [.1], still: true),
      ...await frames(tester, const [.1],
          still: true, size: const Size(320, 480)),
      ...await frames(tester, const [.1],
          still: true, size: const Size(360, 860)),
      ...await frames(tester, const [.1],
          still: true, size: const Size(700, 860)),
    ]);
  });
}
