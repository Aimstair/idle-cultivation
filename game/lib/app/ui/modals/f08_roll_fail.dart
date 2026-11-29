// F08 Breakthrough · The Heavens refused: a 1:1 port of design/screens/F08_RollFail.dc.html, after a
// failed success roll: half the cost is lost, +1 Insight, the gate pill is kept (the chance pills were
// spent by the roll), no injury. Try again stays greyed until current Qi covers the gate cost again.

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

class F08RollFail extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F08RollFail(this.g, this.e, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sim = g.sim, s = g.state;
    final d = e.d;
    final lost = (d['lost'] as num?)?.toDouble() ?? 0, need = (d['need'] as num?)?.toDouble() ?? sim.qiCost;
    final spent = ((d['pillsSpent'] as List?) ?? const []).cast<String>();
    final gate = sim.nextRealm ?? realmAt(s.realm + 1);
    final pill = gate.gatePill;
    final next = sim.gateChance ?? (d['nextChance'] as num?)?.toDouble() ?? 0;
    final bonus = spent.isEmpty ? chancePillBonus['heart_calming_pill']! : chancePillBonus[spent.first]!;
    final withPill = math.min(btChanceCap, next + bonus);
    final ready = s.qi >= need - 1e-6;
    final w = waitParts(sim.secondsToQi(need));
    final wait = w == null ? t.mWaitNever : w.h == 0 ? t.mWaitMin('${w.m}') : t.mWaitHm('${w.h}', '${w.m}');
    final qiPill = 'qi_recovery_pill';
    final qiPillN = sim.count(qiPill);

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        const ModalDim(Color(0xB30E0A1E)),
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => CustomPaint(painter: _MoonClouds(Kf.wave(tm, 9)))))),
        closeAt(330, 14, () => closeModal(g, e), t.mClose), // board (334, 10), in from the rounded phone corner
        Positioned(left: 163, top: 40, child: Seal(t.rfSeal, size: 64, fontSize: 26)),
        Positioned(left: 0, right: 0, top: 118, child: Column(children: [
          St(t.rfTitle, size: 28, align: TextAlign.center),
          const SizedBox(height: 6),
          Text(t.rfSub, style: nunito(12.5, color: K.muted, height: 1.25)),
        ])),

        const Positioned(left: 18, top: 398, child: KitWindow(width: 354, height: 412, child: SizedBox())),
        Positioned(left: 40, top: 418, child: Lbl(t.rfHalfLost, color: K.qiText, drop: false)),
        Positioned(right: 40, top: 418, child: St.thin(t.rfLostQi(fmtNum(lost)), size: 11, color: K.hp1)),
        Positioned(left: 40, width: 310, top: 438, child: MarkerBar(need <= 0 ? 0 : s.qi / need, marker: 1, markerColor: K.goldEdge, markerRight: -1)),
        Positioned(left: 40, top: 460, child: St(t.rfQiCost(fmtNum(s.qi), fmtNum(need)), size: 12, color: K.qiText)),
        Positioned(right: 40, top: 460, child: St.thin(t.rfNeeds(fmtNum(need)), size: 11, color: K.goldEdge)),

        // Insight
        Positioned(left: 40, top: 486, child: DarkCell(width: 310, height: 54, children: [
          Positioned(left: 6, top: 5, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 2.6),
              child: const RadialGlow(width: 48, height: 48, colors: [Color(0xE6FFD45A), Color(0x00FFD45A)]))))),
          Positioned(left: 10, top: 9, child: KitImage(Art.ui('kit/rarity/stat_breakthrough'), width: 40, height: 40)),
          Positioned(left: 62, top: 10, child: St(t.rfInsight('${s.insight}'), size: 14.5, color: K.goldEdge)),
          Positioned(left: 62, top: 30, child: RichLine(t.rfInsightNext(pctPlus(insightBonus * s.insight)), style: nunito(11.5, color: K.muted, height: 1.25))),
        ])),

        // kept / used
        Positioned(left: 40, top: 548, child: DarkCell(width: 310, height: 62, children: [
          if (pill != null)
            Positioned(left: 10, top: 9, child: TopCountSlot(frame: gradeFrame(math.max(0, sim.gatePillGrade)), icon: itemIcon(pill), size: 46,
                count: t.ownedChip('${sim.count(pill)}'), countBottom: true)),
          if (spent.isNotEmpty)
            Positioned(left: 66, top: 9, child: Opacity(opacity: .5 / .55, child: TopCountSlot(frame: itemFrame(spent.first), icon: itemIcon(spent.first), size: 46, dim: true))),
          Positioned(left: spent.isEmpty ? 66 : 124, right: 8, top: 11, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: St(t.rfKept(pill == null ? '' : itemName(pill)), size: 13.5, color: const Color(0xFFB8FFE0)))),
          Positioned(left: spent.isEmpty ? 66 : 124, right: 8, top: 30, child: Text(spent.isEmpty ? t.rfKeptNote : t.rfKeptSpentNote,
              style: nunito(10.5, color: K.muted, height: 1.2))),
        ])),

        // next roll
        Positioned(left: 40, right: 40, top: 618, child: Row(children: [
          CustomPaint(size: const Size.square(24), painter: _MiniDial(next)),
          const SizedBox(width: 9),
          Expanded(child: RichLine(t.rfNextRoll(pct(next), pct(withPill)), style: nunito(12, height: 1.25))),
        ])),

        // actions
        Positioned(left: 40, top: 652, child: KitButton(
          width: 310,
          height: 56,
          semantics: t.neMeditateLabel(wait),
          onTap: () {
            g.modals.close(e);
            g.setActivity(Activity.meditate);
          },
          child: FitRow(alignment: Alignment.center, children: [
            Transform.translate(offset: const Offset(-4, 0), child: KitImage(Art.ui('hub/act_cultivate'), width: 36, height: 36)),
            const SizedBox(width: 2),
            St(t.neMeditateRefill, size: 17),
            const SizedBox(width: 8),
            btnChip(wait, const Color(0xFFB8FFE0)),
          ]),
        )),
        Positioned(left: 40, top: 716, child: Pressable(
          onTap: () => _tryAgain(),
          sink: ready ? 4 : 0,
          semantics: ready ? t.rfTryAgain : t.rfTryLabel(fmtNum(need)),
          child: TabletBox(tone: ready ? ShapeTone.red : ShapeTone.off, width: 214, height: 56, depth: btnDepth(56),
              padding: const EdgeInsets.symmetric(horizontal: 8), child: Center(child: FitRow(alignment: Alignment.center, children: [
            Opacity(opacity: ready ? 1 : .85, child: Text(t.breakthroughGlyph, style: brush(22, color: ready ? K.goldEdge : const Color(0xFFE9E2F0))
                .copyWith(shadows: [const Shadow(blurRadius: 2, color: K.rose), Shadow(offset: const Offset(0, 2), color: ready ? K.lacInk : K.rose)]))),
            const SizedBox(width: 6),
            St(t.rfTryAgain, size: 15, color: ready ? K.white : const Color(0xFFE9E2F0)),
            const SizedBox(width: 6),
            btnChip(t.rfQiChip(fmtNum(s.qi)), K.tanDim, size: 10),
          ]))),
        )),
        Positioned(left: 290, top: 714, child: HelperButton(
          size: 56,
          tagBottom: -10,
          semantics: t.neQiPillLabel(fmtNum(.5 * s.qiMax), '$qiPillN'),
          onTap: qiPillN > 0 ? () => g.act((sm) => sm.usePill(qiPill), sfx: 'ui_tap') : null,
          tag: TagPill(t.rfQiPillTag(pct(items[qiPill]?.qiPct ?? .5)), colors: TagPill.qi),
          child: TopCountSlot(frame: itemFrame(qiPill), icon: itemIcon(qiPill), size: 56, count: t.ownedChip('$qiPillN'), dim: qiPillN == 0),
        )),
      ]),
    );
  }

  void _tryAgain() {
    if (g.state.qi < ((e.d['need'] as num?)?.toDouble() ?? g.sim.qiCost) - 1e-6 || g.sim.qiStatus != BtStatus.ready) {
      g.audio.sfx('ui_error');
      return;
    }
    g.modals.close(e);
    g.modals.open('F03');
    g.act((_) {}, sfx: 'ui_tap');
  }
}

/// The calm moon and the clouds parting (F08): `cl` / `cr` slide 10 px apart over 9 s.
class _MoonClouds extends CustomPainter {
  final double k;
  _MoonClouds(this.k);
  @override
  void paint(Canvas c, Size s) {
    final moon = Rect.fromCircle(center: const Offset(310, 120), radius: 90);
    c.drawCircle(const Offset(310, 120), 90, Paint()..shader = const RadialGradient(colors: [Color(0xE6FFF6DD), Color(0x40FFE6A8), Color(0x00FFE6A8)],
        stops: [0, .5, 1]).createShader(moon));
    c.drawCircle(const Offset(310, 120), 24, Paint()..color = const Color(0xE6FFF6DD));
    final p = Paint()..color = const Color(0x38FFFFFF);
    c.save();
    c.translate(-10 * k, 0);
    c.drawPath(Path()
      ..moveTo(-20, 196)..quadraticBezierTo(10, 176, 50, 186)..quadraticBezierTo(70, 166, 110, 176)..quadraticBezierTo(140, 160, 170, 180)
      ..lineTo(170, 212)..lineTo(-20, 212)..close(), p);
    c.drawPath(Path()
      ..moveTo(-20, 430)..quadraticBezierTo(20, 390, 60, 410)..quadraticBezierTo(90, 380, 130, 405)..quadraticBezierTo(170, 380, 200, 410)
      ..lineTo(200, 470)..lineTo(-20, 470)..close(), p);
    c.restore();
    c.save();
    c.translate(10 * k, 0);
    c.drawPath(Path()
      ..moveTo(410, 206)..quadraticBezierTo(380, 186, 340, 196)..quadraticBezierTo(320, 176, 280, 190)..quadraticBezierTo(250, 176, 230, 196)
      ..lineTo(230, 222)..lineTo(410, 222)..close(), p);
    c.drawPath(Path()
      ..moveTo(410, 420)..quadraticBezierTo(370, 380, 330, 400)..quadraticBezierTo(300, 370, 260, 398)..quadraticBezierTo(230, 376, 200, 404)
      ..lineTo(200, 460)..lineTo(410, 460)..close(), p);
    c.restore();
  }

  @override
  bool shouldRepaint(_MoonClouds o) => o.k != k;
}

/// The 24 px dial icon of "Next roll": parchment disc, jade arc, four tick pairs.
class _MiniDial extends CustomPainter {
  final double p;
  _MiniDial(this.p);
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 24, s.height / 24);
    const ctr = Offset(12, 12);
    c.drawCircle(ctr, 10, Paint()..color = K.parch1);
    c.drawCircle(ctr, 10, Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 1.8);
    c.drawArc(Rect.fromCircle(center: ctr, radius: 10), -math.pi / 2, 2 * math.pi * p.clamp(0.0, 1.0), false,
        Paint()..color = K.jade2..style = PaintingStyle.stroke..strokeWidth = 3);
    final pen = Paint()..color = K.ink..strokeWidth = 1.4..strokeCap = StrokeCap.round;
    c.drawLine(const Offset(10, 4), const Offset(14, 4), pen);
    c.drawLine(const Offset(10, 6), const Offset(14, 6), pen);
    c.drawLine(const Offset(4, 10), const Offset(4, 14), pen);
    c.drawLine(const Offset(20, 10), const Offset(20, 14), pen);
    c.restore();
  }

  @override
  bool shouldRepaint(_MiniDial o) => o.p != p;
}
