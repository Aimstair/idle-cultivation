// The boss entrance over F10 Battle (model and timings: play_view.dart BossIntro). Beats (s):
//   0    the battle dims; the war drums start (stg_boss_intro)
//   .15  an ink band rolls in across the stage (kit/ink_wipe.dart), cloud-edged top and bottom
//   .5   a vermilion glow swells where the boss will stand
//   .6   the boss's silhouette rises out of the ink (black, rimmed in red), settling from 112%
//   1.7  the silhouette resolves into the boss's colours
//   1.9  the name plate slides up with "Boss of <map>" over it
//   2.3  the 首領 seal stamps onto the plate's left end with a gold ring (the gong in the stinger)
//   3.0  the fight starts (the boss steps in on the stage) while the intro fades out by 3.4
// A tap after the first second skips to a .3 s fade-out. Reduce Motion: one still frame (dim, ink,
// boss in colour, plate and seal) until the fight starts.

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../play_view.dart';
import '../kit/kit.dart';

class BossIntroLayer extends StatelessWidget {
  final GameController g;
  final BossIntro b;
  const BossIntroLayer(this.g, this.b, {super.key});

  static double _k(double t, double from, double dur) => ((t - from) / dur).clamp(0.0, 1.0);
  static double _smooth(double x) => x * x * (3 - 2 * x);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final still = reduceMotion(context);
    final m = monsters[b.boss];
    if (m == null) return const SizedBox.shrink();
    final tt = b.t;
    final pres = still ? (tt < b.fightAt ? 1.0 : 0.0) : b.presence;
    if (pres <= 0) return const SizedBox.shrink();
    double at(double from, double dur) => still ? 1 : _k(tt, from, dur);
    final dim = at(0, .35);
    final band = at(.15, .6);
    final glow = _smooth(at(.5, .9));
    final rise = at(.6, 1.2);
    final sil = _smooth(at(.6, .6));
    final colour = _smooth(at(1.7, .6));
    final plate = Kf.easeOut(at(1.9, .35));
    final title = b.dungeon ? t.biGuardianOf(b.place) : t.biBossOf(b.place);
    // the boss, larger than on the stage, feet on y 470
    final h = (m.height * 1.35).clamp(190.0, 290.0);
    final img = Art.char(m.sprite);
    final scale = 1.12 - .12 * Kf.easeOut(rise);
    final dy = 18 * (1 - Kf.easeOut(rise));
    Widget sprite(Widget child) => Positioned(left: 15, width: 360, top: 470 - h + dy, height: h,
        child: Transform.scale(scale: scale, alignment: Alignment.bottomCenter, child: child));
    Widget boss({Color? tint}) => Image(image: AssetImage(img), fit: BoxFit.contain, alignment: Alignment.bottomCenter,
        color: tint, colorBlendMode: tint == null ? null : BlendMode.srcIn, filterQuality: FilterQuality.medium,
        gaplessPlayback: true, errorBuilder: (c, e, s) => const SizedBox.shrink());

    // the seal stamp (the strips' stampin: from 1.7, overshoot to .94, settle)
    final sm = (tt - BossIntro.stamp) * 1000;
    var ss = 1.0, so = 1.0;
    if (!still) {
      if (sm < 0) {
        so = 0;
      } else if (sm < 280) {
        final e = Kf.easeOut(sm / 280);
        ss = 1.7 - .76 * e;
        so = e;
      } else if (sm < 420) {
        ss = .94 + .06 * Kf.easeOut((sm - 280) / 140);
      }
    }
    final ring = still || sm < 200 ? 0.0 : ((sm - 200) / 520).clamp(0.0, 1.0);
    final hint = still ? 0.0 : (b.canSkip ? _k(tt, BossIntro.skippable, .3) : 0.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: g.skipBossIntro,
      child: Semantics(
        liveRegion: true,
        label: t.biLabel(m.name, title),
        excludeSemantics: true,
        child: Opacity(
          opacity: pres,
          child: Stack(clipBehavior: Clip.none, children: [
            // the battle dims
            Positioned.fill(child: Bleed(child: ColoredBox(color: Color.fromRGBO(11, 6, 16, .62 * dim)))),
            // the ink band across the stage, out to the phone's sides (kit/bleed.dart)
            Positioned.fill(child: Bleed.horizontal(child: CustomPaint(painter: InkWipePainter(band,
                band: Rect.fromLTWH(0, 150, 390 + StageBleed.of(context).horizontal, 420), alpha: .94)))),
            // the vermilion glow behind the boss, breathing
            if (glow > 0)
              Positioned(left: 25, top: 210, child: Opacity(opacity: glow, child: Looping(builder: (c, lt) => Transform.scale(
                  scale: 1 + .05 * Kf.wave(lt, 2.2),
                  child: const RadialGlow(width: 340, height: 300, colors: [Color(0xB3F04A30), Color(0x40C21E10), Color(0x00C21E10)],
                      stops: [0, .5, 1]))))),
            // the silhouette, rimmed in red, resolving into colour
            if (sil > 0) ...[
              sprite(Opacity(opacity: (sil * (1 - .6 * colour)).clamp(0.0, 1.0), child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9, tileMode: TileMode.decal),
                  child: boss(tint: const Color(0xFFFF4A2A))))),
              sprite(Opacity(opacity: sil, child: boss(tint: const Color(0xFF0B0508)))),
              if (colour > 0) sprite(Opacity(opacity: colour, child: boss())),
            ],
            // the name plate, its line above, and the seal
            if (plate > 0)
              Positioned(left: 0, right: 0, top: 474 + 14 * (1 - plate), child: Opacity(opacity: plate, child: Column(children: [
                St.thin(title, size: 12.5, color: K.goldEdge, align: TextAlign.center),
                const SizedBox(height: 4),
                RegionBanner(width: 276, height: 46, child: Padding(padding: const EdgeInsets.only(left: 22),
                    child: FittedBox(fit: BoxFit.scaleDown, child: St(m.name, size: 19)))),
              ]))),
            if (ring > 0 && ring < 1)
              Positioned(left: 57 - 70, top: 516 - 70, child: IgnorePointer(child: CustomPaint(size: const Size.square(140), painter: _Ring(ring)))),
            if (so > 0)
              Positioned(left: 28, top: 488, child: Opacity(opacity: so.clamp(0.0, 1.0),
                  child: Transform.scale(scale: ss, child: const Seal('首領', size: 58, fontSize: 22, angle: -8)))),
            if (hint > 0)
              Positioned(left: 0, right: 0, top: 590, child: Opacity(opacity: .75 * hint,
                  child: St.thin(t.biTapSkip, size: 12, color: K.tan, align: TextAlign.center))),
          ]),
        ),
      ),
    );
  }
}

/// The gold ring the seal sends out as it lands.
class _Ring extends CustomPainter {
  final double k;
  const _Ring(this.k);
  @override
  void paint(Canvas c, Size s) {
    final e = 1 - math.pow(1 - k, 2).toDouble();
    c.drawCircle(s.center(Offset.zero), 22 + 46 * e, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * (1 - k) + 1
      ..color = Color.fromRGBO(255, 214, 120, .8 * (1 - k)));
  }

  @override
  bool shouldRepaint(_Ring o) => o.k != k;
}
