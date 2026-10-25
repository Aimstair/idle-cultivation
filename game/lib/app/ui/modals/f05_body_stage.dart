// F05 Body stage breakthrough: a 1:1 port of design/screens/F05_BodyStage.dc.html. The hanging scroll
// over the dimmed Train screen: Step 1 the HP check, Step 2 the materials (owned / needed, source,
// Go! to the boss), Step 3 what changes, the no-roll rule, the Temper plaque (greyed with its reasons
// until every red item is fixed) and the helpers (Healing Pill, Train, the boss's map).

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

class F05BodyStage extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F05BodyStage(this.g, this.e, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sim = g.sim, s = g.state;
    final sealed = sim.bodyStatus == BtStatus.nextMilestone;
    final cur = bodyStageAt(s.bodyStage), next = bodyStageAt(s.bodyStage + 1);
    final cost = sim.bodyCost;
    final covers = s.hp >= cost - 1e-6;
    final mats = sealed ? const <String, int>{} : sim.bodyGateMaterials;
    final missing = sim.bodyGateMissing;
    final hpMax = sim.hpMaxEff;
    final hpAfter = s.hpMax <= 0 ? hpMax : hpMax * math.max(s.hpMax, hpStartMax(math.min(s.bodyStage + 1, bodyStages.length - 1))) / s.hpMax;
    final ready = !sealed && covers && missing.isEmpty;
    final reasons = <String>[
      if (!covers) t.bsHpPct(pct(cost <= 0 ? 1 : s.hp / cost)),
      for (final m in missing.keys) '${_short(t, m)} ${sim.count(m)}/${mats[m]}',
    ];
    // the first missing boss material: its map for the third helper
    MapDef? bossMapFor;
    for (final m in missing.keys) {
      bossMapFor ??= bossMap(m);
    }
    final healN = sim.count(healingPill);
    final trainWait = waitParts(sim.secondsToHp(cost));

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        const ModalDim(Color(0xBD100608)),
        // three violet motes rising behind the scroll
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) {
          const mx = <double>[60, 330, 40], my = <double>[700, 720, 500], dl = <double>[0, 1.6, 3.1];
          return Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 3; i++)
              Builder(builder: (_) {
                final r = Kf.rise(tm, 4.8, dl[i]);
                return Positioned(left: mx[i], top: my[i] + r.dy, child: Opacity(opacity: r.opacity.clamp(0.0, 1.0), child: Transform.scale(scale: r.scale,
                    child: Container(width: 5, height: 5, decoration: const BoxDecoration(shape: BoxShape.circle, color: K.vio1,
                        boxShadow: [BoxShadow(color: Color(0xF28C7BD9), blurRadius: 8, spreadRadius: 2)])))));
              }),
          ]);
        }))),
        ...hangingScroll(),
        closeAt(322, 76, () => closeModal(g, e), t.mClose),

        // the stage gate charging behind its seal, in the Train violet (kit/ambient.dart)
        if (!sealed) const Positioned(left: 20, top: 62, child: SealCharge(size: 104, glow: Color(0xFFC9BEFF), ring: Color(0xFF6E5AC0))),
        Positioned(left: 42, top: 84, child: PaperSeal(sealed ? bodyHanzi(s.bodyStage + 1) : next.hanzi.isEmpty ? bodyHanzi(s.bodyStage + 1) : next.hanzi, size: 60)),
        Positioned(left: 114, top: 82, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Lbl(t.bsTitle, color: K.ink2, drop: false),
          const SizedBox(height: 2),
          Text(next.name, style: baloo(27, color: K.ink, height: 1.05)),
          const SizedBox(height: 3),
          Text(t.btFromTo('${cur.name} 9', '${next.name} 1'), style: inkStyle(12, color: K.ink2, height: 1.05)),
        ])),

        // STEP 1 · HP check
        Positioned(left: 40, top: 156, child: ParchBox(width: 310, height: 82, children: [
          Positioned(left: 12, top: 8, child: Lbl(t.bsStep1(fmtNum(cost)), color: K.ink2, drop: false)),
          Positioned(left: 12, right: 12, top: 28, child: Row(children: [
            CheckDot(covers, glyph: 10),
            const SizedBox(width: 8),
            Expanded(child: RichLine(covers ? t.bsHpCovers(fmtNum(cost)) : t.bsHpShort(fmtNum(cost)), style: inkStyle(12.5),
                strong: covers ? K.ink : K.sealPaper, colors: RichLine.inkColors)),
            Text(t.bsHave(fmtNum(s.hp)), style: baloo(13, color: covers ? K.jade3 : K.sealPaper, height: 1.25)),
          ])),
          Positioned(left: 40, right: 12, top: 54, child: KitBar(cost <= 0 ? 1 : s.hp / cost, tone: BarTone.hp, height: 10)),
        ])),

        // STEP 2 · materials
        Positioned(left: 40, top: 246, child: ParchBox(width: 310, height: 154, children: [
          Positioned(left: 12, top: 8, child: Lbl(t.bsStep2, color: K.ink2, drop: false)),
          if (sealed) Positioned(left: 12, right: 12, top: 30, child: Text(sim.bodyBlockedReason ?? '', style: inkStyle(12))),
          for (final (i, m) in mats.entries.indexed)
            Positioned(left: 10, right: 10, top: 28.0 + 42 * i, height: 36, child: _material(t, m.key, m.value)),
        ])),

        // STEP 3 · what changes
        Positioned(left: 40, top: 408, child: ParchBox(width: 310, height: 94, children: [
          Positioned(left: 12, top: 8, child: Lbl(t.bsStep3, color: K.ink2, drop: false)),
          Positioned(left: 10, right: 10, top: 27, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _pchip('kit/rarity/stat_def', t.bsDefMult(cur.defMult.toStringAsFixed(1))),
            const SizedBox(width: 6),
            _pchip('kit/rarity/stat_hp', null, rich: (t.bsMaxHp, fmtNum(hpAfter))),
            if (next.temperBonus > 0) ...[const SizedBox(width: 6), _pchip('kit/rarity/stat_tempering', pctPlus(next.temperBonus))],
          ])),
          Positioned(left: 12, right: 12, top: 61, child: Text(
              next.id == 'silver' ? '${t.bsVisualSilver} ${t.bsLeftStays}' : t.bsLeftStays, style: inkStyle(11, color: K.ink2, height: 1.2))),
        ])),

        // the rule
        Positioned(left: 44, right: 44, top: 512, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          KitImage(Art.ui('kit/status/st_injury'), width: 22, height: 22),
          const SizedBox(width: 8),
          Expanded(child: RichLine(t.bsNoRoll(injuryEffect(InjuryType.internalInjury, 1).rate, injuryEffect(InjuryType.internalInjury, 1).stat,
              '${(injuryStackSeconds / 60).round()}'), style: inkStyle(12), strong: K.ink, colors: RichLine.inkColors)),
        ])),

        // the action
        Positioned(left: 44, top: 584, child: ActionPlaque(
          width: 302,
          height: 62,
          glyph: t.temperGlyph,
          off: !ready,
          label: St(t.bsTemper, size: 19, color: ready ? K.white : const Color(0xFFE9E2F0)),
          extra: reasons.isEmpty ? null : Padding(padding: const EdgeInsets.only(left: 10), child: btnChip(reasons.join(' · '), K.hpText, size: 10.5)),
          semantics: ready ? t.bsTemper : t.bsTemperNotReady(reasons.join(', ')),
          onTap: () => _temper(),
        )),

        // helpers
        Positioned(left: 44, right: 44, top: 666, height: 70, child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HelperButton(
                semantics: t.bsHealLabel('$healN'),
                onTap: healN > 0 && s.hp < hpMax ? () => g.act((sm) => sm.usePill(healingPill), sfx: 'ui_tap') : null,
                tagBottom: -11,
                tag: TagPill(t.bsHealTag(pct(healingPillRestore)), colors: TagPill.hp),
                child: TopCountSlot(frame: Art.ui('kit/rarity/rarity_mortal'), icon: itemIcon(healingPill), count: t.ownedChip('$healN'), dim: healN == 0),
              ),
              const SizedBox(width: 30),
              HelperButton(
                semantics: t.bsTrainLabel(_wait(t, trainWait)),
                onTap: () {
                  g.modals.closeBoards({'F05'});
                  g.setActivity(Activity.train);
                },
                tagBottom: -11,
                tag: TagPill(t.bsTrainTag(_wait(t, trainWait)), colors: TagPill.violet2),
                child: GradMedallion(size: 52, colors: GradMedallion.violet, stops: const [0, .55, 1],
                    child: KitImage(Art.ui('hub/act_train'), width: 40, height: 40)),
              ),
              if (bossMapFor != null) ...[
                const SizedBox(width: 30),
                HelperButton(
                  semantics: t.bsGoBossLabel(bossMapFor.name, monsters[bossMapFor.boss]?.name ?? ''),
                  onTap: () => _go(bossMapFor!),
                  tagBottom: -11,
                  tag: TagPill(bossMapFor.name, colors: TagPill.jade),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(left: -2, top: -3, child: KitImage(Art.ui('kit/map/node_boss'), width: 56, height: 56, dropShadow: const Offset(0, 2))),
                  ]),
                ),
              ],
            ])),
        Positioned(left: 0, right: 0, top: 750, child: Center(child: Text((ready ? t.bsAllReady : t.bsFixFooter(reasons.length)).toUpperCase(),
            style: lbl(color: K.ink2, size: 9.5)))),
      ]),
    );
  }

  /// The short name on the Temper chip ("Blood 2/3"): bloods and the body pill by kind, others by name.
  String _short(L10n t, String id) => bloodTiers.containsKey(id) || id.endsWith('_blood')
      ? t.bsBlood
      : items[id]?.kind == ItemKind.pill
          ? t.bsPill
          : itemName(id).split(' ').last;

  String _wait(L10n t, ({int h, int m})? w) => w == null ? t.mWaitNever : w.h == 0 ? t.mWaitMin('${w.m}') : t.mWaitHm('${w.h}', '${w.m}');

  Widget _pchip(String icon, String? text, {(String, String)? rich}) => Container(
        padding: const EdgeInsets.fromLTRB(5, 3, 7, 3),
        decoration: BoxDecoration(color: const Color(0xFFFFFDF4), borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFFC9A86A), width: 1.5)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          KitImage(Art.ui(icon), width: 20, height: 20),
          const SizedBox(width: 4),
          if (text != null) Text(text, style: baloo(11, color: K.ink, height: 1.2)),
          if (rich != null) Text.rich(TextSpan(style: baloo(11, color: K.ink, height: 1.2), children: [
            TextSpan(text: '${rich.$1} → '),
            TextSpan(text: rich.$2, style: const TextStyle(color: K.jade3)),
          ])),
        ]),
      );

  Widget _material(L10n t, String id, int need) {
    final sim = g.sim;
    final have = sim.count(id);
    final ok = have >= need;
    final boss = bossMap(id);
    final ore = miningLevel[id];
    final pillLvl = alchemyLevel[id];
    final source = ore != null
        ? t.bsSourceMining('$ore', materialMap(id)?.name ?? '')
        : boss != null
            ? t.bsSourceBoss(monsters[boss.boss]?.name ?? '', boss.name)
            : pillLvl != null
                ? (id == 'marrow_pill' ? t.bsSourceMarrow('$pillLvl') : t.mAlchemyN('$pillLvl'))
                : '';
    return Row(children: [
      SizedBox(width: 34, height: 34, child: Stack(children: [
        Positioned.fill(child: KitImage(itemFrame(id))),
        Positioned(left: 34 * .17, top: 34 * .17, width: 34 * .66, height: 34 * .66, child: KitImage(itemIcon(id))),
      ])),
      const SizedBox(width: 8),
      Expanded(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(itemName(id), maxLines: 1, style: inkStyle(12.5, weight: FontWeight.w800, height: 1.1)),
        Text(ok ? source : t.bsNeedMore('${need - have}', source), maxLines: 2,
            style: inkStyle(10.5, color: ok ? K.ink2 : K.sealPaper, height: 1.1)),
      ])),
      const SizedBox(width: 8),
      Text('$have / $need', style: baloo(13, color: ok ? K.jade3 : K.sealPaper, height: 1.25)),
      const SizedBox(width: 8),
      if (ok)
        const CheckDot(true)
      else if (boss != null)
        Pressable(
          onTap: () => _go(boss),
          semantics: t.bsGoLabel(boss.name),
          child: SizedBox(width: 44, height: 24, child: Stack(children: [
            Positioned.fill(child: KitImage(Art.ui('hub/btn_go'))),
            Positioned.fill(child: Padding(padding: const EdgeInsets.only(bottom: 2), child: Center(child: St(t.goalGo, size: 12)))),
          ])),
        )
      else
        const CheckDot(false, glyph: 10),
    ]);
  }

  void _go(MapDef m) {
    final ok = g.sim.travel(m.n - 1);
    if (!ok) {
      g.audio.sfx('ui_error');
      return;
    }
    g.modals.closeBoards({'F05'});
    g.setActivity(Activity.battle);
  }

  void _temper() {
    final sim = g.sim;
    final st = sim.bodyStatus;
    if (st == BtStatus.ready) {
      g.modals.close(e);
      g.act((sm) => sm.attemptBody());
      return;
    }
    // HP short but every material in the bag: warn first (F04, HP), the player may still try
    if (st == BtStatus.short && sim.bodyGateMissing.isEmpty) {
      g.modals.open('F04', d: {'track': 'hp', 'from': 'F05'});
      g.act((_) {}, sfx: 'ui_tap');
      return;
    }
    g.audio.sfx('ui_error');
  }
}
