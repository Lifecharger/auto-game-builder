import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'lifecharger_intro.dart';

const _blueprint = Color(0xFF0F3460);
const _ink = Color(0xFF0A1B33);
const _coral = Color(0xFFE94560);
const _coralDark = Color(0xFFA9264A);
const _coralLight = Color(0xFFFF8C9B);
const _amber = Color(0xFFFFC93C);
const _steel = Color(0xFFE9EFF7);
const _steelDark = Color(0xFF9FB3CB);
const _line = Color(0x8CCFE4FF);
const _fineLine = Color(0x1FCFE4FF);
const _fullTurn = math.pi * 2;

double _clamp(double x, [double lo = 0, double hi = 1]) =>
    x < lo ? lo : (x > hi ? hi : x);

double _easeOut(double p) => 1 - math.pow(1 - _clamp(p), 3).toDouble();

double _easeInOut(double p) {
  final x = _clamp(p);
  return x * x * (3 - 2 * x);
}

/// Draws one and the same shape twice: as a line on the plan, or built.
class _Pen {
  const _Pen(this.canvas, {required this.built, this.width = 1});

  final Canvas canvas;
  final bool built;
  final double width;

  void path(Path p, Color color) => canvas.drawPath(
      p,
      built
          ? (Paint()..color = color)
          : (Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..strokeJoin = StrokeJoin.round
            ..color = _line));

  void rect(double x, double y, double w, double h, Color color,
          [double r = 0]) =>
      path(
          Path()
            ..addRRect(RRect.fromRectAndRadius(
                Rect.fromLTWH(x, y, w, h), Radius.circular(r))),
          color);

  void circle(double x, double y, double r, Color color) => path(
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)), color);

  void poly(List<Offset> points, Color color) =>
      path(Path()..addPolygon(points, true), color);
}

/// Where the two belts run, in logical pixels.
class _Lanes {
  _Lanes(IntroFrame f) {
    final markTop = f.center.dy - 232 * f.scale;
    final wordBottom = f.center.dy + 345 * f.scale;
    final below = f.size.height - wordBottom;
    phone = math.max(24, math.min(170, math.min(markTop * .56, below * .56)));
    pitch = phone * .84;
    topBelt = markTop - belt * 1.5;
    bottomBelt = wordBottom + (below - phone - belt) * .42 + phone;
  }

  late final double phone, pitch, topBelt, bottomBelt;
  double get belt => phone * .15;
}

/// The app's start intro: a blueprint gets built. Two robot arms set the ring
/// plate by plate, blocks stack up inside the bolt. At the hit the mark is
/// pressed like a button and the build runs through the whole plan: the drawn
/// phones on the drawn belts become real ones, each with a game on its screen,
/// and the line starts to move.
class AssemblyIntroLook extends LifechargerIntroLook {
  @override
  Color get background => _blueprint;
  @override
  String get chargeSound => 'lifecharger_intro/lc_intro_charge.m4a';
  @override
  String get strikeSound => 'lifecharger_intro/lc_intro_strike.m4a';
  @override
  double get shake => 5;

  // ---- Plan and hall ----

  Size _size = Size.zero;
  _Lanes? _lanes;
  IntroPicture? _plan, _hall, _drawnLine, _builtLine;

  void _layOut(IntroFrame f) {
    if (_lanes != null && _size == f.size) return;
    _freeScreen();
    _size = f.size;
    final lanes = _lanes = _Lanes(f);
    // A little larger than the screen, so the shake shows no edge.
    final all = (Offset.zero & f.size).inflate(shake);
    _plan = IntroPicture(
        all, (c) => _drawPlan(c, all, f.center, f.scale));
    _hall = IntroPicture(all, (c) => _drawHall(c, all, f.center, lanes));
    final strip = Rect.fromLTRB(0, -lanes.phone * 1.08,
        lanes.pitch * _games, lanes.belt * 1.25);
    _drawnLine =
        IntroPicture(strip, (c) => _drawLine(c, lanes, built: false));
    _builtLine = IntroPicture(strip, (c) => _drawLine(c, lanes, built: true));
  }

  void _freeScreen() {
    for (final p in [_plan, _hall, _drawnLine, _builtLine]) {
      p?.dispose();
    }
  }

  /// How far the build has run from the mark to the edges, 0..1.
  double _built(IntroFrame f) => !f.struck
      ? 0
      : _easeInOut((f.sinceHit - .06) / (f.full ? .55 : .32));

  @override
  void paintBackground(Canvas canvas, IntroFrame f) {
    _layOut(f);
    // Twice is sharp enough here, and half the memory of three times.
    final res = math.min(f.pixelRatio, 2.0);
    final p = _built(f);
    canvas
      ..save()
      ..translate(f.shake.dx * .5, f.shake.dy * .5);
    if (p < 1) {
      _plan!.paint(canvas, res);
      _paintLanes(canvas, f, _drawnLine!, res);
    }
    if (p > 0) {
      final up = f.center.dy * p + shake;
      final down = (f.size.height - f.center.dy) * p + shake;
      final area = Rect.fromLTRB(-shake, f.center.dy - up,
          f.size.width + shake, f.center.dy + down);
      canvas
        ..save()
        ..clipRect(area);
      _hall!.paint(canvas, res);
      _paintLanes(canvas, f, _builtLine!, res);
      canvas.restore();
      if (p < 1) {
        for (final y in [area.top, area.bottom]) {
          canvas
            ..drawRect(
                Rect.fromLTRB(area.left, y - 7, area.right, y + 7), _haloPaint)
            ..drawRect(Rect.fromLTRB(area.left, y - 1.5, area.right, y + 1.5),
                _buildPaint);
        }
      }
    }
    canvas.restore();
  }

  static final _haloPaint = Paint()..color = const Color(0x4DFFC93C);
  static final _buildPaint = Paint()..color = const Color(0xFFFFF1C2);

  void _paintLanes(
      Canvas canvas, IntroFrame f, IntroPicture line, double res) {
    final lanes = _lanes!;
    // The line stands while it is a plan and rolls once it is built.
    final s = f.still ? 0.0 : math.max(0.0, f.sinceHit - .2);
    final way = lanes.phone * .5 * (s - (1 - math.exp(-3 * s)) / 3);
    final length = line.bounds.width;
    void lane(double y, double shift) {
      var x = shift % length - length;
      canvas
        ..save()
        ..translate(x, y);
      for (; x < f.size.width + shake; x += length) {
        line.paint(canvas, res);
        canvas.translate(length, 0);
      }
      canvas.restore();
    }

    lane(lanes.topBelt, way + f.size.width / 2);
    lane(lanes.bottomBelt, -way + f.size.width / 2 + lanes.pitch * 2.5);
  }

  static void _drawPlan(Canvas c, Rect area, Offset centre, double unit) {
    c.drawRect(area, Paint()..color = _blueprint);
    final fine = Path(), major = Path();
    final step = 26 * unit;
    void rule(double from, double to, void Function(Path p, double at) add) {
      for (var i = (from / step).floor(); i * step < to; i++) {
        add(i % 5 == 0 ? major : fine, i * step);
      }
    }

    rule(area.left - centre.dx, area.right - centre.dx, (p, at) {
      p
        ..moveTo(centre.dx + at, area.top)
        ..lineTo(centre.dx + at, area.bottom);
    });
    rule(area.top - centre.dy, area.bottom - centre.dy, (p, at) {
      p
        ..moveTo(area.left, centre.dy + at)
        ..lineTo(area.right, centre.dy + at);
    });
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7;
    c
      ..drawPath(fine, paint..color = const Color(0x12CFE4FF))
      ..drawPath(major, paint..color = _fineLine);
  }

  static void _drawHall(Canvas c, Rect area, Offset centre, _Lanes lanes) {
    c.drawRect(
        area,
        Paint()
          ..shader = ui.Gradient.linear(area.topCenter, area.bottomCenter,
              const [Color(0xFF2F86B8), Color(0xFF1C5F94), Color(0xFF17487A)],
              const [0, .5, 1]));
    // Wall panels.
    final seam = Paint()
      ..strokeWidth = 1.2
      ..color = const Color(0x1F08203E);
    final panel = lanes.phone * 1.15;
    for (var x = centre.dx - panel * 20.5; x < area.right; x += panel) {
      c.drawLine(Offset(x, area.top), Offset(x, area.bottom), seam);
    }
    // Lamps over the upper belt, light falling on the line.
    final gap = math.max(panel * 1.5, area.width / 6);
    final n = (area.width / 2 / gap).ceil();
    for (var i = -n; i <= n; i++) {
      final x = centre.dx + i * gap;
      final cone = Path()
        ..moveTo(x - gap * .1, area.top)
        ..lineTo(x + gap * .1, area.top)
        ..lineTo(x + gap * .52, lanes.topBelt)
        ..lineTo(x - gap * .52, lanes.topBelt)
        ..close();
      c.drawPath(
          cone,
          Paint()
            ..shader = ui.Gradient.linear(
                Offset(x, area.top),
                Offset(x, lanes.topBelt),
                const [Color(0x73FFF1C2), Color(0x0DFFF1C2)]));
    }
    // The floor under the lower belt.
    final floor = lanes.bottomBelt + lanes.belt * 1.6;
    c
      ..drawRect(Rect.fromLTRB(area.left, floor, area.right, area.bottom),
          Paint()..color = const Color(0xFF123A63))
      ..drawRect(
          Rect.fromLTRB(area.left, floor, area.right, floor + 2),
          Paint()..color = const Color(0x40CFE4FF));
    // Legs of the lower belt.
    for (var i = -12; i <= 12; i++) {
      final x = centre.dx + (i + .5) * lanes.phone * 1.7;
      c.drawRect(
          Rect.fromLTWH(x, lanes.bottomBelt, lanes.belt * .55,
              floor - lanes.bottomBelt + lanes.belt * .8),
          Paint()..color = _ink);
    }
  }

  // ---- The line: phones with games, on a belt ----

  static const _games = 6;

  static void _drawLine(Canvas c, _Lanes lanes, {required bool built}) {
    final length = lanes.pitch * _games, belt = lanes.belt;
    final line = math.max(1.0, belt * .08);
    if (built) {
      c
        ..drawRect(Rect.fromLTWH(-1, 0, length + 2, belt),
            Paint()..color = const Color(0xFF14243B))
        ..drawRect(Rect.fromLTWH(-1, 0, length + 2, belt * .2),
            Paint()..color = _amber);
    } else {
      final p = Paint()
        ..strokeWidth = line
        ..color = _line;
      c
        ..drawLine(Offset(-1, line / 2), Offset(length + 1, line / 2), p)
        ..drawLine(Offset(-1, belt), Offset(length + 1, belt), p);
    }
    final marks = Paint()
      ..strokeWidth = built ? belt * .16 : line
      ..color = built ? const Color(0xFF3B5474) : _line;
    const treads = _games * 5;
    for (var i = 0; i < treads; i++) {
      final x = (i + .35) * length / treads;
      c.drawLine(
          Offset(x, belt * .82), Offset(x + belt * .3, belt * .38), marks);
    }
    for (var i = 0; i < _games; i++) {
      c
        ..save()
        ..translate((i + .5) * lanes.pitch, 0)
        ..scale(lanes.phone / 100);
      _drawPhone(
          _Pen(c, built: built, width: math.max(.9, 90 / lanes.phone)), i);
      c.restore();
    }
  }

  /// A phone 54 wide and 100 high, standing on the origin.
  static void _drawPhone(_Pen pen, int game) {
    const screen = Rect.fromLTRB(-23, -93, 23, -7);
    pen.rect(-27, -100, 54, 100, _ink, 9);
    final c = pen.canvas
      ..save()
      ..clipRRect(
          RRect.fromRectAndRadius(screen, const Radius.circular(5)));
    c.translate(0, -50);
    _drawGame(pen, game);
    c.restore();
    if (pen.built) {
      // Light along the glass.
      c.drawPath(
          Path()
            ..addPolygon(const [
              Offset(-23, -88),
              Offset(-2, -93),
              Offset(-23, -44),
            ], true),
          Paint()..color = const Color(0x2EFFFFFF));
    } else {
      pen.rect(screen.left, screen.top, screen.width, screen.height, _ink, 5);
    }
  }

  /// The six games, on a screen of 46 x 86 around the origin.
  static void _drawGame(_Pen pen, int game) {
    void fill(Color color) {
      if (pen.built) pen.rect(-24, -44, 48, 88, color);
    }

    switch (game) {
      case 0: // Jump and run.
        fill(const Color(0xFF7FD3F7));
        pen
          ..circle(12, -28, 7, const Color(0xFFFFE27A))
          ..path(
              Path()
                ..moveTo(-26, 26)
                ..quadraticBezierTo(-10, -10, 6, 26)
                ..close(),
              const Color(0xFF58B368))
          ..rect(-26, 24, 52, 24, const Color(0xFF3E8E4E))
          ..rect(-2, -4, 9, 9, const Color(0xFFE08A3C), 1.5)
          ..rect(8, -4, 9, 9, const Color(0xFFE08A3C), 1.5)
          ..circle(12.5, -11, 3.6, _amber)
          ..rect(-16, 9, 14, 15, _coral, 5)
          ..circle(-6, 14, 1.6, Colors.white);
      case 1: // Gems.
        fill(const Color(0xFF5B3A9E));
        const colors = [
          Color(0xFFFF6B81),
          Color(0xFF4DD0E1),
          _amber,
          Color(0xFF7BE07B),
        ];
        for (var y = 0; y < 5; y++) {
          for (var x = 0; x < 3; x++) {
            final k = (x * 2 + y * 3 + x * y) % 4;
            final cx = (x - 1) * 14.0, cy = (y - 2) * 15.0 + 2;
            if (k == 0) {
              pen.circle(cx, cy, 5.4, colors[k]);
            } else if (k == 1) {
              pen.poly([
                Offset(cx, cy - 7),
                Offset(cx + 6, cy),
                Offset(cx, cy + 7),
                Offset(cx - 6, cy),
              ], colors[k]);
            } else if (k == 2) {
              pen.rect(cx - 5, cy - 5, 10, 10, colors[k], 2.5);
            } else {
              pen.poly([
                Offset(cx, cy - 6),
                Offset(cx + 6.4, cy + 5),
                Offset(cx - 6.4, cy + 5),
              ], colors[k]);
            }
          }
        }
      case 2: // Space.
        fill(const Color(0xFF1C1548));
        pen
          ..circle(10, -22, 10, const Color(0xFFFF9F68))
          ..path(
              Path()
                ..addOval(Rect.fromCenter(
                    center: const Offset(10, -22), width: 34, height: 7)),
              const Color(0x99FFE0B8))
          ..circle(-14, -4, 4.5, const Color(0xFF9AA6C4))
          ..rect(-1.2, -4, 2.4, 9, _amber, 1)
          ..poly(const [
            Offset(0, 9),
            Offset(11, 30),
            Offset(0, 25),
            Offset(-11, 30),
          ], const Color(0xFF6FE3FF))
          ..poly(const [Offset(-3, 28), Offset(3, 28), Offset(0, 38)], _coral);
        if (pen.built) {
          for (final o in const [
            Offset(-16, -34),
            Offset(-8, -18),
            Offset(17, 2),
            Offset(-18, 14),
          ]) {
            pen.circle(o.dx, o.dy, 1, Colors.white);
          }
        }
      case 3: // Racing.
        fill(const Color(0xFF6BBF59));
        pen.rect(-15, -46, 30, 92, const Color(0xFF4A5568));
        for (var y = -40.0; y < 44; y += 18) {
          pen.rect(-1.2, y, 2.4, 9, Colors.white);
        }
        for (final (x, y, color) in [
          (-12.5, 6.0, _coral),
          (3.0, -28.0, const Color(0xFF4DB6FF)),
        ]) {
          pen
            ..rect(x, y, 10, 20, color, 3)
            ..rect(x + 1.8, y + 5, 6.4, 4.5, const Color(0xFFDDF1FF), 1);
        }
      case 4: // Castle.
        fill(const Color(0xFFFFB27A));
        pen
          ..circle(-10, -26, 8, const Color(0xFFFFE9B0))
          ..path(
              Path()
                ..moveTo(-26, 24)
                ..quadraticBezierTo(0, 8, 26, 24)
                ..lineTo(26, 46)
                ..lineTo(-26, 46)
                ..close(),
              const Color(0xFF7A9E4B))
          ..rect(-9, -4, 18, 22, const Color(0xFFD9DEE8))
          ..rect(-16, -10, 9, 28, const Color(0xFFBFC8D8))
          ..rect(7, -10, 9, 28, const Color(0xFFBFC8D8))
          ..poly(const [Offset(-18, -10), Offset(-5, -10), Offset(-11.5, -22)],
              const Color(0xFF7D4CC2))
          ..poly(const [Offset(5, -10), Offset(18, -10), Offset(11.5, -22)],
              const Color(0xFF7D4CC2))
          ..rect(-3.5, 7, 7, 11, const Color(0xFF6B4A36), 3);
      default: // Garden.
        fill(const Color(0xFFD9F4E3));
        pen.rect(-26, 30, 52, 16, const Color(0xFFB98A5E));
        for (final (x, y, color) in [
          (-12.0, 2.0, const Color(0xFFFF7FA5)),
          (11.0, -14.0, _amber),
        ]) {
          pen.rect(x - 1.2, y, 2.4, 20 - y, const Color(0xFF4CA35B));
          for (var i = 0; i < 5; i++) {
            final a = i / 5 * _fullTurn - math.pi / 2;
            pen.circle(
                x + math.cos(a) * 6, y + math.sin(a) * 6, 4.2, color);
          }
          pen
            ..circle(x, y, 3.4, Colors.white)
            ..poly([
              Offset(x - 8, 18),
              Offset(x + 8, 18),
              Offset(x + 5.5, 32),
              Offset(x - 5.5, 32),
            ], const Color(0xFFE07A4B));
        }
    }
  }

  // ---- Ring: sixteen plates ----

  static const _plates = 16;
  static const _plateTurn = _fullTurn / _plates;

  /// How many plates are on their way down at once.
  static const _air = 1.5;

  /// Plate 0; the others are the same, turned.
  static final Path _plate = () {
    const r1 = 184.0, r2 = 226.0, gap = .012;
    return Path()
      ..arcTo(Rect.fromCircle(center: Offset.zero, radius: r2),
          IntroMark.startAngle + gap, _plateTurn - gap * 2, true)
      ..arcTo(Rect.fromCircle(center: Offset.zero, radius: r1),
          IntroMark.startAngle + _plateTurn - gap * 1.2,
          -(_plateTurn - gap * 2.4), false)
      ..close();
  }();

  final _platePicture = IntroPicture(
      const Rect.fromLTRB(-6, -232, 96, -160), _drawPlate);
  final _ringPicture = IntroPicture(
      Rect.fromCircle(center: Offset.zero, radius: 232), (c) {
    for (var i = 0; i < _plates; i++) {
      _drawPlate(c);
      c.rotate(_plateTurn);
    }
  });
  final _ringPlan = IntroPicture(
      Rect.fromCircle(center: Offset.zero, radius: 262), _drawRingPlan);

  static void _drawPlate(Canvas c) {
    final stroke = Paint()..style = PaintingStyle.stroke;
    c
      ..drawPath(_plate, Paint()..color = _coral)
      ..save()
      ..clipPath(_plate)
      // Lit outer edge, shaded inner one.
      ..drawCircle(
          Offset.zero,
          222,
          stroke
            ..strokeWidth = 9
            ..color = _coralLight)
      ..drawCircle(
          Offset.zero,
          187,
          stroke
            ..strokeWidth = 9
            ..color = _coralDark)
      ..restore()
      ..drawPath(
          _plate,
          stroke
            ..strokeWidth = 3.5
            ..strokeJoin = StrokeJoin.round
            ..color = _ink);
    for (final u in const [.2, .8]) {
      final at =
          IntroMark.onRing(IntroMark.startAngle + _plateTurn * u, 205);
      c
        ..drawCircle(at + const Offset(0, 1.5), 5, Paint()..color = _coralDark)
        ..drawCircle(at, 4.4, Paint()..color = const Color(0xFFFFE3E6));
    }
  }

  static void _drawRingPlan(Canvas c) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = _line;
    for (var i = 0; i < _plates; i++) {
      c
        ..drawPath(_plate, line)
        ..rotate(_plateTurn);
    }
    // Centre lines, as on every drawing of a round part.
    final dash = Path();
    for (var x = -258.0; x < 258; x += 22) {
      dash
        ..moveTo(x, 0)
        ..lineTo(math.min(x + 12, 258), 0)
        ..moveTo(0, x)
        ..lineTo(0, math.min(x + 12, 258));
    }
    c.drawPath(
        dash,
        line
          ..strokeWidth = 1.3
          ..color = const Color(0x4DCFE4FF));
  }

  /// The mark is pressed like a button and springs back.
  double _press(IntroFrame f) {
    final s = f.sinceHit;
    if (!f.struck || s > .5) return 1;
    if (s < .06) return 1 - .09 * s / .06;
    final p = s - .06;
    return 1 - .09 * math.exp(-9 * p) * math.cos(p * 22);
  }

  static final _housing = Paint()..color = const Color(0xFF0C2A4E);

  @override
  void paintRing(Canvas canvas, IntroFrame f) {
    final res = f.pixelRatio * f.scale;
    canvas
      ..save()
      ..scale(_press(f));
    if (f.struck) {
      final p = _easeOut(f.sinceHit / .18);
      canvas.drawCircle(Offset.zero, 188 * p, _housing);
      _ringPicture.paint(canvas, res);
      canvas.restore();
      return;
    }
    _ringPlan.paint(canvas, res);
    final placed = f.charge * (_plates + _air);
    for (var i = 0; i < _plates && i < placed; i++) {
      final lift = 1 - _easeInOut((placed - i) / _air);
      canvas
        ..save()
        ..rotate(i * _plateTurn);
      if (lift > 0) {
        final out = IntroMark.onRing(
            IntroMark.startAngle + _plateTurn / 2, 30 * lift);
        canvas.translate(out.dx, out.dy);
      }
      _platePicture.paint(canvas, res);
      canvas.restore();
    }
    canvas.restore();
  }

  // ---- Bolt: stacked blocks ----

  static const _block = 22.0;
  static const _rows = 15;

  final _blocks =
      IntroPicture(const Rect.fromLTRB(-88, -170, 88, 170), _drawBlocks);

  static void _drawBlocks(Canvas c) {
    c.drawPath(IntroMark.boltPath, Paint()..color = const Color(0xFFB4531B));
    c
      ..save()
      ..clipPath(IntroMark.boltPath);
    for (var row = 0; row < _rows; row++) {
      final color = Color.lerp(const Color(0xFFFF8A3D),
          const Color(0xFFFFE066), row / (_rows - 1))!;
      final y = 165 - (row + 1) * _block;
      for (var x = -5; x < 5; x++) {
        final left = x * _block + (row.isOdd ? _block / 2 : 0);
        c
          ..drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromLTWH(left + .8, y + .8, _block - 1.6, _block - 1.6),
                  const Radius.circular(3)),
              Paint()..color = color)
          ..drawRect(Rect.fromLTWH(left + 3, y + 2.6, _block - 6, 3.4),
              Paint()..color = const Color(0x73FFFFFF))
          ..drawRect(
              Rect.fromLTWH(left + 2, y + _block - 5, _block - 4, 3.4),
              Paint()..color = const Color(0x2E8A3200));
      }
    }
    c.restore();
  }

  static final _boltLine = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;

  @override
  void paintBolt(Canvas canvas, IntroFrame f) {
    final res = f.pixelRatio * f.scale;
    canvas
      ..save()
      ..scale(_press(f));
    if (f.struck) {
      canvas.drawPath(
          IntroMark.boltPath,
          _boltLine
            ..strokeWidth = 17
            ..color = _ink);
      _blocks.paint(canvas, res);
      canvas.drawPath(
          IntroMark.boltPath,
          _boltLine
            ..strokeWidth = 7
            ..color = Colors.white);
      canvas.restore();
      return;
    }
    // Finished rows, and the next ones dropping in from above.
    final rows = f.charge * (_rows + 1.4);
    for (var row = 0; row < _rows && row < rows; row++) {
      final p = _clamp((rows - row) / 1.4);
      final done = rows - 1.4;
      final top = 165 - (row + 1) * _block;
      if (row == 0 && done >= 1) {
        // All finished rows at once.
        final n = math.min(_rows, done.floor());
        canvas
          ..save()
          ..clipRect(Rect.fromLTRB(-88, 165 - n * _block, 88, 170));
        _blocks.paint(canvas, res);
        canvas.restore();
        row = n - 1;
        continue;
      }
      canvas
        ..save()
        ..translate(0, -34 * (1 - p * p))
        ..clipRect(Rect.fromLTRB(-88, top, 88, top + _block));
      _blocks.paint(canvas, res);
      canvas.restore();
    }
    canvas
      ..drawPath(
          IntroMark.boltPath,
          _boltLine
            ..strokeWidth = 3
            ..color = const Color(0xCCDCEBFF))
      ..restore();
  }

  // ---- Arms ----

  static const _shoulder = Offset(296, 0);
  static const _parked = Offset(318, -200);
  static const _link = 206.0;
  static const _wristR = 274.0;

  static final _sparkPaint = Paint()
    ..strokeCap = StrokeCap.round
    ..color = _amber;

  @override
  void paintHit(Canvas canvas, IntroFrame f) {
    if (f.still) return;
    final s = f.sinceHit;
    if (s < .4) {
      final p = f.struck ? _clamp(s / .3) : 0.0;
      final gone = p * p * (f.size.width / 2 / f.scale + 330);
      // The right arm sets the first half, the left one, which is the same
      // arm turned round, the second.
      _paintArm(canvas, f.charge / .5, gone, 0);
      _paintArm(canvas, (f.charge - .5) / .5, gone, math.pi);
    }
    // Chips fly off the ring as it is pressed.
    if (f.struck && s < .42) {
      final p = s / .42;
      final out = 236 + 90 * _easeOut(p);
      for (var i = 0; i < 24; i++) {
        final a = (i + .5) / 24 * _fullTurn;
        final far = i.isEven ? 1.0 : .72;
        final r = 236 + (out - 236) * far;
        canvas.drawLine(
            IntroMark.onRing(a, r),
            IntroMark.onRing(a, r + 24 * far * (1 - p)),
            _sparkPaint..strokeWidth = 7 * (1 - p) + .5);
      }
    }
  }

  /// [work] runs from 0 to 1 over the arm's half of the ring; [gone] is how
  /// far it has drawn back out of the picture.
  void _paintArm(Canvas canvas, double work, double gone, double turn) {
    final away = work < 0
        ? _easeInOut(-work / .3)
        : (work > 1 ? _easeInOut((work - 1) / .3) : 0.0);
    final angle = IntroMark.startAngle + _clamp(work) * math.pi;
    final wrist =
        Offset.lerp(IntroMark.onRing(angle, _wristR), _parked, away)!;
    final reach = wrist - _shoulder;
    final d = math.min(reach.distance, _link * 1.99);
    final mid = _shoulder + reach / 2;
    final side = Offset(reach.dy, -reach.dx) / reach.distance;
    final elbow =
        mid + side * -math.sqrt(math.max(0, _link * _link - d * d / 4));

    canvas
      ..save()
      ..rotate(turn)
      ..translate(gone, 0);
    _rail(canvas);
    _bar(canvas, _shoulder, elbow, 40);
    _bar(canvas, elbow, wrist, 30);
    _joint(canvas, _shoulder, 34);
    _joint(canvas, elbow, 23);
    // The hand points at the mark and holds the plate at both ends.
    canvas
      ..translate(wrist.dx, wrist.dy)
      ..rotate(math.atan2(-wrist.dy, -wrist.dx) - math.pi / 2)
      ..drawPath(_hand, _handEdge)
      ..drawPath(_hand, _handFill)
      ..restore();
  }

  static final _hand = Path()
    ..addPolygon(const [
      Offset(-12, -14),
      Offset(12, -14),
      Offset(16, 2),
      Offset(36, 8),
      Offset(33, 44),
      Offset(24, 40),
      Offset(24, 18),
      Offset(-24, 18),
      Offset(-24, 40),
      Offset(-33, 44),
      Offset(-36, 8),
      Offset(-16, 2),
    ], true);
  static final _handFill = Paint()..color = _amber;
  static final _handEdge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 8
    ..color = _ink;
  static final _limb = Paint()..strokeCap = StrokeCap.round;
  static final _dot = Paint();

  static void _bar(Canvas c, Offset a, Offset b, double width) {
    final d = b - a;
    final n = Offset(-d.dy, d.dx) / math.max(1, d.distance) * (width * .24);
    c
      ..drawLine(
          a,
          b,
          _limb
            ..strokeWidth = width + 8
            ..color = _ink)
      ..drawLine(
          a,
          b,
          _limb
            ..strokeWidth = width
            ..color = _steel)
      ..drawLine(
          a + n,
          b + n,
          _limb
            ..strokeWidth = width * .36
            ..color = _steelDark);
  }

  static void _joint(Canvas c, Offset at, double r) => c
    ..drawCircle(at, r + 4, _dot..color = _ink)
    ..drawCircle(at, r, _dot..color = _amber)
    ..drawCircle(at, r * .42, _dot..color = _ink);

  /// What the arm hangs on; a phone shows only its edge.
  static void _rail(Canvas c) => c
    ..drawRect(const Rect.fromLTRB(284, -236, 308, 236), _dot..color = _ink)
    ..drawRect(
        const Rect.fromLTRB(288, -232, 304, 232), _dot..color = _steelDark);

  // ---- Word ----

  double _styledFor = 0;
  TextStyle _drawn = const TextStyle();
  static const _life = TextStyle(color: Colors.white);
  static const _charger = TextStyle(color: _amber);
  static const _side = TextStyle(color: _ink);

  @override
  void paintLetter(Canvas canvas, IntroFrame f, IntroLetter letter) {
    final size = letter.fontSize;
    if (_styledFor != size) {
      _styledFor = size;
      _drawn = TextStyle(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(1, size * .018)
            ..color = const Color(0x8CCFE4FF));
    }
    final p = !f.struck
        ? 0.0
        : _clamp((f.sinceHit - .06 - letter.index * (f.full ? .045 : .016)) /
            (f.full ? .2 : .15));
    if (p <= 0) {
      if (_built(f) < .4) letter.paint(canvas, _drawn);
      return;
    }
    // Each letter is set down like a part: large and high, then in place.
    final at = letter.rect.center;
    final lift = 1 - p * p;
    canvas
      ..save()
      ..translate(at.dx, at.dy - size * .5 * lift)
      ..scale(1 + .6 * lift)
      ..translate(-at.dx, -at.dy);
    for (final deep in const [.075, .04]) {
      canvas
        ..save()
        ..translate(0, size * deep);
      letter.paint(canvas, _side);
      canvas.restore();
    }
    letter.paint(canvas, letter.charger ? _charger : _life);
    canvas.restore();
  }

  @override
  void dispose() {
    _freeScreen();
    _platePicture.dispose();
    _ringPicture.dispose();
    _ringPlan.dispose();
    _blocks.dispose();
  }
}
