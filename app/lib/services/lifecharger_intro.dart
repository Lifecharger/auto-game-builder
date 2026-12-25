import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The LifeCharger intro played while the app starts. SHARED FILE: the same in
/// every game, do not edit it in one of them. What a game may design is its
/// [LifechargerIntroLook], in `lifecharger_intro_look.dart`.
///
/// The same in every game: a ring fills with the real start-up progress, the
/// lightning bolt inside it fills with the ring, one hit lands at 100 %, the
/// word LIFECHARGER lights up and the intro fades into the app underneath. The
/// first launch of the day plays the full sequence; later launches play a
/// short one. A tap skips it once the app is ready. With reduced motion it is
/// one still picture. The charge sound plays under the ring and the strike
/// sound on the hit, mixed with whatever else is playing, once the app has
/// said its sound effects are on ([LifechargerIntroController.soundEnabled]).
///
/// Assets (pubspec): `assets/lifecharger_intro/` holding the look's two sounds
/// and BigShouldersDisplay-Black.ttf, declared as the `BigShouldersDisplay`
/// family.
///
/// Usage from `main()`:
///   final intro = await LifechargerIntroController.create();
///   runApp(LifechargerIntroHost(controller: intro, look: GameIntroLook()));
///   ... start-up work, reporting `intro.progress` ...
///   intro.soundEnabled = settings.soundEffectsEnabled; // as soon as known
///   intro.attachApp(MyApp());
class LifechargerIntroController extends ChangeNotifier {
  LifechargerIntroController._(this.full);

  static const _lastFullDayKey = 'lc_intro_last_full_day';

  /// Full sequence (first launch of the day) or the short one.
  final bool full;

  double _progress = 0;
  bool? _soundEnabled;
  Widget? _app;
  bool _finished = false;

  static Future<LifechargerIntroController> create() async {
    var full = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final today = '${now.year}-${now.month}-${now.day}';
      full = prefs.getString(_lastFullDayKey) != today;
      if (full) await prefs.setString(_lastFullDayKey, today);
    } catch (e) {
      debugPrint('[Intro] Last intro day unavailable, playing full: $e');
    }
    return LifechargerIntroController._(full);
  }

  /// Start-up progress, 0..1. Only ever moves forward.
  double get progress => _progress;
  set progress(double value) {
    final v = value.clamp(0.0, 1.0);
    if (v <= _progress) return;
    _progress = v;
    notifyListeners();
  }

  /// Awaits [futures] together, moving [progress] from [from] to [to] as each
  /// one completes.
  Future<List<Object?>> track(
    List<Future<Object?>> futures, {
    required double from,
    required double to,
  }) {
    var done = 0;
    final n = futures.isEmpty ? 1 : futures.length;
    progress = from;
    return Future.wait(futures.map((f) => f.whenComplete(() {
          done++;
          progress = from + (to - from) * done / n;
        })));
  }

  /// The app's own sound-effects switch. Silent until it is set to true.
  bool? get soundEnabled => _soundEnabled;
  set soundEnabled(bool? value) {
    if (value == _soundEnabled) return;
    _soundEnabled = value;
    notifyListeners();
  }

  Widget? get app => _app;
  bool get finished => _finished;

  /// Hands over the real app; the intro strikes and fades into it.
  void attachApp(Widget app) {
    _app = app;
    _progress = 1;
    notifyListeners();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    notifyListeners();
  }
}

/// The mark every game shares, in mark units and centred on the origin: a
/// lightning bolt inside a ring of radius [ringR].
abstract final class IntroMark {
  static const bolt = <Offset>[
    Offset(-6, -165),
    Offset(62, -165),
    Offset(16, -28),
    Offset(80, -28),
    Offset(-42, 165),
    Offset(-8, 14),
    Offset(-72, 14),
  ];
  static const ringR = 205.0;

  /// The mark's height and width on screen, ring marks included.
  static const units = 470.0;

  /// The ring fills clockwise from the top.
  static const startAngle = -math.pi / 2;

  static final Path boltPath = Path()..addPolygon(bolt, true);

  static final List<double> _segLen = [
    for (var i = 0; i < bolt.length; i++)
      (bolt[(i + 1) % bolt.length] - bolt[i]).distance,
  ];
  static final double _perimeter = _segLen.reduce((a, b) => a + b);

  /// The point [u] (0..1) of the way round the bolt's outline.
  static Offset onBolt(double u) {
    var d = (u % 1) * _perimeter;
    for (var i = 0; i < bolt.length; i++) {
      if (d <= _segLen[i]) {
        return Offset.lerp(bolt[i], bolt[(i + 1) % bolt.length], d / _segLen[i])!;
      }
      d -= _segLen[i];
    }
    return bolt.first;
  }

  static Offset onRing(double angle, [double r = ringR]) =>
      Offset(math.cos(angle) * r, math.sin(angle) * r);
}

/// What a look can read: where the intro is in time and on the screen.
class IntroFrame {
  IntroFrame._(this.rnd, {required this.full});

  final math.Random rnd;

  /// The full sequence, or the short one of later launches.
  final bool full;

  /// Reduced motion: one still, finished picture. [LifechargerIntroLook.hit]
  /// and [LifechargerIntroLook.step] are never called.
  bool get still => _still;
  bool _still = false;

  /// Seconds since the start.
  double get t => _t;
  double _t = 0;

  /// How full the ring and the bolt are, 0..1.
  double get charge => _charge;
  double _charge = 0;

  bool get struck => _struck;
  bool _struck = false;
  double _strikeT = 0;

  /// Seconds since the hit, -1 before it. Large in a [still] picture.
  double get sinceHit => _struck ? _t - _strikeT : -1;

  /// The screen in logical pixels.
  Size get size => _size;
  Size _size = Size.zero;
  double get pixelRatio => _pixelRatio;
  double _pixelRatio = 1;

  /// The mark's centre on the screen, and logical pixels per mark unit.
  Offset get center => _center;
  Offset _center = Offset.zero;
  double get scale => _scale;
  double _scale = 1;

  /// How far the mark is shaken off [center] right now, in logical pixels.
  Offset get shake => _shake;
  Offset _shake = Offset.zero;

  /// Top of the screen in mark units.
  double get topY => _scale == 0 ? -400 : -_center.dy / _scale;
}

/// One letter of the word, laid out by the shared code.
class IntroLetter {
  IntroLetter._(this._char, this.index, this._base);

  final String _char;
  final TextStyle _base;

  /// 0..10 in LIFECHARGER.
  final int index;

  /// The second word, CHARGER, which has the second colour.
  bool get charger => index >= 4;

  /// The letter's place.
  Rect get rect => _rect;
  Rect _rect = Rect.zero;

  double get fontSize => _base.fontSize!;

  final _cache = <TextStyle, TextPainter>{};

  /// Paints the letter in its place. [style] gives colour, shadows or
  /// `foreground`; font and size are fixed. Laid out once per style, so use a
  /// handful of styles, not a new one per frame.
  void paint(Canvas canvas, TextStyle style) {
    if (_cache.length > 40 && !_cache.containsKey(style)) _clear();
    (_cache[style] ??= _layout(style)).paint(canvas, _rect.topLeft);
  }

  TextPainter _layout(TextStyle style) => TextPainter(
        text: TextSpan(text: _char, style: _base.merge(style)),
        textDirection: TextDirection.ltr,
      )..layout();

  void _clear() {
    for (final p in _cache.values) {
      p.dispose();
    }
    _cache.clear();
  }
}

/// A part of a look that does not change, drawn once into a picture. Coordinates
/// are those of the canvas it is painted on; [bounds] is all it may cover.
class IntroPicture {
  IntroPicture(this.bounds, this.draw);

  final Rect bounds;
  final void Function(Canvas canvas) draw;

  ui.Image? _image;
  double _res = 0;

  /// [resolution] is device pixels per unit of the canvas:
  /// `f.pixelRatio * f.scale` for the mark, `f.pixelRatio` for the screen.
  void paint(Canvas canvas, double resolution) {
    if (_image == null || _res != resolution) {
      _image?.dispose();
      _res = resolution;
      final recorder = ui.PictureRecorder();
      draw(Canvas(recorder)
        ..scale(resolution)
        ..translate(-bounds.left, -bounds.top));
      final picture = recorder.endRecording();
      _image = picture.toImageSync(
          math.max(1, (bounds.width * resolution).ceil()),
          math.max(1, (bounds.height * resolution).ceil()));
      picture.dispose();
    }
    final image = _image!;
    canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        bounds.topLeft & Size(image.width / _res, image.height / _res),
        _paint);
  }

  static final _paint = Paint()..filterQuality = FilterQuality.medium;

  void dispose() {
    _image?.dispose();
    _image = null;
  }
}

/// What one game's intro looks and sounds like. Painted in this order:
/// background, ring, bolt, hit, the word, overlay.
///
/// Ring, bolt and hit are painted in mark units ([IntroMark]); background,
/// letters and overlay in logical pixels of the whole screen. Paint only what
/// [IntroFrame] says: a tap can jump to the hit, and a still picture starts
/// finished.
abstract class LifechargerIntroLook {
  /// The first colour on the screen. The Android and iOS launch screens must
  /// have the same one.
  Color get background;

  /// Under `assets/`, for example `lifecharger_intro/lc_intro_charge.m4a`.
  String get chargeSound;
  String get strikeSound;

  /// How hard the mark shakes at the hit, in logical pixels. 0: not at all.
  double get shake => 10;

  /// The moment of the hit: set loose what flies.
  void hit(IntroFrame f) {}

  /// Moves what flies by [dt] seconds.
  void step(IntroFrame f, double dt) {}

  void paintBackground(Canvas canvas, IntroFrame f);

  /// The ring, filled up to `f.charge`, and whatever moves along it.
  void paintRing(Canvas canvas, IntroFrame f);

  /// The bolt, filled up to `f.charge`.
  void paintBolt(Canvas canvas, IntroFrame f);

  /// The hit and what it leaves behind; called before it too.
  void paintHit(Canvas canvas, IntroFrame f) {}

  /// One letter; called for all eleven in every frame. The whole word has to
  /// be readable `f.full ? 1.0 : .45` seconds after the hit.
  void paintLetter(Canvas canvas, IntroFrame f, IntroLetter letter);

  /// Over everything, in screen pixels.
  void paintOverlay(Canvas canvas, IntroFrame f) {}

  /// Frees its pictures.
  void dispose() {}
}

/// Root widget: the app (once attached) with the intro on top of it.
class LifechargerIntroHost extends StatefulWidget {
  const LifechargerIntroHost({
    super.key,
    required this.controller,
    required this.look,
    this.appBars,
    this.random,
  });

  final LifechargerIntroController controller;

  /// Owned by the intro, which disposes it at the end.
  final LifechargerIntroLook look;

  /// The app's own system bar style. Needed only when the intro is dark and
  /// the app light, or the other way round: bar icons are then readable on the
  /// intro, and this style is set when it ends. Without it the bars are left
  /// alone.
  final SystemUiOverlayStyle? appBars;

  /// For pictures and tests that must come out the same every time.
  final math.Random? random;

  @override
  State<LifechargerIntroHost> createState() => _LifechargerIntroHostState();
}

class _LifechargerIntroHostState extends State<LifechargerIntroHost> {
  final _appKey = GlobalKey();
  bool _barsGivenBack = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    final bars = widget.appBars;
    if (bars == null) return;
    final light = widget.look.background.computeLuminance() > .4;
    final icons = light ? Brightness.dark : Brightness.light;
    SystemChrome.setSystemUIOverlayStyle(bars.copyWith(
      statusBarIconBrightness: icons,
      statusBarBrightness: light ? Brightness.light : Brightness.dark,
      systemNavigationBarIconBrightness: icons,
    ));
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final bars = widget.appBars;
    if (bars != null && widget.controller.finished && !_barsGivenBack) {
      _barsGivenBack = true;
      SystemChrome.setSystemUIOverlayStyle(bars);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final app = c.app;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (app != null)
            KeyedSubtree(key: _appKey, child: app)
          else
            ColoredBox(color: widget.look.background),
          if (!c.finished)
            _IntroOverlay(
                controller: c, look: widget.look, random: widget.random),
        ],
      ),
    );
  }
}

/// The clock: charge, hit, hold, fade.
class _Sim extends ChangeNotifier {
  _Sim(this.controller, this.look, math.Random? random)
      : f = IntroFrame._(random ?? math.Random(), full: controller.full);

  final LifechargerIntroController controller;
  final LifechargerIntroLook look;
  final IntroFrame f;

  double shake = 0, fade = 0, holdUntil = double.infinity;

  double get _minCharge => controller.full ? 1.7 : 0.55;
  double get _hold => controller.full ? 1.25 : 0.5;
  static const _fadeTime = .35;

  void strike() {
    if (f._struck) return;
    f
      .._struck = true
      .._strikeT = f._t
      .._charge = 1;
    shake = 1;
    look.hit(f);
    holdUntil = f._t + _hold;
  }

  void skip() {
    if (controller.app == null) return;
    strike();
    holdUntil = math.min(holdUntil, f._t + .2);
  }

  void step(double dt) {
    f._t += dt;
    final ready = controller.app != null;

    if (f._still) {
      // One still frame of the finished mark, gone shortly after the app is in.
      if (!f._struck) {
        f
          .._struck = true
          .._charge = 1
          .._strikeT = -10;
      }
      if (ready && holdUntil == double.infinity) holdUntil = f._t + .5;
      if (f._t >= holdUntil) controller._finish();
      notifyListeners();
      return;
    }

    if (!f._struck) {
      final byTime = (f._t / _minCharge).clamp(0.0, 1.0);
      final target = math.min(controller.progress, byTime);
      f._charge += (target - f._charge) * math.min(1.0, dt * 7);
      if (ready && f._t >= _minCharge && f._charge > .985) strike();
    } else if (f._t >= holdUntil) {
      fade += dt / _fadeTime;
      if (fade >= 1) controller._finish();
    }
    shake = math.max(0, shake - dt * 4);
    look.step(f, dt);
    notifyListeners();
  }
}

class _IntroOverlay extends StatefulWidget {
  const _IntroOverlay(
      {required this.controller, required this.look, this.random});

  final LifechargerIntroController controller;
  final LifechargerIntroLook look;
  final math.Random? random;

  @override
  State<_IntroOverlay> createState() => _IntroOverlayState();
}

class _IntroOverlayState extends State<_IntroOverlay>
    with SingleTickerProviderStateMixin {
  late final _Sim _sim = _Sim(widget.controller, widget.look, widget.random);
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  AudioPlayer? _chargePlayer, _strikePlayer;
  bool _chargeStarted = false, _strikeHandled = false;
  List<IntroLetter> _letters = const [];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, .05);
      _last = elapsed;
      _sim.step(dt);
      _syncSound();
    })
      ..start();
    // After the intro's first frame, so no audio platform call runs before
    // the window has been drawn.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSounds());
  }

  Future<void> _loadSounds() async {
    // Low latency (SoundPool), not MediaPlayer: preparing two MediaPlayers on
    // the main thread right after the first frame was a Play ANR
    // (MediaPlayerWrapper.<init> / UrlSource.setForMediaPlayer, 2026-10-26).
    // No position polling either: nothing here reads positions.
    final charge = AudioPlayer(playerId: 'lc_intro_charge')
      ..positionUpdater = null;
    final strike = AudioPlayer(playerId: 'lc_intro_strike')
      ..positionUpdater = null;
    try {
      await Future.wait([
        charge.setPlayerMode(PlayerMode.lowLatency),
        strike.setPlayerMode(PlayerMode.lowLatency),
      ]);
      // Mixed with other audio: the intro never pauses the player's music.
      // iOS: `ambient`, so the sting respects the silent switch like the game
      // does. audioplayers' iOS default is `playback`, and on iOS a player's
      // context is the whole app's AVAudioSession, so leaving it would flip
      // the game out of `ambient` for the rest of the session.
      final base =
          AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
              .build();
      final ctx = AudioContext(
        android: base.android,
        // Ambient always mixes; asking for mixWithOthers as well is an error.
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.ambient,
          options: const {},
        ),
      );
      await Future.wait([
        charge.setAudioContext(ctx),
        strike.setAudioContext(ctx),
      ]);
      await Future.wait([
        charge.setSource(AssetSource(widget.look.chargeSound)),
        strike.setSource(AssetSource(widget.look.strikeSound)),
      ]);
    } catch (e) {
      debugPrint('[Intro] Intro sounds could not be loaded: $e');
      await charge.dispose();
      await strike.dispose();
      return;
    }
    if (!mounted) {
      await charge.dispose();
      await strike.dispose();
      return;
    }
    _chargePlayer = charge;
    _strikePlayer = strike;
  }

  void _syncSound() {
    if (widget.controller.soundEnabled != true || _sim.f.still) return;
    final charge = _chargePlayer, strike = _strikePlayer;
    if (charge == null || strike == null) return;
    if (!_chargeStarted && !_sim.f.struck) {
      _chargeStarted = true;
      charge.resume();
    }
    if (!_strikeHandled && _sim.f.struck) {
      _strikeHandled = true;
      if (_chargeStarted) charge.stop();
      // A crack that would land well after the flash is left out.
      if (_sim.f.sinceHit < .25) strike.resume();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sim.f
      .._still = MediaQuery.maybeDisableAnimationsOf(context) ?? false
      .._pixelRatio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _chargePlayer?.dispose();
    // The strike's tail outlives the fade; let it finish, then release.
    final strike = _strikePlayer;
    if (strike != null) {
      Future.delayed(const Duration(seconds: 2), strike.dispose);
    }
    _sim.dispose();
    for (final l in _letters) {
      l._clear();
    }
    widget.look.dispose();
    super.dispose();
  }

  /// Places the mark and the word; the same in every game.
  void _place(Size size) {
    final f = _sim.f;
    if (size == f._size) return;
    final markSize = math.min(size.width * .8, size.height * .46);
    f
      .._size = size
      .._scale = markSize / IntroMark.units
      .._center = Offset(size.width / 2, size.height * .43);
    for (final l in _letters) {
      l._clear();
    }
    // Sized by the mark, not by the phone's text size: it is a logo.
    List<IntroLetter> lay(double fontSize) {
      final base = TextStyle(
        fontFamily: 'BigShouldersDisplay',
        fontWeight: FontWeight.w900,
        fontSize: fontSize,
        height: 1,
        letterSpacing: fontSize * .02,
      );
      const word = 'LIFECHARGER';
      var x = 0.0;
      final letters = <IntroLetter>[];
      for (var i = 0; i < word.length; i++) {
        final l = IntroLetter._(word[i], i, base);
        final p = l._layout(const TextStyle());
        l._rect = Offset(x, 0) & p.size;
        p.dispose();
        x += l._rect.width;
        letters.add(l);
      }
      return letters;
    }

    final fontSize = markSize * .2;
    var letters = lay(fontSize);
    final room = size.width - 32;
    if (letters.last._rect.right > room) {
      letters = lay(fontSize * room / letters.last._rect.right);
    }
    final at = Offset((size.width - letters.last._rect.right) / 2,
        f._center.dy + markSize * .5 + fontSize * .15);
    for (final l in letters) {
      l._rect = l._rect.shift(at);
    }
    _letters = letters;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _sim.skip,
      child: Semantics(
        label: 'LifeCharger',
        child: LayoutBuilder(builder: (context, box) {
          _place(box.biggest);
          final picture = RepaintBoundary(
            child: CustomPaint(
                painter: _IntroPainter(_sim, _letters), size: Size.infinite),
          );
          return AnimatedBuilder(
            animation: _sim,
            builder: (context, child) => Opacity(
                opacity: (1 - _sim.fade).clamp(0.0, 1.0), child: child),
            child: picture,
          );
        }),
      ),
    );
  }
}

class _IntroPainter extends CustomPainter {
  _IntroPainter(this.sim, this.letters) : super(repaint: sim);

  final _Sim sim;
  final List<IntroLetter> letters;

  @override
  void paint(Canvas canvas, Size size) {
    final f = sim.f, look = sim.look;
    final reach = look.shake * sim.shake;
    f._shake = Offset((f.rnd.nextDouble() - .5) * reach,
        (f.rnd.nextDouble() - .5) * reach);
    look.paintBackground(canvas, f);
    canvas
      ..save()
      ..translate(f.center.dx + f.shake.dx, f.center.dy + f.shake.dy)
      ..scale(f.scale);
    look
      ..paintRing(canvas, f)
      ..paintBolt(canvas, f)
      ..paintHit(canvas, f);
    canvas.restore();
    for (final l in letters) {
      look.paintLetter(canvas, f, l);
    }
    look.paintOverlay(canvas, f);
  }

  @override
  bool shouldRepaint(covariant _IntroPainter old) => old.letters != letters;
}
