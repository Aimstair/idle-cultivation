// Text families of the boards: `.st` outlined game text, `.st.thin`, brush hanzi, ink on parchment,
// `.lbl` small caps, and the SVG-style stroked text of the hero plaques (`paint-order: stroke`,
// `textLength`).

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'tokens.dart';

/// `.st`: Baloo 2 800, white (or [color]), thick rosewood outline and a 3 px drop; one line.
class St extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  final bool thin;
  final TextAlign align;
  final double? spacing;
  const St(this.text, {super.key, this.size = 14, this.color = K.white, this.thin = false, this.align = TextAlign.left, this.spacing});
  const St.thin(this.text, {super.key, this.size = 11, this.color = K.white, this.align = TextAlign.left, this.spacing}) : thin = true;

  @override
  Widget build(BuildContext context) => Text(text,
      maxLines: 1, softWrap: false, overflow: TextOverflow.visible, textAlign: align,
      textHeightBehavior: const TextHeightBehavior(leadingDistribution: TextLeadingDistribution.even),
      style: baloo(size, color: color, spacing: spacing).copyWith(shadows: thin ? KOutline.thin : KOutline.st));
}

// ---- fitting longer translations (game/L10N.md): text shrinks to the room it has instead of overflowing.

/// A direct child of a Row/Column (one line of text, a chip ...) that scales down to the room left
/// instead of overflowing. Fits as before when there is room.
class Shrink extends StatelessWidget {
  final Widget child;
  final AlignmentGeometry alignment;
  final int flex;
  const Shrink(this.child, {super.key, this.alignment = Alignment.centerLeft, this.flex = 1});
  @override
  Widget build(BuildContext context) => Flexible(flex: flex, child: FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child));
}

/// A Row of fixed-size children (no Expanded / Spacer) that scales down as a whole when it is wider
/// than its box.
class FitRow extends StatelessWidget {
  final List<Widget> children;
  final AlignmentGeometry alignment;
  final CrossAxisAlignment crossAxisAlignment;
  const FitRow({super.key, required this.children, this.alignment = Alignment.centerLeft, this.crossAxisAlignment = CrossAxisAlignment.center});
  @override
  Widget build(BuildContext context) => FittedBox(fit: BoxFit.scaleDown, alignment: alignment,
      child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: crossAxisAlignment, children: children));
}

/// A fixed-height box's content (a Column with mainAxisSize.min, no Expanded) that scales down when a
/// translation wraps to more lines than the box holds. Keeps the box's width.
class ShrinkBox extends StatelessWidget {
  final Widget child;
  final AlignmentGeometry alignment;
  const ShrinkBox({super.key, required this.child, this.alignment = Alignment.topLeft});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) => c.maxWidth.isFinite && c.maxHeight.isFinite
      ? FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: SizedBox(width: c.maxWidth, child: child))
      : child);
}

/// The width of a label column (the "HP" / "Qi" in front of pool bars): what the longest of [labels]
/// needs as `.st.thin` text at [size], never less than [min]. Rows that share it stay aligned when a
/// translation is longer than the board's ("Khí huyết", "Linh khí") instead of running under the bar.
double labelColumnWidth(BuildContext context, List<String> labels, {double size = 11, double min = 22}) {
  var w = min;
  for (final l in labels) {
    final tp = TextPainter(text: TextSpan(text: l, style: baloo(size)), textDirection: TextDirection.ltr, maxLines: 1,
        textScaler: MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling)
      ..layout();
    w = math.max(w, tp.width.ceilToDouble() + 1);
    tp.dispose();
  }
  return w;
}

/// The one-line width of [text] in [style] (to choose between a one-line and a two-line layout).
double textWidth(String text, TextStyle style) {
  final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr, maxLines: 1)..layout();
  final w = tp.width;
  tp.dispose();
  return w;
}

/// Outlined brush hanzi (the name plate's 林月, seals' glyphs with an outline).
class BrushText extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  final List<Shadow> shadows;
  final double height;
  final TextAlign align;
  const BrushText(this.text, {super.key, this.size = 17, this.color = K.goldEdge, this.shadows = KOutline.brushName, this.height = 1, this.align = TextAlign.center});
  @override
  Widget build(BuildContext context) => Text(text, softWrap: false, textAlign: align,
      style: brush(size, color: color, height: height).copyWith(shadows: shadows));
}

/// `.ink` / `.ink2` copy on parchment (Nunito).
class InkText extends StatelessWidget {
  final String text;
  final double size;
  final bool secondary;
  final FontWeight weight;
  final TextAlign align;
  const InkText(this.text, {super.key, this.size = 12.5, this.secondary = false, this.weight = FontWeight.w700, this.align = TextAlign.left});
  @override
  Widget build(BuildContext context) => Text(text, textAlign: align, style: nunito(size, color: secondary ? K.ink2 : K.ink, weight: weight));
}

/// `.lbl` small caps label.
class Lbl extends StatelessWidget {
  final String text;
  final Color color;
  final bool drop;
  const Lbl(this.text, {super.key, this.color = K.goldEdge, this.drop = true});
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), maxLines: 1, softWrap: false,
      style: lbl(color: color).copyWith(shadows: drop ? KOutline.drop15 : null));
}

/// One line of SVG `<text>` as the plaques draw it: anchored at its middle ([x]) on a baseline ([y]),
/// stroked first and filled on top (`paint-order: stroke`), optionally squeezed or stretched to
/// [textLength] (`lengthAdjust="spacingAndGlyphs"`) or capped at [maxWidth].
class SvgText {
  final String text;
  final double x, y;
  final TextStyle style;
  final Gradient? fill;
  final Color stroke;
  final double strokeWidth;
  final double? textLength, maxWidth;
  const SvgText(this.text, {required this.x, required this.y, required this.style, this.fill, this.stroke = K.rose,
      this.strokeWidth = 5, this.textLength, this.maxWidth});
}

/// Paints [SvgText] lines in a box of the plaque's size.
class SvgTextLayer extends StatelessWidget {
  final List<SvgText> lines;
  final Size size;
  const SvgTextLayer(this.lines, {super.key, required this.size});
  @override
  Widget build(BuildContext context) => IgnorePointer(child: CustomPaint(size: size, painter: _SvgTextPainter(lines)));
}

TextStyle _paintStyle(TextStyle s, Paint p) => TextStyle(fontFamily: s.fontFamily, fontFamilyFallback: s.fontFamilyFallback, fontSize: s.fontSize, fontWeight: s.fontWeight,
    height: s.height, leadingDistribution: s.leadingDistribution, letterSpacing: s.letterSpacing, foreground: p);

class _SvgTextPainter extends CustomPainter {
  final List<SvgText> lines;
  _SvgTextPainter(this.lines);

  @override
  void paint(Canvas canvas, Size size) {
    for (final l in lines) {
      final probe = TextPainter(text: TextSpan(text: l.text, style: l.style), textDirection: TextDirection.ltr)..layout();
      final natural = probe.width;
      var target = l.textLength ?? natural;
      if (l.maxWidth != null && target > l.maxWidth!) target = l.maxWidth!;
      final sx = natural <= 0 ? 1.0 : target / natural;
      final base = probe.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      final stroke = TextPainter(
          text: TextSpan(text: l.text, style: _paintStyle(l.style, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = l.strokeWidth
            ..strokeJoin = StrokeJoin.round
            ..color = l.stroke)),
          textDirection: TextDirection.ltr)
        ..layout();
      final fillPaint = Paint();
      if (l.fill != null) {
        fillPaint.shader = l.fill!.createShader(Rect.fromLTWH(0, base - l.style.fontSize! * .86, natural, l.style.fontSize! * .98));
      } else {
        fillPaint.color = l.style.color ?? K.white;
      }
      final fill = TextPainter(text: TextSpan(text: l.text, style: _paintStyle(l.style, fillPaint)), textDirection: TextDirection.ltr)..layout();
      canvas.save();
      canvas.translate(l.x - target / 2, l.y - base);
      canvas.scale(sx, 1);
      stroke.paint(canvas, Offset.zero);
      fill.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SvgTextPainter o) {
    if (o.lines.length != lines.length) return true;
    for (var i = 0; i < lines.length; i++) {
      if (o.lines[i].text != lines[i].text || o.lines[i].x != lines[i].x) return true;
    }
    return false;
  }
}
