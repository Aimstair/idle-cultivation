// F03 Realm Breakthrough: a 1:1 port of design/screens/F03_Breakthrough.dc.html. The hanging scroll
// over the dimmed Hub: Step 1 the gate pill (no Qi check: the run on F09 finds out), Step 2 Heaven's
// roll (bagua dial + breakdown, the ad +10%), what happens on a fail / a success, the Attempt plaque,
// and the helpers (ad, two chance-pill slots). Attempting starts the breakthrough run (F09).

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/rewarded_ad.dart';
import 'breakthrough_flow.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../vm/modal_vm.dart';
import 'modal_common.dart';
import 'modal_queue.dart';

class F03Breakthrough extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F03Breakthrough(this.g, this.e, {super.key});

  bool get _ad => e.d['ad'] == true;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sim = g.sim, s = g.state;
    final target = sim.gateRealm ?? realmAt(s.realm + 1);
    final sealed = sim.qiStatus == BtStatus.nextMilestone;
    final pill = target.gatePill;
    final grade = sealed ? -1 : sim.gatePillGrade;
    final pillOwned = pill != null && sim.count(pill) > 0;
    final roll = sealed ? null : sim.gateChanceWith();
    final rollAd = sealed ? null : sim.gateChanceWith(ad: true);
    final parts = sealed ? const <ChancePart>[] : sim.gateChanceBreakdown();
    // the sealed gate past the v1.0 ceiling (VB 9 -> Mahayana) names no pill and no tribulation
    final trib = sealed || target.tribulation == null ? null : tribulations[target.tribulation];
    final tribLabel = trib == null ? null : '${trib.numeral} · ${trib.name}';
    // NS -> SF: Soul Lotus x3 beside the gate pill (checked and spent with it)
    final gateItems = sealed ? const <String, int>{} : sim.gateItems;
    final itemsH = 30.0 * gateItems.length;
    final hpMax = sim.hpMaxEff;
    final from = realmLevel(s.realm, s.level);
    // without a roll (tutorial gates) there is no fail line, no helpers and no chance footer: the action
    // follows the consequences and the scroll unrolls only that far
    final step2Top = pill == null ? 156.0 : 232.0 + itemsH;
    final top2 = step2Top + 168;
    final plaqueTop = roll != null ? top2 + 152 : top2 + 52 + (tribLabel != null ? 48 : 0);
    final paper = roll != null ? plaqueTop + 112 : plaqueTop + 26;

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        const ModalDim(Color(0xB8100608)),
        ...hangingScroll(paper: paper),
        closeAt(322, 76, () => closeModal(g, e), t.mClose),

        // header
        // the gate charging behind the realm seal (kit/ambient.dart); still when the gate is sealed
        if (!sealed) const Positioned(left: 20, top: 62, child: SealCharge(size: 104)),
        Positioned(left: 42, top: 84, child: PaperSeal(target.hanzi, size: 60)),
        Positioned(left: 114, top: 82, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Lbl(t.btRealmBreakthrough, color: K.ink2, drop: false),
          const SizedBox(height: 2),
          SizedBox(width: 200, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: Text(target.name, maxLines: 1, style: baloo(27, color: K.ink, height: 1.05)))),
          const SizedBox(height: 3),
          SizedBox(width: 200, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: Text(t.btFromTo(from, '${target.name} 1'), maxLines: 1, style: inkStyle(12, color: K.ink2, height: 1.05)))),
        ])),

        // STEP 1 · the gate pill (no Qi check: the cost is never shown, F09)
        if (pill != null)
          Positioned(left: 40, top: 156, child: ParchBox(width: 310, height: 66 + itemsH, children: [
            Positioned(left: 12, top: 8, child: Lbl(t.btStep1Vessel, color: K.ink2, drop: false)),
            Positioned(left: 12, right: 12, top: 28, child: Row(children: [
              CheckDot(pillOwned),
              const SizedBox(width: 8),
              SizedBox(width: 26, height: 26, child: Stack(children: [
                Positioned.fill(child: KitImage(pillOwned ? gradeFrame(math.max(0, grade)) : Art.ui('kit/rarity/slot_empty'))),
                Positioned(left: 26 * .17, top: 26 * .17, width: 26 * .66, height: 26 * .66, child: KitImage(itemIcon(pill))),
              ])),
              const SizedBox(width: 8),
              Expanded(child: RichLine(t.btGatePill(itemName(pill), pillOwned ? t.btGrade(pillGradeNames[math.max(0, grade)]) : t.btPillMissing),
                  style: inkStyle(12.5, height: 1.15), strong: K.ink, colors: RichLine.inkColors, maxLines: 2)),
              const SizedBox(width: 8), // the pill's name no longer runs into "owned" (es)
              Text(t.btOwned('${sim.count(pill)}'), style: baloo(13, color: pillOwned ? K.jade3 : K.sealPaper, height: 1.25)),
            ])),
            for (final (i, m) in gateItems.entries.indexed)
              Positioned(left: 12, right: 12, top: 58.0 + 30 * i, child: _gateItem(t, m.key, m.value)),
          ])),

        // STEP 2 · Heaven's roll
        Positioned(left: 40, top: step2Top, child: ParchBox(width: 310, height: 158, children: [
          Positioned(left: 12, top: 8, child: Lbl(t.btStep2Roll, color: K.ink2, drop: false)),
          Positioned(left: 8, top: 22, child: BaguaDial(value: sealed ? 0 : roll == null ? 1 : (_ad ? rollAd! : roll),
              label: sealed ? t.btSealed : t.btSuccess, glyph: sealed ? '封' : null)),
          Positioned(left: 138, right: 12, top: 28, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (sealed)
              Text(sim.qiBlockedReason ?? '', style: inkStyle(12))
            else if (roll == null)
              Text(t.btNoRoll, style: inkStyle(12))
            else ...[
              for (final p in parts) Padding(padding: const EdgeInsets.only(bottom: 3), child: _kv(_partLabel(t, p), p.kind == 'base' ? pct(p.value) : pctPlus(p.value),
                  p.kind == 'base' ? K.ink : K.jade3)),
              Container(
                padding: const EdgeInsets.only(top: 3),
                margin: const EdgeInsets.only(top: 1),
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFC9A86A), width: 1.5))),
                child: _kv(_ad ? t.btAdWatched : t.btWatchAd, '${pctPlus(adBtBonus)} → ${pct(rollAd!)}', K.gold4, muted: true),
              ),
            ],
          ])),
        ])),

        // consequences
        if (sealed)
          Positioned(left: 44, right: 44, top: top2, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            KitImage(Art.ui('kit/map/lock_badge'), width: 22, height: 22),
            const SizedBox(width: 8),
            Expanded(child: RichLine(t.btSealedLine(target.name, from), style: inkStyle(12), strong: K.ink,
                colors: RichLine.inkColors)),
          ]))
        else
        Positioned(left: 44, right: 44, top: top2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (roll != null)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              KitImage(Art.ui('kit/rarity/stat_breakthrough'), width: 22, height: 22),
              const SizedBox(width: 8),
              Expanded(child: RichLine(t.btIfFails, style: inkStyle(12), strong: K.ink, colors: RichLine.inkColors)),
            ]),
          if (roll != null) const SizedBox(height: 7),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.rose, width: 1.5),
                  gradient: const RadialGradient(center: Alignment(-.3, -.4), radius: .8, colors: [Color(0xFFFFF2A0), K.goldDeep, K.gold4], stops: [0, .6, 1])),
              child: KitImage(Art.ui('kit/vfx/fx_lightning'), width: 16, height: 16),
            ),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              RichLine(
                  trib == null || tribLabel == null
                      ? t.btIfSucceedsRealm('${target.name} 1')
                      : trib.mirror
                          ? t.btIfSucceedsMirror(tribLabel, pct(trib.mirrorShare))
                          : t.btIfSucceedsTrib(tribLabel, trib.lastStrikeMult > 1
                              ? t.btLastStrike('${trib.strikes}', '×${trib.lastStrikeMult.toStringAsFixed(0)}')
                              : trib.paralysisFrom > 0
                                  ? t.btParalysisFrom('${trib.paralysisFrom}', pct(1 - trib.paralysisHeal))
                                  : ''),
                  style: inkStyle(12),
                  strong: K.ink,
                  colors: RichLine.inkColors),
              if (tribLabel != null) ...[
                const SizedBox(height: 4),
                Row(children: [
                  Expanded(child: KitBar(hpMax <= 0 ? 0 : s.hp / hpMax, tone: BarTone.hp, height: 9)),
                  const SizedBox(width: 6),
                  Text(t.btHpLine(fmtNum(s.hp), fmtNum(hpMax), pct(hpMax <= 0 ? 0 : s.hp / hpMax)), style: baloo(11.5, color: K.hp3, height: 1.25)),
                ]),
                Text(t.btMayPostpone, style: inkStyle(11, color: K.ink2)),
              ],
            ])),
          ]),
        ])),

        // the action
        Positioned(left: 44, top: plaqueTop, child: ActionPlaque(
          width: 302,
          height: 62,
          glyph: t.breakthroughGlyph,
          off: sealed || (pill != null && !pillOwned),
          label: St(t.btAttempt, size: 19, color: sealed ? const Color(0xFFE9E2F0) : K.white),
          semantics: t.btAttempt,
          onTap: () => _attempt(),
        )),

        // helpers: ad +10%, two chance-pill slots
        if (roll != null)
          Positioned(left: 44, right: 44, top: plaqueTop + 76, height: 70, child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HelperButton(
                  semantics: t.btAdLabel,
                  onTap: _ad ? null : () => _watchAd(),
                  tag: TagPill(_ad ? t.btAdDone : pctPlus(adBtBonus), colors: TagPill.jade),
                  child: Opacity(opacity: _ad ? .6 : 1, child: GradMedallion(size: 52, colors: GradMedallion.gold,
                      child: CustomPaint(size: const Size.square(24), painter: MGlyphPainter(MGlyph.play)))),
                ),
                const SizedBox(width: 34),
                _chanceSlot(t, 0),
                const SizedBox(width: 34),
                _chanceSlot(t, 1),
              ])),
        if (roll != null)
          // inside the paper with 8 px each side (it ran edge to edge)
          Positioned(left: 36, right: 36, top: plaqueTop + 152, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
              child: Text(t.btChanceFooter.toUpperCase(), style: lbl(color: K.ink2, size: 9.5))))),
      ]),
    );
  }

  /// A raw item the gate needs beside its pill (NS -> SF: Soul Lotus x3): owned / needed, its source.
  Widget _gateItem(L10n t, String id, int need) {
    final have = g.sim.count(id);
    final ok = have >= need;
    return Row(children: [
      CheckDot(ok),
      const SizedBox(width: 8),
      SizedBox(width: 26, height: 26, child: Stack(children: [
        Positioned.fill(child: KitImage(ok ? itemFrame(id) : Art.ui('kit/rarity/slot_empty'))),
        Positioned(left: 26 * .17, top: 26 * .17, width: 26 * .66, height: 26 * .66, child: KitImage(itemIcon(id))),
      ])),
      const SizedBox(width: 8),
      Expanded(child: RichLine(t.btGateItem(itemName(id), '$need', materialSource(t, id)), style: inkStyle(12, height: 1.15), strong: K.ink,
          colors: RichLine.inkColors, maxLines: 1)),
      const SizedBox(width: 8),
      Text('$have / $need', style: baloo(13, color: ok ? K.jade3 : K.sealPaper, height: 1.25)),
    ]);
  }

  Widget _kv(String k, String v, Color vc, {bool muted = false}) => Row(children: [
        Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text(k, maxLines: 1, style: inkStyle(12, color: muted ? K.ink2 : K.ink)))),
        const SizedBox(width: 8),
        Text(v, style: inkStyle(12, color: vc, weight: FontWeight.w800)),
      ]);

  String _partLabel(L10n t, ChancePart p) => switch (p.kind) {
        'base' => t.btBaseChance,
        'insight' => t.btInsightN('${g.state.insight}'),
        'body' => t.btBodyPart(bodyStages[g.sim.completedBodyStages - 1].name),
        'affix' => t.btAffix,
        'ad' => t.btWatchAd,
        _ => p.label, // gate pill "Golden Core Pill · High", chance pill names (item data)
      };

  Widget _chanceSlot(L10n t, int slot) {
    final sim = g.sim;
    final id = sim.s.chancePills.length > slot ? sim.s.chancePills[slot] : null;
    final inUse = sim.chancePillsInUse;
    final used = id != null && inUse.contains(id) && (slot == 0 || inUse.length > 1 || sim.s.chancePills[0] != id);
    final options = chanceOptions(sim, slot);
    if (used) {
      return HelperButton(
        semantics: t.btPillInUseLabel(itemName(id), pctPlus(chancePillBonus[id]!), '${sim.count(id)}'),
        onTap: () => _cycle(slot),
        tagBottom: -11,
        tag: TagPill(t.btInUse, colors: TagPill.jade),
        child: TopCountSlot(frame: itemFrame(id), icon: itemIcon(id), count: t.ownedChip('${sim.count(id)}')),
      );
    }
    // an owned pill the other slot does not already hold: offer it; otherwise suggest the best one (board F03)
    final other0 = sim.s.chancePills.length > 1 - slot ? sim.s.chancePills[1 - slot] : null;
    if (options.any((o) => o != null && o != other0)) {
      return HelperButton(
        semantics: t.btPillAddLabel,
        onTap: () => _cycle(slot),
        tagBottom: -11,
        tag: TagPill(t.btAddPill, colors: TagPill.rose, color: K.tanDim),
        child: TopCountSlot(frame: Art.ui('kit/rarity/slot_empty'), icon: itemIcon(options.firstWhere((o) => o != null && o != other0)!), dim: true),
      );
    }
    final other = sim.s.chancePills.length > 1 - slot ? sim.s.chancePills[1 - slot] : null;
    final suggest = bestChancePill({?other, if (slot == 1 && other == null) bestChancePill(const {})});
    return HelperButton(
      semantics: t.btPillLockedLabel(itemName(suggest), pctPlus(chancePillBonus[suggest]!), '${alchemyLevel[suggest] ?? 1}'),
      onTap: options.length > 1 ? () => _cycle(slot) : () => g.audio.sfx('ui_error'),
      tagBottom: -11,
      tag: TagPill(t.mAlchemyN('${alchemyLevel[suggest] ?? 1}'), colors: TagPill.rose, color: K.tanDim),
      child: TopCountSlot(frame: Art.ui('kit/rarity/slot_empty'), icon: itemIcon(suggest), dim: true),
    );
  }

  void _cycle(int slot) {
    final sim = g.sim;
    final opts = chanceOptions(sim, slot);
    final cur = sim.s.chancePills.length > slot ? sim.s.chancePills[slot] : null;
    final i = opts.indexOf(cur);
    g.act((sm) => sm.setChancePill(slot, opts[(i + 1) % opts.length]), sfx: 'ui_tap');
  }

  Future<void> _watchAd() async {
    if (await showRewardedAd('breakthrough_chance')) {
      e.d['ad'] = true;
      g.act((_) {}, sfx: 'ui_tap');
    }
  }

  void _attempt() {
    final sim = g.sim;
    final st = sim.qiStatus;
    if (st == BtStatus.nextMilestone || st == BtStatus.needPill) {
      g.audio.sfx('ui_error');
      return;
    }
    if (st == BtStatus.tribulation) {
      g.modals.close(e);
      g.modals.open('F21');
      g.act((_) {}, sfx: 'ui_tap');
      return;
    }
    g.modals.close(e);
    startBreakthroughRun(g, body: false, ad: _ad); // F09: the drain, then Heaven's roll
  }
}

/// The bagua dial of Step 2: 122 px, eight trigrams on the rim, the success arc in jade.
class BaguaDial extends StatelessWidget {
  final double value;
  final String label;
  /// A brush glyph in place of the percentage (the sealed gate: 封).
  final String? glyph;
  const BaguaDial({super.key, required this.value, required this.label, this.glyph});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 122,
        height: 122,
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _DialPainter(value))),
          Positioned.fill(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const SizedBox(height: 2),
            glyph != null ? Text(glyph!, style: brush(30, color: K.sealPaper, height: 1.1)) : SizedBox(width: 68, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text(pct(value), style: baloo(30, color: K.jade3))))),
            const SizedBox(height: 1),
            // the inner disc is ~66 px across at the label's height
            SizedBox(width: 62, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
                child: Text(label.toUpperCase(), maxLines: 1, style: lbl(color: K.ink2, size: 9))))),
          ])),
        ]),
      );
}

class _DialPainter extends CustomPainter {
  final double p;
  _DialPainter(this.p);
  static const _trigrams = [
    [1, 1, 1], [0, 1, 1], [1, 0, 1], [0, 0, 1], [0, 0, 0], [1, 0, 0], [0, 1, 0], [1, 1, 0],
  ];
  @override
  void paint(Canvas c, Size s) {
    const ctr = Offset(61, 61);
    c.drawCircle(ctr, 58, Paint()..shader = const RadialGradient(center: Alignment(0, -.2), radius: .6 * 1.414 / 1.18,
        colors: [Color(0xFFFFFDF4), Color(0xFFEBD9AE)]).createShader(Rect.fromCircle(center: ctr, radius: 58)));
    c.drawCircle(ctr, 58, Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 2);
    c.drawCircle(ctr, 49, Paint()..color = const Color(0xFFC9A86A)..style = PaintingStyle.stroke..strokeWidth = 1);
    final pen = Paint()..color = K.ink..strokeWidth = 2.2..strokeCap = StrokeCap.round;
    for (var k = 0; k < 8; k++) {
      c.save();
      c.translate(61, 61);
      c.rotate(k * math.pi / 4);
      c.translate(-61, -61);
      for (var l = 0; l < 3; l++) {
        final y = 6.0 + 4 * l;
        if (_trigrams[k][l] == 1) {
          c.drawLine(Offset(55, y), Offset(67, y), pen);
        } else {
          c.drawLine(Offset(55, y), Offset(59, y), pen);
          c.drawLine(Offset(63, y), Offset(67, y), pen);
        }
      }
      c.restore();
    }
    final ring = Rect.fromCircle(center: ctr, radius: 42);
    c.drawCircle(ctr, 42, Paint()..color = const Color(0x1F1A0804)..style = PaintingStyle.stroke..strokeWidth = 11);
    final sweep = 2 * math.pi * p.clamp(0.0, 1.0);
    if (sweep > 0) {
      c.drawArc(ring, -math.pi / 2, sweep, false, Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 12..strokeCap = StrokeCap.round);
      c.drawArc(ring, -math.pi / 2, sweep, false, Paint()
        ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jadeBar1, K.jade2, K.jade3], stops: [0, .55, 1])
            .createShader(ring)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round);
    }
    c.drawCircle(ctr, 33, Paint()..color = const Color(0xFFFFFDF4));
    c.drawCircle(ctr, 33, Paint()..color = const Color(0xFFC9A86A)..style = PaintingStyle.stroke..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_DialPainter o) => o.p != p;
}
