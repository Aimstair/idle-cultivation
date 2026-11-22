// F64 Tutorial: the guided layer of design/screens/F64_Tutorial.dc.html over the live activity screens
// (the Hub at MO 1 on the board). Everything dims except the target (a soft elliptical hole), a hand
// taps it, a parchment coach mark explains, "Skip tutorial" sits top-right and "Tutorial · n of 6"
// under the name plate. Forced steps hold back taps outside the hole; the two info steps close with
// Got it. Which step is due comes from ShellDirector (ui/vm/onboarding.dart).

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../vm/onboarding.dart';

class _Spec {
  final Offset hole; // centre
  final Size radii; // ellipse radii (0 = no hole)
  final double coachTop, coachHeight;
  final double? arrowX; // screen x of the coach's arrow
  final bool arrowDown;
  final Offset? hand; // top-left of the hand
  final bool ripples;
  final String seal, label, title, body;
  final String? foot;
  const _Spec({required this.hole, required this.radii, required this.coachTop, this.coachHeight = 116, this.arrowX, this.arrowDown = false,
      this.hand, this.ripples = false, required this.seal, required this.label, required this.title, required this.body, this.foot});
}

class F64Tutorial extends StatelessWidget {
  final GameController g;
  final TutorialStep step;
  const F64Tutorial(this.g, this.step, {super.key});

  _Spec _spec(L10n t) {
    switch (step.index) {
      case 0:
        return _Spec(hole: const Offset(195, 390), radii: const Size(175, 205), coachTop: 582, coachHeight: 124, arrowX: 207, hand: const Offset(214, 404), ripples: true,
            seal: '开脉', label: t.tu1Label, title: t.tu1Title, body: t.tu1Body, foot: t.tu1Foot);
      case 1:
        return _Spec(hole: const Offset(195, 673), radii: const Size(170, 74), coachTop: 436, coachHeight: 132, arrowX: 195, arrowDown: true, hand: const Offset(236, 668),
            seal: '突破', label: t.tu2Label, title: t.tu2Title, body: t.tu2Body, foot: t.tu2Foot);
      case 2:
        return _Spec(hole: Offset.zero, radii: Size.zero, coachTop: 330, coachHeight: 150,
            seal: '无涯', label: t.tu3Label, title: t.tu3Title, body: t.tu3Body);
      case 3:
        return _Spec(hole: const Offset(66, 782), radii: const Size(72, 72), coachTop: 560, arrowX: 66, arrowDown: true, hand: const Offset(76, 772),
            seal: '战斗', label: t.tu4Label, title: t.tu4Title, body: t.tu4Body(maps.first.name), foot: t.tu4Foot(unlockById('combat_maps').at));
      case 4:
        return _Spec(hole: const Offset(86, 206), radii: const Size(84, 44), coachTop: 272, coachHeight: 166, arrowX: 86,
            seal: '退守', label: t.tu5Label, title: t.tu5Title, body: t.tu5Body('${(g.state.retreatPct * 100).round()}'), foot: t.tu5Foot);
      default:
        return _Spec(hole: const Offset(324, 782), radii: const Size(72, 72), coachTop: 544, coachHeight: 132, arrowX: 324, arrowDown: true, hand: const Offset(334, 772),
            seal: '炼体', label: t.tu6Label, title: t.tu6Title, body: t.tu6Body, foot: t.tu6Foot(unlockById('body').at));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sp = _spec(t);
    final d = ShellDirector.current;
    final hasHole = sp.radii != Size.zero;
    final hole = Rect.fromCenter(center: sp.hole, width: sp.radii.width * 2, height: sp.radii.height * 2);
    final info = !step.forced;
    return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
      // the dim with its soft hole, and the hand-off of taps: forced steps let only the hole through
      // over the whole phone (kit/bleed.dart); the hole stays at its stage place
      Positioned.fill(child: IgnorePointer(child: BleedPaint(_DimPainter(hasHole ? hole : null)))),
      if (!hasHole || info)
        Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {}))
      else ...[
        Positioned(left: 0, top: 0, right: 0, height: hole.top, child: _block()),
        Positioned(left: 0, top: hole.bottom, right: 0, bottom: 0, child: _block()),
        Positioned(left: 0, top: hole.top, width: hole.left.clamp(0, 390), height: hole.height, child: _block()),
        Positioned(left: hole.right.clamp(0, 390), top: hole.top, right: 0, height: hole.height, child: _block()),
      ],

      if (sp.ripples) ...[
        Positioned(left: 95, top: 300, child: IgnorePointer(child: Looping(builder: (c, tm) => SizedBox(width: 200, height: 200, child: Stack(children: [
              for (final delay in const [0.0, .8])
                Builder(builder: (_) {
                  final k = Kf.phase(tm, 1.6, delay);
                  final e = Kf.easeOut(k);
                  return Positioned.fill(child: Opacity(opacity: (.95 * (1 - e)).clamp(0.0, 1.0), child: Transform.scale(scale: .35 + .8 * e,
                      child: const CustomPaint(painter: _Ring(K.jadeBar1, 4, Color(0xE69AFFD8), 18)))));
                }),
              Positioned(left: 64, top: 64, child: Builder(builder: (_) {
                final b = Kf.breathe(tm, 1.6);
                return Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale, child: SizedBox(width: 72, height: 72, child: Stack(children: [
                  Positioned.fill(child: Container(decoration: const BoxDecoration(shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [Color(0x8CC8FFE6), Color(0x269AFFD8), Color(0x009AFFD8)], stops: [0, .6, 1])))),
                  const Positioned.fill(child: CustomPaint(painter: _Ring(K.qi2, 6, K.qi2, 28, outline: 3))),
                ]))));
              })),
            ]))))),
        Positioned(left: 206, top: 352, child: IgnorePointer(child: Looping(builder: (c, tm) {
          final k = Kf.phase(tm, 1.6);
          final up = k < .12 ? 6 * k / .12 : 6 + 58 * (k - .12) / .88;
          final op = k < .12 ? k / .12 : k < .7 ? 1.0 : 1 - (k - .7) / .3;
          return Transform.translate(offset: Offset(0, -up), child: Opacity(opacity: op.clamp(0.0, 1.0),
              child: St('+${fmtGain(g.sim.qiRateNow)}', size: 18, color: K.qi1)));
        }))),
      ],
      if (sp.hand != null)
        Positioned(left: sp.hand!.dx, top: sp.hand!.dy, child: IgnorePointer(child: Looping(builder: (c, tm) {
          final k = Kf.wave(tm, 1.6);
          return Transform.translate(offset: Offset(-6 * k, -8 * k), child: Transform.rotate(angle: -.2094, alignment: const Alignment(0, .8),
              child: const CustomPaint(size: Size(64, 72), painter: _HandPainter())));
        }))),

      // skip + step counter
      Positioned(right: 12, top: 16, child: Pressable(
        onTap: d?.skip,
        semantics: t.tuSkip,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5),
              boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            St.thin(t.tuSkip, size: 12, color: K.muted),
            const SizedBox(width: 4),
            const Glyph(GlyphDef(strokes: ['M8 4l8 8-8 8'], width: 4), size: 11, color: K.muted),
          ]),
        ),
      )),
      Positioned(left: 14, top: 94, child: St.thin(t.tuCounter(step.index + 1, 6), size: 11, color: K.goldEdge)),

      // coach mark
      // the card grew by _Coach.pad for its inner padding: a card pointing down keeps its arrow in place
      Positioned(left: 26, top: sp.coachTop - (sp.arrowDown ? _Coach.pad : 0), child: _Coach(sp, t, onNext: info ? d?.next : null)),
    ]));
  }

  Widget _block() => GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => g.audio.sfx('ui_error'));
}

class _Coach extends StatelessWidget {
  final _Spec sp;
  final L10n t;
  final VoidCallback? onNext;
  const _Coach(this.sp, this.t, {this.onNext});

  /// Extra height for the inner padding (the copy used to run into the parchment's border).
  static const pad = 16.0;

  @override
  Widget build(BuildContext context) => FrameBox(Frame.parch, width: 338, height: sp.coachHeight + pad, child: Stack(clipBehavior: Clip.none, children: [
        if (sp.arrowX != null)
          Positioned(left: sp.arrowX! - 26 - 18 - 13, top: sp.arrowDown ? null : -14, bottom: sp.arrowDown ? -14 : null,
              child: CustomPaint(size: const Size(26, 14), painter: _Arrow(sp.arrowDown))),
        Positioned(right: 2, top: 2, child: PaperSeal(sp.seal, size: 34)),
        Positioned(left: 4, top: 2, child: Text(sp.label.toUpperCase(), style: lbl(color: K.ink2, size: 9.5))),
        Positioned(left: 4, top: 16, right: 42, child: Text(sp.title, maxLines: 1, softWrap: false, overflow: TextOverflow.visible,
            style: baloo(18, color: K.ink))),
        // the body starts below the seal (2-36), so it takes the card's full width
        Positioned(left: 4, right: 6, top: 42, child: RichLine(sp.body, strong: K.ink, style: nunito(11.5, color: K.ink, height: 1.3))),
        if (sp.foot != null && onNext == null) Positioned(left: 4, bottom: 2, child: Text(sp.foot!, style: nunito(10, color: K.ink2, height: 1.2))),
        if (onNext != null)
          Positioned(right: 2, bottom: 0, child: BtnBox(tone: BtnTone.primary, width: 112, height: 40, side: 14, onTap: onNext, semantics: t.tuGotIt,
              child: St(t.tuGotIt, size: 14))),
        if (sp.foot != null && onNext != null)
          Positioned(left: 4, bottom: 10, right: 124, child: Text(sp.foot!, style: nunito(10, color: K.ink2, height: 1.2))),
      ]));
}

class _Arrow extends CustomPainter {
  final bool down;
  _Arrow(this.down);
  @override
  void paint(Canvas c, Size s) {
    final p = down
        ? (Path()
          ..moveTo(0, 0)
          ..lineTo(13, 14)
          ..lineTo(26, 0)
          ..close())
        : (Path()
          ..moveTo(0, 14)
          ..lineTo(13, 0)
          ..lineTo(26, 14)
          ..close());
    c.drawPath(p, Paint()..color = K.paper);
    c.drawPath(p, Paint()
      ..color = K.roseRim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_Arrow o) => o.down != down;
}

/// A ring with a rosewood outline on both sides and an outer glow (CSS border + box-shadows, which
/// never paint inside the box).
class _Ring extends CustomPainter {
  final Color color, glow;
  final double width, blur, outline;
  const _Ring(this.color, this.width, this.glow, this.blur, {this.outline = 2});
  @override
  void paint(Canvas c, Size s) {
    final ctr = s.center(Offset.zero);
    final r = s.width / 2 - width / 2;
    c.drawCircle(ctr, s.width / 2 + outline / 2, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = blur * .6
      ..color = glow.withAlpha((glow.a * 160).round())
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2));
    c.drawCircle(ctr, r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width + outline * 2
      ..color = K.rose);
    c.drawCircle(ctr, r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color);
  }

  @override
  bool shouldRepaint(_Ring o) => false;
}

/// rgba(16,6,8,.78) over everything, with a soft elliptical hole (clear to 62% of the radius).
class _DimPainter extends CustomPainter {
  final Rect? hole;
  _DimPainter(this.hole);
  @override
  void paint(Canvas c, Size s) {
    final all = (Offset.zero & s).inflate(600); // past the stage too (BleedPaint)
    c.saveLayer(all, Paint());
    c.drawRect(all, Paint()..color = const Color(0xC7100608));
    if (hole != null) {
      c.drawOval(hole!, Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = const RadialGradient(colors: [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)], stops: [0, .62, 1])
            .createShader(hole!));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_DimPainter o) => o.hole != hole;
}

/// The board's pointing hand (64 x 72).
class _HandPainter extends CustomPainter {
  const _HandPainter();
  static const _d = 'M22 66 L14 46 C11 40 18 36 22 41 L26 48 L26 14 C26 8 36 8 36 14 L36 36 L38 32 C40 27 48 29 47 35 L47 38 C49 33 57 35 56 41 L56 44 C58 40 64 42 63 48 L60 62 C58 68 52 70 46 70 L30 70 C26 70 23 68 22 66 Z';
  @override
  void paint(Canvas c, Size s) {
    final p = svgPath(_d);
    c.drawPath(p.shift(const Offset(0, 3)), Paint()..color = const Color(0x8C140804));
    c.drawPath(p, Paint()..color = K.cream);
    c.drawPath(p, Paint()
      ..color = K.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round);
    c.drawPath(svgPath('M30 22 L30 40 M36 36 L36 44'), Paint()
      ..color = const Color(0xFFD9B890)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_HandPainter o) => false;
}
