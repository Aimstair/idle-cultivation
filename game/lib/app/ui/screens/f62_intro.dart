// F62 Opening cutscene, following the storyboard design/screens/F62_Intro.dc.html (each frame is a
// full 390 x 844 screen): 1 the strongest under heaven (0-6 s), 2 betrayal (6-12 s), 3 waking as a
// mortal (12-18 s, "Tap to continue") -> character creation (F63) -> 4 the title card ("Tap to open
// your meridians") -> the Hub and the tutorial (F64). Frames advance by themselves or on a tap; Skip ▸
// sits top-right of every frame (before creation it jumps to creation, after it to the tutorial).
// Plays on a fresh install (no account prompt, no ads before it); replay from the Memory Fragments
// journal (F65, ?replay=1: frames 1-3, then back). Reduce Motion: the cracks and shards stay still.
// Route /intro (?frame=1..4).

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/modal_vm.dart' show spriteRect;

class F62Intro extends StatefulWidget {
  final GameController g;
  final int frame; // 1-4
  final bool replay;
  const F62Intro(this.g, {super.key, this.frame = 1, this.replay = false});
  @override
  State<F62Intro> createState() => _F62IntroState();
}

class _F62IntroState extends State<F62Intro> {
  late int frame = widget.frame.clamp(1, 4);
  bool _auto = true;

  GameController get g => widget.g;

  @override
  void initState() {
    super.initState();
    _schedule();
    if (frame == 4) WidgetsBinding.instance.addPostFrameCallback((_) => g.audio.stinger('stg_realm')); // the title stamps in with a gong
  }

  /// Frames 1-2 move on after 6 s each (the storyboard's timing); frame 3 waits for a tap.
  void _schedule() {
    if (frame > 2 || g.demoMode) return;
    final f = frame;
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted && _auto && frame == f) _next();
    });
  }

  void _next() {
    g.audio.sfx('ui_tap');
    if (frame < 3) {
      setState(() => frame++);
      _schedule();
      return;
    }
    if (frame == 3) return _toCreation();
    _toGame();
  }

  void _toCreation() {
    _auto = false;
    if (widget.replay) {
      final r = GoRouter.of(context);
      r.canPop() ? r.pop() : r.go('/');
      return;
    }
    GoRouter.of(context).go('/create');
  }

  void _toGame() => GoRouter.of(context).go('/');

  void _skip() {
    g.audio.sfx('ui_tap');
    frame == 4 ? _toGame() : _toCreation();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final female = g.state.female;
    final still = reduceMotion(context);
    final scene = switch (frame) {
      1 => _frame1(t, female, still),
      2 => _frame2(t, female, still),
      3 => _frame3(t, female),
      _ => _frame4(t, female, still),
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _next,
      child: SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: AnimatedSwitcher(duration: Duration(milliseconds: still ? 0 : 420), child: KeyedSubtree(key: ValueKey(frame), child: scene))),
        // subtitle band and the five dots (frame 4 keeps only the dots)
        Positioned(left: 0, right: 0, bottom: 0, height: frame == 4 ? 60 : 150, child: IgnorePointer(child: Stack(clipBehavior: Clip.none, children: [
          // out to the phone's sides and foot (kit/bleed.dart)
          const Positioned.fill(child: EdgeBand.bottom(outer: Color(0xE00A0408), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter,
                end: Alignment.bottomCenter, colors: [Color(0x000A0408), Color(0xE00A0408)], stops: [0, .4]))))),
          if (frame < 4)
            Positioned(left: 24, right: 24, bottom: 44, child: Text(
              switch (frame) { 1 => t.inLine1, 2 => t.inLine2, _ => t.inPlace },
              textAlign: TextAlign.center,
              style: frame == 3
                  ? nunito(13, color: K.muted, height: 1.3).copyWith(shadows: _subShadow)
                  : nunito(17, color: K.cream, height: 1.3).copyWith(fontStyle: FontStyle.italic, shadows: _subShadow),
            )),
          Positioned(left: 0, right: 0, bottom: 18, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 1; i <= 5; i++) ...[
              if (i > 1) const SizedBox(width: 8),
              Container(width: 11, height: 11, decoration: BoxDecoration(shape: BoxShape.circle,
                  color: i == (frame == 4 ? 5 : frame) ? K.gold2 : const Color(0x4DFFF3D6), border: Border.all(color: const Color(0xCC2A1008), width: 1.5))),
            ],
          ])),
        ]))),
        // Skip ▸ (top-right of frames 1-3; the title card has none on the board, a tap starts the tutorial)
        if (frame < 4) Positioned(right: 14, top: 16, child: GestureDetector(
          onTap: _skip,
          child: Semantics(button: true, label: t.inSkip, child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              St.thin(t.inSkip, size: 12.5, color: K.muted),
              const SizedBox(width: 5),
              const Glyph(GlyphDef(strokes: ['M8 4l8 8-8 8'], width: 4), size: 11, color: K.muted),
            ]),
          )),
        )),
      ])),
    );
  }

  static const _subShadow = [Shadow(offset: Offset(0, 2), color: K.rose), Shadow(blurRadius: 6, color: Color(0xCC000000))];

  // ------------------------------------------------------------------ 1 · the strongest under heaven
  Widget _frame1(L10n t, bool female, bool still) {
    final hero = 'hero_${female ? 'f' : 'm'}_golden_core';
    final hb = spriteRect(hero, const Rect.fromLTWH(45, 230, 300, 450));
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: BleedPaint(_Frame1Bg())), // full bleed (kit/bleed.dart)
      Positioned(left: 15, top: 150, child: Looping(builder: (c, tm) {
        final k = Kf.wave(tm, 2.4);
        return Opacity(opacity: .7 + .3 * k, child: Transform.scale(scale: 1 + .06 * k, child: const RadialGlow(width: 360, height: 480,
            colors: [Color(0xF2FFF0B0), Color(0x80FFC040), Color(0x00FF8020)], stops: [0, .45, 1])));
      })),
      Positioned(left: -65, top: 130, child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 18),
          child: Opacity(opacity: .75, child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 520, height: 520))))),
      Positioned.fromRect(rect: hb, child: _glowSprite(Art.char(hero), hb.size, const Color(0xE6FFDC78), 24)),
      Positioned.fill(child: CustomPaint(painter: _SwordOfLight())),
      const Positioned.fill(child: MoteLayer([Mote(90, 620, 0), Mote(280, 600, 1.3), Mote(190, 650, 2.6)], size: 6)),
      Positioned(right: 26, top: 60, child: Column(children: [
        for (final ch in '天下第一'.characters)
          Text(ch, style: brush(62, color: K.goldEdge, height: 1).copyWith(shadows: const [
            Shadow(blurRadius: 2, color: K.rose), Shadow(offset: Offset(2, 0), color: K.rose), Shadow(offset: Offset(-2, 0), color: K.rose),
            Shadow(offset: Offset(0, 2), color: K.rose), Shadow(offset: Offset(0, -2), color: K.rose), Shadow(offset: Offset(0, 4), color: K.rose),
            Shadow(blurRadius: 18, color: Color(0xE6FFC850)),
          ])),
      ])),
      Positioned(left: 18, top: 60, child: Transform.rotate(angle: -4 * math.pi / 180, child: Container(
        width: 110,
        padding: const EdgeInsets.fromLTRB(0, 3.5, 0, 3.5),
        decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
        child: St.thin(t.inPastTitle, size: 11, color: K.goldEdge, align: TextAlign.center),
      ))),
    ]);
  }

  // ------------------------------------------------------------------ 2 · betrayal
  Widget _frame2(L10n t, bool female, bool still) {
    final hero = 'hero_${female ? 'f' : 'm'}_golden_core';
    final hb = spriteRect(hero, const Rect.fromLTWH(85, 430, 220, 330));
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: BleedPaint(_Frame2Bg())), // full bleed (kit/bleed.dart)
      // the hero, a dark silhouette from behind, the gold aura shattering
      Positioned.fromRect(rect: hb, child: _glowSprite(Art.char(hero), hb.size, const Color(0xCCFFC850), 18,
          // CSS brightness(.18) sepia(1) saturate(3) hue-rotate(-20deg), composed
          filter: const ColorFilter.matrix([.0988, .1927, .0475, 0, 0, .0564, .1111, .0272, 0, 0, .0299, .0582, .0144, 0, 0, 0, 0, 0, 1, 0]))),
      if (!still)
        Positioned.fill(child: Looping(builder: (c, tm) => Stack(children: [
          for (final (x, y, dx, dy, d, paper) in const [
            (150.0, 520.0, -120.0, -160.0, 0.0, false), (230.0, 500.0, 110.0, -180.0, .5, false), (190.0, 560.0, 40.0, -220.0, 1.0, false),
            (120.0, 600.0, -80.0, -120.0, 1.5, true), (260.0, 580.0, 90.0, -140.0, 2.0, true), (200.0, 470.0, -30.0, -240.0, .8, true),
          ])
            Builder(builder: (_) {
              final p = Kf.phase(tm, 2.6, d);
              final e = Kf.easeOut(p);
              return Positioned(left: x + dx * e, top: y + dy * e, child: Opacity(opacity: 1 - p, child: Transform.rotate(angle: 200 * math.pi / 180 * e,
                  child: CustomPaint(size: paper ? const Size(22, 26) : const Size(16, 22), painter: _ShardPainter(paper)))));
            }),
        ]))),
    ]);
  }

  // ------------------------------------------------------------------ 3 · waking as a mortal
  Widget _frame3(L10n t, bool female) {
    final w = female ? 375 * 777 / 1448 : 176.0;
    return Stack(clipBehavior: Clip.none, children: [
      // full bleed (kit/bleed.dart)
      Positioned.fill(child: Bleed(child: KitImage(Art.bg('grounds/ground00a_humble_hut'), fit: BoxFit.cover))),
      const Positioned.fill(child: Bleed(child: ColoredBox(color: Color(0x47281410)))),
      Positioned.fill(child: CustomPaint(painter: _Frame3Rays())),
      Positioned(left: 195 - w / 2, top: 270, width: w, height: 375, child: _glowSprite(
          Art.char('hero_${female ? 'f' : 'm'}_mortal_stand'), Size(w, 375), const Color(0x59FFE2AA), 10)),
      Positioned(left: 22, top: 84, width: 346, height: 126, child: KitParchment(child: Stack(clipBehavior: Clip.none, children: [
        const Positioned(right: -3, top: -3, child: PaperSeal('醒', size: 30)),
        Positioned(left: 4, top: 0, child: Text(t.inLine3a, style: baloo(19, color: K.ink, height: 1.1))),
        Positioned(left: 4, top: 36, child: Text(t.inLine3b, style: baloo(19, color: K.sealPaper, height: 1.1))),
        Positioned(left: 4, top: 68, child: Text(t.inTapContinue, style: nunito(11, color: K.ink2, height: 1.2))),
      ]))),
    ]);
  }

  // ------------------------------------------------------------------ 4 · first breath · title card
  Widget _frame4(L10n t, bool female, bool still) {
    final w = female ? 275 * 985 / 1283 : 219.0;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: BleedPaint(_Frame4Bg())), // full bleed (kit/bleed.dart)
      Positioned(left: 135, top: 150, child: Transform.rotate(angle: -5 * math.pi / 180, child: Container(
        width: 120,
        height: 120,
        alignment: Alignment.center,
        decoration: BoxDecoration(gradient: KGrad.seal, borderRadius: BorderRadius.circular(5), border: Border.all(color: K.goldEdge, width: 2),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 2), BoxShadow(color: K.shadow, offset: Offset(0, 6)),
              BoxShadow(color: Color(0x99FF7850), blurRadius: 30)]),
        child: Text('修\n仙', textAlign: TextAlign.center, style: brush(50, color: K.goldEdge, height: .95)),
      ))),
      Positioned(left: 0, right: 0, top: 292, child: St(t.inGame, size: 40, color: K.goldEdge, align: TextAlign.center)),
      Positioned(left: 0, right: 0, top: 342, child: St.thin(t.inTagline, size: 13, color: K.cream, align: TextAlign.center, spacing: 3)),
      Positioned(left: 195 - w / 2, top: 450, width: w, height: 275, child: KitImage(Art.char('hero_${female ? 'f' : 'm'}_mortal_meditate'))),
      Positioned(left: 115, top: 520, width: 160, height: 160, child: IgnorePointer(child: Looping(builder: (c, tm) => Stack(children: [
        for (final d in const [0.0, 1.1])
          Builder(builder: (_) {
            final p = Kf.phase(tm, 2.2, d);
            return Positioned.fill(child: Opacity(opacity: (.95 * (1 - p)).clamp(0.0, 1.0), child: Transform.scale(scale: .55 + .7 * p,
                child: CustomPaint(painter: _Ring(4, glow: 16, glowColor: const Color(0xE69AFFD8))))));
          }),
        Positioned(left: 40, top: 40, child: Builder(builder: (_) {
          final b = Kf.breathe(tm);
          return Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale, child: CustomPaint(size: const Size(80, 80),
              painter: _Ring(5, glow: 24, glowColor: const Color(0xFF9AFFD8), outline: true))));
        })),
      ])))),
      Positioned(left: 0, right: 0, top: 736, child: St(t.inTapMeridians, size: 17, color: K.jade1, align: TextAlign.center)),
    ]);
  }

  Widget _glowSprite(String path, Size size, Color glow, double radius, {ColorFilter? filter}) => Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: radius / 2, sigmaY: radius / 2, tileMode: TileMode.decal),
          child: Image.asset(path, width: size.width, height: size.height, fit: BoxFit.fill, color: glow, colorBlendMode: BlendMode.srcIn,
              errorBuilder: (c, e, s) => const SizedBox()),
        )),
        Positioned.fill(child: KitImage(path, filter: filter)),
      ]);
}

/// A ring of [width] (border-box like CSS) with an outer glow, and optionally the board's rosewood
/// outlines (box-shadow 0 0 0 3px and inset 0 0 0 3px #2A1008).
class _Ring extends CustomPainter {
  final double width, glow;
  final Color glowColor;
  final bool outline;
  _Ring(this.width, {required this.glow, required this.glowColor, this.outline = false});
  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    final r = s.width / 2 - width / 2;
    c.drawCircle(o, s.width / 2 + (outline ? 3 : 0), Paint()..color = glowColor..style = PaintingStyle.stroke..strokeWidth = glow * .6
      ..maskFilter = MaskFilter.blur(BlurStyle.outer, glow / 2));
    if (outline) {
      final ink = Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 3;
      c.drawCircle(o, s.width / 2 + 1.5, ink);
      c.drawCircle(o, s.width / 2 - width - 1.5, ink);
    }
    c.drawCircle(o, r, Paint()..color = K.jade1..style = PaintingStyle.stroke..strokeWidth = width);
  }

  @override
  bool shouldRepaint(_Ring o) => false;
}

// ------------------------------------------------------------------ painted scenes (the board's SVG)
void _fill(Canvas c, String d, Paint p) => c.drawPath(svgPath(d), p);

class _Frame1Bg extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTWH(0, 0, 390, 844);
    // the sky fills the whole canvas (past the stage: the bleed, kit/bleed.dart); the hills run on past it
    c.drawRect(r.inflate(600), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF3A1020), Color(0xFFB8402A), Color(0xFFF0A040), Color(0xFFFFE0A0)], stops: [0, .4, .7, 1]).createShader(r));
    c.drawCircle(const Offset(195, 330), 190, Paint()..shader = const RadialGradient(colors: [Color(0xFFFFF8D0), Color(0xCCFFD060), Color(0x00FFB040)],
        stops: [0, .5, 1]).createShader(Rect.fromCircle(center: const Offset(195, 330), radius: 190)));
    final ray = Paint()..color = const Color(0x8CFFE7A0)..strokeWidth = 2;
    for (final e in const [Offset(-40, 60), Offset(430, 60), Offset(-60, 330), Offset(450, 330), Offset(-20, 640), Offset(410, 640),
      Offset(195, -40), Offset(60, -20), Offset(330, -20)]) {
      c.drawLine(const Offset(195, 330), e, ray);
    }
    _fill(c, 'M-600 620 L0 620 Q60 540 120 600 Q180 520 250 590 Q310 540 390 600 L990 600 V1444 H-600Z', Paint()..shader = const LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF5A2030), Color(0xFF2A0C18)]).createShader(const Rect.fromLTWH(0, 520, 390, 324)));
    _fill(c, 'M-600 700 L0 700 Q80 640 160 690 Q240 630 320 680 Q360 660 390 690 L990 690 V1444 H-600Z', Paint()..color = const Color(0xFF1A0810));
    final dark = Paint()..color = const Color(0xFF140610);
    for (final d in const ['M40 760 c0 -14 10 -22 22 -22 c12 0 20 8 20 22 l6 20 h-54z', 'M290 752 c0 -16 10 -24 24 -24 c14 0 22 8 22 24 l8 26 h-62z',
      'M120 790 l60 -14 l70 10 l-10 12 h-120z', 'M240 800 l50 -10 l50 8 l-6 10 h-94z']) {
      _fill(c, d, dark);
    }
    c.drawPath(svgPath('M60 700 l10 50M330 706 l-8 44M130 760 l30 10'), Paint()..color = const Color(0xFF140610)..style = PaintingStyle.stroke
      ..strokeWidth = 5..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_Frame1Bg o) => false;
}

class _SwordOfLight extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.translate(300, 300);
    c.rotate(-32 * math.pi / 180);
    c.translate(-300, -300);
    final blade = svgPath('M300 120 L312 300 L300 330 L288 300Z');
    c.drawPath(blade, Paint()..shader = const LinearGradient(colors: [K.white, K.gold2]).createShader(const Rect.fromLTWH(288, 120, 24, 210)));
    final edge = Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 2;
    c.drawPath(blade, edge);
    final guard = RRect.fromRectAndRadius(const Rect.fromLTWH(286, 328, 28, 8), const Radius.circular(3));
    c.drawRRect(guard, Paint()..color = K.gold2);
    c.drawRRect(guard, edge);
    final grip = RRect.fromRectAndRadius(const Rect.fromLTWH(295, 336, 10, 26), const Radius.circular(3));
    c.drawRRect(grip, Paint()..color = K.lac2);
    c.drawRRect(grip, edge);
    c.restore();
    c.drawLine(const Offset(250, 140), const Offset(330, 70), Paint()..color = const Color(0xCCFFFFFF)..strokeWidth = 3..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_SwordOfLight o) => false;
}

class _Frame2Bg extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTWH(0, 0, 390, 844);
    c.drawRect(r.inflate(600), Paint()..shader = const RadialGradient(center: Alignment(0, -.1), radius: .7 * 1.41,
        colors: [Color(0xFF3A1628), Color(0xFF140810), Color(0xFF050204)], stops: [0, .6, 1]).createShader(r));
    final sh = Paint()..color = const Color(0xFF06030A);
    _fill(c, 'M60 1444 L60 844 C40 640 90 440 170 330 C210 270 250 250 290 300 C330 360 360 520 350 844 L350 1444Z', sh);
    _fill(c, 'M150 330 C180 230 280 230 300 320 C280 300 190 300 150 330Z', sh);
    for (final o in const [Offset(206, 292), Offset(258, 286)]) {
      c.drawCircle(o, 16, Paint()..shader = const RadialGradient(colors: [Color(0xFFFFB0A0), Color(0xFFFF3A2A), Color(0x00FF3A2A)], stops: [0, .4, 1])
          .createShader(Rect.fromCircle(center: o, radius: 16)));
      c.drawCircle(o, 4, Paint()..color = const Color(0xFFFFF0E0));
    }
    c.save();
    c.translate(120, 560);
    c.rotate(38 * math.pi / 180);
    c.translate(-120, -560);
    c.drawRect(const Rect.fromLTWH(-120, 552, 420, 16), Paint()..shader = const LinearGradient(
        colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)]).createShader(const Rect.fromLTWH(-120, 552, 420, 16)));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-60, 556, 300, 8), const Radius.circular(4)), Paint()..color = const Color(0xF2FFFFFF));
    c.restore();
    const cracks = ['M20 40 L130 250 L110 330 L190 470 L170 600 L250 844', 'M130 250 L220 190 L260 90 L300 20', 'M190 470 L300 420 L370 470',
      'M110 330 L40 380 L0 470 L-90 520'];
    final glow = Paint()..color = const Color(0xE6FF3A2A)..style = PaintingStyle.stroke..strokeWidth = 8..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final red = Paint()..color = const Color(0xFFFF3A2A)..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    final hi = Paint()..color = const Color(0xCCFF8A6A)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    for (final d in cracks) {
      c.drawPath(svgPath(d), glow);
    }
    for (final d in cracks) {
      c.drawPath(svgPath(d), red);
    }
    for (final d in cracks.take(3)) {
      c.drawPath(svgPath(d), hi);
    }
  }

  @override
  bool shouldRepaint(_Frame2Bg o) => false;
}

class _ShardPainter extends CustomPainter {
  final bool paper;
  _ShardPainter(this.paper);
  @override
  void paint(Canvas c, Size s) {
    if (!paper) {
      c.drawPath(svgPath('M9 0 L18 10 L12 26 L0 18Z'), Paint()..color = K.white);
      return;
    }
    final r = RRect.fromRectAndRadius(const Rect.fromLTWH(1, 1, 18, 22), const Radius.circular(2));
    c.drawRRect(r, Paint()..color = K.paper);
    c.drawRRect(r, Paint()..color = K.roseRim..style = PaintingStyle.stroke..strokeWidth = 1.5);
    c.drawPath(svgPath('M5 7h10M5 11h10M5 15h7'), Paint()..color = K.sealPaper..style = PaintingStyle.stroke..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(_ShardPainter o) => false;
}

class _Frame3Rays extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final shader = const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xBFFFF0C0), Color(0x00FFF0C0)])
        .createShader(const Rect.fromLTWH(0, 0, 390, 640));
    _fill(c, 'M390 0 L390 120 L40 620 L0 560Z', Paint()..shader = shader);
    _fill(c, 'M390 150 L390 230 L120 640 L70 600Z', Paint()
      ..shader = shader
      ..color = const Color(0xB3FFFFFF));
    c.drawOval(Rect.fromCenter(center: const Offset(195, 640), width: 220, height: 32), Paint()..color = const Color(0x661A0804));
  }

  @override
  bool shouldRepaint(_Frame3Rays o) => false;
}

class _Frame4Bg extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTWH(0, 0, 390, 844);
    c.drawRect(r.inflate(600), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF2A1E4A), Color(0xFF8E7BC9), Color(0xFFE7A9B8), Color(0xFFFAD9B0)], stops: [0, .45, .7, 1]).createShader(r));
    c.drawCircle(const Offset(300, 120), 40, Paint()..color = const Color(0xE6FFF6DD));
    _fill(c, 'M-600 560 L-600 500 L0 500 Q40 460 80 490 Q130 420 180 480 Q230 440 280 470 Q330 420 390 470 L990 470 V560Z', Paint()..color = const Color(0xCC7E6AAE));
    _fill(c, 'M-600 1444 L-600 580 L0 580 Q60 540 120 580 Q200 520 280 570 Q340 540 390 580 L990 580 V1444Z', Paint()..shader = const LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF5A4C86), Color(0xFF2E2450)]).createShader(const Rect.fromLTWH(0, 520, 390, 324)));
    c.drawCircle(const Offset(195, 600), 150, Paint()..shader = const RadialGradient(colors: [Color(0xE6FFE7A0), Color(0x00FFE7A0)])
        .createShader(Rect.fromCircle(center: const Offset(195, 600), radius: 150)));
    c.drawOval(Rect.fromCenter(center: const Offset(195, 720), width: 240, height: 36), Paint()..color = const Color(0x591A0804));
  }

  @override
  bool shouldRepaint(_Frame4Bg o) => false;
}
