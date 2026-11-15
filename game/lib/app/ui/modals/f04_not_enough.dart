// F04 Not enough Qi: a 1:1 port of design/screens/F04_NotEnough.dc.html, shown before a short
// attempt. The cost is revealed only here (no affordability hint anywhere else). The same window
// warns for a short body breakthrough ("Not enough HP", 14-UI-Tutorial §2.2 Temper Through).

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

class F04NotEnough extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F04NotEnough(this.g, this.e, {super.key});

  bool get qi => e.d['track'] != 'hp';

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sim = g.sim, s = g.state;
    final cost = qi ? sim.qiCost : sim.bodyCost;
    final have = qi ? s.qi : s.hp;
    final max = qi ? s.qiMax : sim.hpMaxEff;
    final dest = qi
        ? (s.level < 9 ? realmLevel(s.realm, s.level + 1) : '${(sim.gateRealm ?? realmAt(s.realm + 1)).name} 1')
        : (s.bodyLayer < 9 ? bodyLevel(t, s.bodyStage, s.bodyLayer + 1) : '${bodyStageAt(s.bodyStage + 1).name} 1');
    final inj = qi ? InjuryType.qiDeviation : InjuryType.internalInjury;
    final carry = sim.stacks(inj);
    final one = injuryEffect(inj, 1), both = injuryEffect(inj, carry + 1);
    final pill = qi ? 'qi_recovery_pill' : healingPill;
    final pillN = sim.count(pill);
    final pillGain = qi ? (items[pill]?.qiPct ?? .5) * max : healingPillRestore * max;
    final wait = qi ? sim.secondsToQi(cost) : sim.secondsToHp(cost);
    final scale = math.max(max, cost);
    final fillCol = qi ? K.qiText : K.hp1;
    final markerAt = cost / scale;

    // auto-close once the pool covers the cost (a pill or a refill made it)
    if (have >= cost - 1e-6) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (g.modals.entries.contains(e)) closeModal(g, e);
      });
    }

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        const ModalDim(Color(0xB8100608)),
        const Positioned(left: 18, top: 118, child: KitWindow(width: 354, height: 586, child: SizedBox())),
        Positioned(left: 60, top: 120, width: 270, height: 60, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(
            opacity: Kf.pulse(tm, 1.6), child: const BlurGlow(color: Color(0x8CFF5032), blur: 16))))),
        Positioned(left: 34, top: 128, child: FrameBox(Frame.banner, width: 322, height: 44, child: Center(child: Padding(
            padding: const EdgeInsets.only(left: 30), child: St(qi ? t.neTitleQi : t.neTitleHp, size: 20))))),
        Positioned(left: 34, top: 112, child: Seal(t.neSeal, size: 50, fontSize: 19)),
        closeAt(326, 104, () => _close(), t.mClose),

        Positioned(left: 40, right: 40, top: 186, child: Column(children: [
          St(t.neWillFail, size: 17, color: K.hp1, align: TextAlign.center),
          const SizedBox(height: 4),
          RichLine(qi ? t.neCostsQi(t.breakthrough, dest, fmtNum(cost), fmtNum(have)) : t.neCostsHp(t.temperThrough, dest, fmtNum(cost), fmtNum(have)),
              style: nunito(12, color: K.muted, height: 1.3), align: TextAlign.center),
        ])),

        // current vs required
        Positioned(left: 40, top: 246, child: DarkCell(width: 310, height: 74, children: [
          Positioned(left: 12, top: 8, child: Lbl(t.neCurrentVsRequired, color: fillCol, drop: false)),
          Positioned(right: 12, top: 8, child: St.thin(t.neMax(fmtNum(max)), size: 10.5, color: K.muted)),
          Positioned(left: 12, right: 12, top: 30, child: MarkerBar(have / scale, fill: qi ? KGrad.qiBar : KGrad.hpBar, marker: markerAt,
              restFrom: markerAt)),
          Positioned(left: 12, top: 52, child: St(t.neHave(fmtNum(have)), size: 12, color: fillCol)),
          Positioned(left: (markerAt * 307 - 44).clamp(96.0, 214.0), top: 52, child: St(t.neCost(fmtNum(cost)), size: 12, color: K.hp1)),
        ])),

        // what will be lost
        Positioned(left: 52, top: 332, child: Lbl(t.neWhatYouLose, color: K.hp1, drop: false)),
        Positioned(left: 40, top: 350, child: DarkCell(width: 310, height: 116, children: [
          Positioned(left: 12, right: 12, top: 8, child: Row(children: [
            KitImage(Art.ui(qi ? 'kit/rarity/stat_qi' : 'kit/rarity/stat_hp'), width: 30, height: 30),
            const SizedBox(width: 9),
            Expanded(child: RichLine(qi ? t.neDrainedQi(fmtNum(have)) : t.neDrainedHp(fmtNum(have)), style: nunito(12.5, height: 1.25))),
          ])),
          Positioned(left: 12, right: 12, top: 50, child: Row(children: [
            SizedBox(width: 30, height: 30, child: qi ? const CrackedOrb() : KitImage(Art.ui('kit/status/st_injury'), width: 30, height: 30)),
            const SizedBox(width: 9),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              RichLine(qi ? t.neStackQi(one.rate, one.stat, fmtClock(injuryStackSeconds)) : t.neStackHp(one.rate, one.stat, fmtClock(injuryStackSeconds)),
                  style: nunito(12.5, height: 1.25)),
              if (carry > 0) ...[
                const SizedBox(height: 3),
                RichLine(qi
                    ? t.neCarryQi('$carry', fmtClock(oldestStackLeft(s, inj)), '${carry + 1}', both.rate, both.stat)
                    : t.neCarryHp('$carry', fmtClock(oldestStackLeft(s, inj)), '${carry + 1}', both.rate, both.stat),
                    style: nunito(11, color: K.muted, height: 1.25)),
              ],
            ])),
          ])),
        ])),

        // fixes
        Positioned(left: 52, top: 476, child: Lbl(t.neRefillFirst, color: const Color(0xFFB8FFE0), drop: false)),
        Positioned(left: 40, top: 494, child: KitButton(
          width: 310,
          height: 56,
          semantics: qi ? t.neMeditateLabel(_wait(t, wait)) : t.neTrainLabel(_wait(t, wait)),
          onTap: () => _refill(),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Transform.translate(offset: const Offset(-4, 0), child: KitImage(Art.ui(qi ? 'hub/act_cultivate' : 'hub/act_train'), width: 36, height: 36)),
            const SizedBox(width: 2),
            St(qi ? t.neMeditateRefill : t.neTrainRefill, size: 17),
            const SizedBox(width: 8),
            btnChip(_wait(t, wait), const Color(0xFFB8FFE0)),
          ]),
        )),
        Positioned(left: 40, top: 558, child: KitButton(
          width: 310,
          height: 56,
          tone: BtnTone.dark,
          semantics: qi ? t.neQiPillLabel(fmtNum(pillGain), '$pillN') : t.neHealPillLabel(fmtNum(pillGain), '$pillN'),
          onTap: pillN > 0 ? () => _usePill(pill) : null,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Transform.translate(offset: const Offset(-6, 0), child: TopCountSlot(frame: itemFrame(pill), icon: itemIcon(pill), size: 36,
                count: t.ownedChip('$pillN'), countBottom: true, dim: pillN == 0)),
            St(qi ? t.neUseQiPill : t.neUseHealPill, size: 16, color: pillN > 0 ? K.white : K.muted),
            const SizedBox(width: 8),
            btnChip(qi ? t.nePlusQi(fmtNum(pillGain)) : t.nePlusHp(fmtNum(pillGain)), qi ? K.qiText : K.hp1),
          ]),
        )),
        Positioned(left: 40, right: 40, top: 626, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          ColorFiltered(colorFilter: saturate(.8), child: Pressable(
            onTap: () => _tryAnyway(),
            sink: 4,
            semantics: qi ? t.neTryLabelQi : t.neTryLabelHp,
            child: NineSlice(asset: Frame.btnRed.path, slice: Frame.btnRed.slice, border: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                width: 140, height: 44, child: onBtnFace(Center(child: St(t.neTryAnyway, size: 14)), 12)),
          )),
          const SizedBox(width: 10),
          SizedBox(width: 150, child: Text(qi ? t.neTryNoteQi : t.neTryNoteHp, style: nunito(11, color: K.muted, height: 1.2))),
        ])),
      ]),
    );
  }

  String _wait(L10n t, double seconds) {
    final w = waitParts(seconds);
    if (w == null) return t.mWaitNever;
    return w.h == 0 ? t.mWaitMin('${w.m}') : t.mWaitHm('${w.h}', '${w.m}');
  }

  void _close() => closeModal(g, e);

  /// Meditate / Train to refill: closes the whole breakthrough flow and starts the activity.
  void _refill() {
    g.modals.closeBoards({'F03', 'F04', 'F05'});
    g.setActivity(qi ? Activity.meditate : Activity.train);
  }

  void _usePill(String id) => g.act((sm) => sm.usePill(id), sfx: 'ui_tap');

  void _tryAnyway() {
    g.modals.closeBoards({'F03', 'F04', 'F05'});
    g.act((sm) => qi ? sm.attemptQi() : sm.attemptBody());
  }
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
