// F07 Breakthrough · Qi Deviation: a 1:1 port of design/screens/F07_QiDeviation.dc.html, shown after a
// short attempt (the pool drained, +1 stack). Had vs needed, the stack card with its live timer, what
// is safe, a tip for next time, and three ways out (cure, Meditate, Qi Recovery Pill). A short body
// attempt shows the same report for Internal Injury.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../vm/modal_vm.dart';
import 'modal_common.dart';
import 'modal_queue.dart';

class F07QiDeviation extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F07QiDeviation(this.g, this.e, {super.key});

  bool get qi => e.d['track'] != 'hp';

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sim = g.sim, s = g.state;
    final d = e.d;
    final had = (d['had'] as num?)?.toDouble() ?? 0, need = (d['need'] as num?)?.toDouble() ?? 1;
    final max = qi ? ((d['qiMax'] as num?)?.toDouble() ?? s.qiMax) : ((d['hpMax'] as num?)?.toDouble() ?? sim.hpMaxEff);
    final scale = math.max(max, need);
    final m = need / scale;
    final inj = qi ? InjuryType.qiDeviation : InjuryType.internalInjury;
    final n = sim.stacks(inj);
    final eff = injuryEffect(inj, math.max(1, n));
    final left = newestStackLeft(s, inj);
    final dest = qi
        ? ((d['level'] as int? ?? s.level) < 9 ? realmLevel(d['realm'] as int? ?? s.realm, (d['level'] as int? ?? s.level) + 1) : '${(sim.gateRealm ?? realmAt(s.realm + 1)).name} 1')
        : ((d['layer'] as int? ?? s.bodyLayer) < 9 ? bodyLevel(t, d['stage'] as int? ?? s.bodyStage, (d['layer'] as int? ?? s.bodyLayer) + 1) : '${bodyStageAt(s.bodyStage + 1).name} 1');
    final mendN = sim.count('mending_pill');
    final pill = qi ? 'qi_recovery_pill' : healingPill;
    final pillN = sim.count(pill);
    final w = waitParts(qi ? sim.secondsToQi(need) : sim.secondsToHp(need));
    final wait = w == null ? t.mWaitNever : w.h == 0 ? t.mWaitMinShort('${w.m}') : t.mWaitHm('${w.h}', '${w.m}');
    final fill = qi ? K.qiText : K.hp1;

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        ModalDim(qi ? const Color(0xC70A1630) : const Color(0xC7200A10)),
        Positioned(left: 35, top: 90, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 3.2),
            child: RadialGlow(width: 320, height: 320, colors: qi ? const [Color(0x735FD3E0), Color(0x005FD3E0)] : const [Color(0x73F0503A), Color(0x00F0503A)]))))),
        closeAt(330, 14, () => closeModal(g, e), t.mClose), // board (334, 10), in from the rounded phone corner
        // the injury seal (blue ink for Qi)
        Positioned(left: 163, top: 40, child: Transform.rotate(angle: 5 * math.pi / 180, child: Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: qi
                ? const RadialGradient(center: Alignment(-.3, -.4), radius: 1.1, colors: [K.qi2, Color(0xFF1A5A78), Color(0xFF0E3A52)], stops: [0, .7, 1])
                : KGrad.seal,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: K.goldEdge, width: 2),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5), BoxShadow(color: K.shadow, offset: Offset(0, 3))],
          ),
          child: Text(stack2(qi ? t.qdSeal : t.iiSeal), textAlign: TextAlign.center,
              style: brush(26, color: qi ? const Color(0xFFE8FDFF) : K.goldEdge, height: .95)),
        ))),
        // the cracked orb with shards breaking away, Qi leaking out
        Positioned(left: 85, top: 126, child: IgnorePointer(child: Looping(builder: (c, tm) => qi
            ? CustomPaint(size: const Size(220, 220), painter: _BigOrbPainter(tm))
            : SizedBox(width: 220, height: 220, child: Center(child: KitImage(Art.ui('kit/status/st_injury'), width: 150, height: 150)))))),
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => Stack(clipBehavior: Clip.none, children: [
              for (final (i, x) in const <double>[200, 182, 214].indexed)
                Builder(builder: (_) {
                  final k = Kf.phase(tm, 3, i * 1.0);
                  final op = k < .2 ? k / .2 : 1 - (k - .2) / .8;
                  return Positioned(left: x, top: const <double>[306, 300, 296][i] + 70 * k * k, child: Opacity(opacity: op.clamp(0.0, 1.0),
                      child: Container(width: 5, height: 5, decoration: BoxDecoration(shape: BoxShape.circle, color: qi ? K.qi1 : K.hp1,
                          boxShadow: [BoxShadow(color: qi ? const Color(0xF25FD3E0) : const Color(0xF2F0503A), blurRadius: 8, spreadRadius: 2)]))));
                }),
            ])))),

        Positioned(left: 0, right: 0, top: 360, child: Column(children: [
          St(qi ? t.qdTitle : t.iiTitle, size: 31, align: TextAlign.center),
          const SizedBox(height: 6),
          Text(qi ? t.qdSub : t.iiSub, style: nunito(12.5, color: K.muted, height: 1.25)),
        ])),

        // the report
        const Positioned(left: 18, top: 420, child: KitWindow(width: 354, height: 278, child: SizedBox())),
        Positioned(left: 40, top: 440, child: Lbl(t.qdHadVsNeeded, color: fill, drop: false)),
        Positioned(right: 40, top: 440, child: St.thin('${qi ? t.breakthrough : t.temperThrough} → $dest', size: 10.5, color: K.muted)),
        Positioned(left: 40, width: 310, top: 460, child: MarkerBar(had / scale, striped: qi, fill: KGrad.hpBar, marker: m)),
        Positioned(left: 40, top: 482, child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          St(t.qdHad(fmtNum(had)), size: 12, color: fill),
          St(' ${t.qdNow(qi ? '0' : '1')}', size: 10.5, color: K.muted),
        ])),
        Positioned(left: (40 + m * 310 - 30).clamp(170.0, 290.0), top: 482, child: St(t.qdNeeded(fmtNum(need)), size: 12, color: K.hp1)),

        // the stack card
        Positioned(left: 40, top: 508, child: DarkCell(width: 310, height: 72, children: [
          Positioned(left: 10, top: 11, width: 48, height: 48, child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: qi ? const CrackedOrb(cold: true) : KitImage(Art.ui('kit/status/st_injury'), width: 48, height: 48)),
            Positioned(right: -6, top: -4, child: KitBadge('×${math.max(1, n)}')),
          ])),
          Positioned(left: 68, top: 11, child: St(qi ? t.qdStack('${math.max(1, n)}') : t.iiStack('${math.max(1, n)}'), size: 14, color: fill)),
          Positioned(left: 68, top: 31, child: Row(children: [
            St(qi ? t.qdRate(eff.rate) : t.iiRate(eff.rate), size: 13.5),
            St(qi ? t.qdAtk(eff.stat) : t.iiDef(eff.stat), size: 13.5, color: K.hp1),
          ])),
          // ends 10 px inside the cell (es ran past the frame and the screen); shrinks rather than wrap
          Positioned(left: 68, right: 10, top: 52, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: Text(t.qdHeals(fmtClock(g.sim.injuryLength(injuryStackSeconds))), maxLines: 1, style: nunito(11, color: K.muted, height: 1.25)))),
          // the ring sits high enough that the heals line (top 52) runs under it without touching
          Positioned(right: 10, top: 4, child: Semantics(label: t.qdLeftLabel(fmtClock(left)), child: SizedBox(width: 48, height: 48, child: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: _TimerRing(left / g.sim.injuryLength(injuryStackSeconds), qi ? K.qi2 : K.hp2))),
            Positioned.fill(child: Center(child: St.thin(fmtClock(left), size: 11, color: qi ? K.qi1 : K.hpText))),
          ])))),
        ])),
        // the two notes stack (a three-line first note pushed into the second at a fixed top: 632)
        Positioned(left: 40, right: 40, top: 590, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            KitImage(Art.ui('kit/status/st_shield'), width: 24, height: 24),
            const SizedBox(width: 9),
            Expanded(child: RichLine(qi ? t.qdSafe(fmtNum(max)) : t.iiSafe(fmtNum(max)), style: nunito(11.5, height: 1.2))),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            KitImage(Art.ui('kit/controls/btn_info'), width: 22, height: 22),
            const SizedBox(width: 9),
            Expanded(child: RichLine(t.qdNextTime(pct(m), qi ? t.breakthrough : t.temperThrough), style: nunito(11.5, color: K.muted, height: 1.2))),
          ]),
        ])),

        // three ways out
        Positioned(left: 0, right: 0, top: 708, child: Center(child: Text(t.qdWaysOut.toUpperCase(), style: lbl(color: K.goldEdge)
            .copyWith(letterSpacing: 2, shadows: const [Shadow(offset: Offset(0, 1), color: K.rose)])))),
        Positioned(left: 62, top: 734, child: HelperButton(
          size: 56,
          tagBottom: -10,
          semantics: t.qdCureLabel('$mendN'),
          onTap: mendN > 0 && n > 0 ? () => _cure() : null,
          tag: TagPill(t.qdCure, colors: TagPill.violet),
          child: TopCountSlot(frame: itemFrame('mending_pill'), icon: itemIcon('mending_pill'), size: 56, count: t.ownedChip('$mendN'), dim: mendN == 0),
        )),
        Positioned(left: 155, top: 724, child: Pressable(
          onTap: () => _refill(),
          semantics: qi ? t.qdMeditateLabel(wait) : t.iiTrainLabel(wait),
          child: SizedBox(width: 80, height: 80, child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
            Positioned(left: -8, top: -8, right: -8, bottom: -8, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
                child: RadialGlow(width: 96, height: 96, colors: qi ? const [Color(0xE6A0FFD6), Color(0x003FC79A)] : const [Color(0xE6C8B4FF), Color(0x008C7BD9)]))))),
            Positioned.fill(child: GradMedallion(size: 80, colors: qi ? GradMedallion.jade : GradMedallion.violet, stops: const [0, .55, 1], whiteRim: true,
                child: KitImage(Art.ui(qi ? 'hub/act_cultivate' : 'hub/act_train'), width: 62, height: 62))),
            Positioned(bottom: -6, left: -40, right: -40, child: Center(child: TagPill(qi ? t.qdMeditateTag(wait) : t.iiTrainTag(wait),
                colors: qi ? TagPill.jade : TagPill.violet, size: 10))),
          ])),
        )),
        Positioned(left: 272, top: 734, child: HelperButton(
          size: 56,
          tagBottom: -10,
          semantics: qi ? t.neQiPillLabel(fmtNum(.5 * s.qiMax), '$pillN') : t.neHealPillLabel(fmtNum(healingPillRestore * sim.hpMaxEff), '$pillN'),
          onTap: pillN > 0 ? () => g.act((sm) => sm.usePill(pill), sfx: 'ui_tap') : null,
          tag: TagPill(qi ? t.qdQiPillTag(pct(items[pill]?.qiPct ?? .5)) : t.bsHealTag(pct(healingPillRestore)), colors: qi ? TagPill.qi : TagPill.hp),
          child: TopCountSlot(frame: itemFrame(pill), icon: itemIcon(pill), size: 56, count: t.ownedChip('$pillN'), dim: pillN == 0),
        )),
      ]),
    );
  }

  void _cure() {
    g.modals.close(e);
    g.act((sm) => sm.usePill('mending_pill'), sfx: 'ui_tap');
  }

  void _refill() {
    g.modals.close(e);
    g.setActivity(qi ? Activity.meditate : Activity.train);
  }
}

class _TimerRing extends CustomPainter {
  final double f;
  final Color color;
  _TimerRing(this.f, this.color);
  @override
  void paint(Canvas c, Size s) {
    final k = s.width / 48;
    final ctr = s.center(Offset.zero);
    c.drawCircle(ctr, 19 * k, Paint()..color = K.rose3);
    c.drawCircle(ctr, 19 * k, Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 2);
    c.drawArc(Rect.fromCircle(center: ctr, radius: 19 * k), -math.pi / 2, 2 * math.pi * f.clamp(0.0, 1.0), false,
        Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_TimerRing o) => o.f != f;
}

/// The 220 px cracked Qi orb with four shards drifting away from it.
class _BigOrbPainter extends CustomPainter {
  final double t;
  _BigOrbPainter(this.t);
  static const _ink = Color(0xFF0A2A33);
  @override
  void paint(Canvas c, Size s) {
    const ctr = Offset(110, 110);
    final orb = Rect.fromCircle(center: ctr, radius: 82);
    c.drawCircle(ctr, 82, Paint()..shader = const RadialGradient(center: Alignment(-.2, -.3), radius: .75,
        colors: [Color(0xFFE8FDFF), Color(0xFF8FE8F0), Color(0xFF2FAAB8), Color(0xFF0F4F5A)], stops: [0, .3, .7, 1]).createShader(orb));
    c.drawCircle(ctr, 82, Paint()..color = _ink..style = PaintingStyle.stroke..strokeWidth = 3.5);
    c.drawCircle(const Offset(110, 118), 34, Paint()..shader = const RadialGradient(colors: [Color(0xE6FFFFFF), Color(0x00C8FBFF)])
        .createShader(Rect.fromCircle(center: const Offset(110, 118), radius: 34)));
    c.save();
    c.translate(78, 66);
    c.rotate(-32 * math.pi / 180);
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: 40, height: 22), Paint()..color = const Color(0xBFFFFFFF));
    c.restore();
    Paint pen(Color col, double w, [double op = 1]) => Paint()
      ..color = col.withValues(alpha: op)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    c.drawPath(Path()..moveTo(110, 30)..lineTo(96, 78)..lineTo(122, 104)..lineTo(92, 146)..lineTo(112, 190), pen(_ink, 5));
    c.drawPath(Path()
      ..moveTo(122, 104)..lineTo(162, 90)
      ..moveTo(92, 146)..lineTo(54, 152)
      ..moveTo(96, 78)..lineTo(66, 66)
      ..moveTo(162, 90)..lineTo(178, 72), pen(_ink, 3.5));
    c.drawPath(Path()..moveTo(112, 34)..lineTo(98, 78)..lineTo(124, 104)..lineTo(94, 146)..lineTo(114, 188), pen(const Color(0xFFE8FDFF), 1.4, .7));
    // shards: drift1 (-4,-7, -8deg) 3.4 s, drift2 (5,-6, 9deg) 4.1 s
    final shards = [
      ([const Offset(30, 70), const Offset(46, 60), const Offset(48, 80)], 1, 0.0),
      ([const Offset(184, 46), const Offset(200, 56), const Offset(186, 68)], 2, 0.0),
      ([const Offset(192, 150), const Offset(206, 164), const Offset(188, 170)], 1, 1.0),
      ([const Offset(24, 158), const Offset(38, 150), const Offset(40, 170)], 2, .6),
    ];
    for (final (pts, kind, delay) in shards) {
      final k = Kf.wave(t, kind == 1 ? 3.4 : 4.1, delay);
      final dx = (kind == 1 ? -4 : 5) * k, dy = (kind == 1 ? -7 : -6) * k, rot = (kind == 1 ? -8 : 9) * k * math.pi / 180;
      final cx = (pts[0].dx + pts[1].dx + pts[2].dx) / 3, cy = (pts[0].dy + pts[1].dy + pts[2].dy) / 3;
      c.save();
      c.translate(cx + dx, cy + dy);
      c.rotate(rot);
      c.translate(-cx, -cy);
      final path = Path()..addPolygon(pts, true);
      final b = path.getBounds();
      c.drawPath(path, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFFE8FDFF), Color(0xFF2FAAB8)]).createShader(b));
      c.drawPath(path, pen(_ink, 1.8));
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_BigOrbPainter o) => o.t != t;
}

/// The cracked Qi orb of a Qi Deviation stack (F04 30 px, F07 48 px): a 32 x 32 viewBox drawing.
class CrackedOrb extends StatelessWidget {
  final bool cold;
  const CrackedOrb({super.key, this.cold = false});
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _OrbPainter(cold));
}

class _OrbPainter extends CustomPainter {
  final bool cold;
  _OrbPainter(this.cold);
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 32, s.height / 32);
    const ctr = Offset(16, 16);
    final ink = cold ? const Color(0xFF0A2A33) : K.rose;
    final grad = cold
        ? const RadialGradient(center: Alignment(-.2, -.3), radius: .75, colors: [Color(0xFFE8FDFF), Color(0xFF8FE8F0), Color(0xFF2FAAB8), Color(0xFF0F4F5A)], stops: [0, .3, .7, 1])
        : const RadialGradient(center: Alignment(-.28, -.4), radius: .8, colors: [K.qi1, K.qi2, K.qi3], stops: [0, .55, 1]);
    c.drawCircle(ctr, 13, Paint()..shader = grad.createShader(Rect.fromCircle(center: ctr, radius: 13)));
    c.drawCircle(ctr, 13, Paint()..color = ink..style = PaintingStyle.stroke..strokeWidth = cold ? 2 : 2.2);
    Paint pen(double w) => Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    c.drawPath(Path()..moveTo(16, 3.5)..lineTo(13, 11)..lineTo(18, 15)..lineTo(12, 21)..lineTo(16, 28.5), pen(2.2));
    c.drawPath(Path()..moveTo(18, 15)..lineTo(24, 13)..moveTo(12, 21)..lineTo(7, 23), pen(1.8));
    c.save();
    c.translate(11, 9);
    c.rotate(-30 * math.pi / 180);
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: 6, height: 3.6), Paint()..color = const Color(0xCCFFFFFF));
    c.restore();
    c.restore();
  }

  @override
  bool shouldRepaint(_OrbPainter o) => o.cold != cold;
}
