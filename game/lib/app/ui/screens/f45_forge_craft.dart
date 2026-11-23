// F45 Forge · Craft: a 1:1 port of design/screens/F45_ForgeCraft.dc.html (in the Forge shell of
// f43_forge.dart). The selected recipe's blade on the anvil with its name, tier, time and XP; the
// text-only category switch (Swords · Armor · Accessories · Tools); the recipe strip (tier labels,
// "!" when a boss material is missing, the next locked recipe with its Forging level); the recipe card
// (slot, tier and level, the type trait, the Spirit Stone cost, needs / owned, the rarity odds bar
// and legend); the queue + rule band; Queue (with the queue count) · Forge · Repeat.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart';
import '../vm/life_fixture.dart';
import 'f43_forge.dart';
import 'life_common.dart';

const _cats = ['swords', 'armor', 'accessories', 'tools'];

class F45ForgeCraft extends StatefulWidget {
  final GameController g;
  final ValueChanged<int> onTab;
  const F45ForgeCraft(this.g, {super.key, required this.onTab});
  @override
  State<F45ForgeCraft> createState() => _F45ForgeCraftState();
}

class _F45ForgeCraftState extends State<F45ForgeCraft> {
  int _cat = 0;
  String? _sel;
  bool _repeat = false;
  GameController get g => widget.g;
  Sim get sim => g.sim;

  /// The recipes of a category the strip shows: every open one, then the first locked one.
  List<ForgeRecipe> _strip(String cat) {
    final all = [for (final r in sim.forgeTab(cat)) if (!r.m2) r]..sort((a, b) => a.tier != b.tier ? a.tier.compareTo(b.tier) : 0);
    final open = [for (final r in all) if (sim.forgeRecipeState(r) != 'locked') r];
    final locked = all.where((r) => sim.forgeRecipeState(r) == 'locked').firstOrNull;
    return [...open, ?locked];
  }

  int? get _slot {
    final f = sim.slotsOf('forging');
    if (f.isNotEmpty) return f.first;
    for (var i = 0; i < sim.workerSlots; i++) {
      if (i >= g.state.workers.length || g.state.workers[i].idle) return i;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final fx = LifeFixture.of(g);
          final strip = _strip(_cats[_cat]);
          if (_sel == null && fx?.craftRecipe != null && strip.any((r) => r.id == fx!.craftRecipe)) _sel = fx!.craftRecipe;
          final sel = strip.where((r) => r.id == _sel).firstOrNull ?? _defaultPick(strip);
          return ForgeShell(
            g: g,
            tab: 0,
            onTab: widget.onTab,
            xpLine: t.lfXpAStrike(fmtNum(forgeXpEnhance)),
            onAnvil: [if (sel != null) anvilPiece(_icon(sel))],
            body: [
              ..._head(t, sel),
              Positioned(left: 0, right: 0, top: 338, child: Center(child: SegSwitch(
                labels: [t.lfCatSwords, t.lfCatArmor, t.lfCatAccessories, t.lfCatTools],
                selected: _cat,
                onSelect: (i) {
                  g.audio.sfx('ui_tap');
                  setState(() {
                    _cat = i;
                    _sel = null;
                  });
                },
              ))),
              Positioned(left: 8, right: 8, top: 398, height: 62, child: _recipeStrip(t, strip, sel)),
              if (sel != null) Positioned(left: 10, right: 10, top: 470, height: 152, child: _card(t, sel)),
              Positioned(left: 10, right: 10, top: 630, child: _note(t, strip)),
              ..._actions(t, sel),
            ],
          );
        },
      );

  /// The default pick: the highest-tier open sword of the equipped type, else the last open recipe.
  ForgeRecipe? _defaultPick(List<ForgeRecipe> strip) {
    final open = [for (final r in strip) if (sim.forgeRecipeState(r) == 'open') r];
    if (open.isEmpty) return strip.firstOrNull;
    final type = sim.equippedItem(ItemKind.sword)?.def.swordType;
    final same = [for (final r in open) if (r.slot == type) r];
    return (same.isNotEmpty ? same : open).last;
  }

  String _icon(ForgeRecipe r) => r.isTool ? toolIconOf(toolById(r.id)!.skill, toolById(r.id)!.tier) : items[r.id]?.icon ?? '';
  String _name(ForgeRecipe r) => r.isTool ? toolById(r.id)!.name : itemName(r.id);

  String _typeName(L10n t, ForgeRecipe r) => switch (r.slot) {
        'jian' || 'saber' || 'great' => swordTypeNames[r.slot] ?? '',
        'tool' => switch (toolById(r.id)!.skill) { 'woodcutting' => t.lfAxe, 'fishing' => t.lfRod, _ => t.lfPickaxe },
        _ => gearKindNames[ItemKind.values.byName(r.slot)] ?? r.slot,
      };

  String _trait(L10n t, ForgeRecipe r) => switch (r.slot) {
        'jian' || 'saber' || 'great' => swordTrait(r.slot, r.tier),
        'tool' => switch (toolById(r.id)!.skill) {
            'woodcutting' => t.lfToolTraitChop('${(toolTimeStep * 100).round()}'),
            'fishing' => t.lfToolTraitCast('${(toolTimeStep * 100).round()}'),
            _ => t.lfToolTrait('${(toolTimeStep * 100).round()}'),
          },
        _ => t.lfArmorTrait,
      };

  List<Widget> _head(L10n t, ForgeRecipe? r) {
    if (r == null) return const [];
    return [
      Positioned(left: 0, right: 0, top: 138, child: Semantics(
        label: t.lfRecipeHeadLabel(_name(r), '${r.tier}', _typeName(t, r), fmtSpan(t, r.seconds), fmtNum(r.xp)),
        child: Column(children: [
          St(_name(r), size: 24, color: K.goldEdge),
          const SizedBox(height: 5),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            mini(t.lfTierType('${r.tier}', _typeName(t, r)), kind: MiniKind.cyan),
            const SizedBox(width: 5),
            mini(fmtSpan(t, r.seconds)),
            const SizedBox(width: 5),
            mini(t.lfXpPlus(fmtNum(r.xp)), kind: MiniKind.gold),
          ]),
        ]),
      )),
    ];
  }

  bool _bossMissing(ForgeRecipe r) {
    final miss = sim.forgeMissing(r);
    return miss.keys.any((k) => maps.any((m) => m.bossSig.containsKey(k)) || forgeGreatBoss.any((e) => e.key == k));
  }

  Widget _recipeStrip(L10n t, List<ForgeRecipe> strip, ForgeRecipe? sel) {
    Widget slot(ForgeRecipe r) {
      final st = sim.forgeRecipeState(r);
      final locked = st == 'locked';
      return Pressable(
        sink: 0,
        semantics: locked ? t.lfCraftLockedLabel(_name(r), '${r.tier}', '${r.level}') : t.lfCraftRecipeLabel(_name(r), '${r.tier}'),
        onTap: () {
          g.audio.sfx('ui_tap');
          setState(() => _sel = r.id);
        },
        child: SizedBox(width: 44, height: 62, child: Stack(clipBehavior: Clip.none, children: [
          GearSlot(size: 44, rarity: SlotRarity.empty, icon: null, selected: r.id == sel?.id,
              overlay: Positioned(left: 7, top: 7, width: 30, height: 30, child: KitImage(Art.ui(_icon(r)), filter: locked ? grayBright(1, .5) : null))),
          if (locked) Positioned(left: 7, top: 7, child: KitImage(Art.ui('kit/map/lock_badge'), width: 30, height: 30, filter: grayBright(1, .5))),
          if (!locked && st != 'owned' && _bossMissing(r))
            Positioned(right: -6, top: -6, child: Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.badge, border: Border.all(color: K.white, width: 2),
                  boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
              child: Text('!', style: baloo(12, height: 1)),
            )),
          Positioned(left: locked ? -18 : -12, right: locked ? -6 : -12, top: 47, child: St.thin(
              locked ? t.lfForgingLv('${r.level}') : st == 'owned' ? t.lfOwned : 'T${r.tier}', size: 9.5, align: TextAlign.center)),
        ])),
      );
    }

    final row = Row(mainAxisAlignment: strip.length >= 6 ? MainAxisAlignment.spaceBetween : MainAxisAlignment.center,
        children: [for (final (i, r) in strip.indexed) ...[if (i > 0 && strip.length < 6) const SizedBox(width: 14), slot(r)]]);
    if (strip.length <= 7) return Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 0), child: row);
    return SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(12, 0, 12, 0), child: Row(children: [
      for (final (i, r) in strip.indexed) ...[if (i > 0) const SizedBox(width: 6), slot(r)],
    ]));
  }

  Widget _card(L10n t, ForgeRecipe r) {
    final odds = r.isTool ? null : sim.forgeRarityOdds(r);
    final need = <String, int>{...r.inputs};
    final sig = r.anyOf.isEmpty ? null : r.anyOf.reduce((a, b) => sim.count(a) >= sim.count(b) ? a : b);
    if (sig != null) need[sig] = 1;
    final locked = sim.forgeRecipeState(r) == 'locked';
    return Semantics(
      label: t.lfCraftCardLabel(_name(r)),
      child: KitCard(selected: true, padding: const EdgeInsets.symmetric(horizontal: 2), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        Row(children: [
          GearSlot(size: 52, rarity: SlotRarity.empty, icon: null,
              overlay: Positioned(left: 9, top: 9, width: 34, height: 34, child: KitImage(Art.ui(_icon(r))))),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            St(_name(r), size: 16),
            const SizedBox(height: 5),
            Row(children: [
              mini(t.lfTierForging('${r.tier}', '${r.level}'), kind: locked ? MiniKind.red : MiniKind.cyan),
              const SizedBox(width: 5),
              Flexible(child: mini(_trait(t, r), kind: MiniKind.gold)),
            ]),
          ])),
          pill([KitImage(Art.ui('hub/cur_stone'), width: 22, height: 22), pillText(fmtInt(r.stones), color: K.goldEdge, size: 13)],
              height: 28, padding: const EdgeInsets.fromLTRB(6, 0, 10, 0)),
        ]),
        const SizedBox(height: 8),
        Semantics(label: t.lfNeedsLabel([for (final e in need.entries) '${itemName(e.key)} ${e.value} / ${sim.count(e.key)}'].join(', ')), child: Row(children: [
          St.thin(t.lfNeeds.toUpperCase(), size: 9, color: K.muted, spacing: 1),
          const SizedBox(width: 8),
          for (final e in need.entries) ...[
            pill([
              KitImage(Art.ui(itemIcon(e.key) ?? ''), width: 20, height: 20),
              pillText('${e.value}', color: sim.count(e.key) >= e.value ? K.goldEdge : K.hp1),
              Text('/ ${fmtCount(sim.count(e.key).toDouble())}', style: nunito(10, color: K.dim, height: 1)),
            ], height: 26, padding: const EdgeInsets.fromLTRB(6, 0, 8, 0)),
            const SizedBox(width: 6),
          ],
        ])),
        const SizedBox(height: 9),
        if (odds != null) ...[
          Semantics(label: t.lfRarityOddsLabel('${sim.skillLevel('forging')}', _pc(odds[0]), _pc(odds[1]), _pc(odds[2]), _pc(odds[3])),
              child: Row(children: [
            St.thin(t.lfRarityOdds.toUpperCase(), size: 9, color: K.muted, spacing: 1),
            const SizedBox(width: 7),
            Expanded(child: SegmentBar(shares: odds, fills: SegmentBar.rarity)),
          ])),
          const SizedBox(height: 5),
          Row(children: [
            for (final (i, c) in const [Color(0xFFC8C2D0), K.qi2, K.jade2, K.vio2].indexed)
              Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: c, border: Border.all(color: K.rose))),
                const SizedBox(width: 4),
                Shrink(RichLineLite('${rarityNames[i]} <b>${_pc(odds[i])}%</b>', style: baloo(10, color: K.muted, height: 1.2)), alignment: Alignment.center),
              ])),
          ]),
        ],
      ])),
    );
  }

  String _pc(double f) {
    final p = (f * 1000).round() / 10;
    return p == p.roundToDouble() ? p.toStringAsFixed(0) : p.toStringAsFixed(1);
  }

  Widget _note(L10n t, List<ForgeRecipe> strip) {
    final slot = _slot;
    final w = slot != null && slot < g.state.workers.length ? g.state.workers[slot] : null;
    final j = w?.job?.skill == 'forging' ? w!.job : null;
    final views = sim.workerViews;
    final left = slot != null && slot < views.length ? views[slot].actionLeft : null;
    final nextLocked = strip.where((r) => sim.forgeRecipeState(r) == 'locked').firstOrNull;
    return NoteBand(
      width: 370,
      height: 66,
      label: t.lfQueue,
      row: [
        if (j != null) mini('${itemName(j.id)} · ${fmtMinSec(left ?? 0)}', kind: MiniKind.jade, gap: 4,
            icon: Glyph(CraftGlyphs.clock, size: 11, color: K.tileCultivateChip))
        else mini(t.lfForgeIdle, color: K.dim),
        const Spacer(),
        if (nextLocked != null) mini(t.lfTierLocked('${nextLocked.tier}', '${nextLocked.level}'), color: K.tanDim2, gap: 4,
            icon: KitImage(Art.ui('kit/map/lock_badge'), width: 12, height: 12)),
      ],
      text: t.lfCraftRule,
    );
  }

  List<Widget> _actions(L10n t, ForgeRecipe? r) {
    final slot = _slot;
    final q = slot != null && slot < g.state.workers.length ? g.state.workers[slot].queue.where((j) => j.skill == 'forging').length : 0;
    final open = r != null && sim.forgeRecipeState(r) == 'open';
    return [
      Positioned(left: 62, top: 734, child: ActButton(
        label: t.lfQueue,
        semantics: t.lfCraftQueueLabel('$q', '$workerQueueMax'),
        badge: mini('$q / $workerQueueMax', kind: MiniKind.gold, height: 17, size: 10.5, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0)),
        badgeAt: const Offset(-18, -7),
        onTap: r == null ? null : () => _start(t, r, queue: true),
        child: Glyph(CraftGlyphs.queueAdd, size: 24),
      )),
      Positioned(left: 147, top: 708, child: ActButton(
        tone: open ? ActTone.red : ActTone.off,
        ready: open,
        label: t.lfForge,
        labelSize: 16,
        semantics: r == null ? t.lfForge : t.lfForgeLabel(_name(r), fmtInt(r.stones)),
        onTap: r == null ? null : () => _start(t, r),
        child: const HammerGlyph(),
      )),
      Positioned(left: 276, top: 734, child: ActButton(
        label: t.lfRepeat,
        semantics: t.lfForgeRepeatLabel,
        onTap: () => setState(() => _repeat = !_repeat),
        child: Glyph(CraftGlyphs.repeat45, size: 24, color: _repeat ? K.jadeBar1 : K.goldEdge),
      )),
    ];
  }

  void _start(L10n t, ForgeRecipe r, {bool queue = false}) {
    final why = sim.jobBlockReason(Job('forging', r.id));
    if (why != null) return lifeToast(g, why);
    final miss = sim.forgeMissing(r);
    if (!queue && miss.isNotEmpty) {
      final k = miss.keys.first;
      return lifeToast(g, t.lfForgeMissing(k == 'stones' ? fmtInt(miss[k]!) : '${miss[k]!.round()}', k == 'stones' ? t.lfSpiritStones : itemName(k)));
    }
    final slot = _slot;
    if (slot == null) return lifeToast(g, t.lfAllBusy);
    final busy = slot < g.state.workers.length && !g.state.workers[slot].idle;
    var ok = false;
    g.act((sm) => ok = sm.startForging(slot, r.id, count: _repeat ? null : 1, queue: queue && busy));
    lifeToast(g, ok ? (queue && busy ? t.lfQueuedToastShort(_name(r)) : t.lfForgingStarted(_name(r))) : t.lfQueueFull('$workerQueueMax'),
        sfx: ok ? 'ui_confirm' : 'ui_error');
  }
}
