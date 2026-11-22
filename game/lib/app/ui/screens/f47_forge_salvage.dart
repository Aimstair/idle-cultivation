// F47 Forge · Salvage: a 1:1 port of design/screens/F47_ForgeSalvage.dc.html (in the Forge shell of
// f43_forge.dart). The picked pieces piled on the anvil (two behind, the last pick in front, a ×N
// chip); what the heap is worth over the anvil; the Bag's gear to pick from (equipped pieces stay
// out, locked ones are shown sealed); "You get back" (items, XP, stones, Refining Stones, ores) with
// the rules behind an info button; the Confirm Earth+ switch and the Auto-salvage chip (sealed until
// 200 hand salvages); returns per rarity and the rule; Select all · Salvage ×N · Filters (which rarities
// Select all picks, info_sheets.dart).

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../info_sheets.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart';
import '../vm/life_fixture.dart';
import 'f43_forge.dart';
import 'life_common.dart';

class F47ForgeSalvage extends StatefulWidget {
  final GameController g;
  final ValueChanged<int> onTab;
  const F47ForgeSalvage(this.g, {super.key, required this.onTab});
  @override
  State<F47ForgeSalvage> createState() => _F47ForgeSalvageState();
}

class _F47ForgeSalvageState extends State<F47ForgeSalvage> {
  final List<int> _pick = []; // in pick order
  /// Filters: the rarities Select all picks (kept for the session; Spirit and below by default).
  static Set<Rarity> _filter = {Rarity.mortal, Rarity.spirit};
  bool _confirmEarth = true, _armed = false, _seeded = false;
  GameController get g => widget.g;
  Sim get sim => g.sim;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final vm = GearVm(g, t);
          final bag = [for (final it in g.state.bag) if (it.isGear && !sim.isKept(it.uid)) it]; // loadout pieces are kept
          if (!_seeded) {
            _seeded = true;
            final fx = LifeFixture.of(g);
            if (fx != null) _pick.addAll([for (final i in fx.salvagePicks) if (i < bag.length) bag[i].uid]);
          }
          _pick.removeWhere((u) => !bag.any((b) => b.uid == u && !b.locked));
          final picked = [for (final u in _pick) sim.itemByUid(u)!];
          final p = sim.salvagePreview(_pick);
          return ForgeShell(
            g: g,
            tab: 3,
            onTab: widget.onTab,
            xpLine: t.lfXpAStrike(fmtNum(forgeXpEnhance)),
            onAnvil: _pile(picked),
            body: [
              Positioned(left: 0, right: 0, top: 138, child: Semantics(
                label: t.lfHeapLabel('${p.items}', fmtInt(p.stones), '${p.refining}'),
                child: p.items == 0
                    ? Center(child: St(t.lfPickToSalvage, size: 18, color: K.goldEdge))
                    : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        KitImage(Art.ui('hub/cur_stone'), width: 30, height: 30, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
                        const SizedBox(width: 5),
                        St('+${fmtInt(p.stones)}', size: 28, color: K.goldEdge),
                        const SizedBox(width: 14),
                        KitImage(Art.ui('items/materials/refining_stone'), width: 28, height: 28, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
                        const SizedBox(width: 5),
                        St('+${p.refining}', size: 24, color: K.jade1),
                      ]),
              )),
              // the bag
              const Positioned(left: 10, right: 10, top: 338, height: 134, child: DarkWell()),
              Positioned(left: 22, top: 344, child: St.thin(t.lfBagPick.toUpperCase(), size: 9.5, color: K.muted, spacing: 1)),
              Positioned(right: 18, top: 342, child: mini(t.lfBagSlots('${bag.length}', '${sim.bagUsed}', '${sim.bagCapacity}'),
                  color: K.muted, height: 16, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0))),
              Positioned(left: 12, right: 12, top: 356, height: 112, child: ClipRect(child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                child: Wrap(spacing: (350 - 6 * 44) / 5, runSpacing: 12, children: [for (final it in bag) _slot(t, vm, it)]),
              ))),
              // what you get back
              Positioned(left: 10, right: 10, top: 484, height: 88, child: Semantics(
                label: t.lfReturnsLabel('${p.items}'),
                child: KitCard(padding: const EdgeInsets.symmetric(horizontal: 2), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Transform.translate(offset: const Offset(0, -2), child: SizedBox(height: 32, child: Row(children: [
                    St(t.lfYouGetBack, size: 14),
                    const SizedBox(width: 6),
                    mini(t.lfItemsN('${p.items}'), kind: MiniKind.gold, height: 16, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0)),
                    const SizedBox(width: 6),
                    mini(t.lfXpPlus(fmtNum(p.xp)), height: 16, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0)),
                    const Spacer(),
                    Transform.translate(offset: const Offset(8, 0), child: infoButton(g, t.lfSalvageInfo, t.lfSalvageInfoLabel)),
                  ]))),
                  const SizedBox(height: 4),
                  Row(children: [
                    pill([KitImage(Art.ui('hub/cur_stone'), width: 20, height: 20), pillText(fmtInt(p.stones), color: K.goldEdge)], height: 26),
                    const SizedBox(width: 6),
                    pill([KitImage(Art.ui('items/materials/refining_stone'), width: 20, height: 20), pillText('${p.refining}', color: K.goldEdge)],
                        height: 26),
                    for (final e in p.ores.entries) ...[
                      const SizedBox(width: 6),
                      pill([
                        KitImage(Art.ui(itemIcon(e.key) ?? ''), width: 20, height: 20),
                        pillText('${e.value}', color: K.goldEdge),
                        Text(t.lfTierOre('${oreByTier.indexOf(e.key).clamp(1, 3)}'), style: nunito(10, color: K.dim, height: 1)),
                      ], height: 26, padding: const EdgeInsets.fromLTRB(6, 0, 8, 0)),
                    ],
                  ]),
                ])),
              )),
              // Confirm Earth+ · Auto-salvage
              Positioned(left: 10, right: 10, top: 582, height: 44, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Flexible(child: Pressable(
                  sink: 0,
                  semantics: t.lfConfirmEarthLabel(_confirmEarth ? t.lfOn : t.lfOff),
                  onTap: () {
                    g.audio.sfx('ui_toggle');
                    setState(() => _confirmEarth = !_confirmEarth);
                  },
                  child: _chip([
                    KitImage(Art.ui('kit/rarity/rarity_earth'), width: 18, height: 18),
                    Text(t.lfConfirmEarth, style: baloo(11.5, color: K.cream, height: 1.2)),
                    toggleArt(_confirmEarth, width: 40, height: 20),
                  ]),
                )),
                const SizedBox(width: 6),
                Flexible(child: Pressable(
                  sink: 0,
                  semantics: sim.autoSalvageUnlocked ? t.lfAutoSalvageLabel(g.state.autoSalvage['on'] == true ? t.lfOn : t.lfOff)
                      : t.lfAutoSalvageLockedLabel('${g.state.manualSalvages}', '$autoSalvageUnlockCount'),
                  onTap: () {
                    if (!sim.autoSalvageUnlocked) {
                      return lifeToast(g, t.lfAutoSalvageToast('${g.state.manualSalvages}', '$autoSalvageUnlockCount'));
                    }
                    g.act((sm) => sm.setAutoSalvage(on: sm.s.autoSalvage['on'] != true), sfx: 'ui_toggle');
                  },
                  child: sim.autoSalvageUnlocked
                      ? _chip([
                          Text(t.lfAutoSalvage, style: baloo(11.5, color: K.cream, height: 1.2)),
                          toggleArt(g.state.autoSalvage['on'] == true, width: 40, height: 20),
                        ])
                      : _chip([
                          KitImage(Art.ui('kit/map/lock_badge'), width: 16, height: 16),
                          Text(t.lfAutoSalvageCount('${g.state.manualSalvages}', '$autoSalvageUnlockCount'),
                              style: baloo(11.5, color: K.tanDim2, height: 1.2)),
                        ], locked: true),
                )),
              ])),
              Positioned(left: 10, right: 10, top: 634, child: NoteBand(
                width: 370,
                height: 62,
                label: t.lfPerItem,
                row: [
                  for (final (r, kind) in const [(Rarity.mortal, MiniKind.mortal), (Rarity.spirit, MiniKind.cyan), (Rarity.earth, MiniKind.jade)])
                    mini('${rarityNames[r.index]} ${fmtInt(_perItem(picked, r))}', kind: kind),
                ],
                text: t.lfSalvageRule('${(salvageHeavenDaoChance * 100).round()}'),
              )),
              // actions
              Positioned(left: 62, top: 734, child: ActButton(
                label: t.lfSelectAll,
                semantics: t.lfSelectAllLabel,
                onTap: () => _selectAll(bag),
                child: Glyph(CraftGlyphs.selectAll, size: 24),
              )),
              Positioned(left: 147, top: 708, child: ActButton(
                tone: p.items > 0 ? ActTone.red : ActTone.off,
                ready: p.items > 0,
                label: p.items > 0 ? t.lfSalvageN('${p.items}') : t.lfTabSalvage,
                labelSize: 16,
                semantics: t.lfSalvageLabel('${p.items}', fmtInt(p.stones), '${p.refining}'),
                onTap: () => _salvage(t, p),
                child: ShapeArt(_binGlyph, viewBox: const Size(64, 64), width: 56, height: 56),
              )),
              Positioned(left: 276, top: 734, child: ActButton(
                label: t.lfFilters,
                semantics: t.lfFiltersLabel,
                onTap: () => showSalvageFilters(context, g, _filter, {
                  for (final r in Rarity.values) r: bag.where((it) => !it.locked && it.rarity == r).length,
                }, (f) => setState(() => _filter = f)),
                child: Glyph(CraftGlyphs.filter, size: 24),
              )),
            ],
          );
        },
      );

  /// Spirit Stones one piece of [r] returns: a picked piece's value, else the value at your tier.
  double _perItem(List<Item> picked, Rarity r) {
    final p = picked.where((i) => i.rarity == r).firstOrNull;
    if (p != null) return sim.salvageValue(p).stones;
    return salvageStones[r.index] * pow7(tierOfRealm(g.state.realm) - 1);
  }

  double pow7(int n) {
    var v = 1.0;
    for (var i = 0; i < n; i++) {
      v *= tierCostGrowth;
    }
    return v;
  }

  Widget _chip(List<Widget> children, {bool locked = false}) => Container(
        height: 32,
        padding: const EdgeInsets.fromLTRB(7, 0, 10, 0),
        decoration: BoxDecoration(
          gradient: KGrad.roseV,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: locked ? K.roseRim : K.goldRim, width: 1.5),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1)],
        ),
        child: FitRow(children: [
          for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(width: 6), c],
        ]),
      );

  /// The picked pieces on the anvil: the last pick in front (88 px, glowing), two earlier ones behind.
  List<Widget> _pile(List<Item> picked) {
    if (picked.isEmpty) return const [];
    final front = picked.last;
    final back = picked.length >= 2 ? picked.sublist(0, picked.length - 1).reversed.take(2).toList().reversed.toList() : <Item>[];
    Widget behind(Item it, double left, double deg) => Positioned(left: left, top: 52, child: Transform.rotate(angle: deg * 3.14159 / 180,
        child: KitImage(Art.ui(it.def.icon), width: 82, height: 82, filter: grayBright(0, .82), dropShadow: const Offset(0, 3), dropColor: K.shadow50)));
    return [
      if (back.isNotEmpty) behind(back.first, 100, -28),
      if (back.length > 1) behind(back[1], 208, 28),
      anvilPiece(front.def.icon, size: 88, left: 151, top: 66),
      Positioned(left: 224, top: 132, child: Container(
        height: 22,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(11), border: Border.all(color: K.goldEdge, width: 1.5),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1)]),
        child: Text('×${picked.length}', style: baloo(13, color: K.goldEdge, height: 20 / 13)),
      )),
    ];
  }

  Widget _slot(L10n t, GearVm vm, Item it) {
    final sel = _pick.contains(it.uid);
    return Pressable(
      sink: 0,
      semantics: it.locked ? t.lfSalvageLockedLabel(vm.name(it)) : t.lfSalvagePickLabel(vm.name(it), vm.rarityName(it.rarity), '${it.def.tier}'),
      onTap: () {
        if (it.locked) return lifeToast(g, t.lfLockedToast);
        g.audio.sfx('ui_tap');
        setState(() {
          _armed = false;
          sel ? _pick.remove(it.uid) : _pick.add(it.uid);
        });
      },
      child: GearSlot(
        size: 44,
        rarity: GearVm.slotRarity(it.rarity),
        icon: null,
        selected: sel,
        overlay: Stack(clipBehavior: Clip.none, children: [
          // GearSlot draws the empty frame for icon: null; the rarity frame goes over it
          Positioned.fill(child: KitImage(rarityFrame(GearVm.slotRarity(it.rarity)))),
          Positioned(left: 7, top: 7, width: 30, height: 30, child: KitImage(Art.ui(it.def.icon),
              filter: it.locked ? saturateBright(.6, .55) : null)),
          // `.gear>img+img` also places the lock badge over the icon (30 px at 7, 7), greyed with it
          if (it.locked) Positioned(left: 7, top: 7, child: KitImage(Art.ui('kit/map/lock_badge'), width: 30, height: 30,
              filter: saturateBright(.6, .55))),
          if (sel) const Positioned(left: -6, top: -6, child: _Check()),
          if (it.enh > 0) Positioned(right: -4, bottom: -4, child: countChip('+${it.enh}', size: 9.5)),
        ]),
      ),
    );
  }

  void _selectAll(List<Item> bag) {
    final cands = [for (final it in bag) if (!it.locked && _filter.contains(it.rarity)) it.uid];
    g.audio.sfx('ui_tap');
    setState(() {
      _armed = false;
      if (cands.every(_pick.contains)) {
        _pick.removeWhere(cands.contains);
      } else {
        for (final u in cands) {
          if (!_pick.contains(u)) _pick.add(u);
        }
      }
    });
  }

  void _salvage(L10n t, SalvagePreview p) {
    if (p.items == 0) return lifeToast(g, t.lfPickToSalvage);
    if (_confirmEarth && p.hasEarthPlus && !_armed) {
      setState(() => _armed = true);
      return lifeToast(g, t.lfConfirmEarthToast, sfx: 'ui_tap');
    }
    var n = 0;
    final uids = List.of(_pick);
    g.act((sm) => n = sm.salvageMany(uids), sfx: 'ui_confirm');
    setState(() {
      _pick.clear();
      _armed = false;
    });
    // the strip says how many; Spirit Stones and Refining Stones fly to the hero's counters (F71A)
    lifeToast(g, t.lfSalvaged('$n'), sfx: 'ui_confirm', tone: 'progress', gains: {'stones': p.stones, 'refining_stone': p.refining});
  }
}

class _Check extends StatelessWidget {
  const _Check();
  @override
  Widget build(BuildContext context) => Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [K.jade1, K.jade2, K.jade3], stops: [0, .55, 1]),
          border: Border.all(color: K.white, width: 2),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)],
        ),
        child: const Glyph(CraftGlyphs.tick, size: 11, color: Color(0xFF0E3A2C)),
      );
}

final _binGlyph = <Shape>[
  const Shape('M14 22h36l-4 30H18z', fill: K.gold1, stroke: K.rose, width: 3, roundJoin: true),
  const Shape('M22 30v16M32 30v16M42 30v16', stroke: Color(0xFFC07A3E), width: 3, round: true),
  const Shape('M10 22h44', stroke: K.rose, width: 4, round: true),
  const Shape('M26 14h12l2 8H24z', fill: K.gold1, stroke: K.rose, width: 3, roundJoin: true),
  const Shape('M50 8l1.5 3 3 1.5-3 1.5-1.5 3-1.5-3-3-1.5 3-1.5z', fill: K.white),
];
