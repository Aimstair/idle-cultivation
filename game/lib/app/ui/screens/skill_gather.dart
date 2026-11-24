// Woodcutting and Fishing (v1.0): no board of their own; 14-UI-Tutorial "Skill detail (Mining F41; same
// layout for Woodcutting and Fishing)". So this is F41's layout with the skill's place, tool and nodes:
// the painted place, dimmed (Bamboo Grove Hermitage for the trees, Moonlit Lake Pavilion for the spots);
// header tool chip ("Iron Axe −8%"); skill level, XP and "+20 / chop"; the active node card (node art,
// worker, action time with the tool, yield per hour, rare drop, XP per hour, the action ring, the Main /
// Rare yield switch, the next tool); the node list (level, time, XP, rare drop, per hour; "Chopping now",
// "Queued ×200"; locked nodes show the level they need); the mastery track (25 · 50 · 75 · 99); Focus,
// the big round action (pause / start) and Queue.
//
// Tap a node to put the worker on it; long-press to queue it (×200). Queue lists the jobs.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart' show fmtCount;
import 'f41_mining.dart' show BigRingPainter, fmtPct1, fmtSecs;
import 'life_common.dart';
import 'play_common.dart';

/// What differs between the two gathering screens.
class _GatherLook {
  final String bg, seal;
  final Color dim;
  final List<Color> glow; // the active node's halo
  const _GatherLook(this.bg, this.seal, this.dim, this.glow);
}

const _looks = {
  'woodcutting': _GatherLook('grounds/ground01_bamboo_grove_hermitage', '伐木', Color(0x9A16120C), [Color(0x99B8F0A0), Color(0x00B8F0A0)]),
  'fishing': _GatherLook('grounds/ground03_moonlit_lake_pavilion', '垂钓', Color(0x94101622), [Color(0x99A8DCFF), Color(0x00A8DCFF)]),
};

class GatherScreen extends StatelessWidget {
  final GameController g;
  final String skill; // woodcutting | fishing
  const GatherScreen(this.g, {super.key, required this.skill});

  Sim get sim => g.sim;
  bool get _wood => skill == 'woodcutting';

  /// The worker the screen drives: the first one on this skill, else the first idle one, else worker 1.
  int get _slot {
    final m = sim.slotsOf(skill);
    if (m.isNotEmpty) return m.first;
    for (var i = 0; i < sim.workerSlots; i++) {
      if (i >= g.state.workers.length || g.state.workers[i].idle) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final look = _looks[skill]!;
          final slot = _slot;
          final views = sim.workerViews;
          final v = slot < views.length ? views[slot] : null;
          final job = v?.job?.skill == skill ? v!.job : null;
          final node = job != null ? gatherNode(job.id)! : sim.bestGatherNode(skill);
          final lvl = sim.skillLevel(skill);
          final into = sim.skillXpInto(skill), next = sim.skillXpToNext(skill);
          final tool = sim.toolDefOf(skill);
          final cut = (toolTimeStep * tool.tier * 100).round();
          final secs = job != null ? (v?.actionSeconds ?? 0) : sim.jobActionSeconds(Job(skill, node.id));
          final left = job != null ? (v?.actionLeft ?? secs) : secs;
          final prog = job == null || secs <= 0 ? 0.0 : 1 - left / secs;
          final nodes = gatherNodesOf(skill);
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            ...lifeBackdrop(look.bg, dim: look.dim),
            ...lifeHeader(context, g, seal: look.seal, title: _wood ? t.lfWoodcuttingTitle : t.lfFishingTitle, backLabel: t.lfBackWorkers,
                toWorkers: true),
            Positioned(right: 14, top: 20, child: pill([
              KitImage(Art.ui(toolIconOf(skill, tool.tier)), width: 20, height: 20),
              Text.rich(TextSpan(children: [
                TextSpan(text: tool.name),
                if (cut > 0) TextSpan(text: ' −$cut%', style: const TextStyle(color: K.jadeBar1)),
              ]), style: baloo(12, color: K.cream, height: 1.2)),
            ])),
            // skill level
            Positioned(left: 14, right: 14, top: 68, child: Row(children: [
              St(t.lfLv('$lvl'), size: 14, color: K.goldEdge),
              const SizedBox(width: 8),
              Expanded(child: thinBar(next <= 0 ? 1 : into / next, height: 11)),
              const SizedBox(width: 8),
              St.thin(t.lfXpOf(fmtCount(into), fmtCount(next)), size: 11, color: K.muted),
              const SizedBox(width: 8),
              mini(_wood ? t.lfXpPerChop(fmtNum(node.xp)) : t.lfXpPerCast(fmtNum(node.xp)), kind: MiniKind.gold),
            ])),
            Positioned(left: 10, right: 10, top: 90, height: 120, child: _activeCard(t, look, slot, node, job, left, prog)),
            for (final (i, n) in nodes.indexed)
              Positioned(left: 10, right: 10, top: 216 + 50.0 * i, height: 48, child: _nodeRow(t, slot, n, job)),
            // mastery track (7 nodes end at 566: the track sits where F41 has it)
            Positioned(left: 14, top: 622, child: St(t.lfMastery, size: 13)),
            Positioned(left: 80, top: 624, child: Text(t.lfPerksAt('25', '50', '75', '99'), style: nunito(10, color: K.muted, height: 1.2))),
            Positioned(left: 46, right: 46, top: 664, child: thinBar(lvl / 100, height: 8)),
            ..._mastery(t, lvl),
            // actions
            Positioned(left: 62, top: 738, child: ActButton(
              label: t.lfFocus,
              semantics: job?.rare == true ? t.lfFocusMainLabel : t.lfFocusRareLabel,
              onTap: job == null ? () => lifeToast(g, t.lfFocusNeedsJob) : () => g.act((sm) => sm.setGatherFocus(slot, !job.rare), sfx: 'ui_toggle'),
              child: Glyph(CraftGlyphs.star, size: 26, color: job?.rare == true ? K.jadeBar1 : K.goldEdge),
            )),
            Positioned(left: 138, top: 704, child: IgnorePointer(child: CustomPaint(size: const Size(114, 114), painter: BigRingPainter(prog)))),
            Positioned(left: 147, top: 713, child: ActButton(
              tone: ActTone.gold,
              label: job != null ? (_wood ? t.lfChopping : t.lfFishingNow) : (_wood ? t.lfChop : t.lfFish),
              labelGap: 12,
              semantics: job != null ? t.lfGatherOnLabel(node.name, '${slot + 1}') : t.lfGatherStartLabel(node.name),
              onTap: () => _toggle(slot, node, job),
              child: KitImage(Art.ui(toolIconOf(skill, tool.tier)), width: 60, height: 60, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
            )),
            Positioned(left: 276, top: 738, child: ActButton(
              label: t.lfQueue,
              semantics: t.lfQueueLabel('${v?.queue.length ?? 0}', '$workerQueueMax'),
              badge: (v?.queue.length ?? 0) > 0 ? KitBadge('${v!.queue.length}') : null,
              onTap: () => _showQueue(t, v),
              child: Glyph(CraftGlyphs.queue, size: 24),
            )),
            toastLane(g, top: 120),
          ]));
        },
      );

  void _toggle(int slot, GatherNode node, Job? job) {
    if (job != null) {
      g.act((sm) => sm.removeJob(slot, 0), sfx: 'ui_tap');
      return;
    }
    final why = sim.jobBlockReason(Job(skill, node.id));
    if (why != null) return lifeToast(g, why);
    g.act((sm) => sm.startGathering(slot, node.id), sfx: 'ui_confirm');
  }

  String _jobName(Job j) => switch (j.skill) {
        'woodcutting' || 'fishing' => gatherNode(j.id)?.name ?? j.id,
        'mining' => miningNode(j.id).name,
        'alchemy' => alchemyRecipes[j.id]?.name ?? j.id,
        'cooking' => cookRecipes[j.id]?.name ?? j.id,
        _ => itemName(j.id),
      };

  void _showQueue(L10n t, WorkerView? v) {
    if (v == null || v.queue.isEmpty) return lifeToast(g, t.lfQueueEmpty, sfx: 'ui_tap');
    final names = [for (final j in v.queue) j.target == null ? _jobName(j) : '${_jobName(j)} ×${j.target! - j.done}'];
    lifeToast(g, t.lfQueueList('${v.queue.length}', '$workerQueueMax', names.join(' → ')), sfx: 'ui_tap');
  }

  String _skillName(L10n t) => _wood ? t.lfWoodcuttingTitle : t.lfFishingTitle;

  Widget _activeCard(L10n t, _GatherLook look, int slot, GatherNode n, Job? job, double left, double prog) {
    final rareOn = job?.rare ?? false;
    final r = sim.jobRates(Job(skill, n.id, rare: rareOn));
    final rare = sim.gatherRareChance(n, rare: rareOn);
    final rareName = n.rareCount > 1 ? '${itemName(n.rareItem)} ×${n.rareCount}' : itemName(n.rareItem);
    final nt = sim.nextToolOf(skill);
    final tool = sim.toolDefOf(skill);
    return Semantics(
      label: job != null ? t.lfActiveNodeLabel(n.name, '${slot + 1}') : t.lfActiveNodeIdleLabel(n.name),
      child: KitCard(selected: true, padding: const EdgeInsets.symmetric(horizontal: 2), child: Column(mainAxisAlignment: MainAxisAlignment.center,
          children: [
        Row(children: [
          SizedBox(width: 60, height: 60, child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: -6, top: -6, right: -6, bottom: -6, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
                child: RadialGlow(width: 72, height: 72, colors: look.glow))))),
            GearSlot(size: 60, rarity: n.tier >= 3 ? SlotRarity.spirit : SlotRarity.mortal, icon: itemIcon(n.out)),
            if (job != null) Positioned(left: -4, top: -4, child: cornerFlag(t.lfWorkerN('${slot + 1}'), tone: CornerTone.gold)),
          ])),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(n.name, size: 15))),
              const SizedBox(width: 6),
              mini(_wood ? t.lfTreeLevel('${n.level}') : t.lfSpotLevel('${n.level}')),
            ]),
            const SizedBox(height: 1),
            RichLineLite(
                (_wood ? t.lfChopLine : t.lfCastLine)(fmtSecs(t, n.seconds), fmtSecs(t, sim.jobActionSeconds(Job(skill, n.id))), tool.name),
                style: nunito(9.5, color: K.muted, height: 1.25), maxLines: 1),
            const SizedBox(height: 1),
            St.thin(t.lfOrePerHour(fmtNum(r.perHour), itemName(n.out)), size: 12.5, color: K.jadeBar1),
            const SizedBox(height: 2),
            Row(children: [
              Flexible(child: mini(t.lfRareChance(rareName, fmtPct1(rare)), kind: MiniKind.cyan,
                  icon: KitImage(Art.ui(itemIcon(n.rareItem) ?? 'items/materials/pearl_spirit'), width: 12, height: 12))),
              const SizedBox(width: 4),
              mini(t.lfXpPerHour(fmtK(r.xpPerHour))),
            ]),
          ])),
          ProgressRing(size: 54, disc: 22, r: 20, w: 4.5, value: prog, color: K.gold2,
              child: St.thin(job == null ? '—' : fmtClock(t, left), size: 12, color: K.goldEdge)),
        ]),
        const SizedBox(height: 5),
        Row(children: [
          Pressable(
            sink: 0,
            semantics: t.lfRareSwitchLabelAny,
            onTap: job == null ? () => lifeToast(g, t.lfFocusNeedsJob) : () => g.act((sm) => sm.setGatherFocus(slot, !job.rare), sfx: 'ui_toggle'),
            child: Row(children: [
              toggleArt(rareOn),
              const SizedBox(width: 5),
              St.thin(rareOn ? t.lfRareYieldCap : t.lfMainYieldCap, size: 11),
            ]),
          ),
          const SizedBox(width: 6),
          Flexible(child: Text(
              (_wood ? t.lfFocusRuleWood : t.lfFocusRuleFish)('${rareFocusChanceMult.round()}', '${((1 - rareFocusYield) * 100).round()}'),
              maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(9.5, color: K.dim, height: 1.2))),
          const SizedBox(width: 6),
          if (nt != null) mini(t.lfNextTool('${nt.forging}'), icon: KitImage(Art.ui(toolIconOf(skill, nt.tier)), width: 12, height: 12)),
        ]),
      ])),
    );
  }

  Widget _nodeRow(L10n t, int slot, GatherNode n, Job? job) {
    final open = sim.gatherNodeState(n) == 'open';
    final now = job?.id == n.id;
    final w = slot < g.state.workers.length ? g.state.workers[slot] : null;
    final queued = w?.queue.skip(1).where((j) => j.skill == skill && j.id == n.id).firstOrNull;
    final rareName = n.rareCount > 1 ? '${n.rareCount} ${itemName(n.rareItem)}' : itemName(n.rareItem);
    final outName = itemName(n.out);
    final meta = open
        ? t.lfNodeMetaOpen('${n.level}', fmtSecs(t, n.seconds), fmtNum(n.xp), rareName, fmtPct1(n.rareChance))
        : t.lfNodeMetaLocked(outName, fmtSecs(t, n.seconds), fmtNum(n.xp));
    final perHour = sim.jobRates(Job(skill, n.id)).perHour;
    final lvlText = _wood ? t.lfWoodcuttingLevel('${n.level}') : t.lfFishingLevel('${n.level}');
    Widget icon = SizedBox(width: 28, height: 28, child: Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: KitImage(rarityFrame(open && n.tier >= 3 ? SlotRarity.spirit : SlotRarity.mortal))),
      Positioned(left: 4, top: 4, width: 20, height: 20, child: KitImage(Art.ui(itemIcon(n.out)!), filter: open ? null : grayBright(1, .5))),
      if (!open) Positioned(left: 6, top: 6, child: KitImage(Art.ui('kit/map/lock_badge'), width: 16, height: 16, filter: grayBright(1, .5))),
    ]));
    final row = Row(children: [
      icon,
      const SizedBox(width: 8),
      Expanded(child: OverflowBox(maxHeight: 40, alignment: Alignment.center, child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: 16, child: Row(children: [
          Flexible(child: St(n.name, size: 12.5, color: open ? K.white : K.tanDim2)),
          if (now) ...[
            const SizedBox(width: 5),
            mini(_wood ? t.lfChoppingNowChip : t.lfFishingNowChip, kind: MiniKind.jade, height: 15, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0)),
          ],
          if (!now && queued != null) ...[
            const SizedBox(width: 5),
            mini(queued.target == null ? t.lfQueuedChip : t.lfQueuedN('${queued.target! - queued.done}'), kind: MiniKind.cyan, height: 15,
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 0)),
          ],
        ])),
        const SizedBox(height: 1),
        Text(meta, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: nunito(9.5, color: K.muted, height: 1.2)),
      ]))),
      const SizedBox(width: 8),
      open ? St.thin(t.lfPerHourShort(fmtNum(perHour)), size: 11, color: K.jadeBar1) : mini(lvlText, color: K.goldEdge),
    ]);
    return Pressable(
      sink: 0,
      semantics: open
          ? t.lfNodeLabel(n.name, '${n.level}', fmtSecs(t, n.seconds), fmtNum(perHour), outName)
          : t.lfNodeLockedSkillLabel(n.name, _skillName(t), '${n.level}'),
      onTap: () {
        if (!open) return lifeToast(g, sim.jobBlockReason(Job(skill, n.id)) ?? lvlText);
        if (now) return;
        g.act((sm) => sm.startGathering(slot, n.id, rare: job?.rare ?? false), sfx: 'ui_confirm');
      },
      child: GestureDetector(
        onLongPress: !open ? null : () {
          final ok = g.sim.startGathering(slot, n.id, target: 200, queue: true);
          lifeToast(g, ok ? t.lfQueuedToast(n.name) : t.lfQueueFull('$workerQueueMax'), sfx: ok ? 'ui_confirm' : 'ui_error');
        },
        child: Opacity(opacity: open ? 1 : .8, child: KitCard(selected: now, padding: const EdgeInsets.symmetric(horizontal: 2), child: row)),
      ),
    );
  }

  List<Widget> _mastery(L10n t, int lvl) {
    final perks = _wood
        ? [
            (woodDoubleLevel, t.lfPerkDoubleLogs('${(woodDoubleChance * 100).round()}')),
            (woodSeasonedLevel, t.lfPerkSeasoned('${(woodSeasonedFuel * 100).round()}')),
            (woodFastLevel, t.lfPerkFastAction('${((1 - woodFastMult) * 100).round()}')),
            (woodMasterLevel, titleText(lifeSkill(skill).title)),
          ]
        : [
            (fishPearlLevel, t.lfPerkPearls('${((fishPearlMult - 1) * 100).round()}')),
            (fishDoubleLevel, t.lfPerkDoubleCatch('${(fishDoubleChance * 100).round()}')),
            (fishFastLevel, t.lfPerkFastAction('${((1 - fishFastMult) * 100).round()}')),
            (fishMasterLevel, titleText(lifeSkill(skill).title)),
          ];
    return masteryTrack(t, lvl, perks);
  }
}

/// The F41 mastery track: four medallions at 25 · 50 · 75 · 99 with their perk names under them.
List<Widget> masteryTrack(L10n t, int lvl, List<(int, String)> perks, {double top = 646}) {
  const xs = [14.0, 108.0, 210.0, 306.0]; // F41: the end labels stay 12 px inside the screen
  final nextIdx = perks.indexWhere((p) => lvl < p.$1);
  return [
    for (final (i, p) in perks.indexed)
      Positioned(left: xs[i], top: top, width: 70, child: Column(children: [
        Medallion(size: 44, tone: lvl >= p.$1 ? MedTone.jade : MedTone.dark, locked: lvl < p.$1 && i != nextIdx,
            child: lvl >= p.$1 ? const Glyph(GlyphDef(strokes: ['M5 12l5 5 9-10'], width: 3.6), size: 22, color: K.white) : St('${p.$1}', size: 13)),
        const SizedBox(height: 4),
        Text(lvl >= p.$1 ? t.lfPerkReached('${p.$1}', p.$2) : p.$2, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: baloo(9.5, color: lvl >= p.$1 ? K.tileCultivate : K.muted, height: 1.1).copyWith(shadows: KOutline.thin)),
      ])),
  ];
}
