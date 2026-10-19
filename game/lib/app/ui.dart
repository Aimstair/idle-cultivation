// Shared look: palette, outlined game text, kit images, pool bars, the activity tiles, toasts.
// Matches the ★ Hub and ★ Battle boards (rosewood + gold UI, Baloo 2 / Nunito / Ma Shan Zheng).

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/data.dart';
import '../core/model.dart';
import 'controller.dart';

const kRose = Color(0xFF2A1008), kRoseMid = Color(0xFF5A2A16), kRoseDark = Color(0xFF1A0804);
const kGold = Color(0xFFE8B657), kGoldLight = Color(0xFFFFE7A0), kGoldDeep = Color(0xFFD6A443);
const kCream = Color(0xFFFFF3D6), kMuted = Color(0xFFE9D9C0), kDim = Color(0xFF9A8A7A);
const kHp1 = Color(0xFFFF9A86), kHp2 = Color(0xFFF0503A), kHp3 = Color(0xFFA81A0E);
const kQi1 = Color(0xFFC8FBFF), kQi2 = Color(0xFF5FD3E0), kQi3 = Color(0xFF1A8E98);
const kJade = Color(0xFF3FC79A), kLacquer = Color(0xFFC21E10);

TextStyle baloo(double size, {Color color = Colors.white, FontWeight w = FontWeight.w800, double? height}) =>
    GoogleFonts.baloo2(fontSize: size, color: color, fontWeight: w, height: height ?? 1.0);
TextStyle nunito(double size, {Color color = kCream, FontWeight w = FontWeight.w700, double? height}) =>
    GoogleFonts.nunito(fontSize: size, color: color, fontWeight: w, height: height ?? 1.3);
TextStyle brush(double size, {Color color = kGoldLight}) => GoogleFonts.maShanZheng(fontSize: size, color: color, height: 1.0);

/// White (or coloured) game text with a thick rosewood outline and drop, like the boards' `.st`.
class St extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  final TextAlign align;
  final double stroke;
  const St(this.text, {super.key, this.size = 14, this.color = Colors.white, this.align = TextAlign.left, this.stroke = 3.2});
  @override
  Widget build(BuildContext context) {
    final base = baloo(size, color: color);
    return Stack(children: [
      Transform.translate(
          offset: const Offset(0, 2.5),
          child: Text(text, textAlign: align, style: base.copyWith(foreground: Paint()..style = PaintingStyle.stroke..strokeWidth = stroke..color = kRose..strokeJoin = StrokeJoin.round))),
      Text(text, textAlign: align, style: base.copyWith(foreground: Paint()..style = PaintingStyle.stroke..strokeWidth = stroke..color = kRose..strokeJoin = StrokeJoin.round)),
      Text(text, textAlign: align, style: base),
    ]);
  }
}

Widget img(String name, {double? w, double? h, BoxFit fit = BoxFit.contain, double opacity = 1, Color? tint}) {
  Widget i = Image.asset('assets/img/$name.png', width: w, height: h, fit: fit, filterQuality: FilterQuality.medium,
      color: tint, colorBlendMode: tint == null ? null : BlendMode.modulate);
  if (opacity < 1) i = Opacity(opacity: opacity, child: i);
  return i;
}

String fmt(double v) {
  if (v.isNaN) return '0';
  final a = v.abs();
  if (a >= 1e9) return '${(v / 1e9).toStringAsFixed(2)}B';
  if (a >= 1e6) return '${(v / 1e6).toStringAsFixed(2)}M';
  if (a >= 1e4) return '${(v / 1e3).toStringAsFixed(1)}K';
  if (a >= 100) return v.toStringAsFixed(0);
  if (a >= 10) return v.toStringAsFixed(1);
  return v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1);
}

String fmtTime(double s) {
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, sec = (s % 60).floor();
  if (h > 0) return '${h}h ${m}m';
  if (m > 0) return '${m}m ${sec}s';
  return '${sec}s';
}

/// Horizontal pool bar: ghost (max/cap) + current fill, optional tick (retreat point).
class PoolBar extends StatelessWidget {
  final double value, max;
  final bool qi;
  final double height;
  final double? tick;
  const PoolBar({super.key, required this.value, required this.max, this.qi = false, this.height = 10, this.tick});
  @override
  Widget build(BuildContext context) {
    final f = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return Container(
      height: height,
      decoration: BoxDecoration(color: kRoseDark, borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(color: kGold, width: 1.4), boxShadow: const [BoxShadow(color: kRose, spreadRadius: 1.1)]),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: LayoutBuilder(builder: (c, box) {
          return Stack(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: box.maxWidth * f,
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: qi ? const [kQi1, kQi2, kQi3] : const [kHp1, kHp2, kHp3])),
            ),
            if (tick != null) Positioned(left: box.maxWidth * tick! - 1, top: 0, bottom: 0, child: Container(width: 2, color: Colors.white)),
          ]);
        }),
      ),
    );
  }
}

/// Vertical Vessel pillar for the hub (current solid, max pale, cap marker).
class Pillar extends StatelessWidget {
  final double value, max, cap;
  final bool qi;
  final bool glow;
  const Pillar({super.key, required this.value, required this.max, required this.cap, this.qi = false, this.glow = false});
  @override
  Widget build(BuildContext context) {
    final fMax = cap <= 0 ? 0.0 : (max / cap).clamp(0.0, 1.0);
    final fCur = cap <= 0 ? 0.0 : (value / cap).clamp(0.0, 1.0);
    final colors = qi ? const [kQi3, kQi1, kQi3] : const [kHp3, kHp2, kHp3];
    return Container(
      width: 18,
      decoration: BoxDecoration(color: kRoseDark, borderRadius: BorderRadius.circular(4), border: Border.all(color: kGold, width: 2),
          boxShadow: [const BoxShadow(color: kRose, spreadRadius: 1.4), if (glow) BoxShadow(color: kQi2.withValues(alpha: 0.8), blurRadius: 14)]),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: LayoutBuilder(builder: (c, box) {
          return Stack(alignment: Alignment.bottomCenter, children: [
            Container(height: box.maxHeight * fMax, color: (qi ? kQi2 : kHp2).withValues(alpha: 0.28)),
            AnimatedContainer(duration: const Duration(milliseconds: 200), height: box.maxHeight * fCur,
                decoration: BoxDecoration(gradient: LinearGradient(colors: colors))),
            Positioned(top: 0, left: 0, right: 0, child: Container(height: 2, color: kGoldLight)),
          ]);
        }),
      ),
    );
  }
}

class RosePill extends StatelessWidget {
  final Widget child;
  final EdgeInsets pad;
  final Color border;
  const RosePill({super.key, required this.child, this.pad = const EdgeInsets.fromLTRB(8, 3, 10, 2), this.border = kGold});
  @override
  Widget build(BuildContext context) => Container(
        padding: pad,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3A190C), kRoseDark]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border, width: 1.6),
          boxShadow: const [BoxShadow(color: kRose, spreadRadius: 1), BoxShadow(color: Color(0x80140804), offset: Offset(0, 2))],
        ),
        child: child,
      );
}

class Chip2 extends StatelessWidget {
  final String text;
  final Color color;
  const Chip2(this.text, {super.key, this.color = kGoldLight});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(6, 2, 6, 1),
        decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3A190C), kRoseDark]),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kGold, width: 1.4)),
        child: St(text, size: 11, color: color, stroke: 2.4),
      );
}

/// Bottom activity tiles, the same geometry on the hub, train and battle screens.
class ActivityTiles extends StatelessWidget {
  final GameController g;
  const ActivityTiles(this.g, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = g.state, sim = g.sim;
    final a = s.activity;
    Widget tile(Activity act, String icon, String label, String chip, Color col, {double w = 88, double h = 102, double icon_ = 80, bool locked = false}) {
      final active = a == act;
      return GestureDetector(
        onTap: locked ? null : () => g.setActivity(act),
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
            if (active)
              Positioned(
                  top: -6,
                  child: Container(width: icon_ + 16, height: icon_ + 16, decoration: BoxDecoration(shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [col.withValues(alpha: 0.85), col.withValues(alpha: 0.25), col.withValues(alpha: 0)])))),
            Positioned(top: 2, child: img(icon, w: icon_, h: icon_, opacity: locked ? 0.45 : 0.97)),
            Positioned(right: -6, top: 0, child: Chip2(chip, color: col.withValues(alpha: 1))),
            Positioned(bottom: 2, child: St(label, size: active ? 16 : 15, color: active ? Colors.white : col)),
          ]),
        ),
      );
    }

    final medMult = groundById(s.meditateGround).mult;
    final trMult = groundById(s.trainGround).mult;
    return SizedBox(
      height: 126,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
            child: DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [kRoseDark.withValues(alpha: 0), kRoseDark.withValues(alpha: 0.85), kRoseDark], stops: const [0, 0.4, 1])))),
        Positioned(left: 0, right: 0, top: 6, child: img('ledge_divider', w: 390, h: 16, fit: BoxFit.fill)),
        Positioned(left: 22, bottom: 8,
            child: tile(Activity.battle, 'act_battle', 'Battle', sim.battleUnlocked ? 'Grove ${s.zone >= 3 ? 'Boss' : 'Z${s.zone + 1}'}' : 'MO 5',
                const Color(0xFFFFD9C8), locked: !sim.battleUnlocked)),
        Positioned(left: 143, bottom: 10, child: tile(Activity.meditate, 'act_cultivate', 'Cultivate', '×${medMult.toStringAsFixed(2)}', const Color(0xFFB8FFE0), w: 104, h: 114, icon_: 92)),
        Positioned(right: 22, bottom: 8,
            child: tile(Activity.train, 'act_train', 'Train', sim.bodyUnlocked ? '×${trMult.toStringAsFixed(2)}' : 'Heal', const Color(0xFFDCD6F5))),
      ]),
    );
  }
}

class ToastLayer extends StatelessWidget {
  final GameController g;
  final double top;
  const ToastLayer(this.g, {super.key, this.top = 140});
  @override
  Widget build(BuildContext context) {
    final ts = g.liveToasts;
    return Positioned(
      left: 20,
      right: 20,
      top: top,
      child: IgnorePointer(
        child: Column(
          children: [
            for (final t in ts)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: RosePill(
                  border: t.kind == 'injury' || t.kind == 'defeat' ? kHp2 : t.kind == 'realm' || t.kind == 'firstClear' ? kGoldLight : kGold,
                  pad: const EdgeInsets.fromLTRB(12, 5, 12, 4),
                  child: Text(t.text, textAlign: TextAlign.center, style: baloo(13, color: kCream)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String realmLabel(GameState s) => '${realms[s.realm].name} ${s.level}';
String realmShort(GameState s) => '${realms[s.realm].id} ${s.level}';
