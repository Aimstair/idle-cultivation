// Cooking (v1.0): no board of its own; 14-UI-Tutorial "Not drawn yet ... the other skill-detail screens
// (Woodcutting, Fishing, Cooking: same layout as Mining F41)". So this is F41's layout for a processing
// skill (with F42's ingredient pills): the Humble Hut's hearth, dimmed; header chip with the active meal
// and its timer; skill level, XP and "+35 / dish"; the selected recipe card (dish art, worker, cook time,
// burn chance, ingredients needed / owned, its buff or pet XP, XP per hour, the cook ring); the text-only
// switch Meals · Pet food; the recipe list (level, time, what it gives, owned; "Cooking now", "Queued";
// locked rows show the Cooking level they need); the mastery track; Eat, the big round Cook and Queue.
//
// Tap a recipe to select it; Cook puts the worker on it until the ingredients run out (tap again to
// stop); long-press a recipe to queue it. Eat eats the best meal in the bag (one meal at a time).

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart' show fmtCount;
import 'f41_mining.dart' show BigRingPainter, fmtSecs;
import 'life_common.dart';
import 'play_common.dart';
import 'skill_gather.dart' show masteryTrack;

/// The dish art of a recipe (meals: their item icon; pet food: the drawn dishes, content/life_skills.dart).
String cookIcon(String id) => petFoodIcon[id] ?? items[id]?.icon ?? 'screens/skill_cooking';

class CookingScreen extends StatefulWidget {
  final GameController g;
  const CookingScreen(this.g, {super.key});
  @override
  State<CookingScreen> createState() => _CookingScreenState();
}

class _CookingScreenState extends State<CookingScreen> {
  int _tab = 0; // 0 meals · 1 pet food
  String? _sel;
  bool _picked = false; // the running job was shown once (a tab switch must not jump back to it)
  GameController get g => widget.g;
  Sim get sim => g.sim;

  int get _slot {
    final m = sim.slotsOf('cooking');
    if (m.isNotEmpty) return m.first;
    for (var i = 0; i < sim.workerSlots; i++) {
      if (i >= g.state.workers.length || g.state.workers[i].idle) return i;
    }
    return 0;
  }

  List<CookRecipe> get _list => [for (final r in cookRecipes.values) if (r.isMeal == (_tab == 0)) r];

  /// The default pick: the highest open recipe of the tab the stock can cook, else the highest open one.
  CookRecipe _defaultPick() {
    final open = [for (final r in _list) if (sim.cookRecipeState(r) == 'open') r];
    if (open.isEmpty) return _list.first;
    return open.lastWhere((r) => sim.cookMissing(r).isEmpty, orElse: () => open.last);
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
          final job = v?.job?.skill == 'cooking' ? v!.job : null;
          if (!_picked && job != null) {
            _picked = true;
            _sel = job.id;
            _tab = cookRecipes[job.id]!.isMeal ? 0 : 1;
          }
          final sel = cookRecipes[_sel] != null && cookRecipes[_sel]!.isMeal == (_tab == 0) ? cookRecipes[_sel]! : _defaultPick();
          final lvl = sim.skillLevel('cooking');
          final into = sim.skillXpInto('cooking'), next = sim.skillXpToNext('cooking');
          final cookingSel = job != null && job.id == sel.id;
          final secs = cookingSel ? (v?.actionSeconds ?? 0) : sim.jobActionSeconds(Job('cooking', sel.id));
          final left = cookingSel ? (v?.actionLeft ?? secs) : secs;
          final prog = !cookingSel || secs <= 0 ? 0.0 : 1 - left / secs;
          final meal = sim.activeMeal;
          final list = _list;
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            ...lifeBackdrop('grounds/ground00a_humble_hut', dim: const Color(0x9C1E1010)),
            ...lifeHeader(context, g, seal: '烹饪', title: t.lfCookingTitle, backLabel: t.lfBackWorkers, toWorkers: true),
            // the active meal and its time left (one meal at a time)
            Positioned(right: 14, top: 20, child: Semantics(
              label: meal == null ? t.lfNoMealLabel : t.lfMealNowLabel(meal.name, fmtSpan(t, sim.mealLeft)),
              child: pill([
                KitImage(Art.ui(meal == null ? 'screens/skill_cooking' : cookIcon(meal.id)), width: 20, height: 20),
                // the dish and its time left (the name would run into the title: it is in the label and the card)
                if (meal == null)
                  Text(t.lfNoMeal, style: baloo(12, color: K.tanDim2, height: 1.2))
                else
                  Text.rich(TextSpan(children: [
                    TextSpan(text: '${t.lfMealChip} '),
                    TextSpan(text: fmtSpan(t, sim.mealLeft), style: const TextStyle(color: K.jadeBar1)),
                  ]), style: baloo(12, color: K.cream, height: 1.2)),
              ]),
            )),
            // skill level
            Positioned(left: 14, right: 14, top: 68, child: Row(children: [
              St(t.lfLv('$lvl'), size: 14, color: K.goldEdge),
              const SizedBox(width: 8),
              Expanded(child: thinBar(next <= 0 ? 1 : into / next, height: 11)),
              const SizedBox(width: 8),
              St.thin(t.lfXpOf(fmtCount(into), fmtCount(next)), size: 11, color: K.muted),
              const SizedBox(width: 8),
              mini(t.lfXpPerDish(fmtNum(sel.xp)), kind: MiniKind.gold),
            ])),
            Positioned(left: 10, right: 10, top: 90, height: 120, child: _card(t, slot, sel, job, left, prog)),
            Positioned(left: 0, right: 0, top: 218, child: Center(child: SegSwitch(
              height: 34,
              labels: [t.lfMeals, t.lfPetFood],
              selected: _tab,
              onSelect: (i) {
                g.audio.sfx('ui_tap');
                setState(() {
                  _tab = i;
                  _sel = null;
                });
              },
            ))),
            // the recipe list: 9 meals scroll inside the band F41 gives its nodes (262-614)
            Positioned(left: 10, right: 10, top: 262, height: 352, child: ClipRect(child: ListView(
              padding: EdgeInsets.zero,
              physics: const ClampingScrollPhysics(),
              children: [
                for (final r in list)
                  Padding(padding: const EdgeInsets.only(bottom: 2), child: SizedBox(height: 48, child: _row(t, slot, r, sel, job))),
              ],
            ))),
            // mastery track
            Positioned(left: 14, top: 622, child: St(t.lfMastery, size: 13)),
            Positioned(left: 80, top: 624, child: Text(t.lfPerksAt('$cookTwoLevel', '$cookLongLevel', '$cookFastLevel', '$cookChefLevel'),
                style: nunito(10, color: K.muted, height: 1.2))),
            Positioned(left: 46, right: 46, top: 664, child: thinBar(lvl / 100, height: 8)),
            ...masteryTrack(t, lvl, [
              (cookTwoLevel, t.lfPerkCookTwo('${(cookTwoChance * 100).round()}')),
              (cookLongLevel, t.lfPerkMealTime('${(cookLongBonus * 100).round()}')),
              (cookFastLevel, t.lfPerkCookFast('${((1 - cookFastMult) * 100).round()}')),
              (cookChefLevel, titleText(lifeSkill('cooking').title)),
            ]),
            // actions: Eat · Cook · Queue
            Positioned(left: 62, top: 738, child: _eatButton(t)),
            Positioned(left: 138, top: 704, child: IgnorePointer(child: CustomPaint(size: const Size(114, 114), painter: BigRingPainter(prog)))),
            Positioned(left: 147, top: 713, child: ActButton(
              tone: cookingSel ? ActTone.gold : ActTone.red,
              label: cookingSel ? t.lfCookingNow : t.lfCook,
              labelGap: 12,
              semantics: cookingSel ? t.lfCookOnLabel(sel.name, '${slot + 1}') : t.lfCookStartLabel(sel.name),
              onTap: () => _toggle(t, slot, sel, job),
              child: KitImage(Art.ui(cookIcon(sel.id)), width: 60, height: 60, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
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

  Widget _eatButton(L10n t) {
    final best = sim.bestMealInBag;
    return ActButton(
      label: t.lfEat,
      dim: best == null,
      semantics: best == null ? t.lfNoMealToEat : t.lfEatLabel(itemName(best)),
      onTap: () {
        if (best == null) return lifeToast(g, t.lfNoMealToEat);
        g.act((sm) => sm.eatMeal(best), sfx: 'ui_claim');
      },
      badge: best == null ? null : KitBadge('${sim.count(best)}'),
      child: best == null
          ? Glyph(CraftGlyphs.star, size: 24, color: K.tanDim2)
          : KitImage(Art.ui(cookIcon(best)), width: 32, height: 32),
    );
  }

  void _toggle(L10n t, int slot, CookRecipe r, Job? job) {
    if (job != null && job.id == r.id) {
      g.act((sm) => sm.removeJob(slot, 0), sfx: 'ui_tap');
      return;
    }
    final why = sim.jobBlockReason(Job('cooking', r.id));
    if (why != null) return lifeToast(g, why);
    final miss = sim.cookMissing(r);
    if (miss.isNotEmpty) {
      final e = miss.entries.first;
      return lifeToast(g, t.lfCookMissing('${e.value}', itemName(e.key)));
    }
    g.act((sm) => sm.startCooking(slot, r.id), sfx: 'ui_confirm');
  }

  void _showQueue(L10n t, WorkerView? v) {
    if (v == null || v.queue.isEmpty) return lifeToast(g, t.lfQueueEmpty, sfx: 'ui_tap');
    String name(Job j) => cookRecipes[j.id]?.name ?? gatherNode(j.id)?.name ?? alchemyRecipes[j.id]?.name ?? itemName(j.id);
    final names = [for (final j in v.queue) j.target == null ? name(j) : '${name(j)} ×${j.target! - j.done}'];
    lifeToast(g, t.lfQueueList('${v.queue.length}', '$workerQueueMax', names.join(' → ')), sfx: 'ui_tap');
  }

  /// "+15% ATK, 1 h" (the meal line of the item) or "+100 pet XP".
  String _gives(L10n t, CookRecipe r) {
    if (r.isMeal) return (items[r.id]?.desc ?? '').replaceFirst(RegExp(r'^[^·]+ · '), ''); // "Meal · " in any language
    final xp = petFoods.where((f) => f.id == r.id).firstOrNull?.xp ?? 0;
    return t.lfPetXp(fmtCount(xp));
  }

  Widget _card(L10n t, int slot, CookRecipe r, Job? job, double left, double prog) {
    final cooking = job != null && job.id == r.id;
    final rates = sim.jobRates(Job('cooking', r.id));
    final burn = sim.cookBurnChance(r);
    final state = sim.cookRecipeState(r);
    return Semantics(
      label: cooking ? t.lfCookOnLabel(r.name, '${slot + 1}') : t.lfSelectedRecipeLabel(r.name),
      child: KitCard(selected: true, padding: const EdgeInsets.symmetric(horizontal: 2), child: Row(children: [
        SizedBox(width: 60, height: 60, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: -6, top: -6, right: -6, bottom: -6, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
              child: const RadialGlow(width: 72, height: 72, colors: [Color(0x99FFC890), Color(0x00FFC890)]))))),
          GearSlot(size: 60, rarity: r.level >= 30 ? SlotRarity.spirit : SlotRarity.mortal, icon: cookIcon(r.id)),
          if (cooking) Positioned(left: -4, top: -4, child: cornerFlag(t.lfWorkerN('${slot + 1}'), tone: CornerTone.gold)),
        ])),
        const SizedBox(width: 9),
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(r.name, size: 15))),
            const SizedBox(width: 6),
            mini(t.lfRecipeLevel('${r.level}'), kind: state == 'open' ? MiniKind.plain : MiniKind.red),
          ]),
          const SizedBox(height: 2),
          RichLineLite(t.lfCookLine(fmtSecs(t, r.seconds), fmtSecs(t, sim.jobActionSeconds(Job('cooking', r.id))), fmtPctWhole(burn)),
              style: nunito(9.5, color: K.muted, height: 1.25), maxLines: 1),
          const SizedBox(height: 3),
          Semantics(
            label: t.lfNeedsLabel([for (final e in r.inputs.entries) '${itemName(e.key)} ${e.value} / ${sim.count(e.key)}'].join(', ')),
            child: Row(children: [
              for (final e in r.inputs.entries) ...[
                pill([
                  KitImage(Art.ui(itemIcon(e.key) ?? 'items/materials/beast_core'), width: 16, height: 16),
                  pillText('${e.value}', color: sim.count(e.key) >= e.value ? K.goldEdge : K.hp1, size: 11),
                  Text('/ ${fmtCount(sim.count(e.key).toDouble())}', style: nunito(9.5, color: K.dim, height: 1)),
                ], height: 22, padding: const EdgeInsets.fromLTRB(4, 0, 6, 0), gap: 3),
                const SizedBox(width: 4),
              ],
            ]),
          ),
          const SizedBox(height: 3),
          Row(children: [
            Flexible(child: mini(_gives(t, r), kind: r.isMeal ? MiniKind.cyan : MiniKind.violet)),
            const SizedBox(width: 4),
            mini(t.lfXpPerHour(fmtK(rates.xpPerHour))),
          ]),
        ])),
        const SizedBox(width: 4),
        ProgressRing(size: 54, disc: 22, r: 20, w: 4.5, value: prog, color: K.lac1,
            child: St.thin(cooking ? fmtClock(t, left) : '—', size: 12, color: K.hpText)),
      ])),
    );
  }

  Widget _row(L10n t, int slot, CookRecipe r, CookRecipe sel, Job? job) {
    final state = sim.cookRecipeState(r);
    final open = state == 'open';
    final now = job?.id == r.id;
    final w = slot < g.state.workers.length ? g.state.workers[slot] : null;
    final queued = w?.queue.skip(1).where((j) => j.skill == 'cooking' && j.id == r.id).firstOrNull;
    final meta = t.lfCookMeta('${r.level}', fmtSecs(t, r.seconds), _gives(t, r));
    final owned = sim.count(r.id);
    final row = Row(children: [
      SizedBox(width: 28, height: 28, child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: KitImage(rarityFrame(open && r.level >= 30 ? SlotRarity.spirit : SlotRarity.mortal))),
        Positioned(left: 3, top: 3, width: 22, height: 22, child: KitImage(Art.ui(cookIcon(r.id)), filter: open ? null : grayBright(1, .5))),
        if (!open) Positioned(left: 6, top: 6, child: KitImage(Art.ui('kit/map/lock_badge'), width: 16, height: 16, filter: grayBright(1, .5))),
      ])),
      const SizedBox(width: 8),
      Expanded(child: OverflowBox(maxHeight: 40, alignment: Alignment.center, child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: 16, child: Row(children: [
          Flexible(child: St(r.name, size: 12.5, color: open ? K.white : K.tanDim2)),
          if (now) ...[
            const SizedBox(width: 5),
            mini(t.lfCookingNowChip, kind: MiniKind.jade, height: 15, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0)),
          ],
          if (!now && queued != null) ...[
            const SizedBox(width: 5),
            mini(t.lfQueuedChip, kind: MiniKind.cyan, height: 15, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0)),
          ],
        ])),
        const SizedBox(height: 1),
        Text(meta, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: nunito(9.5, color: K.muted, height: 1.2)),
      ]))),
      const SizedBox(width: 8),
      switch (state) {
        'sealed' => mini(t.lfOpensLaterShort, color: K.tanDim2),
        'locked' => mini(t.lfCookingLevel('${r.level}'), color: K.goldEdge),
        _ => St.thin(t.lfOwnedN(fmtCount(owned.toDouble())), size: 11, color: owned > 0 ? K.jadeBar1 : K.dim),
      },
    ]);
    return Pressable(
      sink: 0,
      semantics: open ? t.lfCookRowLabel(r.name, '${r.level}', _gives(t, r), '$owned') : t.lfCookRowLockedLabel(r.name, '${r.level}'),
      onTap: () {
        g.audio.sfx('ui_tap');
        setState(() => _sel = r.id);
        if (!open) lifeToast(g, sim.jobBlockReason(Job('cooking', r.id)) ?? t.lfCookingLevel('${r.level}'));
      },
      child: GestureDetector(
        onLongPress: !open ? null : () {
          final ok = g.sim.startCooking(slot, r.id, queue: true);
          lifeToast(g, ok ? t.lfQueuedToastShort(r.name) : t.lfQueueFull('$workerQueueMax'), sfx: ok ? 'ui_confirm' : 'ui_error');
        },
        child: Opacity(opacity: open ? 1 : .8,
            child: KitCard(selected: r.id == sel.id || now, padding: const EdgeInsets.symmetric(horizontal: 2), child: row)),
      ),
    );
  }
}
