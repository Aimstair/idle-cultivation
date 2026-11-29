// F42 Alchemy furnace: a 1:1 port of design/screens/F42_Alchemy.dc.html (390 x 844). The Volcano
// Crater Forge, dimmed; header furnace chip and the next furnace's upgrade chip; Alchemy level and XP;
// the bronze cauldron over its fire (the board's inline SVG, flickering, with smoke and motes); the
// brewing ring (current pill, done / target, time left); the Fuel switch; the recipe grid (gate pills
// marked 关, owned counts, the Brewing tag, locked recipes show their level); the selected recipe
// card (gate tag, brew time, level, XP, ingredients owned / needed, the success ring and its sources,
// the quality bar, the missing-ingredient line with › to its source); the queue strip; − ×1 + (batch),
// the big Brew action ("missing 1 ingredient" when short), Queue and Repeat.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart';
import 'character_common.dart' show hasRoute;
import 'life_common.dart';
import 'play_common.dart';

/// The grid order: the board's twelve first (gate pills, then the pills a GC 4 save brews), then the rest.
const _order = ['nascent_pill', 'golden_core_pill', 'qi_gathering_pill', 'healing_pill', 'qi_recovery_pill', 'mending_pill', 'marrow_pill',
  'heart_calming_pill', 'medicinal_bath', 'purple_cloud_bath', 'lightning_ward_pill', 'greater_healing_pill', 'insight_pill', 'foundation_pill',
  'clear_mind_pill', 'greater_qi_gathering_pill', 'minor_qi_recovery_pill', 'strength_pill', 'iron_skin_pill', 'swift_wind_pill'];

/// Frames as the board draws them (gate pills by realm, the stronger pills Spirit).
SlotRarity _frame(String id) => switch (id) {
      'nascent_pill' => SlotRarity.heaven,
      'golden_core_pill' => SlotRarity.earth,
      'foundation_pill' || 'qi_recovery_pill' || 'marrow_pill' || 'heart_calming_pill' || 'purple_cloud_bath' || 'insight_pill' => SlotRarity.spirit,
      _ => SlotRarity.mortal,
    };

class F42Alchemy extends StatefulWidget {
  final GameController g;
  const F42Alchemy(this.g, {super.key});
  @override
  State<F42Alchemy> createState() => _F42AlchemyState();
}

class _F42AlchemyState extends State<F42Alchemy> {
  String? _sel;
  int _batch = 1;
  bool _repeat = false;
  GameController get g => widget.g;
  Sim get sim => g.sim;

  /// The worker that brews: the one brewing, else the first idle one (null when every worker is busy elsewhere).
  int? get _slot {
    final a = sim.slotsOf('alchemy');
    if (a.isNotEmpty) return a.first;
    for (var i = 0; i < sim.workerSlots; i++) {
      if (i >= g.state.workers.length || g.state.workers[i].idle) return i;
    }
    return null;
  }

  List<String> get _recipes => [for (final id in _order) if (alchemyRecipes.containsKey(id)) id,
      for (final id in alchemyRecipes.keys) if (!_order.contains(id)) id];

  /// The selected recipe: the tapped one, else the next gate pill you can brew, else the first.
  String get _selected {
    if (_sel != null) return _sel!;
    final lvl = sim.skillLevel('alchemy');
    for (final id in _recipes) {
      final r = alchemyRecipes[id]!;
      if (r.kind == 'gate' && r.level <= lvl && sim.count(id) == 0) return id;
    }
    return _recipes.first;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final lvl = sim.skillLevel('alchemy');
          final into = sim.skillXpInto('alchemy'), next = sim.skillXpToNext('alchemy');
          final slot = _slot;
          final views = sim.workerViews;
          final v = slot != null && slot < views.length ? views[slot] : null;
          final brewing = v?.job?.skill == 'alchemy' ? v!.job : null;
          final f = sim.furnaceDef, nf = sim.nextFurnace;
          final sel = _selected;
          final r = alchemyRecipes[sel]!;
          final batchMax = f.batch;
          final batch = _batch.clamp(1, batchMax);
          final q = sim.alchemyQuote(sel, batch: batch);
          final locked = lvl < r.level;
          final missing = q.missing.values.fold<int>(0, (a, b) => a + b);
          final canBrew = !locked && missing == 0;
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            ...lifeBackdrop('grounds/ground13_volcano_crater_forge', dim: const Color(0x8C1E0C08)),
            ...lifeHeader(context, g, seal: '炼丹', title: t.lfAlchemyTitle, backLabel: t.lfBackWorkers, toWorkers: true),
            Positioned(right: 14, top: 14, child: Pressable(
              sink: 0,
              semantics: t.lfFurnaceLabel(f.name, '${(f.success * 100).round()}', '${(f.shift * 100).round()}', fmtMult(f.timeMult)),
              onTap: () => lifeToast(g, t.lfFurnaceToast(f.name, '${(f.success * 100).round()}'), sfx: 'ui_tap'),
              child: pill([KitImage(Art.ui('items/drops/furnace_${f.id}'), width: 18, height: 18), pillText(f.name)], height: 22),
            )),
            if (nf != null)
              Positioned(right: 14, top: 41, child: Pressable(
                sink: 0,
                semantics: t.lfFurnaceUpgradeLabel(nf.name, fmtNum(nf.stones)),
                onTap: () {
                  final why = sim.furnaceUpgradeBlock();
                  if (why != null) return lifeToast(g, why);
                  g.act((sm) => sm.upgradeFurnace(), sfx: 'ui_purchase');
                },
                child: mini('${nf.name} · ${fmtNum(nf.stones)}', kind: MiniKind.gold, height: 16, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      KitImage(Art.ui('hub/cur_stone'), width: 12, height: 12),
                      const SizedBox(width: 3),
                      Text('›', style: baloo(10, color: K.goldEdge, height: 1.2)),
                    ])),
              )),
            Positioned(left: 14, right: 14, top: 68, child: Row(children: [
              St(t.lfLv('$lvl'), size: 14, color: K.goldEdge),
              const SizedBox(width: 8),
              Expanded(child: thinBar(next <= 0 ? 1 : into / next, height: 11)),
              const SizedBox(width: 8),
              St.thin(t.lfXpOf(fmtCount(into), fmtCount(next)), size: 11, color: K.muted),
            ])),
            // the furnace
            const Positioned(left: 0, top: 76, width: 390, height: 224, child: IgnorePointer(child: _Cauldron())),
            // brewing now
            Positioned(right: 14, top: 104, width: 72, child: Pressable(
              sink: 0,
              semantics: brewing == null ? t.lfFurnaceIdle
                  : t.lfBrewingLabel(alchemyRecipes[brewing.id]!.name, '${brewing.done}', '${brewing.target ?? '∞'}', fmtClock(t, v!.actionLeft ?? 0)),
              onTap: () => setState(() => _sel = brewing?.id ?? _sel),
              child: Column(children: [
                ProgressRing(size: 62, disc: 26, r: 23.5, w: 4.5, color: K.lac1,
                    value: brewing == null || (v!.actionSeconds ?? 0) <= 0 ? 0 : 1 - (v.actionLeft ?? 0) / v.actionSeconds!,
                    child: brewing == null ? null : KitImage(Art.ui(itemIcon(brewing.id) ?? ''), width: 30, height: 30)),
                const SizedBox(height: 3),
                St.thin(brewing == null ? t.lfIdle
                    : '${brewing.target == null ? '${brewing.done}' : '${brewing.done} / ${brewing.target}'} · ${fmtClock(t, v!.actionLeft ?? 0)}',
                    size: 11, color: K.hpText),
              ]),
            )),
            // fuel
            ..._fuel(t, r),
            // recipe grid
            const Positioned(left: 10, right: 10, top: 300, height: 132, child: DarkWell(highlight: true)),
            Positioned(left: 10, right: 10, top: 300, height: 132, child: ClipRect(child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
              child: Wrap(spacing: (354 - 6 * 52) / 5, runSpacing: 14, children: [
                for (final id in _recipes) _recipeSlot(t, id, id == sel, brewing?.id == id),
              ]),
            ))),
            // selected recipe
            Positioned(left: 10, right: 10, top: 439, height: 238, child: _recipeCard(context, t, r, q, locked)),
            // queue strip
            Positioned(left: 14, right: 14, top: 681, height: 28, child: _queueStrip(t, v, slot)),
            // actions
            Positioned(left: 12, top: 748, child: QtyButton(plus: false, semantics: t.lfFewer,
                onTap: batch > 1 ? () => setState(() => _batch = batch - 1) : () => g.audio.sfx('ui_error'))),
            Positioned(left: 60, top: 760, width: 38, child: St('×$batch', size: 20, align: TextAlign.center)),
            Positioned(left: 49, top: 782, width: 60, child: Text(t.lfBatchOf('$batch', '$batchMax'), textAlign: TextAlign.center,
                style: nunito(9, color: K.dim, height: 1.2))),
            Positioned(left: 100, top: 748, child: QtyButton(plus: true, semantics: t.lfMore,
                onTap: batch < batchMax ? () => setState(() => _batch = batch + 1) : () => lifeToast(g, t.lfBatchMax(f.name, '$batchMax')))),
            Positioned(left: 152, top: 716, child: ActButton(
              tone: canBrew ? ActTone.red : ActTone.off,
              size: 88,
              ready: canBrew,
              label: t.lfBrew,
              labelColor: canBrew ? K.white : const Color(0xFFDCD6E0),
              semantics: canBrew ? t.lfBrewLabel(r.name) : locked ? t.lfBrewLockedLabel('${r.level}') : t.lfBrewMissingLabel('$missing'),
              badge: canBrew ? null : KitImage(Art.ui('kit/map/lock_badge'), width: 26, height: 26),
              badgeAt: const Offset(-6, -4),
              onTap: () => _brew(t, slot, r, batch, canBrew, locked, missing),
              child: CustomPaint(size: const Size(48, 48), painter: _BrewGlyph(canBrew ? K.white : const Color(0xFF9A94A4))),
            )),
            if (!canBrew)
              Positioned(left: 110, right: 110, top: 828, child: Text(locked ? t.lfNeedsAlchemy('${r.level}') : (missing == 1 ? t.lfMissingOne : t.lfMissingMany('$missing')),
                  textAlign: TextAlign.center, style: nunito(9.5, color: K.hp1, height: 1.2))),
            Positioned(left: 262, top: 748, child: ActButton(
              label: t.lfQueue,
              semantics: t.lfQueueLabel('${v?.queue.length ?? 0}', '$workerQueueMax'),
              badge: (v?.queue.length ?? 0) > 0 ? KitBadge('${v!.queue.length}') : null,
              onTap: () => _queue(t, slot, r, batch, locked),
              child: Glyph(CraftGlyphs.queue, size: 24),
            )),
            Positioned(left: 326, top: 748, child: ActButton(
              label: t.lfRepeat,
              semantics: t.lfRepeatLabel,
              onTap: () => setState(() => _repeat = !_repeat),
              child: Glyph(CraftGlyphs.repeat, size: 24, color: _repeat ? K.jadeBar1 : K.goldEdge),
            )),
            toastLane(g, top: 120),
          ]));
        },
      );

  // ------------------------------------------------------------------ fuel
  List<Widget> _fuel(L10n t, AlchemyRecipe r) {
    String? wood;
    var tier = 0;
    for (var tt = r.tier; tt >= 1; tt--) {
      final w = fuelWood.entries.where((e) => e.value == tt).firstOrNull?.key;
      if (w != null && sim.count(w) >= fuelPerCraft) {
        wood = w;
        tier = tt;
        break;
      }
    }
    final best = wood ?? fuelWood.entries.lastWhere((e) => e.value <= r.tier, orElse: () => fuelWood.entries.first).key;
    final shown = tier > 0 ? tier : fuelWood[best]!;
    final on = g.state.autoFuel;
    return [
      Positioned(left: 14, top: 112, child: Pressable(
        sink: 0,
        semantics: t.lfFuelLabel(on ? t.lfOn : t.lfOff, itemName(best), '$fuelPerCraft'),
        onTap: () => g.act((sm) => sm.setAutoFuel(!on), sfx: 'ui_toggle'),
        child: pill([
          KitImage(Art.ui(itemIcon(best) ?? ''), width: 22, height: 22),
          Text.rich(TextSpan(children: [
            TextSpan(text: '${t.lfFuel} '),
            TextSpan(text: t.lfFuelBonus('${(fuelSuccessStep * shown * 100).round()}', '${(fuelShiftStep * shown * 100).round()}'),
                style: const TextStyle(color: K.jadeBar1)),
          ]), style: baloo(11).copyWith(shadows: KOutline.thin)),
          toggleArt(on, width: 36, height: 18),
        ], height: 26, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0)),
      )),
      Positioned(left: 18, top: 142, width: 90, child: Text(
          wood == null ? t.lfNoFuel : t.lfFuelLine(itemName(best), '$fuelPerCraft', fmtInt(sim.count(best).toDouble())),
          style: nunito(9.5, color: K.tanDim2, height: 1.2))),
    ];
  }

  // ------------------------------------------------------------------ recipe grid
  Widget _recipeSlot(L10n t, String id, bool sel, bool brewing) {
    final r = alchemyRecipes[id]!;
    final locked = sim.skillLevel('alchemy') < r.level;
    final n = sim.count(id);
    return Pressable(
      sink: 0,
      semantics: locked ? t.lfRecipeLockedLabel(r.name, '${r.level}') : t.lfRecipeLabel(r.name, '$n'),
      onTap: () {
        g.audio.sfx('ui_tap');
        setState(() => _sel = id);
      },
      child: GearSlot(
        size: 52,
        rarity: _frame(id),
        icon: itemIcon(id),
        selected: sel,
        dimIcon: locked,
        overlay: Stack(clipBehavior: Clip.none, children: [
          // the board's `.rc>img+img` rule places the lock badge over the icon at (9, 9), greyed with it
          if (locked) Positioned(left: 9, top: 9, child: KitImage(Art.ui('kit/map/lock_badge'), width: 20, height: 20, filter: grayBright(1, .45))),
          if (r.kind == 'gate')
            Positioned(left: -6, top: -6, child: Transform.rotate(angle: -0.14, child: Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: BoxDecoration(gradient: KGrad.seal, borderRadius: BorderRadius.circular(3), border: Border.all(color: K.goldEdge, width: 1.5),
                  boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
              child: Text('关', style: brush(11, color: K.goldEdge, height: 1)),
            ))),
          if (brewing) Positioned(left: -4, top: -4, child: cornerFlag(t.lfBrewingTag, tone: CornerTone.red, size: 8.5,
              padding: const EdgeInsets.symmetric(horizontal: 4))),
          Positioned(right: -4, bottom: -4, child: countChip(locked ? t.lfLv('${r.level}') : '$n', color: locked ? K.goldEdge : K.cream)),
        ]),
      ),
    );
  }

  // ------------------------------------------------------------------ selected recipe
  Widget _recipeCard(BuildContext context, L10n t, AlchemyRecipe r, AlchemyQuote q, bool locked) {
    final gate = r.kind == 'gate';
    final all = [...realms, realmBeyond];
    final gr = gate ? all.indexWhere((x) => x.gatePill == r.id) : -1;
    final missingId = q.missing.keys.firstOrNull;
    final sources = [
      t.lfSrcBase('${(q.base * 100).round()}'),
      if (q.level.abs() > 1e-9) t.lfSrcLevel('${q.level >= 0 ? '+' : '−'}${(q.level.abs() * 100).round()}'),
      if (q.furnace > 0) t.lfSrcFurnace('${(q.furnace * 100).round()}'),
      if (q.fuel > 0) t.lfSrcFuel('${(q.fuel * 100).round()}'),
    ];
    final odds = q.quality.odds;
    return Semantics(
      label: t.lfSelectedRecipeLabel(r.name),
      child: KitCard(selected: true, padding: const EdgeInsets.symmetric(horizontal: 2), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        SizedBox(height: 30, child: Row(children: [
          gate && gr > 0
              ? Seal(all[gr].hanzi, size: 30, fontSize: 10.5)
              : GearSlot(size: 30, rarity: _frame(r.id), icon: itemIcon(r.id)),
          const SizedBox(width: 7),
          St(r.name, size: 15),
          const Spacer(),
          if (gate && gr > 0) mini(t.lfGateTag(realmAbbr(gr - 1), realmAbbr(gr)), kind: MiniKind.red)
          else mini(_kindName(t, r.kind)),
        ])),
        const SizedBox(height: 3),
        Padding(padding: const EdgeInsets.only(left: 37), child: Row(children: [
          mini(fmtSpan(t, q.seconds), icon: Glyph(CraftGlyphs.timer, size: 11, color: K.tan)),
          const SizedBox(width: 5),
          mini(t.lfLv('${r.level}')),
          const SizedBox(width: 5),
          mini(t.lfXpPlus(fmtInt(r.xp * (_batch.clamp(1, sim.furnaceDef.batch)))), kind: MiniKind.jade),
        ])),
        const SizedBox(height: 5),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final e in r.inputs.entries) ...[_ingredient(e.key, e.value * _batch.clamp(1, sim.furnaceDef.batch)), const SizedBox(width: 4)],
          const Spacer(),
          SizedBox(width: 92, child: Column(children: [
            ProgressRing(size: 62, disc: 27, r: 24, w: 5, value: q.chance, color: K.jade2, ticks: true,
                child: St('${(q.chance * 100).round()}%', size: 19, color: K.jade1)),
            const SizedBox(height: 2),
            St.thin(t.lfSuccess.toUpperCase(), size: 9, color: K.muted, spacing: 1),
            const SizedBox(height: 2),
            Text(_twoLines(sources), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: nunito(8.5, color: K.dim, height: 1.1)),
          ])),
        ]),
        const SizedBox(height: 4),
        Row(children: [
          SizedBox(width: 50, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: St.thin(t.lfQuality.toUpperCase(), size: 9, color: K.muted, spacing: 1))),
          const SizedBox(width: 6),
          Expanded(child: Semantics(label: t.lfQualityLabel(_p(odds[0]), _p(odds[1]), _p(odds[2]), _p(odds[3])),
              child: SegmentBar(shares: odds, fills: SegmentBar.quality))),
        ]),
        const SizedBox(height: 1),
        Padding(padding: const EdgeInsets.only(left: 56), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(t.lfLow(_p(odds[0])), style: baloo(9.5, color: const Color(0xFFC9C1D9), height: 1.2)),
          Text(t.lfMid(_p(odds[1])), style: baloo(9.5, color: K.jadeBar1, height: 1.2)),
          Text(t.lfHigh(_p(odds[2])), style: baloo(9.5, color: K.vioText, height: 1.2)),
          Text(t.lfPerfect(_p(odds[3])), style: baloo(9.5, color: K.goldEdge, height: 1.2)),
        ])),
        const SizedBox(height: 5),
        if (missingId != null) _missingLine(context, t, missingId, q.missing[missingId]!),
      ])),
    );
  }

  String _p(double f) => '${(f * 100).round()}';

  /// Splits the success sources over two lines like the board ("55 base · +1 lvl" / "+5 furnace").
  String _twoLines(List<String> s) => s.length <= 2 ? s.join(' · ') : '${s.take(2).join(' · ')}\n${s.skip(2).join(' · ')}';

  String _kindName(L10n t, String kind) => switch (kind) {
        'chance' => t.lfKindChance,
        'buff' => t.lfKindBuff,
        'combat' => t.lfKindCombat,
        'restore' => t.lfKindRestore,
        'body' => t.lfKindBody,
        _ => t.lfKindGate,
      };

  Widget _ingredient(String id, int need) {
    final have = sim.count(id);
    final miss = have < need;
    Widget slot = SizedBox(width: 46, height: 46, child: Stack(children: [
      Positioned.fill(child: KitImage(rarityFrame(SlotRarity.mortal))),
      Positioned(left: 46 * .17, top: 46 * .17, width: 46 * .66, height: 46 * .66, child: KitImage(Art.ui(itemIcon(id) ?? ''))),
    ]));
    if (miss) {
      // inset 2.5 px red ring + a 10 px red glow outside the slot (drawn behind it, like CSS's outer shadow)
      slot = Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),
            boxShadow: const [BoxShadow(color: Color(0xCCE0533D), blurRadius: 10)])))),
        ColorFiltered(colorFilter: saturate(.5), child: slot),
        Positioned(left: 2, top: 2, right: 2, bottom: 2, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0533D), width: 2.5))))),
      ]);
    }
    return SizedBox(width: 62, child: Column(children: [
      slot,
      const SizedBox(height: 3),
      St.thin('${fmtInt(have.toDouble())} / $need', size: 11, color: miss ? K.hp1 : K.jadeBar1),
      const SizedBox(height: 3),
      Text(itemName(id), textAlign: TextAlign.center, maxLines: 2, style: nunito(9, color: K.muted, height: 1)),
    ]));
  }

  /// "Need 1 Frost Qilin Horn · Frost Qilin, Frozen Abyss R3 ›": the first boss, map or node that yields it.
  Widget _missingLine(BuildContext context, L10n t, String id, int n) {
    String where = '';
    MapDef? map;
    for (final m in maps) {
      if (m.bossSig.containsKey(id)) {
        where = t.lfSourceBoss(monsters[m.boss]?.name ?? '', m.name, '${m.region}');
        map = m;
        break;
      }
    }
    if (map == null) {
      for (final m in maps) {
        if (m.materials.containsKey(id) || m.rareMaterials.containsKey(id)) {
          where = t.lfSourceMap(m.name, '${m.region}');
          map = m;
          break;
        }
      }
    }
    if (map == null) {
      final node = miningNodes.where((x) => x.ore == id && !x.m2).firstOrNull;
      if (node != null) where = t.lfSourceNode(node.name, '${node.level}');
      if (alchemyRecipes.containsKey(id)) where = t.lfSourceRecipe('${alchemyRecipes[id]!.level}');
    }
    // herbs grow in the Spirit Fields once they open (GC 1)
    final herb = herbDef(id);
    final fieldsSrc = herb != null && herb.id == id && g.sim.fieldsUnlocked;
    if (fieldsSrc) where = t.lfSourceFields('${herb.level}');
    return Pressable(
      sink: 0,
      semantics: t.lfMissingLabel('$n', itemName(id), where),
      onTap: () {
        g.audio.sfx('ui_tap');
        final path = fieldsSrc ? LifeRoutes.fields : map == null ? LifeRoutes.mining : '/map/stage/${map.n}';
        if (hasRoute(context, fieldsSrc ? LifeRoutes.fields : map == null ? LifeRoutes.mining : '/map/stage/:m')) GoRouter.of(context).push(path);
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
        decoration: BoxDecoration(color: const Color(0x8C5A0A04), borderRadius: BorderRadius.circular(9),
            border: Border.all(color: const Color(0xFFE0533D), width: 1.5)),
        child: Row(children: [
          Glyph(CraftGlyphs.alert, size: 14, color: K.hp1),
          const SizedBox(width: 6),
          Expanded(child: RichLineLite(t.lfNeedLine('$n', itemName(id), where), maxLines: 1, strong: K.cream,
              style: nunito(10, color: K.cream, height: 1.2))),
          const SizedBox(width: 6),
          const Glyph(GlyphDef(strokes: ['M9 5l7 7-7 7'], width: 3.2), size: 16),
        ]),
      ),
    );
  }

  // ------------------------------------------------------------------ queue
  Widget _queueStrip(L10n t, WorkerView? v, int? slot) {
    final q = v?.queue ?? const <Job>[];
    final eta = slot == null ? null : sim.queueEtaSeconds(slot);
    Widget chip(Job j, {bool first = false}) {
      final txt = j.target == null ? (first ? '${j.done}' : '∞') : first ? '${j.done} / ${j.target}' : '×${j.target}';
      return mini(txt, kind: first ? MiniKind.red : MiniKind.plain, height: 16, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0),
          icon: KitImage(Art.ui(itemIcon(j.id) ?? ''), width: 12, height: 12));
    }

    return Semantics(
      label: t.lfQueueStripLabel('${q.length}', '$workerQueueMax'),
      child: DarkWell(radius: 10, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Row(children: [
        St.thin(t.lfQueueOfMax('${q.length}', '$workerQueueMax').toUpperCase(), size: 9, color: K.muted, spacing: 1),
        const SizedBox(width: 6),
        for (var i = 0; i < q.length && q[i].skill == 'alchemy'; i++) ...[
          if (i > 0) ...[const Glyph(GlyphDef(strokes: ['M9 5l7 7-7 7'], width: 3.5), size: 10, color: K.dim), const SizedBox(width: 6)],
          chip(q[i], first: i == 0),
          const SizedBox(width: 6),
        ],
        const Spacer(),
        if (eta != null) St.thin(t.lfEndsIn(fmtSpan(t, eta)), size: 11, color: K.goldEdge),
      ]))),
    );
  }

  // ------------------------------------------------------------------ actions
  void _brew(L10n t, int? slot, AlchemyRecipe r, int batch, bool can, bool locked, int missing) {
    if (locked) return lifeToast(g, t.lfNeedsAlchemy('${r.level}'));
    if (!can) return lifeToast(g, (missing == 1 ? t.lfMissingOne : t.lfMissingMany('$missing')));
    if (slot == null) return lifeToast(g, t.lfAllBusy);
    final cur = g.state.workers.length > slot ? g.state.workers[slot].job : null;
    if (cur?.skill == 'alchemy' && cur!.id == r.id) return lifeToast(g, t.lfAlreadyBrewing(r.name), sfx: 'ui_tap');
    g.act((sm) => sm.startAlchemy(slot, r.id, count: _repeat ? null : 1, batch: batch), sfx: 'ui_confirm');
  }

  void _queue(L10n t, int? slot, AlchemyRecipe r, int batch, bool locked) {
    if (locked) return lifeToast(g, t.lfNeedsAlchemy('${r.level}'));
    if (slot == null) return lifeToast(g, t.lfAllBusy);
    final idle = g.state.workers.length <= slot || g.state.workers[slot].idle;
    final ok = idle
        ? sim.startAlchemy(slot, r.id, count: _repeat ? null : 1, batch: batch)
        : sim.startAlchemy(slot, r.id, count: _repeat ? null : 1, batch: batch, queue: true);
    lifeToast(g, ok ? t.lfQueuedToastShort(r.name) : t.lfQueueFull('$workerQueueMax'), sfx: ok ? 'ui_confirm' : 'ui_error');
  }
}

// ------------------------------------------------------------------ the brew glyph (32-unit viewBox)
class _BrewGlyph extends CustomPainter {
  final Color body;
  _BrewGlyph(this.body);
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 32);
    final stroke = Paint()
      ..color = K.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final pot = svgPath('M7 13h18l-2 9a3 3 0 0 1-3 2H12a3 3 0 0 1-3-2z');
    c.drawPath(pot, Paint()..color = body);
    c.drawPath(pot, stroke);
    c.drawPath(svgPath('M5 13h22M12 9c0-2 2-2 2-4M18 9c0-2 2-2 2-4'), stroke);
    c.drawPath(svgPath('M8 24l-2 4M24 24l2 4'), stroke);
    c.restore();
  }

  @override
  bool shouldRepaint(_BrewGlyph o) => o.body != body;
}

// ------------------------------------------------------------------ the cauldron (the board's inline SVG)
const _br = LinG([(0, Color(0xFFE8B657)), (.45, Color(0xFF8A5A1E)), (1, Color(0xFF3A2410))], x2: 1, y2: 1);
const _br2 = LinG([(0, Color(0xFFFFE7A0)), (.5, Color(0xFFC08A2E)), (1, Color(0xFF5A3A10))]);
const _stone = LinG([(0, Color(0xFF8E8296)), (1, Color(0xFF3E3448))]);
const _fire = RadG([(0, Color(0xFFFFF6C8)), (.35, Color(0xFFFFA020)), (.75, Color(0xFFE8301A)), (1, Color(0x00E8301A))], cy: 1, r: .9);
const _mouth = RadG([(0, Color(0xFFFFF2A0)), (.6, Color(0xFFFF8A20)), (1, Color(0xFF8A2A08))], cy: .6, r: .6);

final _hearth = <Shape>[
  Shape(ellipsePath(195, 206, 120, 14), fill: const Color(0xFF120604), opacity: .6),
  const Shape('M90 186 Q195 170 300 186 L292 206 Q195 222 98 206Z', fill: _stone, stroke: K.rose, width: 2.5, roundJoin: true),
  const Shape('M104 190 h30 M150 186 h40 M240 186 h38', stroke: Color(0xFFC9BFD0), width: 2, round: true, opacity: .5),
];
const _flames = <Shape>[
  Shape('M150 192 C146 170 162 160 160 142 C172 154 176 164 174 174 C182 166 180 154 188 146 C196 162 204 166 206 150 C218 164 222 176 216 192Z',
      fill: _fire),
  Shape('M168 192 C166 180 176 176 178 166 C184 174 186 180 184 186 C190 182 192 176 196 170 C202 180 202 186 200 192Z',
      fill: Color(0xFFFFF6C8), opacity: .85),
];
final _pot = <Shape>[
  const Shape('M128 182 L142 136 M262 182 L248 136 M195 192 L195 150', stroke: K.rose, width: 12, round: true),
  const Shape('M128 182 L142 136 M262 182 L248 136 M195 192 L195 150', stroke: _br, width: 7, round: true),
  const Shape('M112 66 C104 120 128 160 195 160 C262 160 286 120 278 66 Z', fill: _br, stroke: K.rose, width: 3, roundJoin: true),
  const Shape('M124 78 C120 118 142 148 195 148', stroke: K.goldEdge, width: 3, round: true, opacity: .55),
  const Shape('M116 92 Q195 108 274 92', stroke: K.rose, width: 9, round: true),
  const Shape('M116 92 Q195 108 274 92', stroke: _br2, width: 6, round: true),
  for (final (x, y, r) in const [(160.0, 100.0, 3.0), (195.0, 104.0, 3.4), (230.0, 100.0, 3.0)])
    Shape(circlePath(x, y, r), fill: const Color(0xFF3A2410), stroke: K.goldEdge, width: 1, opacity: .9),
  const Shape('M148 98 q6 -6 12 0 M184 102 q5 -6 11 0 M220 98 q6 -6 12 0', stroke: K.goldEdge, width: 1.6, round: true, opacity: .8),
  Shape(ellipsePath(195, 66, 84, 16), fill: _br2, stroke: K.rose, width: 3),
  Shape(ellipsePath(195, 66, 68, 10), fill: _mouth, stroke: K.rose, width: 2),
  Shape(ellipsePath(180, 63, 20, 3), fill: K.gold1, opacity: .7),
  const Shape('M118 52 C100 40 96 70 112 74', stroke: K.rose, width: 10, round: true),
  const Shape('M118 52 C100 40 96 70 112 74', stroke: _br2, width: 6, round: true),
  const Shape('M272 52 C290 40 294 70 278 74', stroke: K.rose, width: 10, round: true),
  const Shape('M272 52 C290 40 294 70 278 74', stroke: _br2, width: 6, round: true),
  Shape(ellipsePath(150, 50, 56, 11), fill: _br2, stroke: K.rose, width: 3, rotate: -10, rcx: 150, rcy: 48),
  Shape(circlePath(150, 42, 7), fill: _br2, stroke: K.rose, width: 2.5, rotate: -10, rcx: 150, rcy: 48),
];

class _Cauldron extends StatelessWidget {
  const _Cauldron();
  @override
  Widget build(BuildContext context) => Looping(builder: (c, tm) {
        final b = Kf.breathe(tm);
        // flick: scaleY 1 -> 1.12, scaleX 1 -> .94 about the base of the fire (1.1 s)
        final k = Kf.wave(tm, 1.1);
        return Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 85, top: 20, child: Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale,
              child: const RadialGlow(width: 220, height: 220, colors: [Color(0x8CFF963C), Color(0x00FF963C)])))),
          ShapeArt(_hearth, viewBox: const Size(390, 224), width: 390, height: 224),
          Positioned.fill(child: Transform(
            alignment: const Alignment((183 / 195) - 1, (192 / 112) - 1),
            transform: Matrix4.diagonal3Values(1 - .06 * k, 1 + .12 * k, 1),
            child: const ShapeArt(_flames, viewBox: Size(390, 224), width: 390, height: 224),
          )),
          ShapeArt(_pot, viewBox: const Size(390, 224), width: 390, height: 224),
          for (final (i, e) in const [(214.0, 40.0, 2.4, 0.0), (236.0, 28.0, 1.8, .6), (252.0, 46.0, 2.0, 1.1), (170.0, 30.0, 1.6, 1.5)].indexed)
            Builder(builder: (_) {
              final tw = Kf.twinkle(tm, 1.9, e.$4);
              return Positioned(left: e.$1 - e.$3, top: e.$2 - e.$3, child: Opacity(opacity: tw.opacity, child: Transform.scale(scale: tw.scale,
                  child: Container(key: ValueKey(i), width: e.$3 * 2, height: e.$3 * 2,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: K.goldEdge)))));
            }),
          for (final (x, y, d) in const [(196.0, 34.0, 0.0), (214.0, 40.0, 1.4), (184.0, 44.0, 2.8)])
            Builder(builder: (_) {
              final p = Kf.phase(tm, 4.2, d);
              final e = Kf.easeOut(p);
              final op = p < .15 ? .75 * p / .15 : .75 * (1 - (p - .15) / .85);
              return Positioned(left: x + 14 * e, top: y - 110 * e, child: Opacity(opacity: reduceMotion(c) ? 0 : op.clamp(0.0, 1.0),
                  child: Transform.scale(scale: .5 + e, child: KitImage(Art.ui('kit/vfx/fx_smoke'), width: 34, height: 34))));
            }),
          const MoteLayer([Mote.red(160, 200, 0), Mote.red(230, 196, 1.3), Mote(195, 204, 2.6), Mote.red(120, 190, 3.6), Mote.red(270, 192, 4.2)]),
        ]);
      });
}
