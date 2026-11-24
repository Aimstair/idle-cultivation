// F41 Mining: a 1:1 port of design/screens/F41_Mining.dc.html (390 x 844). The Thunderstruck Summit,
// dimmed; header pickaxe chip; skill level, XP and "+75 / swing"; the active node card (node art,
// worker, swing time with the tool, ore per hour, rare drop, XP per hour, the action ring, the
// Main / Rare yield switch, the next tool); the node list (level, time, XP, rare drop, ore per hour;
// "Queued ×200", "Mining now"; locked nodes show the level they need); the mastery track
// (25 · 50 · 75 · 99); Focus, the big round Mine action (pause / start) and Queue.
//
// Tap a node to put the active worker on it; long-press to queue it (×200). Queue lists the jobs.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart';
import 'life_common.dart';
import 'play_common.dart';

/// Node art (the v1.0 Dragon Vein has none yet: the boards show the Ice Jade as a dark silhouette).
const _nodeIcon = {
  'copper_vein': 'items/materials/ore_copper', 'iron_vein': 'items/materials/ore_iron',
  'spirit_crystal_vein': 'items/materials/ore_spirit_crystal', 'thunder_rock': 'items/materials/ore_thunder_crystal',
  'glacial_vein': 'items/materials/ore_ice_jade', 'starsilver_lode': 'items/materials/ore_starsilver',
  'void_fissure': 'items/materials/ore_void_stone', 'dragon_vein': 'items/materials/ore_ice_jade',
};

/// The boards frame Spirit Crystal and Thunder Rock in the Spirit frame, the rest Mortal.
SlotRarity _nodeFrame(MiningNode n) => n.tier >= 3 && n.level <= 40 ? SlotRarity.spirit : SlotRarity.mortal;

class F41Mining extends StatelessWidget {
  final GameController g;
  const F41Mining(this.g, {super.key});

  Sim get sim => g.sim;

  /// The worker the screen drives: the first one mining, else the first idle one, else worker 1.
  int get _slot {
    final m = sim.slotsOf('mining');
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
          final slot = _slot;
          final views = sim.workerViews;
          final v = slot < views.length ? views[slot] : null;
          final job = v?.job?.skill == 'mining' ? v!.job : null;
          final node = job != null ? miningNode(job.id) : _bestOpen();
          final lvl = sim.skillLevel('mining');
          final into = sim.skillXpInto('mining'), next = sim.skillXpToNext('mining');
          final pk = sim.s.pickaxe;
          final cut = (toolTimeStep * pk * 100).round();
          final secs = v?.actionSeconds ?? sim.miningActionSeconds(node), left = v?.actionLeft ?? secs;
          final prog = job == null || secs <= 0 ? 0.0 : 1 - left / secs;
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            ...lifeBackdrop('grounds/ground06_thunderstruck_summit', dim: const Color(0x941A101E)),
            ...lifeHeader(context, g, seal: '采矿', title: t.lfMiningTitle, backLabel: t.lfBackWorkers, toWorkers: true),
            Positioned(right: 14, top: 20, child: pill([
              KitImage(Art.ui(pickaxeIcon(pk)), width: 20, height: 20),
              Text.rich(TextSpan(children: [
                TextSpan(text: sim.pickaxeDef.name),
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
              mini(t.lfXpPerSwing(fmtNum(node.xp)), kind: MiniKind.gold),
            ])),
            Positioned(left: 10, right: 10, top: 90, height: 120, child: _activeCard(context, t, slot, node, job, left, prog)),
            for (final (i, n) in miningNodes.indexed)
              Positioned(left: 10, right: 10, top: 216 + 50.0 * i, height: 48, child: _nodeRow(context, t, slot, n, job)),
            // mastery track
            Positioned(left: 14, top: 622, child: St(t.lfMastery, size: 13)),
            Positioned(left: 80, top: 624, child: Text(t.lfPerksAt('$miningDoubleLevel', '$miningBonusLevel', '$miningFastLevel', '$miningMasterLevel'),
                style: nunito(10, color: K.muted, height: 1.2))),
            Positioned(left: 46, right: 46, top: 664, child: thinBar(lvl / 100, height: 8)),
            ..._mastery(t, lvl),
            // actions
            Positioned(left: 62, top: 738, child: ActButton(
              label: t.lfFocus,
              semantics: job?.rare == true ? t.lfFocusMainLabel : t.lfFocusRareLabel,
              onTap: job == null ? () => lifeToast(g, t.lfFocusNeedsJob) : () => g.act((sm) => sm.setMiningFocus(slot, !job.rare), sfx: 'ui_toggle'),
              child: Glyph(CraftGlyphs.star, size: 26, color: job?.rare == true ? K.jadeBar1 : K.goldEdge),
            )),
            Positioned(left: 138, top: 704, child: IgnorePointer(child: CustomPaint(size: const Size(114, 114), painter: BigRingPainter(prog)))),
            Positioned(left: 147, top: 713, child: ActButton(
              tone: ActTone.gold,
              label: job != null ? t.lfMiningNow : t.lfMine,
              labelGap: 12,
              semantics: job != null ? t.lfMiningBigLabel(node.name, '${slot + 1}') : t.lfMineBigLabel(node.name),
              onTap: () => _toggle(t, slot, node, job),
              child: KitImage(Art.ui(pickaxeIcon(pk)), width: 60, height: 60, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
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

  MiningNode _bestOpen() {
    MiningNode best = miningNodes.first;
    for (final n in miningNodes) {
      if (sim.miningNodeState(n) == 'open') best = n;
    }
    return best;
  }

  void _toggle(L10n t, int slot, MiningNode node, Job? job) {
    if (job != null) {
      g.act((sm) => sm.removeJob(slot, 0), sfx: 'ui_tap');
      return;
    }
    final why = sim.jobBlockReason(Job('mining', node.id));
    if (why != null) return lifeToast(g, why);
    g.act((sm) => sm.startMining(slot, node.id), sfx: 'ui_confirm');
  }

  void _showQueue(L10n t, WorkerView? v) {
    if (v == null || v.queue.isEmpty) return lifeToast(g, t.lfQueueEmpty, sfx: 'ui_tap');
    final names = [for (final j in v.queue) j.target == null ? miningNode(j.id).name : '${miningNode(j.id).name} ×${j.target! - j.done}'];
    lifeToast(g, t.lfQueueList('${v.queue.length}', '$workerQueueMax', names.join(' → ')), sfx: 'ui_tap');
  }

  Widget _activeCard(BuildContext context, L10n t, int slot, MiningNode n, Job? job, double left, double prog) {
    final r = sim.jobRates(Job('mining', n.id, rare: job?.rare ?? false));
    final rare = sim.miningRareChance(n, rare: job?.rare ?? false);
    final rareName = n.rareIsStones ? t.lfStonesN('${n.rareCount}') : itemName(n.rareItem!);
    final np = sim.nextPickaxe;
    return Semantics(
      label: job != null ? t.lfActiveNodeLabel(n.name, '${slot + 1}') : t.lfActiveNodeIdleLabel(n.name),
      child: KitCard(selected: true, padding: const EdgeInsets.symmetric(horizontal: 2), child: Column(mainAxisAlignment: MainAxisAlignment.center,
          children: [
        Row(children: [
          SizedBox(width: 60, height: 60, child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: -6, top: -6, right: -6, bottom: -6, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
                child: const RadialGlow(width: 72, height: 72, colors: [Color(0x99C8E6FF), Color(0x00C8E6FF)]))))),
            GearSlot(size: 60, rarity: SlotRarity.spirit, icon: _nodeIcon[n.id]),
            if (job != null) Positioned(left: -4, top: -4, child: cornerFlag(t.lfWorkerN('${slot + 1}'), tone: CornerTone.gold)),
          ])),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            FitRow(children: [St(n.name, size: 15), const SizedBox(width: 6), mini(t.lfNodeLevel('${n.level}'))]),
            const SizedBox(height: 1),
            RichLineLite(t.lfSwingLine(fmtSecs(t, n.seconds), fmtSecs(t, sim.miningActionSeconds(n)), sim.pickaxeDef.name),
                style: nunito(9.5, color: K.muted, height: 1.25), maxLines: 1),
            const SizedBox(height: 1),
            St.thin(t.lfOrePerHour(fmtNum(r.perHour), itemName(n.ore)), size: 12.5, color: K.jadeBar1),
            const SizedBox(height: 2),
            FitRow(children: [
              mini(t.lfRareChance(rareName, fmtPct1(rare)), kind: MiniKind.cyan,
                  icon: n.rareIsStones ? KitImage(Art.ui('hub/cur_stone'), width: 12, height: 12)
                      : KitImage(Art.ui(itemIcon(n.rareItem!) ?? 'items/materials/refining_stone'), width: 12, height: 12)),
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
            semantics: t.lfRareSwitchLabel,
            onTap: job == null ? () => lifeToast(g, t.lfFocusNeedsJob) : () => g.act((sm) => sm.setMiningFocus(slot, !job.rare), sfx: 'ui_toggle'),
            child: Row(children: [
              toggleArt(job?.rare ?? false),
              const SizedBox(width: 5),
              St.thin(job?.rare == true ? t.lfRareYieldCap : t.lfMainYieldCap, size: 11),
            ]),
          ),
          const SizedBox(width: 6),
          Shrink(Text(t.lfFocusRule('${rareFocusChanceMult.round()}', '${((1 - rareFocusYield) * 100).round()}'), style: nunito(9.5, color: K.dim, height: 1.2)), flex: 4),
          const Spacer(),
          if (np != null) mini(t.lfNextTool('${np.forging}'), icon: KitImage(Art.ui(pickaxeIcon(np.tier)), width: 12, height: 12)),
        ]),
      ])),
    );
  }

  Widget _nodeRow(BuildContext context, L10n t, int slot, MiningNode n, Job? job) {
    final state = sim.miningNodeState(n);
    final open = state == 'open';
    final now = job?.id == n.id;
    final w = slot < g.state.workers.length ? g.state.workers[slot] : null;
    final queued = w?.queue.skip(1).where((j) => j.skill == 'mining' && j.id == n.id).firstOrNull;
    final rareName = n.rareIsStones ? t.lfStonesN('${n.rareCount}') : itemName(n.rareItem!);
    final oreName = items[n.ore]?.name ?? n.ore;
    final meta = open
        ? t.lfNodeMetaOpen('${n.level}', fmtSecs(t, n.seconds), fmtNum(n.xp), rareName, fmtPct1(n.rareChance))
        : t.lfNodeMetaLocked(oreName, fmtSecs(t, n.seconds), fmtNum(n.xp));
    final perHour = sim.jobRates(Job('mining', n.id)).perHour;
    Widget icon = SizedBox(width: 28, height: 28, child: Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: KitImage(rarityFrame(open ? _nodeFrame(n) : SlotRarity.mortal))),
      Positioned(left: 4, top: 4, width: 20, height: 20, child: KitImage(Art.ui(_nodeIcon[n.id]!),
          filter: n.id == 'dragon_vein' ? grayBright(1, 0) : open ? null : grayBright(1, .5), opacity: n.id == 'dragon_vein' ? .6 : 1)),
      if (!open) Positioned(left: 6, top: 6, child: KitImage(Art.ui('kit/map/lock_badge'), width: 16, height: 16, filter: grayBright(1, .5))),
    ]));
    final row = Row(children: [
      icon,
      const SizedBox(width: 8),
      Expanded(child: OverflowBox(maxHeight: 40, alignment: Alignment.center, child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: 16, child: FitRow(children: [
          St(n.name, size: 12.5, color: open ? K.white : K.tanDim2),
          if (now) ...[const SizedBox(width: 5), mini(t.lfMiningNowChip, kind: MiniKind.jade, height: 15, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0))],
          if (!now && queued != null) ...[
            const SizedBox(width: 5),
            mini(queued.target == null ? t.lfQueuedChip : t.lfQueuedN('${queued.target! - queued.done}'), kind: MiniKind.cyan, height: 15,
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 0)),
          ],
        ])),
        const SizedBox(height: 1),
        Text(meta, maxLines: 1, softWrap: false, overflow: TextOverflow.clip, style: nunito(9.5, color: K.muted, height: 1.2)),
      ]))),
      const SizedBox(width: 8),
      open
          ? St.thin(t.lfPerHourShort(fmtNum(perHour)), size: 11, color: K.jadeBar1)
          : mini(n.m2 ? t.lfMiningLevel('${n.level}') : t.lfMiningLevel('${n.level}'), color: K.goldEdge),
    ]);
    return Pressable(
      sink: 0,
      semantics: open ? t.lfNodeLabel(n.name, '${n.level}', fmtSecs(t, n.seconds), fmtNum(perHour), oreName) : t.lfNodeLockedLabel(n.name, '${n.level}'),
      onTap: () {
        if (!open) return lifeToast(g, sim.jobBlockReason(Job('mining', n.id)) ?? t.lfMiningLevel('${n.level}'));
        if (now) return;
        g.act((sm) => sm.startMining(slot, n.id, rare: job?.rare ?? false), sfx: 'ui_confirm');
      },
      child: GestureDetector(
        onLongPress: !open ? null : () {
          final ok = g.sim.queueJob(slot, Job('mining', n.id, target: 200));
          lifeToast(g, ok ? t.lfQueuedToast(n.name) : t.lfQueueFull('$workerQueueMax'), sfx: ok ? 'ui_confirm' : 'ui_error');
        },
        child: Opacity(opacity: open ? 1 : .8, child: KitCard(selected: now, padding: const EdgeInsets.symmetric(horizontal: 2), child: row)),
      ),
    );
  }

  List<Widget> _mastery(L10n t, int lvl) {
    final perks = [
      (miningDoubleLevel, t.lfPerkDouble('${(miningDoubleChance * 100).round()}')),
      (miningBonusLevel, t.lfPerkBonus('${(miningBonusChance * 100).round()}')),
      (miningFastLevel, t.lfPerkFast('${((1 - miningFastMult) * 100).round()}')),
      (miningMasterLevel, titleText(lifeSkill('mining').title)),
    ];
    const xs = [14.0, 108.0, 210.0, 306.0]; // board 8 / 104 / 212 / 312: the end labels stay 12 px inside the screen
    final nextIdx = perks.indexWhere((p) => lvl < p.$1);
    return [
      for (final (i, p) in perks.indexed)
        Positioned(left: xs[i], top: 646, width: 70, child: Column(children: [
          Medallion(size: 44, tone: lvl >= p.$1 ? MedTone.jade : MedTone.dark, locked: lvl < p.$1 && i != nextIdx,
              child: lvl >= p.$1 ? const Glyph(GlyphDef(strokes: ['M5 12l5 5 9-10'], width: 3.6), size: 22, color: K.white) : St('${p.$1}', size: 13)),
          const SizedBox(height: 4),
          Text(lvl >= p.$1 ? t.lfPerkReached('${p.$1}', p.$2) : p.$2, textAlign: TextAlign.center,
              style: baloo(9.5, color: lvl >= p.$1 ? K.tileCultivate : K.muted, height: 1.1).copyWith(shadows: KOutline.thin)),
        ])),
    ];
  }
}

/// "30 s", "27.6 s", "1 min".
String fmtSecs(L10n t, double s) {
  final r = (s * 10).round() / 10;
  return t.tuSec(r == r.roundToDouble() ? r.toStringAsFixed(0) : r.toStringAsFixed(1));
}

/// "1.5%", "2%".
String fmtPct1(double f) {
  final p = (f * 1000).round() / 10;
  return '${p == p.roundToDouble() ? p.toStringAsFixed(0) : p.toStringAsFixed(1)}%';
}

/// The ring around the big action (F41: r 53, a rosewood track 6 px, a jade arc 4 px).
class BigRingPainter extends CustomPainter {
  final double value;
  final Color color;
  BigRingPainter(this.value, {this.color = K.jadeBar1});
  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero), r = s.width / 2 - 4;
    c.drawCircle(o, r, Paint()..color = const Color(0xCC2A1008)..style = PaintingStyle.stroke..strokeWidth = 6);
    if (value > .001) {
      c.drawArc(Rect.fromCircle(center: o, radius: r), -1.5708, 6.2832 * value.clamp(0.0, 1.0), false,
          Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(BigRingPainter o) => o.value != value;
}
