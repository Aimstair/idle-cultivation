// Tap to cultivate (Vessel v2): the hint pill over the hero (F01 rosewood "Tap to gather Qi",
// F02 violet "Tap to train faster"), its pointing-hand glyph, and the rising "+N" floats.

import 'package:flutter/widgets.dart';
import 'chips.dart';
import 'motion.dart';
import 'text.dart';
import 'tokens.dart';

/// The boards' inline hand SVG (24-unit viewBox), cream fill with a rosewood outline.
class HandIcon extends StatelessWidget {
  final double size;
  const HandIcon({super.key, this.size = 14});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _HandPainter());
}

class _HandPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 24);
    const r = Radius.circular(2);
    final p = Path()
      ..moveTo(9, 11)
      ..lineTo(9, 5)
      ..arcToPoint(const Offset(13, 5), radius: r)
      ..lineTo(13, 11)
      ..moveTo(13, 8)
      ..arcToPoint(const Offset(17, 8), radius: r)
      ..lineTo(17, 11)
      ..moveTo(17, 10)
      ..arcToPoint(const Offset(21, 10), radius: r)
      ..lineTo(21, 14)
      ..cubicTo(21, 18, 18, 21, 14, 21)
      ..lineTo(13, 21)
      ..cubicTo(10.5, 21, 9, 20, 7.5, 18)
      ..lineTo(4, 15)
      ..arcToPoint(const Offset(7, 12.5), radius: r)
      ..lineTo(9, 14)
      ..lineTo(9, 9);
    c.drawPath(p, Paint()..color = K.cream);
    c.drawPath(p, Paint()
      ..color = K.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_HandPainter o) => false;
}

enum TapHintStyle { qi, train }

/// The tap hint pill, bobbing 3 px (`tapbob` 1.6 s). Centre it horizontally on the screen.
class TapHint extends StatelessWidget {
  final String text;
  final TapHintStyle style;
  const TapHint(this.text, {super.key, this.style = TapHintStyle.qi});
  @override
  Widget build(BuildContext context) {
    final qi = style == TapHintStyle.qi;
    final pill = KitPill(
      height: qi ? 22 : 24,
      padding: qi ? const EdgeInsets.fromLTRB(6, 0, 9, 0) : const EdgeInsets.fromLTRB(7, 0, 10, 0),
      gradient: qi ? KGrad.roseV : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.vio2, K.vio3]),
      extraShadow: qi ? const [] : const [BoxShadow(color: Color(0xCC8C7BD9), blurRadius: 12)],
      children: [HandIcon(size: qi ? 14 : 15), St(text, size: qi ? 11 : 12, color: qi ? K.goldEdge : K.white)],
    );
    return IgnorePointer(child: Looping(builder: (c, t) => Transform.translate(offset: Offset(0, Kf.bob(t, 1.6, 3)), child: pill)));
  }
}

/// One "+N" float (tap gain).
typedef TapFloat = ({DateTime at, double amount, String kind});

/// "+N" floats rising from [origin] (`tapnum`: 0% scale .7 op 0, 12% op 1 y -6, 70% op 1, 100% y -64 op 0).
class TapFloatLayer extends StatelessWidget {
  final List<TapFloat> floats;
  final Offset origin;
  final Color color;
  final String Function(double) format;
  final double lifetime;
  const TapFloatLayer({super.key, required this.floats, required this.origin, required this.color, required this.format, this.lifetime = 1.2});

  @override
  Widget build(BuildContext context) => IgnorePointer(child: Looping(builder: (c, _) {
        final now = DateTime.now();
        final live = [for (final f in floats) if (now.difference(f.at).inMilliseconds < lifetime * 1000) f];
        return Stack(clipBehavior: Clip.none, children: [
          for (final (i, f) in live.indexed)
            Builder(builder: (_) {
              final k = (now.difference(f.at).inMilliseconds / (lifetime * 1000)).clamp(0.0, 1.0);
              final up = k < .12 ? 6 * k / .12 : 6 + 58 * Kf.easeOut((k - .12) / .88);
              final op = k < .12 ? k / .12 : k < .7 ? 1.0 : 1 - (k - .7) / .3;
              final sc = k < .12 ? .7 + .3 * k / .12 : 1.0;
              final dx = ((f.at.millisecondsSinceEpoch ~/ 100 + i) % 5 - 2) * 9.0;
              return Positioned(left: origin.dx + dx, top: origin.dy - up, child: Opacity(opacity: op.clamp(0.0, 1.0),
                  child: Transform.scale(scale: sc, alignment: Alignment.bottomLeft, child: St('+${format(f.amount)}', size: 16, color: color))));
            }),
        ]);
      }));
}
