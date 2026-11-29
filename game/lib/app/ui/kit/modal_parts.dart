// Parts of the breakthrough / tribulation / unlock modals (boards F03-F08, F21, F22, F69-F71) that the
// rest of the kit does not have yet: the hanging scroll (rods, gold caps, paper, cord), the parchment
// step box (`.box`), the dark report cell (`.cell`), the jade / red check dots (`.ok` / `.no`), helper
// buttons with a tag under them (`.hbtn` + `.tag`), gradient medallions (`.rbtn` with a custom fill),
// bars with a cost marker or stripes, a blurred glow, and a tiny inline markup for rich lines.

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'art.dart';
import 'buttons.dart';
import 'shapes.dart';
import 'text.dart';
import 'tokens.dart';

// ------------------------------------------------------------------ the hanging scroll (F03, F05)

/// `.rod`: 362 x 18 wooden rod with a light streak and gold end caps (`.cap`), at board x 14.
class ScrollRod extends StatelessWidget {
  const ScrollRod({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 362,
        height: 18,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Color(0xFFC07A3E), Color(0xFF6A3414), K.rose2], stops: [0, .6, 1]),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: K.rose, width: 2),
              boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 3))],
            ),
          )),
          Positioned(left: 10, right: 10, top: 5, height: 3,
              child: DecoratedBox(decoration: BoxDecoration(color: const Color(0x8CFFECBE), borderRadius: BorderRadius.circular(2)))),
          const Positioned(left: -10, top: -4, child: _RodCap()),
          const Positioned(right: -10, top: -4, child: _RodCap()),
        ]),
      );
}

class _RodCap extends StatelessWidget {
  const _RodCap();
  @override
  Widget build(BuildContext context) => Container(
        width: 18,
        height: 22,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [K.gold1, K.gold2, K.gold3, K.gold4], stops: [0, .45, .8, 1]),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: K.rose, width: 2),
        ),
      );
}

/// `.paper`: 338 px wide, parchment gradient, 2.5 px dark sides, a gold inner line and a warm inner
/// shadow, with the ink-wash mountains watermark at its foot.
class ScrollPaper extends StatelessWidget {
  final double height;
  final bool watermark;
  const ScrollPaper({super.key, required this.height, this.watermark = true});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 338,
        height: height,
        child: Stack(children: [
          Positioned.fill(child: DecoratedBox(decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [K.parch1, Color(0xFFF6E7C2), K.parch2], stops: [0, .6, 1]),
            border: Border.symmetric(vertical: BorderSide(color: K.rose, width: 2.5)),
          ))),
          // inset 0 0 40px rgba(180,130,60,.18) + inset 0 0 0 1px rgba(214,154,42,.55)
          Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _InsetGlow(const Color(0x2EB4823C), 40)))),
          Positioned(left: 2.5, right: 2.5, top: 0, bottom: 0, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
              border: Border.all(color: const Color(0x8CD69A2A), width: 1))))),
          if (watermark)
            Positioned(left: 0, bottom: 0, width: 334, height: 120, child: IgnorePointer(child: Opacity(opacity: .14,
                child: CustomPaint(painter: _Watermark())))),
        ]),
      );
}

class _InsetGlow extends CustomPainter {
  final Color color;
  final double blur;
  _InsetGlow(this.color, this.blur);
  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.save();
    c.clipRect(r);
    final p = Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = blur;
    c.drawRect(r.inflate(blur / 2), p);
    c.restore();
  }

  @override
  bool shouldRepaint(_InsetGlow o) => false;
}

class _Watermark extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = K.ink;
    final a = Path()
      ..moveTo(0, 120)
      ..lineTo(0, 80)
      ..quadraticBezierTo(40, 40, 80, 70)
      ..quadraticBezierTo(120, 20, 170, 60)
      ..quadraticBezierTo(210, 30, 250, 56)
      ..quadraticBezierTo(290, 24, 334, 60)
      ..lineTo(334, 120)
      ..close();
    final b = Path()
      ..moveTo(0, 120)
      ..lineTo(0, 100)
      ..quadraticBezierTo(60, 70, 110, 96)
      ..quadraticBezierTo(160, 60, 220, 92)
      ..quadraticBezierTo(270, 70, 334, 96)
      ..lineTo(334, 120)
      ..close();
    c.drawPath(a, p);
    c.drawPath(b, p);
  }

  @override
  bool shouldRepaint(_Watermark o) => false;
}

/// The cord the scroll hangs from: M30 64 L195 0 L360 64, rosewood 4.5 px under gold 2 px.
class ScrollCord extends StatelessWidget {
  const ScrollCord({super.key});
  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size(390, 70), painter: _Cord());
}

class _Cord extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final path = Path()
      ..moveTo(30, 64)
      ..lineTo(195, 0)
      ..lineTo(360, 64);
    c.drawPath(path, Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 4.5..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    c.drawPath(path, Paint()..color = K.gold3..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(_Cord o) => false;
}

/// The whole scroll of F03 / F05: cord, top rod at 56, paper 66..776, bottom rod at 770.
/// [paper]: how far the scroll is unrolled (the board's 710; shorter when the content is short, so the
/// scroll never shows an empty stretch).
List<Widget> hangingScroll({bool cord = true, double paper = 710}) => [
      if (cord) const Positioned(left: 0, top: 0, child: IgnorePointer(child: ScrollCord())),
      Positioned(left: 26, top: 66, child: ScrollPaper(height: paper)),
      const Positioned(left: 14, top: 56, child: ScrollRod()),
      Positioned(left: 14, top: 60 + paper, child: const ScrollRod()),
    ];

// ------------------------------------------------------------------ boxes and cells

/// `.box` on the scroll paper: white wash, 1.5 px tan rim, inner white line, a soft drop.
class ParchBox extends StatelessWidget {
  final double width, height;
  final List<Widget> children;
  const ParchBox({super.key, required this.width, required this.height, required this.children});
  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0x80FFFFFF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFC9A86A), width: 1.5),
          boxShadow: const [BoxShadow(color: Color(0x407A5A44), offset: Offset(0, 1))],
        ),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.5), border: Border.all(color: const Color(0x99FFFFFF), width: 1))))),
          ...children,
        ]),
      );
}

/// `.cell`: the dark report cell on rosewood windows (rgba(26,8,4,.55), 1.5 px gold at 55%).
class DarkCell extends StatelessWidget {
  final double width, height;
  final List<Widget> children;
  final double radius;
  const DarkCell({super.key, required this.width, required this.height, required this.children, this.radius = 10});
  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0x8C1A0804),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0x8CE8B657), width: 1.5),
        ),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius - 1.5), border: Border.all(color: const Color(0x59000000), width: 1))))),
          ...children,
        ]),
      );
}

/// A rounded dark panel with a coloured rim (the F21/F22 pools, survival and HUD panels).
class RimPanel extends StatelessWidget {
  final double width, height;
  final Gradient gradient;
  final Color rim;
  final List<BoxShadow> glow;
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  const RimPanel({super.key, required this.width, required this.height, required this.gradient, required this.rim, this.glow = const [],
      required this.child, this.padding = EdgeInsets.zero, this.radius = 12});
  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: rim, width: 1.5),
          boxShadow: [const BoxShadow(color: K.rose, spreadRadius: 1), const BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1), ...glow],
        ),
        child: child,
      );
}

// ------------------------------------------------------------------ check dots

/// `.ok` (jade, white tick) or `.no` (red, white cross): 20 px with a 2 px rosewood rim.
class CheckDot extends StatelessWidget {
  final bool ok;
  final double size, border, glyph;
  const CheckDot(this.ok, {super.key, this.size = 20, this.border = 2, this.glyph = 11});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: ok
              ? const RadialGradient(center: Alignment(-.3, -.4), radius: .8, colors: [K.jadeBar1, K.jadeBar2, K.jade3], stops: [0, .6, 1])
              : const RadialGradient(center: Alignment(-.3, -.4), radius: .8, colors: [Color(0xFFFF9A7A), Color(0xFFE01C0C), Color(0xFF8E0A04)], stops: [0, .55, 1]),
          border: Border.all(color: K.rose, width: border),
        ),
        child: CustomPaint(size: Size.square(ok ? glyph : glyph * 10 / 11), painter: MGlyphPainter(ok ? MGlyph.tick : MGlyph.cross)),
      );
}

enum MGlyph { tick, cross, play, chevron, refresh, repeat, arrow }

/// The boards' small inline SVG glyphs in a 24 x 24 viewBox.
class MGlyphPainter extends CustomPainter {
  final MGlyph g;
  final Color color;
  final double stroke;
  final Color? under;
  final double underStroke;
  MGlyphPainter(this.g, {this.color = K.white, this.stroke = 4.5, this.under, this.underStroke = 6});
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 24, s.height / 24);
    Path p;
    switch (g) {
      case MGlyph.tick:
        p = Path()
          ..moveTo(5, 12)
          ..lineTo(10, 17)
          ..lineTo(19, 7);
      case MGlyph.cross:
        p = Path()
          ..moveTo(6, 6)
          ..lineTo(18, 18)
          ..moveTo(18, 6)
          ..lineTo(6, 18);
      case MGlyph.chevron:
        p = Path()
          ..moveTo(9, 5)
          ..lineTo(16, 12)
          ..lineTo(9, 19);
      case MGlyph.refresh:
        p = Path()
          ..addArc(Rect.fromCircle(center: const Offset(12, 12), radius: 8), 0, 1.72 * math.pi)
          ..moveTo(20, 4)
          ..lineTo(20, 9)
          ..lineTo(15, 9);
      case MGlyph.repeat:
        p = Path()
          ..addArc(Rect.fromCircle(center: const Offset(12, 12), radius: 8), math.pi, .78 * math.pi)
          ..moveTo(20, 3)
          ..lineTo(20, 8)
          ..lineTo(15, 8)
          ..addArc(Rect.fromCircle(center: const Offset(12, 12), radius: 8), 0, .78 * math.pi)
          ..moveTo(4, 21)
          ..lineTo(4, 16)
          ..lineTo(9, 16);
      case MGlyph.arrow:
        c.restore();
        c.save();
        c.scale(s.width / 26, s.height / 18);
        p = Path()
          ..moveTo(2, 9)
          ..lineTo(20, 9)
          ..moveTo(15, 3)
          ..lineTo(21, 9)
          ..lineTo(15, 15);
      case MGlyph.play:
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(3, 5, 18, 14), const Radius.circular(3)),
            Paint()..color = K.gold1);
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(3, 5, 18, 14), const Radius.circular(3)),
            Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 2.2);
        c.drawPath(Path()..moveTo(10, 9)..lineTo(15, 12)..lineTo(10, 15)..close(), Paint()..color = K.rose);
        c.restore();
        return;
    }
    Paint pen(Color col, double w) => Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (under != null) c.drawPath(p, pen(under!, underStroke));
    c.drawPath(p, pen(color, stroke));
    c.restore();
  }

  @override
  bool shouldRepaint(MGlyphPainter o) => o.g != g || o.color != color;
}

// ------------------------------------------------------------------ helper buttons with a tag

/// `.tag` under a helper button: `.st.thin` 10.5 px on a B · hanging plaque whose fill follows [colors]
/// (jade, hp → red, qi → dark well, violet and rose → rosewood).
class TagPill extends StatelessWidget {
  final String text;
  final List<Color> colors;
  final Color color;
  final double size;
  const TagPill(this.text, {super.key, required this.colors, this.color = K.white, this.size = 10.5});
  static const jade = [K.jadeBar1, K.jadeBar2, K.jade3];
  static const hp = [K.hp1, K.hp2, K.hp3];
  static const qi = [K.qi1, K.qi2, K.qi3];
  static const violet = [K.vio1, K.vio2, K.vio3];
  static const violet2 = [K.vio2, K.vio3];
  static const rose = [K.rose1, K.rose];
  ShapeTone get _tone {
    if (identical(colors, jade)) return ShapeTone.jade;
    if (identical(colors, hp)) return ShapeTone.red;
    if (identical(colors, qi)) return ShapeTone.well; // no cyan / violet plaques: the dark well and rosewood
    if (colors.isNotEmpty && (colors.first == K.gold1 || colors.first == K.gold2)) return ShapeTone.gold;
    return ShapeTone.rose;
  }

  @override
  Widget build(BuildContext context) => PlaqueBox(
        tone: _tone,
        height: (size + 8).roundToDouble(),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: St.thin(text, size: size, color: color),
      );
}

/// `.hbtn`: a [size] square button ([child]) with an optional count chip at its top-right (`.n`) and a
/// [tag] pill centred under it at [tagBottom] (CSS bottom: -9 / -10 / -11).
class HelperButton extends StatelessWidget {
  final double size;
  final Widget child;
  final Widget? tag;
  final double tagBottom;
  final VoidCallback? onTap;
  final String semantics;
  const HelperButton({super.key, this.size = 52, required this.child, this.tag, this.tagBottom = -9, this.onTap, required this.semantics});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        semantics: semantics,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
            Positioned.fill(child: child),
            if (tag != null) Positioned(bottom: tagBottom, left: -40, right: -40, child: Center(child: tag!)),
          ]),
        ),
      );
}

/// The `.slot .n` count chip; on helper buttons it sits at the top-right (top: -5).
class CountChip extends StatelessWidget {
  final String text;
  const CountChip(this.text, {super.key});
  @override
  Widget build(BuildContext context) => PlaqueBox(
        height: 19,
        caps: false,
        padding: const EdgeInsets.symmetric(horizontal: 8.5),
        child: Text(text, maxLines: 1, style: baloo(11, color: K.cream, height: 16 / 11)),
      );
}

/// An item slot (rarity frame + icon at 66%) with its count chip at the top-right, as the helper rows draw it.
class TopCountSlot extends StatelessWidget {
  final String frame, icon;
  final double size;
  final String? count;
  final bool dim;
  final bool countBottom;
  const TopCountSlot({super.key, required this.frame, required this.icon, this.size = 52, this.count, this.dim = false, this.countBottom = false});
  @override
  Widget build(BuildContext context) {
    Widget slot = Stack(children: [
      Positioned.fill(child: KitImage(frame)),
      Positioned(left: size * .17, top: size * .17, width: size * .66, height: size * .66, child: KitImage(icon)),
    ]);
    // opacity:.55; filter:saturate(.3)
    if (dim) slot = Opacity(opacity: .55, child: ColorFiltered(colorFilter: saturate(.3), child: slot));
    return SizedBox(width: size, height: size, child: Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: slot),
      if (count != null) Positioned(right: -4, top: countBottom ? null : -5, bottom: countBottom ? -4 : null, child: CountChip(count!)),
    ]));
  }
}

/// `.rbtn` with a custom radial fill (gold ad button, violet Train, jade Meditate).
class GradMedallion extends StatelessWidget {
  final double size;
  final List<Color> colors;
  final List<double> stops;
  final Widget? child;
  final Color rim;
  final bool whiteRim;
  final List<BoxShadow> glow;
  const GradMedallion({super.key, required this.size, required this.colors, this.stops = const [0, .45, .8, 1], this.child, this.rim = K.rose,
      this.whiteRim = false, this.glow = const []});
  static const gold = [K.gold1, K.gold2, K.gold3, K.gold4];
  static const violet = [K.vio1, K.vio2, K.vio3];
  static const jade = [K.jade1, K.jade2, K.jade3];
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(center: const Alignment(-.24, -.44), radius: .95, colors: colors, stops: colors.length == stops.length ? stops : null),
          border: Border.all(color: whiteRim ? K.white : rim, width: 2.5),
          boxShadow: [
            if (whiteRim) const BoxShadow(color: K.rose, spreadRadius: 2.5),
            BoxShadow(color: K.shadow, offset: const Offset(0, 3), spreadRadius: whiteRim ? 2.5 : 0),
            ...glow,
          ],
        ),
        child: Stack(alignment: Alignment.center, children: [
          if (!whiteRim)
            Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle,
                border: Border.all(color: const Color(0xCCFFE7A0), width: 2)))),
          ?child,
        ]),
      );
}

// ------------------------------------------------------------------ bars

/// `.bar` with extras: a striped fill (F07 "had"), a lighter rest band, and a vertical marker line
/// (the cost on F04 / F07, the end of the pool on F08) that pokes 5 px out of the well.
class MarkerBar extends StatelessWidget {
  final double value;
  final double height;
  final Gradient fill;
  final bool striped;
  final double? marker;
  final Color markerColor;
  final double? restFrom;
  final double markerRight;
  const MarkerBar(this.value, {super.key, this.height = 14, this.fill = KGrad.qiBar, this.striped = false, this.marker,
      this.markerColor = K.lac1, this.restFrom, this.markerRight = 0});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (c, box) {
        final w = box.maxWidth;
        return SizedBox(
          height: height,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Container(
              decoration: BoxDecoration(
                color: K.rose3,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: K.goldRim, width: 2),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LayoutBuilder(builder: (c, inner) => Stack(children: [
                  Positioned(left: 0, top: 0, bottom: 0, width: inner.maxWidth * value.clamp(0.0, 1.0),
                      child: striped
                          ? CustomPaint(painter: _Stripes())
                          : DecoratedBox(decoration: BoxDecoration(gradient: fill, borderRadius: BorderRadius.circular(5)))),
                  if (restFrom != null)
                    Positioned(left: inner.maxWidth * restFrom!, right: 0, top: 0, bottom: 0, child: const ColoredBox(color: Color(0x14FFFFFF))),
                ])),
              ),
            )),
            if (marker != null)
              Positioned(left: (w * marker!.clamp(0.0, 1.0) - (marker! >= 1 ? 2 + markerRight : 0)), top: -5, bottom: -5, width: 3,
                  child: DecoratedBox(decoration: BoxDecoration(color: markerColor,
                      boxShadow: [const BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: markerColor, blurRadius: 8)]))),
          ]),
        );
      });
}

class _Stripes extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    // repeating-linear-gradient(45deg, rgba(95,211,224,.55) 0 6px, rgba(95,211,224,.25) 6px 12px)
    c.clipRect(Offset.zero & s);
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0x405FD3E0));
    final p = Paint()..color = const Color(0x8C5FD3E0);
    const step = 12 * 1.4142;
    for (double x = -s.height * 2; x < s.width + s.height * 2; x += step) {
      final path = Path()
        ..moveTo(x, s.height)
        ..lineTo(x + 6 * 1.4142, s.height)
        ..lineTo(x + 6 * 1.4142 + s.height, 0)
        ..lineTo(x + s.height, 0)
        ..close();
      c.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_Stripes o) => false;
}

// ------------------------------------------------------------------ glows

/// A decal-mode gaussian blur (CSS `filter: blur()` / `drop-shadow()` radius ≈ 2 sigma).
ui.ImageFilter blurFilter(double sigma) => ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.decal);

/// CSS `filter: blur(Npx)` on a rounded coloured box (the plaque glows behind Attempt / Face the Heavens).
class BlurGlow extends StatelessWidget {
  final Color color;
  final double blur, radius;
  const BlurGlow({super.key, required this.color, required this.blur, this.radius = 30});
  @override
  Widget build(BuildContext context) => ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur, tileMode: TileMode.decal),
        child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))),
      );
}

// ------------------------------------------------------------------ rich lines

/// One line of copy with inline emphasis, from a tiny markup used in the ARB strings:
/// `<b>bold</b>` (800, [strong] colour), `<r>` red, `<j>` jade, `<c>` cyan, `<g>` gold, `<m>` muted,
/// `<i>` italic, `<v>` violet, `<s>` muted one point smaller. Tags do not nest.
class RichLine extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color strong;
  final Map<String, Color> colors;
  final TextAlign align;
  final int? maxLines;
  const RichLine(this.text, {super.key, required this.style, this.strong = K.cream, this.colors = const {}, this.align = TextAlign.left,
      this.maxLines});

  static final _re = RegExp(r'<([a-z])>(.*?)</\1>');

  static const darkColors = {'r': K.hp1, 'j': Color(0xFFB8FFE0), 'c': K.qiText, 'g': K.goldEdge, 'm': K.muted, 'v': K.vioText};
  static const inkColors = {'r': K.sealPaper, 'j': K.jade3, 'c': K.qi3, 'g': K.gold4, 'm': K.ink2, 'v': K.vio3};

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var i = 0;
    for (final m in _re.allMatches(text)) {
      if (m.start > i) spans.add(TextSpan(text: text.substring(i, m.start)));
      final tag = m.group(1)!, body = m.group(2)!;
      if (tag == 'b') {
        spans.add(TextSpan(text: body, style: TextStyle(fontWeight: FontWeight.w800, color: strong)));
      } else if (tag == 's') {
        spans.add(TextSpan(text: body, style: TextStyle(color: colors['m'] ?? darkColors['m'], fontSize: (style.fontSize ?? 12) - 1)));
      } else if (tag == 'i') {
        spans.add(TextSpan(text: body, style: const TextStyle(fontStyle: FontStyle.italic)));
      } else {
        final col = colors[tag] ?? darkColors[tag];
        spans.add(TextSpan(text: body, style: TextStyle(color: col, fontWeight: tag == 'm' ? null : FontWeight.w800)));
      }
      i = m.end;
    }
    if (i < text.length) spans.add(TextSpan(text: text.substring(i)));
    return Text.rich(TextSpan(style: style, children: spans), textAlign: align, maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis);
  }
}
