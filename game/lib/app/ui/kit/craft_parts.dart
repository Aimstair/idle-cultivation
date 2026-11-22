// Parts of the life-skill and crafting boards (F40-F47, "E · Pets & life skills" shared rules): the
// progress ring (`.ring`), the chevron medallion (`.go`, `.sk .ch`), the round crafting actions
// (`.act.help` 52 px and `.act.big` 96 px in red / gold / jade / off, the `ready` glow), the
// four-colour quality / rarity bar (`.qbar`), the note band under the pickers (`.note`), the dark
// well behind grids (`rgba(26,8,4,.72)` + dim-gold rim), the `.pill` and `.mini` text chips, the
// `.lv` / `.tag` badges, the switch art (`toggle_on/off`) and rising motes.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'art.dart';
import 'buttons.dart';
import 'chips.dart';
import 'glyph.dart';
import 'motion.dart';
import 'text.dart';
import 'tokens.dart';

// ------------------------------------------------------------------ glyphs of these boards

abstract final class CraftGlyphs {
  /// `<path d="M9 5l7 7-7 7"/>` (the `.go` chevron).
  static const chevron = GlyphDef(strokes: ['M9 5l7 7-7 7'], width: 3.4);
  /// The node-list caret on F60 pills (`M8 4l8 8-8 8`).
  static const caret = GlyphDef(strokes: ['M8 4l8 8-8 8'], width: 4);
  static const minus = GlyphDef(strokes: ['M5 12h14'], width: 3.6);
  static const plus = GlyphDef(strokes: ['M12 5v14M5 12h14'], width: 3.6);
  static const queue = GlyphDef(strokes: ['M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01'], width: 2.6);
  static const queueAdd = GlyphDef(strokes: ['M4 6h16M4 12h10M4 18h7', 'M18 14v6M15 17h6'], width: 2.6);
  static const repeat = GlyphDef(strokes: ['M4 12a8 8 0 0 1 13.7-5.6L20 8M20 3v5h-5M20 12a8 8 0 0 1-13.7 5.6L4 16M4 21v-5h5'], width: 2.6);
  static const repeat45 = GlyphDef(strokes: ['M4 12a8 8 0 0 1 14-5.3L20 9', 'M20 4v5h-5', 'M20 12a8 8 0 0 1-14 5.3L4 15', 'M4 20v-5h5'], width: 2.6);
  static const star = GlyphDef(strokes: ['M12 3l2.6 5.6L20 9.4l-4 3.9.9 6.1L12 16.6 7.1 19.4l.9-6.1-4-3.9 5.4-.8z'], width: 2.4);
  static const toTen = GlyphDef(strokes: ['M5 4l8 8-8 8M13 4l6 8-6 8'], width: 2.6);
  static const transfer = GlyphDef(strokes: ['M4 8h14l-4-4M20 16H6l4 4'], width: 2.6);
  static final history = GlyphDef(strokes: [circlePath(12, 12, 8.5), 'M12 7v5l3.5 2'], width: 2.6);
  static final lock = GlyphDef(strokes: [rectPath(5, 11, 14, 10, 2), 'M8 11V8a4 4 0 0 1 8 0v3'], width: 2.8);
  static final selectAll = GlyphDef(strokes: [rectPath(3, 3, 8, 8, 2), rectPath(13, 3, 8, 8, 2), rectPath(3, 13, 8, 8, 2), 'M14 17l2.5 2.5L21 15'],
      width: 2.6);
  static const filter = GlyphDef(strokes: ['M4 5h16l-6 8v6l-4 2v-8z'], width: 2.6);
  static final timer = GlyphDef(strokes: [circlePath(12, 13, 8), 'M12 9v4l3 2M9 3h6'], width: 2.6);
  static final clock = GlyphDef(strokes: [circlePath(12, 12, 9), 'M12 7v5l3 2'], width: 3);
  static final alert = GlyphDef(strokes: [circlePath(12, 12, 9), 'M12 8v5M12 16h.01'], width: 2.8);
  static const warn = GlyphDef(strokes: ['M12 8v5M12 17h.01M10.3 3.9L2.6 17a2 2 0 0 0 1.7 3h15.4a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z'], width: 3);
  static const tick = GlyphDef(strokes: ['M5 12l5 5 9-10'], width: 4.5);
  static const tickWide = GlyphDef(strokes: ['M4 12l5 5L20 7'], width: 4);
  static const arrow = GlyphDef(strokes: ['M5 12h14M13 6l6 6-6 6'], width: 3);
  static const pencil = GlyphDef(strokes: ['M4 20l4-1 11-11-3-3L5 16z', 'M13 7l3 3'], width: 2.6);
  static const bars = GlyphDef(strokes: ['M5 9h14M5 15h14'], width: 3.2);
  static const shield = GlyphDef(strokes: ['M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z', 'M8.5 12l2.5 2.5 4.5-5'], width: 2.8);
  static final workers = GlyphDef(strokes: [circlePath(9, 8, 3.5), 'M2.5 20c0-3.6 2.9-6 6.5-6s6.5 2.4 6.5 6', circlePath(17, 9, 2.6), 'M15.5 14.4c2.9.3 5.5 2.4 5.5 5.6'],
      width: 2.4);
}

/// The note band's info mark: a gold ring with an "i".
class InfoMark extends StatelessWidget {
  final double size;
  const InfoMark({super.key, this.size = 14});
  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: Stack(children: [
        Glyph(GlyphDef(strokes: [circlePath(12, 12, 10)], width: 2.4), size: size, color: K.goldRim),
        Glyph(const GlyphDef(strokes: ['M12 10.5v6.5'], width: 2.8), size: size, color: K.goldEdge),
        Glyph(GlyphDef(fills: [circlePath(12, 6.8, 1.7)]), size: size, color: K.goldEdge),
      ]));
}

// ------------------------------------------------------------------ progress ring

/// `.ring`: a dark disc ([disc] radius, 2 px rosewood rim), a track ring ([r], [w], #5A2A16) and the
/// progress arc in [color] from 12 o'clock (round caps), with [child] centred. Sizes in px.
class ProgressRing extends StatelessWidget {
  final double size, disc, r, w, value;
  final Color color;
  final bool ticks;
  final Widget? child;
  const ProgressRing({super.key, required this.size, required this.disc, required this.r, required this.w, required this.value,
      required this.color, this.ticks = false, this.child});
  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: Stack(alignment: Alignment.center, children: [
        Positioned.fill(child: CustomPaint(painter: _RingPainter(disc, r, w, value, color, ticks))),
        ?child,
      ]));
}

class _RingPainter extends CustomPainter {
  final double disc, r, w, value;
  final Color color;
  final bool ticks;
  _RingPainter(this.disc, this.r, this.w, this.value, this.color, this.ticks);
  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    c.drawCircle(o, disc, Paint()..color = K.rose3);
    c.drawCircle(o, disc, Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 2);
    c.drawCircle(o, r, Paint()..color = K.rose1..style = PaintingStyle.stroke..strokeWidth = w);
    final v = value.clamp(0.0, 1.0);
    if (v > 0.001) {
      c.drawArc(Rect.fromCircle(center: o, radius: r), -math.pi / 2, 2 * math.pi * v, false,
          Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = w..strokeCap = StrokeCap.round);
    }
    if (ticks) {
      final p = Paint()..color = const Color(0xCCE8B657)..strokeWidth = 1.2;
      final k = s.width / 62;
      for (final (a, b) in [(const Offset(31, 6), const Offset(31, 10)), (const Offset(31, 52), const Offset(31, 56)),
        (const Offset(6, 31), const Offset(10, 31)), (const Offset(52, 31), const Offset(56, 31))]) {
        c.drawLine(a * k, b * k, p);
      }
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.value != value || o.color != color;
}

// ------------------------------------------------------------------ medallion buttons

/// `.go` (44 / 36 px) or `.sk .ch` (28 px): a dark medallion with a dim-gold inner ring and a chevron.
class GoChevron extends StatelessWidget {
  final double size;
  final bool dim;
  const GoChevron({super.key, this.size = 36, this.dim = false});
  @override
  Widget build(BuildContext context) {
    final small = size <= 30;
    Widget w = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: craftMedGrad,
        border: Border.all(color: K.rose, width: small ? 2 : 2.5),
        boxShadow: [BoxShadow(color: const Color(0x8C140804), offset: Offset(0, small ? 2 : 3))],
      ),
      child: Stack(fit: StackFit.expand, children: [
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFD6A443), width: small ? 1.5 : 2)))),
        Center(child: Glyph(CraftGlyphs.chevron, size: small ? 15 : 18, color: K.goldEdge)),
      ]),
    );
    if (dim) w = ColorFiltered(colorFilter: saturateBright(.4, .8), child: w);
    return w;
  }
}

/// radial-gradient(circle at 38% 28%, #8A4A26, #5A2A16 55%, #2A1008): `.go`, `.act.help`, `.qty` buttons.
const craftMedGrad = RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [Color(0xFF8A4A26), K.rose1, K.rose], stops: [0, .55, 1]);

/// CSS `filter: saturate(s) brightness(b)`.
ColorFilter saturateBright(double s, double b) {
  final m = <double>[
    .213 + .787 * s, .715 - .715 * s, .072 - .072 * s, 0, 0,
    .213 - .213 * s, .715 + .285 * s, .072 - .072 * s, 0, 0,
    .213 - .213 * s, .715 - .715 * s, .072 + .928 * s, 0, 0,
    0, 0, 0, 1, 0,
  ];
  for (var r = 0; r < 3; r++) {
    for (var c = 0; c < 3; c++) {
      m[r * 5 + c] *= b;
    }
  }
  return ColorFilter.matrix(m);
}

enum ActTone { help, red, gold, jade, off }

/// `.act`: the round crafting actions. [ActTone.help] is the 52 px helper (dark medallion, dim-gold
/// ring); the others are the big 96 px action. [ready] pulses the big one's glow (`glowred` /
/// `glowgold`, 1.8 s). The label hangs under the disc (`.lab`), a badge or chip at its top-right.
class ActButton extends StatelessWidget {
  final ActTone tone;
  final double size;
  final Widget child;
  final String? label;
  final double labelSize, labelGap;
  final bool labelThin, ready;
  final Color labelColor;
  final Widget? badge;
  final Offset badgeAt; // from the top-right corner
  final VoidCallback? onTap;
  final String semantics;
  final bool dim;
  const ActButton({super.key, this.tone = ActTone.help, double? size, required this.child, this.label, double? labelSize, double? labelGap,
      bool? labelThin, this.ready = false, this.labelColor = K.white, this.badge, this.badgeAt = const Offset(-6, -6), this.onTap,
      required this.semantics, this.dim = false})
      : size = size ?? (tone == ActTone.help ? 52 : 96),
        labelSize = labelSize ?? (tone == ActTone.help ? 11 : 14),
        labelGap = labelGap ?? (tone == ActTone.help ? 5 : 6),
        labelThin = labelThin ?? tone == ActTone.help;

  static const _fills = {
    ActTone.red: [Color(0xFFFF9A7A), K.lac2, K.lac3],
    ActTone.gold: [K.gold1, K.gold2, Color(0xFFB07A1E)],
    ActTone.jade: [K.jade1, K.jade2, K.jade3],
    ActTone.off: [Color(0xFFC8C2CC), Color(0xFF7E7888), Color(0xFF3E3848)],
  };
  static const _inset = {ActTone.red: K.goldEdge, ActTone.gold: K.gold1, ActTone.jade: Color(0xFFFFF6C8), ActTone.off: Color(0xFFDCD6E0)};
  static const _glow = {ActTone.red: Color(0xFFFF6A44), ActTone.gold: Color(0xFFFFD45A), ActTone.jade: Color(0xFF3FC79A)};

  @override
  Widget build(BuildContext context) {
    final help = tone == ActTone.help;
    Widget disc(double k) {
      // k: 0..1 phase of the ready glow (0 = the resting glow of a non-ready plaque)
      final glow = _glow[tone];
      final blur = ready ? 10 + 18 * k : 22.0;
      final alpha = ready ? .5 + .5 * k : (tone == ActTone.gold ? .8 : .75);
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: help
              ? craftMedGrad
              : RadialGradient(center: const Alignment(-.24, -.44), radius: .95, colors: _fills[tone]!, stops: [0, tone == ActTone.gold ? .5 : .55, 1]),
          border: Border.all(color: K.rose, width: help ? 2.5 : 3),
          boxShadow: help
              ? const [BoxShadow(color: Color(0x8C140804), offset: Offset(0, 3))]
              : [
                  const BoxShadow(color: K.rose, spreadRadius: 2),
                  const BoxShadow(color: K.shadow50, offset: Offset(0, 5), spreadRadius: 2),
                  if (glow != null) BoxShadow(color: glow.withValues(alpha: alpha), blurRadius: blur),
                ],
        ),
        child: Stack(fit: StackFit.expand, children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(
              color: help ? const Color(0xFFD6A443) : ready ? Color.lerp(_inset[tone], K.white, k)! : _inset[tone]!, width: help ? 2 : 3)))),
          Center(child: child),
        ]),
      );
    }

    Widget face = ready ? Looping(builder: (c, t) => disc(Kf.wave(t, 1.8))) : disc(0);
    if (dim) face = ColorFiltered(colorFilter: saturateBright(.3, .8), child: face);
    return Pressable(
      onTap: onTap,
      sink: help ? 2 : 3,
      semantics: semantics,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(clipBehavior: Clip.none, children: [
          face,
          if (label != null)
            Positioned(left: -60, right: -60, top: size + labelGap, child: Center(child: labelThin
                ? St.thin(label!, size: labelSize, color: labelColor, align: TextAlign.center)
                : St(label!, size: labelSize, color: labelColor, align: TextAlign.center))),
          if (badge != null) Positioned(right: badgeAt.dx, top: badgeAt.dy, child: badge!),
        ]),
      ),
    );
  }
}

/// The small `.qty` / minus-plus medallion (44 px on F42).
class QtyButton extends StatelessWidget {
  final bool plus;
  final double size;
  final VoidCallback? onTap;
  final String semantics;
  const QtyButton({super.key, required this.plus, this.size = 44, this.onTap, required this.semantics});
  @override
  Widget build(BuildContext context) => ActButton(size: size, onTap: onTap, semantics: semantics,
      child: Glyph(plus ? CraftGlyphs.plus : CraftGlyphs.minus, size: 16, color: K.goldEdge));
}

// ------------------------------------------------------------------ bars and bands

/// `.qbar`: a 12 px well with a gold rim, split into coloured segments ([shares] sum to ~1).
class SegmentBar extends StatelessWidget {
  final List<double> shares;
  final List<List<Color>> fills;
  final double height;
  const SegmentBar({super.key, required this.shares, required this.fills, this.height = 12});

  /// Quality grades (Low · Mid · High · Perfect) and crafted rarity (Mortal · Spirit · Earth · Heaven).
  static const quality = [
    [Color(0xFFE4DEEC), Color(0xFFA69EB8)], [K.jade1, K.jade2], [K.vio1, K.vio2], [K.gold1, K.gold2],
  ];
  static const rarity = [
    [Color(0xFFE4DEEC), Color(0xFFA69EB8)], [K.qi1, K.qi2, K.qi3], [K.jade1, K.jade2, K.jade3], [K.vio1, K.vio2, K.vio3],
  ];

  @override
  Widget build(BuildContext context) => Container(
        height: height + 4,
        decoration: BoxDecoration(
          color: K.rose3,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: K.goldRim, width: 2),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < shares.length; i++)
              if (shares[i] > 0)
                Expanded(flex: math.max(1, (shares[i] * 1000).round()), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: fills[i],
                    stops: fills[i].length == 3 ? const [0, .55, 1] : null)))),
          ]),
        ),
      );
}

/// A dark well behind a grid or strip: rgba(26,8,4,.72), 1.5 px #8A5A1E, radius 14.
class DarkWell extends StatelessWidget {
  final double? width, height;
  final bool highlight;
  final Widget? child;
  final double radius;
  const DarkWell({super.key, this.width, this.height, this.highlight = false, this.child, this.radius = 14});
  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xB81A0804),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: K.roseRim, width: 1.5),
        ),
        foregroundDecoration: highlight
            ? BoxDecoration(borderRadius: BorderRadius.circular(radius),
                border: const Border(top: BorderSide(color: Color(0x26FFE7A0), width: 2)))
            : null,
        child: child,
      );
}

/// `.note`: the band under the picker: a row of chips after a small label, then one rule with an info mark.
class NoteBand extends StatelessWidget {
  final double width, height;
  final String? label;
  final List<Widget> row;
  final String text; // RichLine markup: <b>gold bold</b>
  const NoteBand({super.key, required this.width, required this.height, this.label, this.row = const [], required this.text});
  @override
  Widget build(BuildContext context) => DarkWell(
        width: width,
        height: height,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: ShrinkBox(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (label != null || row.isNotEmpty)
              SizedBox(height: 18, child: Row(children: [
                if (label != null) ...[St.thin(label!.toUpperCase(), size: 9.5, color: K.muted, spacing: 1), const SizedBox(width: 6)],
                for (var i = 0; i < row.length; i++) ...[if (i > 0) const SizedBox(width: 5), row[i]],
              ])),
            const SizedBox(height: 4),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.only(top: 1), child: InfoMark()),
              const SizedBox(width: 6),
              Expanded(child: RichLineLite(text, style: nunito(11, color: K.muted, height: 13.5 / 11))),
            ]),
          ])),
        ),
      );
}

/// `<b>` (gold, 800) inside plain copy; a lighter cousin of the modal RichLine without its import.
class RichLineLite extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color strong;
  final TextAlign align;
  final int? maxLines;
  const RichLineLite(this.text, {super.key, required this.style, this.strong = K.goldEdge, this.align = TextAlign.left, this.maxLines});
  static final _re = RegExp(r'<([a-z])>(.*?)</\1>');
  static const colors = {'r': K.hp1, 'j': K.jadeBar1, 'c': K.qiText, 'g': K.goldEdge, 'm': K.muted, 'v': K.vioText, 'w': K.cream,
      'l': Color(0xFFC9B8FF), 'd': K.dim};
  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var i = 0;
    for (final m in _re.allMatches(text)) {
      if (m.start > i) spans.add(TextSpan(text: text.substring(i, m.start)));
      final tag = m.group(1)!, body = m.group(2)!;
      spans.add(TextSpan(text: body, style: TextStyle(fontWeight: FontWeight.w800, color: tag == 'b' ? strong : colors[tag])));
      i = m.end;
    }
    if (i < text.length) spans.add(TextSpan(text: text.substring(i)));
    return Text.rich(TextSpan(style: style, children: spans), textAlign: align, maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis);
  }
}

// ------------------------------------------------------------------ chips

enum MiniKind { plain, jade, red, violet, gold, cyan, mortal, grey }

/// `.mini` (15 px line + 1.5 px rim): the boards' small tags, with an optional icon.
Widget mini(String text, {MiniKind kind = MiniKind.plain, Widget? icon, Widget? trailing, double height = 18, double size = 10, Color? color,
    EdgeInsets padding = const EdgeInsets.fromLTRB(6, 0.5, 6, 0.5), List<BoxShadow>? glow, double gap = 3}) {
  final (border, fg) = switch (kind) {
    MiniKind.plain => (K.roseRim, K.tan),
    MiniKind.jade => (K.jade2, K.tileCultivateChip),
    MiniKind.red => (const Color(0xFFE0533D), K.hpText),
    MiniKind.violet => (K.vio2, K.vioText),
    MiniKind.gold => (K.goldEdge, K.goldEdge),
    MiniKind.cyan => (K.qi2, K.qi1),
    MiniKind.mortal => (const Color(0xFFA69EB8), const Color(0xFFE4DEEC)),
    MiniKind.grey => (const Color(0xFF6A6A72), const Color(0xFFB8B4C0)),
  };
  return Container(
    height: height,
    padding: padding,
    decoration: BoxDecoration(
      color: const Color(0xBF1A0804),
      borderRadius: BorderRadius.circular(7),
      border: Border.all(color: border, width: 1.5),
      boxShadow: glow,
    ),
    child: FitRow(children: [
      if (icon != null) ...[icon, SizedBox(width: gap)],
      Text(text, maxLines: 1, softWrap: false, style: baloo(size, color: color ?? fg, height: 1.2)),
      if (trailing != null) ...[SizedBox(width: gap), trailing],
    ]),
  );
}

/// `.pill`: 24 px rosewood pill; [children] are icons and [pillText] spans.
Widget pill(List<Widget> children, {double height = 24, EdgeInsets padding = const EdgeInsets.fromLTRB(6, 0, 9, 0), double gap = 5}) =>
    KitPill(height: height, padding: padding, gap: gap, children: children);

/// Text inside a `.pill` (Baloo 800 12, cream; no outline).
Widget pillText(String s, {Color color = K.cream, double size = 12}) => Text(s, maxLines: 1, softWrap: false, style: baloo(size, color: color, height: 1.2));

/// The `.lv` / `.n` count chip of the crafting slots (padding 0 4/5, radius 7/8, 1.5 px gold rim).
Widget countChip(String text, {double size = 10, Color color = K.cream}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(color: K.rose, borderRadius: BorderRadius.circular(7), border: Border.all(color: K.goldRim, width: 1.5)),
      child: Text(text, maxLines: 1, style: baloo(size, color: color, height: (size + 4) / size)),
    );

enum CornerTone { jade, gold, red }

/// `.tag` (top-left flag on a slot): jade, gold (`.g`) or red (`.r`).
Widget cornerFlag(String text, {CornerTone tone = CornerTone.jade, double size = 10, EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 5)}) {
  final deco = switch (tone) {
    CornerTone.jade => const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jadeBar1, K.jadeBar2])),
    CornerTone.gold => const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.goldEdge, Color(0xFFD6A443)])),
    CornerTone.red => const BoxDecoration(gradient: RadialGradient(center: Alignment(-.3, -.4), radius: .8, colors: [Color(0xFFFF9A7A), K.lac2])),
  };
  return Container(
    padding: padding,
    decoration: deco.copyWith(borderRadius: BorderRadius.circular(8), border: Border.all(color: K.rose, width: 1.5)),
    child: Text(text, maxLines: 1, style: baloo(size, color: switch (tone) { CornerTone.jade => const Color(0xFF0E3A2C), CornerTone.gold => K.rose, _ => K.white },
        height: 14 / size)),
  );
}

/// The kit switch art (`toggle_on` / `toggle_off`).
Widget toggleArt(bool on, {double width = 44, double height = 22}) =>
    KitImage(Art.ui(on ? 'kit/controls/toggle_on' : 'kit/controls/toggle_off'), width: width, height: height);

/// `.bar` with a custom height (the skill XP bars: 9-11 px).
Widget thinBar(double value, {double height = 11, List<Color>? fill}) => Container(
      height: height + 4,
      decoration: BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(7), border: Border.all(color: K.goldRim, width: 2),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
      child: ClipRRect(borderRadius: BorderRadius.circular(5), child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0), heightFactor: 1,
          child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: fill ?? const [K.goldEdge, K.goldDeep],
              stops: (fill?.length ?? 2) == 3 ? const [0, .55, 1] : null)))))),
    );

// ------------------------------------------------------------------ motes

class Mote {
  final double x, y, delay;
  final Color core, glow;
  const Mote(this.x, this.y, this.delay, {this.core = const Color(0xFFFFF0B8), this.glow = const Color(0xE6FFE08A)});
  const Mote.red(this.x, this.y, this.delay) : core = const Color(0xFFFFC8A0), glow = const Color(0xE6FF8C3C);
  const Mote.jade(this.x, this.y, this.delay) : core = const Color(0xFFB8FFE0), glow = const Color(0xE678FFC8);
  const Mote.cyan(this.x, this.y, this.delay) : core = const Color(0xFFC8FBFF), glow = const Color(0xE66ED2FF);
  const Mote.violet(this.x, this.y, this.delay) : core = const Color(0xFFEAD8FF), glow = const Color(0xF2C9B8FF);
}

/// Rising motes (`rise`: 200 px over [period] s, ease-out); hidden under Reduce Motion.
class MoteLayer extends StatelessWidget {
  final List<Mote> motes;
  final double period, size;
  const MoteLayer(this.motes, {super.key, this.period = 4.5, this.size = 5});
  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return const SizedBox.shrink();
    return IgnorePointer(child: Looping(builder: (c, t) => Stack(clipBehavior: Clip.none, children: [
          for (final m in motes)
            Builder(builder: (_) {
              final r = Kf.rise(t, period, m.delay);
              return Positioned(left: m.x, top: m.y + r.dy, child: Opacity(opacity: r.opacity.clamp(0.0, 1.0), child: Transform.scale(scale: r.scale,
                  child: Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: m.core,
                      boxShadow: [BoxShadow(color: m.glow, blurRadius: 8, spreadRadius: 2)])))));
            }),
        ])));
  }
}

// ------------------------------------------------------------------ segmented switch

/// `.seg`: a text-only segmented radio (F45 categories, F46 modes): rosewood pill, the chosen
/// segment jade with a soft glow; 38 px buttons after the 2026-10-21 declutter pass.
class SegSwitch extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  final double height;
  const SegSwitch({super.key, required this.labels, required this.selected, required this.onSelect, this.height = 38});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          gradient: KGrad.roseV,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: K.goldRim, width: 1.5),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1)],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < labels.length; i++)
            Pressable(
              sink: 0,
              semantics: labels[i],
              onTap: () => onSelect(i),
              child: Container(
                height: height,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: i == selected
                    ? BoxDecoration(
                        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jade1, K.jade2, K.jade3],
                            stops: [0, .55, 1]),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: K.gold1, width: 1.5),
                        boxShadow: const [BoxShadow(color: Color(0xE63FC79A), blurRadius: 10)],
                      )
                    : null,
                child: Text(labels[i], maxLines: 1, style: baloo(12, color: i == selected ? const Color(0xFF0E3A2C) : K.muted, height: 1.2)),
              ),
            ),
        ]),
      );
}
