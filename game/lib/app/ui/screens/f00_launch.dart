// F00 Launch: a port of design/canvas/F00_Launch.dc.html (three 390 x 844 frames), the app's first route
// (/launch, router/routes.dart):
//   1 splash  the native splash (flutter_native_splash: the 修仙 seal on #1A0804; the web shows the same as
//             HTML in web/index.html) hands over to this frame, which grows the rest around the seal in the
//             same place: ink-wash mountains and a pagoda, warm mist, slow golden rays, the gold wordmark
//             and the corner frame
//   2 loading the seal flies up to the title; backdrop = the player's current Meditation Site (Humble Hut
//             on a fresh install) with rising lanterns, cranes crossing the moon, petals and mist; the hero
//             meditates inside turning qi rays and ripple rings; the window panel holds the qi bar showing
//             REAL progress (services/boot.dart), a status line and a 诀 tip (訣 on the board; the brush font is simplified) changing every 7 s. At least
//             0.8 s. After 12 s: "Still gathering… slow connection"; a failed file on the web: "Can't reach
//             the sect" + Retry
//   3 ready   the hero turns gold, the rays brighten, the name plate and "Name · Realm · Ground" chip, the
//             breathing gold 入定 Tap to enter (the tap unlocks sound on the web). Shown on the web always
//             and on the first launch after install; returning phone players fade straight into the game.
// Then the Hub (or the opening cutscene F62 on a fresh install); the offline return (F61) opens over the
// Hub as before. Reduce Motion: rays, rings, petals, lanterns and cranes hold still, frames cut at once.
// Dev board states: ?board=F00A (splash), F00 / F00B (loading at 64%), F00C (ready), frozen.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import '../../../core/data.dart' show offlineCapSeconds, caveOfflineCapSeconds;
import '../../../core/model.dart' show Activity;
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/boot.dart';
import '../kit/kit.dart';
import '../modals/f66_menu.dart' show appVersion;
import '../vm/hero_look.dart';
import '../vm/play_vm.dart';

class F00Launch extends StatefulWidget {
  final GameController g;
  /// The loader (tests pass a fake); by default the real one (services/boot.dart).
  final Boot? boot;
  const F00Launch(this.g, {super.key, this.boot});
  @override
  State<F00Launch> createState() => _F00LaunchState();
}

class _F00LaunchState extends State<F00Launch> with TickerProviderStateMixin {
  GameController get g => widget.g;
  late final Boot boot = widget.boot ?? Boot(g);
  final int? board = Boot.board;

  /// 1: the splash's surroundings grown in around the seal.
  late final grow = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  /// splash -> loading (the seal flies to the title).
  late final toLoading = AnimationController(vsync: this, duration: const Duration(milliseconds: 750));
  /// loading -> ready (the hero turns gold).
  late final toReady = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  /// everything but the backdrop fades before the game's screen fades in.
  late final leave = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));

  /// The bar's shown progress, eased toward the real progress.
  final shown = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(_tick);
  Duration _lastTick = Duration.zero;
  double _now = 0; // seconds since the launch appeared (the ticker's clock)
  double _loadingAt = -1;
  bool _finishing = false, _entering = false, _still = false;
  int _tipStill = 0;
  Timer? _tipTimer;

  static const _tips = 8;

  @override
  void initState() {
    super.initState();
    boot.addListener(_onBoot);
    final b = board;
    if (b != null) {
      // a frozen board frame (dev): the art still loads, nothing advances
      grow.value = 1;
      toLoading.value = b >= 2 ? 1 : 0;
      toReady.value = b == 3 ? 1 : 0;
      shown.value = b == 3 ? 1 : .64;
    } else {
      // the web page already showed the ink, seal, wordmark and glow as HTML; Android only the seal
      grow.forward();
    }
    _tipTimer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (mounted && _still) setState(() => _tipStill = (_tipStill + 1) % _tips);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) boot.run(context);
    });
    _ticker.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = reduceMotion(context);
    if (_still) grow.value = 1;
  }

  void _onBoot() {
    if (mounted) setState(() {});
  }

  /// The launch's clock: eases the bar and moves splash -> loading -> ready / the game.
  void _tick(Duration elapsed) {
    final dt = ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.0, .1);
    _lastTick = elapsed;
    _now = elapsed.inMicroseconds / 1e6;
    if (board != null) return;
    // the bar: eased toward the real work done, never backwards
    final target = boot.progress;
    final v = shown.value;
    if (_still || boot.done && v > .985) {
      shown.value = math.max(v, target);
    } else if (target > v) {
      shown.value = math.min(target, v + math.max((target - v) * math.min(1, dt * 6), dt * .25));
    }
    final now = _now;
    // 1 -> 2: the backdrop and hero are decoded (or the network is slow / failing) and the splash has
    // been seen (Android: the native seal, then ~0.9 s here; web: the HTML already showed it)
    if (toLoading.value == 0 && !toLoading.isAnimating && (boot.sceneReady || boot.slow || boot.failed) && now >= (kIsWeb ? .45 : .9)) {
      _still ? toLoading.value = 1 : toLoading.forward();
    }
    if (toLoading.value == 1 && _loadingAt < 0) _loadingAt = now;
    // 2 -> 3 or the game: everything loaded, the bar full, the loading frame shown at least 0.8 s
    if (!_finishing && boot.done && shown.value >= .999 && _loadingAt >= 0 && now - _loadingAt >= .8) {
      _finishing = true;
      if (Boot.wantsReady(web: kIsWeb, launchedBefore: Boot.launchedBefore)) {
        _still ? toReady.value = 1 : toReady.forward();
      } else {
        _enter();
      }
    }
  }

  /// Into the game: the overlays fade, then the destination route fades in (router/routes.dart).
  Future<void> _enter() async {
    if (_entering) return;
    _entering = true;
    g.audio.unlock();
    if (toReady.value > 0) g.audio.sfx('ui_tap');
    if (!_still) await leave.forward();
    if (!mounted) return;
    final router = g.router;
    if (router != null) Boot.enter(g, router);
  }

  @override
  void dispose() {
    boot.removeListener(_onBoot);
    boot.dispose();
    _ticker.dispose();
    _tipTimer?.cancel();
    grow.dispose();
    toLoading.dispose();
    toReady.dispose();
    leave.dispose();
    shown.dispose();
    super.dispose();
  }

  // ================================================================== build
  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final scale = _stageScale(context);
    return AnimatedBuilder(
      animation: Listenable.merge([grow, toLoading, toReady, leave]),
      builder: (context, _) {
        final kl = Curves.easeInOutCubic.transform(toLoading.value);
        final kr = toReady.value;
        final out = 1 - leave.value;
        final ready = kr > 0;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: ready && kr >= .6 ? _enter : null, // the whole ready frame enters, like its button
          child: SizedBox(
            width: 390,
            height: 844,
            child: Stack(clipBehavior: Clip.none, children: [
              // full bleed past the stage on taller / wider phones (kit/bleed.dart)
              const Positioned.fill(child: Bleed(child: ColoredBox(color: _ink))),
              if (kl > 0) Positioned.fill(child: Opacity(opacity: kl, child: _scene(t, kr, out))),
              if (kl < 1) Positioned.fill(child: Opacity(opacity: 1 - kl, child: _splash(t, Curves.easeOut.transform(grow.value)))),
              // the seal: from the native splash's place (screen centre, 100 dp) up to the title
              _seal(kl, scale, out),
            ]),
          ),
        );
      },
    );
  }

  static const _ink = Color(0xFF1A0804);

  // ------------------------------------------------------------------ the seal
  Widget _seal(double k, double scale, double out) {
    double lerp(double a, double b) => a + (b - a) * k;
    final size = lerp(100 / scale, 76);
    final cy = lerp(422, 78);
    // Android: the glow grows in with the frame (the native icon has none); the web's HTML seal had it
    final glow = kIsWeb ? 1.0 : Curves.easeOut.transform(grow.value);
    return Positioned(
      left: 195 - size / 2,
      top: cy - size / 2,
      child: Opacity(opacity: k > 0 ? out : 1, child: _LaunchSeal(size: size, drop: lerp(6, 5), glowBlur: lerp(34, 26),
          glowColor: Color.lerp(const Color(0xBFFF6E46), const Color(0xB3FF7850), k)!.withValues(alpha: lerp(.75, .7) * glow))),
    );
  }

  // ------------------------------------------------------------------ 1 · splash
  Widget _splash(L10n t, double grow) {
    final g0 = kIsWeb ? 1.0 : grow; // parts the web's HTML splash already showed
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: Opacity(opacity: g0, child: const BleedGradient(_inkGround))),
      Positioned.fill(child: Opacity(opacity: grow, child: const BleedPaint(_InkMountains()))),
      _Mist(left: -60, top: 660, width: 520, height: 110, warm: true, opacity: grow),
      _Mist(left: 40, top: 600, width: 360, height: 70, warm: true, opacity: .7 * grow, delay: -8),
      // slow golden rays and the breathing glow behind the seal
      Positioned(left: -15, top: 212, child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 18),
          child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 420, height: 420, opacity: (.22 * grow).clamp(0.001, 1),
              filter: _cssFilter(sepia: 1, saturate: 2.5, hue: -15))))),
      Positioned(left: 65, top: 292, child: Looping(builder: (c, tm) {
        final b = Kf.breathe(tm);
        return Opacity(opacity: (b.opacity * grow).clamp(0.0, 1.0), child: Transform.scale(scale: b.scale,
            child: KitImage(Art.ui('kit/vfx/fx_glow'), width: 260, height: 260, filter: _cssFilter(hue: -40))));
      })),
      // the gold wordmark (shimmering) on its ledge
      Positioned(left: 0, width: 390, top: 500, child: Looping(builder: (c, tm) => Opacity(opacity: g0 * Kf.pulse(tm, 3.2),
          child: St(t.lcTitle, size: 26, color: K.goldEdge, align: TextAlign.center)))),
      Positioned(left: 95, top: 536, child: KitImage(Art.ui('hub/ledge_divider'), width: 200, height: 14, opacity: (.9 * grow).clamp(0.001, 1))),
      Positioned.fill(child: Opacity(opacity: grow, child: const _LaunchFx(motes: [_Mote(150, 560, 0), _Mote(240, 580, 2), _Mote(196, 600, 3.6)]))),
      Positioned.fill(child: IgnorePointer(child: Opacity(opacity: grow, child: const CustomPaint(painter: _Corners())))),
      // the web's thin progress shimmer, as on the HTML splash (web/index.html), until the loading frame
      if (kIsWeb) Positioned(left: 135, top: 566, child: Looping(builder: (c, tm) => _Shimmer(phase: Kf.phase(tm, 1.6)))),
    ]);
  }

  // ------------------------------------------------------------------ 2 + 3 · loading and ready
  Widget _scene(L10n t, double kr, double out) {
    final look = Boot.launchHero(g);
    final box = _heroBox(look.sprite);
    final rk = Curves.easeInOut.transform(kr);
    // the Hub meditates on the same ground: it stays while the rest fades, so the Hub fades in on it
    final dest = Boot.destination(g);
    final keepGround = dest == '/' && g.state.activity == Activity.meditate;
    double stagger(double a, double b) => Curves.easeOut.transform(((kr - a) / (b - a)).clamp(0.0, 1.0));
    final fresh = dest.startsWith('/intro');
    final vm = PlayVm(g, t);
    final name = vm.nameHanzi.isNotEmpty ? vm.nameHanzi : vm.name;
    return Stack(clipBehavior: Clip.none, children: [
      // the Hub's ground (as the Hub draws it, kit/bleed.dart)
      Positioned.fill(child: Opacity(opacity: keepGround ? 1 : out,
          child: Bleed(child: KitImage(Boot.launchGround(g), fit: BoxFit.cover, alignment: Alignment.topCenter)))),
      Positioned.fill(child: Opacity(opacity: out, child: Stack(clipBehavior: Clip.none, children: [
        const Positioned.fill(child: IgnorePointer(child: EdgeBand.both(above: Color(0xE00E081A), below: Color(0xF2140806), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xE00E081A), Color(0x8C0E081A), Color(0x000E081A), Color(0x000E081A), Color(0xBF140806), Color(0xF2140806)],
            stops: [0, .22, .38, .62, .80, 1])))))),
        const _Mist(left: -60, top: 590, width: 520, height: 90, opacity: .6),
        const _Mist(left: -20, top: 420, width: 430, height: 70, opacity: .35, delay: -6),
        const Positioned.fill(child: _LaunchFx(cranes: true, lanterns: true, petals: true)),
        // the title: wordmark and tagline on a gold ledge (the seal is drawn on top, _seal)
        Positioned(left: 0, width: 390, top: 130, child: Text(t.lcTitle, textAlign: TextAlign.center, maxLines: 1, softWrap: false,
            style: baloo(40, color: K.goldEdge).copyWith(shadows: _titleShadows))),
        Positioned(left: 65, top: 178, child: KitImage(Art.ui('hub/ledge_divider'), width: 260, height: 18)),
        Positioned(left: 0, width: 390, top: 202, child: St.thin(t.lcTagline, size: 12, color: K.cream, spacing: 3, align: TextAlign.center)),
        // qi gathering around the hero: turning rays (brighter when ready), the breathing glow, ripple rings
        Positioned(left: -35, top: 200, child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 18),
            child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 460, height: 460, opacity: .35 + .14 * rk)))),
        Positioned(left: 25, top: 260, child: Looping(builder: (c, tm) => Transform.rotate(angle: -Kf.spin(tm, 40),
            child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 340, height: 340, opacity: .25 + .1 * rk, filter: _cssFilter(hue: 110))))),
        Positioned(left: 45, top: 280, child: Looping(builder: (c, tm) {
          final b = Kf.breathe(tm);
          return Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale,
              child: KitImage(Art.ui('kit/vfx/fx_glow'), width: 300, height: 300)));
        })),
        Positioned(left: 95, top: 390, child: Looping(builder: (c, tm) => Stack(clipBehavior: Clip.none, children: [
          for (final d in const [0.0, 1.5])
            Builder(builder: (_) {
              final still = reduceMotion(c), k = Curves.easeOut.transform(Kf.phase(tm, 3, d));
              return Opacity(opacity: still ? .5 : .95 * (1 - k), child: Transform.scale(scale: still ? 1 : .55 + .8 * k,
                  child: KitImage(Art.ui('kit/vfx/fx_ring'), width: 200, height: 200)));
            }),
        ]))),
        // the hero, bobbing; cyan qi glow while loading, gold when ready
        Positioned.fromRect(rect: box, child: Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm)),
            child: _GlowHero(look: look, gold: Curves.easeInOut.transform((kr / .6).clamp(0.0, 1.0)))))),
        const Positioned.fill(child: _LaunchFx(motes: [
          _Mote(120, 520, 0, cyan: true), _Mote(262, 500, 1.6), _Mote(196, 540, 3.1, cyan: true), _Mote(86, 470, 4.2), _Mote(300, 540, 2.4),
        ])),
        for (final s in const [(70.0, 330.0, 26.0, .4), (298.0, 300.0, 20.0, 1.2), (320.0, 420.0, 18.0, .8)])
          Positioned(left: s.$1, top: s.$2, child: Looping(builder: (c, tm) {
            final w = Kf.twinkle(tm, 1.9, s.$4);
            return Opacity(opacity: w.opacity, child: Transform.scale(scale: w.scale,
                child: KitImage(Art.ui('kit/vfx/fx_spark'), width: s.$3, height: s.$3)));
          })),
        // 2 · the loading panel
        if (kr < 1) Positioned.fill(child: Opacity(opacity: 1 - Curves.easeOut.transform((kr / .5).clamp(0.0, 1.0)), child: _panel(t))),
        // 3 · the returning cultivator: name plate, "Name · Realm · Ground", the gold button, the version
        if (kr > 0 && !fresh && name.isNotEmpty) ...[
          Positioned(left: 100, top: 582 + 8 * (1 - stagger(.25, .7)), child: Opacity(opacity: stagger(.25, .7), child: SizedBox(width: 190, height: 54,
              child: Stack(children: [
                Positioned.fill(child: KitImage(Art.ui('hub/plate_name'))),
                Positioned.fill(child: Padding(padding: const EdgeInsets.only(bottom: 2), child: Center(child: BrushText(name,
                    size: vm.nameHanzi.isNotEmpty ? 26 : 21, shadows: const [Shadow(offset: Offset(0, 2), color: K.rose)])))),
              ])))),
          Positioned(left: 0, right: 0, top: 646 + 8 * (1 - stagger(.35, .8)), child: Opacity(opacity: stagger(.35, .8),
              child: Center(child: _ReturnChip(name: vm.name, realm: vm.realm, ground: vm.meditateRibbonName)))),
        ],
        if (kr > 0) ...[
          Positioned(left: 85, top: 712 + 10 * (1 - stagger(.45, 1)), child: Opacity(opacity: stagger(.45, 1), child: _EnterButton(t, onTap: _enter))),
          Positioned(left: 0, width: 390, top: 800, child: Opacity(opacity: stagger(.5, 1),
              child: St.thin(t.lcVersion(appVersion), size: 11, color: const Color(0x99FFF3D6), align: TextAlign.center))),
        ],
      ]))),
    ]);
  }

  /// The window panel: banner, qi bar (real progress), status, percentage, a ledge and the rotating tip.
  Widget _panel(L10n t) {
    final status = boot.failed
        ? t.lcStatusFailed
        : boot.slow
            ? t.lcStatusSlow
            : switch (boot.step) {
                BootStep.save => t.lcStatusSave,
                BootStep.scene => t.lcStatusScene,
                BootStep.screen => t.lcStatusScreen,
                BootStep.sound => t.lcStatusSound,
                BootStep.done => t.lcStatusDone,
              };
    final frozen = board != null;
    return Stack(clipBehavior: Clip.none, children: [
      const Positioned(left: 18, top: 612, child: KitWindow(width: 354, height: 184, child: SizedBox())),
      Positioned(left: 105, top: 598, child: FrameBox(Frame.banner, width: 180, height: 44,
          // `.st.thin`; its hanzi fall back to the bundled brush font (the web would wait for a CJK download)
          child: Center(child: Text(t.lcBanner, maxLines: 1, softWrap: false,
              style: baloo(14, color: K.goldEdge).copyWith(shadows: KOutline.thin, fontFamilyFallback: const [KFont.brush, ...KFont.headFallback]))))),
      // the qi bar with its cap
      Positioned(left: 64, top: 662, width: 282, child: ValueListenableBuilder<double>(valueListenable: shown,
          builder: (c, v, _) => Semantics(label: t.lcLoadingLabel('${(v * 100).round()}'), child: _QiBar(v)))),
      Positioned(left: 38, top: 652, child: KitImage(Art.ui('hub/cap_qi'), width: 34, height: 34)),
      Positioned(left: 64, top: 690, child: St.thin(frozen ? t.lcStatusScene : status, size: 12,
          color: boot.failed ? K.hpText : K.jade1)),
      Positioned(right: 44, top: 688, child: ValueListenableBuilder<double>(valueListenable: shown,
          builder: (c, v, _) => St('${(v * 100).floor()}%', size: 15, color: K.cream))),
      Positioned(left: 55, top: 714, child: KitImage(Art.ui('hub/ledge_divider'), width: 280, height: 14, opacity: .8)),
      if (boot.failed)
        Positioned(left: 125, top: 730, child: KitButton(label: t.lcRetry, width: 140, height: 44, fontSize: 15, onTap: () {
          g.audio.sfx('ui_tap');
          boot.retry(context);
        }))
      else
        Positioned(left: 44, top: 734, width: 302, child: _still || frozen
            ? _Tip(text: _tipText(t, frozen ? 0 : _tipStill), seal: t.lcTipSeal)
            : Looping(builder: (c, tm) {
                final i = (tm / 7).floor() % _tips, p = Kf.phase(tm, 7);
                // tipfade: 0 -> 1 by 12 %, 1 until 88 %, -> 0 (ease-in-out)
                final o = p < .12 ? Curves.easeInOut.transform(p / .12) : p > .88 ? Curves.easeInOut.transform((1 - p) / .12) : 1.0;
                return Opacity(opacity: o, child: _Tip(text: _tipText(t, i), seal: t.lcTipSeal));
              })),
    ]);
  }

  String _tipText(L10n t, int i) => switch (i) {
        0 => t.lcTip1,
        1 => t.lcTip2,
        2 => t.lcTip3,
        3 => t.lcTip4('${(offlineCapSeconds / 3600).round()}', '${(caveOfflineCapSeconds / 3600).round()}'),
        4 => t.lcTip5,
        5 => t.lcTip6,
        6 => t.lcTip7,
        _ => t.lcTip8,
      };

  /// The board drew the Mortal meditation (219 x 275 at 85, 290). Robes with a lotus cushion are taller
  /// (the Hub draws the Mortal at .74 of them), kept on the same feet line.
  static Rect _heroBox(String sprite) {
    if (sprite.contains('_mortal_')) return const Rect.fromLTWH(85, 290, 219, 275);
    const h = 330.0, w = h * 1.25;
    return const Rect.fromLTWH(194.5 - w / 2, 565 - h, w, h);
  }

  static const _titleShadows = [
    Shadow(offset: Offset(1.6, 0), color: K.rose), Shadow(offset: Offset(-1.6, 0), color: K.rose),
    Shadow(offset: Offset(0, 1.6), color: K.rose), Shadow(offset: Offset(0, -1.6), color: K.rose),
    Shadow(offset: Offset(0, 4), color: K.rose), Shadow(blurRadius: 18, color: Color(0x99FFC85A)),
  ];
}

/// The stage scale PhoneFrame gives the 390 x 844 screen (router/routes.dart): cover when that trims at
/// most 3% off two edges, else contain. The splash seal divides by it to stay 100 dp, the native size.
double _stageScale(BuildContext context) {
  final mq = MediaQuery.of(context);
  var size = mq.size;
  if (defaultTargetPlatform != TargetPlatform.android) size = mq.padding.deflateSize(size);
  if (size.isEmpty) return 1;
  // PhoneFrame always shows the whole stage (contain), centred (router/routes.dart)
  return math.min(size.width / 390, size.height / 844);
}

/// CSS blur radius -> Flutter BoxShadow blurRadius (CSS sigma = r / 2).
double _cssBlur(double r) => math.max(0, (r / 2 - .5) / .57735);

/// CSS `filter: sepia() saturate() hue-rotate()` (applied in that order) as one colour matrix.
ColorFilter _cssFilter({double sepia = 0, double saturate = 1, double hue = 0}) {
  List<double> mul(List<double> a, List<double> b) => [
        for (var r = 0; r < 3; r++)
          for (var c = 0; c < 3; c++) a[r * 3] * b[c] + a[r * 3 + 1] * b[3 + c] + a[r * 3 + 2] * b[6 + c],
      ];
  final s = 1 - sepia;
  final sep = [
    .393 + .607 * s, .769 - .769 * s, .189 - .189 * s,
    .349 - .349 * s, .686 + .314 * s, .168 - .168 * s,
    .272 - .272 * s, .534 - .534 * s, .131 + .869 * s,
  ];
  final sat = [
    .213 + .787 * saturate, .715 - .715 * saturate, .072 - .072 * saturate,
    .213 - .213 * saturate, .715 + .285 * saturate, .072 - .072 * saturate,
    .213 - .213 * saturate, .715 - .715 * saturate, .072 + .928 * saturate,
  ];
  final a = hue * math.pi / 180, cs = math.cos(a), sn = math.sin(a);
  final hr = [
    .213 + cs * .787 - sn * .213, .715 - cs * .715 - sn * .715, .072 - cs * .072 + sn * .928,
    .213 - cs * .213 + sn * .143, .715 + cs * .285 + sn * .140, .072 - cs * .072 - sn * .283,
    .213 - cs * .213 - sn * .787, .715 - cs * .715 + sn * .715, .072 + cs * .928 + sn * .072,
  ];
  final m = mul(hr, mul(sat, sep));
  return ColorFilter.matrix(<double>[
    m[0], m[1], m[2], 0, 0,
    m[3], m[4], m[5], 0, 0,
    m[6], m[7], m[8], 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

// ==================================================================== parts

/// `.seal` 修仙 with the launch's glow: vermilion, cream-gold rim and glyphs, rotated -5deg.
class _LaunchSeal extends StatelessWidget {
  final double size, drop, glowBlur;
  final Color glowColor;
  const _LaunchSeal({required this.size, required this.drop, required this.glowBlur, required this.glowColor});
  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -5 * math.pi / 180,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: KGrad.seal,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: K.goldEdge, width: 2),
            boxShadow: [
              if (glowColor.a > 0) BoxShadow(color: glowColor, blurRadius: _cssBlur(glowBlur)),
              const BoxShadow(color: K.rose, spreadRadius: 2),
              BoxShadow(color: K.shadow, offset: Offset(0, drop), spreadRadius: 2),
            ],
          ),
          child: Text('修\n仙', textAlign: TextAlign.center, style: brush(size * .42, color: K.goldEdge, height: .95)),
        ),
      );
}

/// `.mist`: a soft lilac (or warm) cloud drifting 14 px either way over 16 s.
class _Mist extends StatelessWidget {
  final double left, top, width, height, opacity, delay;
  final bool warm;
  const _Mist({required this.left, required this.top, required this.width, required this.height, this.opacity = 1, this.delay = 0, this.warm = false});
  @override
  Widget build(BuildContext context) => Positioned(
        left: left,
        top: top,
        child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.translate(
            offset: Offset(reduceMotion(c) ? 0 : -14 + 28 * Kf.wave(tm, 16, delay), 0),
            child: Opacity(opacity: opacity.clamp(0.0, 1.0), child: RadialGlow(width: width, height: height,
                colors: warm ? const [Color(0x47FFC8A0), Color(0x00FFC8A0)] : const [Color(0x8CE6DCFF), Color(0x00E6DCFF)]))))),
      );
}

/// The splash's ink: radial-gradient(ellipse at 50% 46%, #3A140A, #1A0804 60%, #0E0402), the CSS
/// farthest-corner ellipse (radii = sqrt(2) x the distances to the farthest sides: 276 x 644 on the
/// stage), its outer colour carried on over the bleed (kit/bleed.dart).
const _inkGround = RadialGradient(center: Alignment(0, -.08), radius: math.sqrt2 * .5, colors: [Color(0xFF3A140A), Color(0xFF1A0804), Color(0xFF0E0402)],
    stops: [0, .6, 1], transform: _Ellipse());

/// Stretches a radial gradient (radius = half the box width here) into the ink's ellipse: y scaled by
/// .54 x 844 / (.5 x 390) about the centre.
class _Ellipse extends GradientTransform {
  const _Ellipse();
  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final c = Offset(bounds.center.dx, bounds.top + bounds.height * .46);
    final k = (.54 * bounds.height) / (.5 * bounds.width);
    return Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..scaleByDouble(1, k, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }
}

/// The splash's ink-wash scene (the board's SVG): the moon, two mountain ranges, the pagoda, two birds.
class _InkMountains extends CustomPainter {
  const _InkMountains();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 390, size.height / 844);
    final gold = Paint()..color = const Color(0x24E8B657);
    canvas.drawCircle(const Offset(195, 250), 64, gold);
    canvas.drawCircle(const Offset(195, 250), 44, gold..color = const Color(0x1AE8B657));
    // (run on past the stage's sides and foot, into the bleed: kit/bleed.dart)
    final far = Path()
      ..moveTo(-600, 640)
      ..lineTo(0, 640);
    for (final p in const [(30, 600), (60, 618), (110, 540), (150, 590), (190, 560), (240, 610), (290, 520), (340, 590), (390, 560)]) {
      far.lineTo(p.$1.toDouble(), p.$2.toDouble());
    }
    far
      ..lineTo(990, 560)
      ..lineTo(990, 1444)
      ..lineTo(-600, 1444)
      ..close();
    canvas.drawPath(far, Paint()
      ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE66A321E), Color(0x001A0804)])
          .createShader(const Rect.fromLTRB(0, 520, 390, 844)));
    final near = Path()
      ..moveTo(-600, 720)
      ..lineTo(0, 720)
      ..quadraticBezierTo(50, 660, 100, 690)
      ..quadraticBezierTo(160, 630, 220, 680)
      ..quadraticBezierTo(290, 640, 340, 670)
      ..quadraticBezierTo(370, 655, 390, 668)
      ..lineTo(990, 668)
      ..lineTo(990, 1444)
      ..lineTo(-600, 1444)
      ..close();
    canvas.drawPath(near, Paint()
      ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF40180C), Color(0xFF140603)])
          .createShader(const Rect.fromLTRB(0, 655, 390, 844)));
    final pagoda = Paint()..color = const Color(0xFF3A1A10);
    canvas.drawPath(Path()
      ..moveTo(64, 690)
      ..relativeLineTo(6, -40)
      ..relativeLineTo(6, 40)
      ..close(), pagoda);
    canvas.drawPath(Path()
      ..moveTo(58, 668)
      ..relativeLineTo(24, 0)
      ..relativeLineTo(-4, -6)
      ..relativeLineTo(-16, 0)
      ..close(), pagoda);
    canvas.drawPath(Path()
      ..moveTo(60, 656)
      ..relativeLineTo(20, 0)
      ..relativeLineTo(-10, -10)
      ..close(), pagoda);
    final bird = Paint()
      ..color = const Color(0xCC6A3A22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()
      ..moveTo(250, 300)
      ..relativeQuadraticBezierTo(8, -7, 16, 0)
      ..relativeQuadraticBezierTo(8, -7, 16, 0), bird);
    canvas.drawPath(Path()
      ..moveTo(290, 280)
      ..relativeQuadraticBezierTo(6, -5, 12, 0)
      ..relativeQuadraticBezierTo(6, -5, 12, 0), bird);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_InkMountains o) => false;
}

/// The ornate gold corner brackets (46 px, 3 px gold with a rosewood edge, a diamond at the tip), 8 px
/// further in than the board so the rounded display corners on phones don't cut the diamonds.
class _Corners extends CustomPainter {
  const _Corners();
  @override
  void paint(Canvas canvas, Size size) {
    final edge = Paint()
      ..color = K.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    final gold = Paint()
      ..color = K.goldRim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final (fx, fy) in const [(false, false), (true, false), (false, true), (true, true)]) {
      canvas.save();
      // mirror each corner from the top-left one
      canvas.translate(fx ? size.width : 0, fy ? size.height : 0);
      canvas.scale(fx ? -1 : 1, fy ? -1 : 1);
      canvas.translate(8, 8);
      final l = Path()
        ..moveTo(17.5, 62)
        ..lineTo(17.5, 27.5)
        ..arcToPoint(const Offset(27.5, 17.5), radius: const Radius.circular(10))
        ..lineTo(62, 17.5);
      canvas.drawPath(l, edge);
      canvas.drawPath(l, gold);
      canvas.save();
      canvas.translate(14, 14);
      canvas.rotate(math.pi / 4);
      final d = Rect.fromCenter(center: Offset.zero, width: 10, height: 10);
      canvas.drawRect(d.inflate(1.5), Paint()..color = K.rose);
      canvas.drawRect(d, Paint()..color = K.goldRim);
      canvas.restore();
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Corners o) => false;
}

/// The web splash's thin gold line with a travelling glint (120 x 3), as in web/index.html.
class _Shimmer extends StatelessWidget {
  final double phase;
  const _Shimmer({required this.phase});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 120,
        height: 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: Stack(children: [
            const Positioned.fill(child: ColoredBox(color: Color(0x40E8B657))),
            Positioned(left: -40 + 160 * phase, top: 0, bottom: 0, width: 40, child: const DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Color(0x00FFE7A0), Color(0xFFFFE7A0), Color(0x00FFE7A0)])))),
          ]),
        ),
      );
}

/// `.bar.qi` with the loading's sheen: a dark well with a gold rim, the cyan fill = [value], a white band
/// sweeping along the fill every 2.2 s (none under Reduce Motion).
class _QiBar extends StatelessWidget {
  final double value;
  const _QiBar(this.value);
  @override
  Widget build(BuildContext context) => Container(
        height: 16,
        decoration: BoxDecoration(
          color: K.rose3,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: K.goldRim, width: 2),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              heightFactor: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Stack(fit: StackFit.expand, children: [
                  const DecoratedBox(decoration: BoxDecoration(gradient: KGrad.qiBar)),
                  if (value > 0)
                    LayoutBuilder(builder: (c, box) => Looping(builder: (c, tm) {
                      if (reduceMotion(c)) return const SizedBox();
                      final k = Curves.easeInOut.transform(Kf.phase(tm, 2.2));
                      final w = box.maxWidth;
                      return Stack(children: [
                        Positioned(left: -.4 * w + 1.6 * w * k, top: 0, bottom: 0, width: .3 * w, child: const DecoratedBox(decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [Color(0x00FFFFFF), Color(0xA6FFFFFF), Color(0x00FFFFFF)])))),
                      ]);
                    })),
                ]),
              ),
            ),
          ),
        ),
      );
}

/// A tip: the 訣 seal and one or two lines of copy.
class _Tip extends StatelessWidget {
  final String text, seal;
  const _Tip({required this.text, required this.seal});
  @override
  Widget build(BuildContext context) => Row(children: [
        Seal(seal, size: 30, fontSize: 19, angle: -4, radius: 4),
        const SizedBox(width: 10),
        Expanded(child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: nunito(13, color: K.muted, height: 1.3))),
      ]);
}

/// The ready frame's chip: "Name · Realm · Ground".
class _ReturnChip extends StatelessWidget {
  final String name, realm, ground;
  const _ReturnChip({required this.name, required this.realm, required this.ground});
  @override
  Widget build(BuildContext context) {
    const dot = St.thin(' · ', size: 13, color: K.goldRim);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 4.5, 12, 4.5),
      decoration: BoxDecoration(
        gradient: KGrad.roseV,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: K.goldRim, width: 1.5),
        boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        St.thin(name, size: 13, color: K.cream),
        dot,
        St.thin(realm, size: 13, color: K.jade1),
        dot,
        St.thin(ground, size: 13, color: K.cream),
      ]),
    );
  }
}

/// The breathing gold 入定 Tap to enter (220 x 62).
class _EnterButton extends StatelessWidget {
  final L10n t;
  final VoidCallback onTap;
  const _EnterButton(this.t, {required this.onTap});
  @override
  Widget build(BuildContext context) => Looping(builder: (c, tm) {
        final b = Kf.breathe(tm, 2.6);
        final still = reduceMotion(c);
        return Opacity(
          opacity: still ? 1 : b.opacity,
          child: Transform.scale(
            scale: still ? 1 : b.scale,
            child: Pressable(
              onTap: onTap,
              sink: 4,
              semantics: t.lcEnterLabel,
              child: FrameBox(Frame.btnGold, width: 220, height: 62, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(t.lcEnterGlyph, style: brush(26, color: K.seal2)),
                const SizedBox(width: 6),
                // a longer translation shrinks to fit the plaque
                Flexible(child: FittedBox(fit: BoxFit.scaleDown,
                    child: Text(t.lcEnter, maxLines: 1, softWrap: false, style: baloo(21, color: K.ink)))),
              ])),
            ),
          ),
        );
      });
}

/// The meditating hero with the board's drop-shadow glow: cyan qi while loading, gold (two layers) when
/// ready ([gold] blends them).
class _GlowHero extends StatelessWidget {
  final HeroLook look;
  final double gold;
  const _GlowHero({required this.look, required this.gold});

  Widget _halo(Color c, double r) => Positioned.fill(child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: r / 2, sigmaY: r / 2, tileMode: TileMode.decal),
        child: Image.asset(look.plain, fit: BoxFit.contain, alignment: Alignment.bottomCenter, color: c, colorBlendMode: BlendMode.srcIn,
            gaplessPlayback: true, errorBuilder: (c, e, s) => const SizedBox()),
      ));

  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        if (gold < 1) Positioned.fill(child: Opacity(opacity: 1 - gold, child: Stack(children: [_halo(const Color(0x8C9AFFD8), 12)]))),
        if (gold > 0)
          Positioned.fill(child: Opacity(opacity: gold, child: Stack(children: [
            _halo(const Color(0xF2FFD678), 16),
            _halo(const Color(0xB3FFD678), 22),
            _halo(const Color(0xFFFFF0BE), 4),
          ]))),
        Positioned.fill(child: KitImage(look.path, fit: BoxFit.contain, alignment: Alignment.bottomCenter, semanticLabel: null)),
      ]);
}

// -------------------------------------------------------------------- particles (one painter, one clock)

class _Mote {
  final double x, y, delay;
  final bool cyan;
  const _Mote(this.x, this.y, this.delay, {this.cyan = false});
}

/// The board's small moving things in one painter on an ambient clock (kit/ambient.dart): rising motes,
/// cranes crossing the moon, lanterns rising off the water, falling petals. Nothing under Reduce Motion
/// (the board hides them).
class _LaunchFx extends StatefulWidget {
  final bool cranes, lanterns, petals;
  final List<_Mote> motes;
  const _LaunchFx({this.cranes = false, this.lanterns = false, this.petals = false, this.motes = const []});
  @override
  State<_LaunchFx> createState() => _LaunchFxState();
}

class _LaunchFxState extends AmbientState<_LaunchFx> {
  late final _painter = _FxPainter(widget, clock);
  @override
  Widget build(BuildContext context) =>
      still ? const SizedBox.expand() : IgnorePointer(child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _painter)));
}

class _FxPainter extends CustomPainter {
  final _LaunchFx w;
  final ValueNotifier<double> clock;
  _FxPainter(this.w, this.clock) : super(repaint: clock);

  final _glow = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
  final _dot = Paint();
  final _wing = Paint()
    ..color = const Color(0xFF1A1430)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4
    ..strokeCap = StrokeCap.round;
  final _lanGlow = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
  final _lan = Paint();
  final _petal = Paint();
  final _petalEdge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = .6
    ..color = const Color(0x73781E3C);

  static const _lanterns = [(40.0, 720.0, 0.0, 1.0), (300.0, 760.0, 3.5, .8), (350.0, 700.0, 7.0, .7), (90.0, 780.0, 10.0, .9)];
  static const _petals = [(60.0, 0.0, 9.0), (150.0, 2.5, 11.0), (250.0, 1.2, 8.5), (330.0, 4.0, 10.0), (110.0, 6.0, 12.0), (290.0, 7.3, 9.5), (390.0, 3.1, 10.5)];
  // the three wings (start, two quads) with the centre line they flap about, and their delays
  static const _wings = [(4.0, 22.0, 10.0, -12.0, 20.0, 19.0, 0.0), (46.0, 10.0, 8.0, -9.0, 16.0, 7.75, .3), (60.0, 32.0, 6.0, -7.0, 12.0, 30.25, .6)];

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    canvas.save();
    canvas.scale(size.width / 390, size.height / 844);
    if (w.cranes) {
      final k = Kf.phase(t, 26);
      canvas.save();
      canvas.translate(-80 + 550 * k, 150 + 20 - 70 * k);
      for (final (x, y, cx, cy, dx, mid, d) in _wings) {
        final s = 1 - 1.55 * Kf.wave(t, 1.1, d);
        canvas.save();
        canvas.translate(0, mid);
        canvas.scale(1, s);
        canvas.translate(0, -mid);
        canvas.drawPath(Path()
          ..moveTo(x, y)
          ..relativeQuadraticBezierTo(cx, cy, dx, 0)
          ..relativeQuadraticBezierTo(cx, cy, dx, 0), _wing);
        canvas.restore();
      }
      canvas.restore();
    }
    if (w.lanterns) {
      for (final (x, y, d, sc) in _lanterns) {
        final k = Kf.phase(t, 14, d);
        final op = k < .12 ? k / .12 : 1 - (k - .12) / .88;
        final c = Offset(x + 6, y + 8 - 420 * k);
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.scale(sc);
        _lanGlow.color = Color.fromRGBO(255, 170, 60, .55 * op);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-10, -12, 20, 24), const Radius.circular(8)), _lanGlow);
        const r = Rect.fromLTWH(-6, -8, 12, 16);
        _lan.shader = RadialGradient(center: const Alignment(0, -.2), radius: .75, colors: [
          const Color(0xFFFFF3C0).withValues(alpha: op), const Color(0xFFFFB040).withValues(alpha: op), const Color(0xFFD0501A).withValues(alpha: op),
        ], stops: const [0, .55, 1]).createShader(r);
        canvas.drawRRect(RRect.fromRectAndCorners(r, topLeft: const Radius.circular(4), topRight: const Radius.circular(4),
            bottomLeft: const Radius.circular(6), bottomRight: const Radius.circular(6)), _lan);
        canvas.restore();
      }
    }
    if (w.petals) {
      for (final (x, d, per) in _petals) {
        final k = Kf.phase(t, per, d);
        final op = k < .1 ? .95 * k / .1 : .95 - .75 * (k - .1) / .9;
        canvas.save();
        canvas.translate(x + 5.5 - 70 * k, 4 - 40 + 920 * k);
        canvas.rotate(k * 3 * math.pi);
        final rr = RRect.fromRectAndCorners(const Rect.fromLTWH(-5.5, -4, 11, 8),
            topRight: const Radius.elliptical(11, 8), bottomLeft: const Radius.elliptical(11, 8));
        _petal.shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [const Color(0xFFFFE3EC).withValues(alpha: op), const Color(0xFFF59AB4).withValues(alpha: op)]).createShader(rr.outerRect);
        canvas.drawRRect(rr, _petal);
        _petalEdge.color = Color.fromRGBO(120, 30, 60, .45 * op);
        canvas.drawRRect(rr, _petalEdge);
        canvas.restore();
      }
    }
    for (final m in w.motes) {
      final r = Kf.rise(t, 5.5, m.delay);
      final op = r.opacity.clamp(0.0, 1.0);
      if (op <= 0) continue;
      final c = Offset(m.x + 3, m.y + 3 + r.dy);
      _glow.color = (m.cyan ? const Color(0xE69AFFD8) : const Color(0xE6FFE08A)).withValues(alpha: .9 * op);
      canvas.drawCircle(c, 5 * r.scale, _glow);
      _dot.color = (m.cyan ? const Color(0xFFC8FFE6) : const Color(0xFFFFF0B8)).withValues(alpha: op);
      canvas.drawCircle(c, 3 * r.scale, _dot);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FxPainter o) => o.w != w || o.clock != clock;
}
