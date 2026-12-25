import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:app_manager_mobile/services/lifecharger_intro.dart';

const _ink = Color(0xFF05070D);
const _inkLift = Color(0xFF0A1226);
const _volt = Color(0xFF5CE1FF);
const _core = Color(0xFFEAFBFF);
const _plasma = Color(0xFF8A6BFF);
const _muted = Color(0xFF6B7896);
const _ticks = 48;
const _strikeHit = Offset(28, -165);

class _Arc {
  _Arc(this.a, this.b,
      {this.life = .12, this.w = 1.2, this.rough = .35, this.branch = .25})
      : max = life;
  final Offset a, b;
  double life;
  final double max, w, rough, branch;
}

class _Spark {
  _Spark(this.pos, this.vel, this.life);
  Offset pos, vel;
  double life;
}

/// The studio's first look: a neon gauge, a battery bolt and a lightning
/// strike in the dark.
class ElectricIntroLook extends LifechargerIntroLook {
  final _arcs = <_Arc>[];
  final _sparks = <_Spark>[];
  double _heat = 0, _flash = 0;

  double _heatIn(IntroFrame f) => f.still ? .4 : _heat;
  double _breath(IntroFrame f) =>
      f.struck ? .5 + .5 * math.sin(f.t * 2.2) : 0.0;

  @override
  Color get background => _ink;
  @override
  String get chargeSound => 'lifecharger_intro/lc_intro_charge.m4a';
  @override
  String get strikeSound => 'lifecharger_intro/lc_intro_strike.m4a';

  void _burst(math.Random r, Offset at, int n, double speed) {
    for (var i = 0; i < n; i++) {
      final ang = r.nextDouble() * math.pi * 2;
      final v = speed * (.3 + r.nextDouble());
      _sparks.add(_Spark(at, Offset(math.cos(ang) * v, math.sin(ang) * v - 60),
          .4 + r.nextDouble() * .5));
    }
  }

  @override
  void hit(IntroFrame f) {
    final r = f.rnd;
    _heat = 1;
    _flash = 1;
    final top = Offset(r.nextDouble() * 260 - 130, f.topY - 30);
    _arcs
      ..add(_Arc(top, _strikeHit, life: .32, w: 3.2, rough: .28, branch: .6))
      ..add(_Arc(top + const Offset(40, 0), _strikeHit,
          life: .22, w: 1.6, rough: .4, branch: .4));
    _burst(r, _strikeHit, 60, 420);
    for (var i = 0; i < 6; i++) {
      _arcs.add(_Arc(IntroMark.onBolt(r.nextDouble()),
          IntroMark.onRing(r.nextDouble() * math.pi * 2),
          life: .25, w: 1.4));
    }
  }

  @override
  void step(IntroFrame f, double dt) {
    final r = f.rnd;
    if (f.sinceHit <= 0) {
      // Ring head: _sparks and small jumps onto the bolt while charging.
      final head = IntroMark.onRing(IntroMark.startAngle + f.charge * math.pi * 2);
      if (f.charge > .01) {
        if (r.nextDouble() < .5) _burst(r, head, 1, 120);
        if (r.nextDouble() < .25) {
          _arcs.add(_Arc(head, IntroMark.onBolt(r.nextDouble()),
              life: .07, w: .9, rough: .5));
        }
        // Arcs skating along the fill line inside the bolt.
        if (r.nextDouble() < .3) {
          final y = 165 - f.charge * 330;
          final x = -60 + r.nextDouble() * 140;
          _arcs.add(_Arc(Offset(x - 30, y), Offset(x + 30, y),
              life: .05, w: .8, rough: .5, branch: 0));
        }
      }
    }

    _heat = math.max(0, _heat - dt * 1.4);
    _flash = math.max(0, _flash - dt * 3.2);

    // Ambient crackle along the bolt, more of it once charged.
    if (f.charge > .05 &&
        r.nextDouble() < (f.struck ? .16 : .1 * f.charge)) {
      final u = r.nextDouble();
      _arcs.add(_Arc(IntroMark.onBolt(u), IntroMark.onBolt(u + .04 + r.nextDouble() * .12),
          life: .08, w: .8, rough: .6, branch: .15));
    }
    if (f.struck && r.nextDouble() < .045) {
      _arcs.add(_Arc(IntroMark.onBolt(r.nextDouble()),
          IntroMark.onRing(r.nextDouble() * math.pi * 2),
          life: .1, w: 1));
    }

    for (var i = _arcs.length - 1; i >= 0; i--) {
      _arcs[i].life -= dt;
      if (_arcs[i].life <= 0) _arcs.removeAt(i);
    }
    for (var i = _sparks.length - 1; i >= 0; i--) {
      final p = _sparks[i];
      p.life -= dt;
      if (p.life <= 0) {
        _sparks.removeAt(i);
        continue;
      }
      p.vel = Offset(p.vel.dx * .985, p.vel.dy + 520 * dt);
      p.pos += p.vel * dt;
    }
  }

  @override
  void paintBackground(Canvas canvas, IntroFrame f) {
    final rect = Offset.zero & f.size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(0, -.2),
            radius: 1.1,
            colors: [_inkLift, _ink],
            stops: [0, .6],
          ).createShader(rect));
  }

  final _paint = Paint()..isAntiAlias = true;

  List<Offset> _zap(math.Random r, Offset a, Offset b, double rough) {
    final out = <Offset>[a];
    void rec(Offset p, Offset q, double disp) {
      if (disp < 3) {
        out.add(q);
        return;
      }
      final m = Offset(
        (p.dx + q.dx) / 2 + (r.nextDouble() - .5) * disp,
        (p.dy + q.dy) / 2 + (r.nextDouble() - .5) * disp,
      );
      rec(p, m, disp / 2);
      rec(m, q, disp / 2);
    }

    rec(a, b, (b - a).distance * rough);
    return out;
  }

  void _strokeZap(Canvas canvas, List<Offset> pts, double w, double alpha) {
    final path = Path()..addPolygon(pts, false);
    _paint
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.miter
      ..blendMode = BlendMode.plus
      ..maskFilter = null;
    _paint
      ..color = _plasma.withAlpha((.18 * alpha * 255).round())
      ..strokeWidth = w * 9;
    canvas.drawPath(path, _paint);
    _paint
      ..color = _volt.withAlpha((.45 * alpha * 255).round())
      ..strokeWidth = w * 3.2;
    canvas.drawPath(path, _paint);
    _paint
      ..color = _core.withAlpha((alpha * 255).round())
      ..strokeWidth = w;
    canvas.drawPath(path, _paint);
  }

  @override
  void paintRing(Canvas canvas, IntroFrame f) {
    final breath = _breath(f);
    final ringRect = Rect.fromCircle(center: Offset.zero, radius: IntroMark.ringR);

    _paint
      ..style = PaintingStyle.stroke
      ..blendMode = BlendMode.srcOver
      ..maskFilter = null
      ..strokeCap = StrokeCap.butt
      ..color = _volt.withAlpha(20)
      ..strokeWidth = 10;
    canvas.drawCircle(Offset.zero, IntroMark.ringR, _paint);

    final sweep = f.charge * math.pi * 2;
    _paint.blendMode = BlendMode.plus;
    if (sweep > .001) {
      _paint
        ..color = _volt.withAlpha(((.25 + .15 * breath) * 255).round())
        ..strokeWidth = 14;
      canvas.drawArc(ringRect, IntroMark.startAngle, sweep, false, _paint);
      _paint
        ..color = _core.withAlpha(230)
        ..strokeWidth = 2.2;
      canvas.drawArc(ringRect, IntroMark.startAngle, sweep, false, _paint);
      if (!f.struck) {
        _paint.style = PaintingStyle.fill;
        _paint.color = _core;
        canvas.drawCircle(IntroMark.onRing(IntroMark.startAngle + sweep), 6, _paint);
        _paint.style = PaintingStyle.stroke;
      }
    }
    for (var i = 0; i < _ticks; i++) {
      final a = IntroMark.startAngle + i / _ticks * math.pi * 2;
      final major = i % 4 == 0;
      final lit = i / _ticks < f.charge;
      final r1 = IntroMark.ringR + 16, r2 = IntroMark.ringR + (major ? 30 : 23);
      _paint
        ..blendMode = lit ? BlendMode.plus : BlendMode.srcOver
        ..color = lit
            ? _volt.withAlpha(((.55 + (major ? .35 * breath : 0)) * 255).round())
            : _muted.withAlpha(64)
        ..strokeWidth = major ? 3 : 1.6;
      canvas.drawLine(Offset(math.cos(a) * r1, math.sin(a) * r1),
          Offset(math.cos(a) * r2, math.sin(a) * r2), _paint);
    }
    if (f.struck) {
      // Current pulse running round the ring.
      final pa = IntroMark.startAngle + (f.t * 1.6) % (math.pi * 2);
      _paint
        ..blendMode = BlendMode.plus
        ..color = _core.withAlpha(180)
        ..strokeWidth = 5;
      canvas.drawArc(ringRect, pa - .35, .35, false, _paint);
    }
  }

  @override
  void paintBolt(Canvas canvas, IntroFrame f) {
    final breath = _breath(f);
    // Bolt body: battery-style fill from the bottom.
    canvas.save();
    canvas.clipPath(IntroMark.boltPath);
    final level = 165 - f.charge * 330;
    _paint
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.srcOver
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xD98A6BFF), Color(0xE65CE1FF)],
      ).createShader(const Rect.fromLTRB(-100, -165, 100, 165));
    canvas.drawRect(Rect.fromLTRB(-100, level, 100, 175), _paint);
    _paint.shader = null;
    if (f.struck) {
      _paint
        ..blendMode = BlendMode.plus
        ..color = _core.withAlpha(
            (math.min(.9, _heatIn(f) * .9 + .12 + .1 * breath) * 255).round());
      canvas.drawRect(const Rect.fromLTRB(-100, -175, 100, 175), _paint);
    } else if (f.charge > 0) {
      _paint
        ..blendMode = BlendMode.plus
        ..color = _core;
      canvas.drawRect(Rect.fromLTRB(-100, level - 1.5, 100, level + 1.5), _paint);
    }
    canvas.restore();

    // Bolt outline with glow.
    _paint
      ..style = PaintingStyle.stroke
      ..blendMode = BlendMode.plus
      ..strokeJoin = StrokeJoin.miter
      ..strokeWidth = 6
      ..color = _volt.withAlpha(((.5 + .4 * _heatIn(f)) * 255).round())
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 + 18 * _heatIn(f) + 4 * breath);
    canvas.drawPath(IntroMark.boltPath, _paint);
    _paint
      ..maskFilter = null
      ..strokeWidth = 3
      ..color = f.struck ? _core : _volt.withAlpha(140);
    canvas.drawPath(IntroMark.boltPath, _paint);
  }

  @override
  void paintHit(Canvas canvas, IntroFrame f) {
    final r = f.rnd;
    // Arcs, re-jagged every frame.
    for (final a in _arcs) {
      final alpha = (a.life / a.max) * (.6 + r.nextDouble() * .4);
      final pts = _zap(r, a.a, a.b, a.rough);
      _strokeZap(canvas, pts, a.w, alpha);
      if (r.nextDouble() < a.branch && pts.length > 4) {
        final p = pts[(r.nextDouble() * pts.length * .8).floor()];
        final d = a.b - a.a;
        final len = d.distance * (.15 + r.nextDouble() * .25);
        final ang = d.direction + (r.nextDouble() - .5) * 1.6;
        _strokeZap(
            canvas,
            _zap(r, p, p + Offset(math.cos(ang) * len, math.sin(ang) * len), .5),
            a.w * .55,
            alpha * .8);
      }
    }

    // Sparks
    _paint
      ..blendMode = BlendMode.plus
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6;
    for (final p in _sparks) {
      _paint.color = _core.withAlpha((math.min(1.0, p.life * 2) * 255).round());
      canvas.drawLine(p.pos - p.vel * .02, p.pos, _paint);
    }
  }

  /// Neon flicker of letter [i], 0..1.
  double _letterOpacity(IntroFrame f, int i) {
    if (!f.struck) return .07;
    final dur = f.full ? .9 : .45;
    final stagger = f.full ? .055 : .02;
    final p = (f.sinceHit - i * stagger) / dur;
    if (p < 0) return .07;
    if (p < .10) return 1;
    if (p < .18) return .15;
    if (p < .30) return .9;
    if (p < .36) return .25;
    return 1;
  }

  @override
  void paintLetter(Canvas canvas, IntroFrame f, IntroLetter letter) {
    final o = _letterOpacity(f, letter.index);
    final lit = o > .5, charger = letter.charger, size = letter.fontSize;
    letter.paint(
      canvas,
      TextStyle(
        color: lit
            ? (charger ? _volt : _core).withAlpha((o * 255).round())
            : _muted.withAlpha((o * 255).round() + 20),
        shadows: lit
            ? [
                Shadow(
                    color: _volt.withAlpha(charger ? 230 : 90),
                    blurRadius: size * .14),
                if (charger)
                  Shadow(color: _volt.withAlpha(120), blurRadius: size * .4),
              ]
            : null,
      ),
    );
  }

  @override
  void paintOverlay(Canvas canvas, IntroFrame f) {
    if (_flash <= 0) return;
    canvas.drawRect(Offset.zero & f.size,
        Paint()..color = _volt.withAlpha((_flash * 70).round()));
  }
}
