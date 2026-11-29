// F34 Bag: a 1:1 port of design/screens/F34_Bag.dc.html (390 x 844). Header: slots used ("62 / 90
// slots", tap to buy +10 slots with Jade) and the sort button (newest · rarity · slot). Tabs Gear ·
// Materials · Pills · Eggs; the grid with rarity frames, + levels, E (equipped), NEW tags and locks;
// the auto-salvage strip (tap to switch it on or off once unlocked); the selected item's card with
// its stats vs equipped and Equip · Details (F32) · Salvage, and the lock.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../modals/f32_item_compare.dart';
import '../vm/gear_vm.dart';
import 'character_common.dart';

class F34Bag extends StatefulWidget {
  final GameController g;
  const F34Bag(this.g, {super.key});
  @override
  State<F34Bag> createState() => _F34BagState();
}

const _sorts = ['newest', 'rarity', 'slot'];

class _F34BagState extends State<F34Bag> {
  int _tab = 0; // Gear, Materials, Pills, Eggs
  String _sort = 'newest';
  int? _sel;
  int? _card; // F32 open for this uid
  bool _buy = false; // bag-slot purchase card

  GameController get g => widget.g;
  Sim get sim => g.sim;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return CharacterPage(
      g: g,
      tab: CharTab.bag,
      title: t.chBagTitle,
      seal: '行囊',
      dim: .66,
      body: (c, vm) => _body(c, vm, t),
      modal: (c, vm) {
        if (_buy) return Positioned.fill(child: _buyCard(t));
        final it = _card == null ? null : sim.itemByUid(_card!);
        if (it == null) return null;
        return Positioned.fill(child: ItemCompareCard(g: g, vm: vm, item: it, onClose: () {
          g.audio.sfx('ui_close');
          setState(() => _card = null);
        }));
      },
    );
  }

  List<Item> _items(GearVm vm) => switch (_tab) {
        0 => vm.sortedGear(_sort),
        1 => [for (final i in g.state.bag) if (i.def.kind == ItemKind.material) i],
        2 => [for (final i in g.state.bag) if (i.def.kind == ItemKind.pill) i],
        _ => [for (final i in g.state.bag) if (eggTierOf(i.def.id) > 0) i], // spirit-beast eggs (content/pets.dart)
      };

  List<Widget> _body(BuildContext context, GearVm vm, L10n t) {
    final list = _items(vm);
    var sel = _sel == null ? null : sim.itemByUid(_sel!);
    if (sel != null && !list.contains(sel)) sel = null;
    sel ??= list.where((i) => !vm.equipped(i)).firstOrNull ?? list.firstOrNull;
    final used = sim.bagUsed, cap = sim.bagCapacity;
    return [
      // capacity (tap: +10 slots for Jade)
      Positioned(right: 62, top: 16, width: 108, child: Pressable(
        sink: 0,
        semantics: t.chBagSlotsLabel('$used', '$cap'),
        onTap: () {
          g.audio.sfx('ui_open');
          setState(() => _buy = true);
        },
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: '$used', style: const TextStyle(color: K.goldEdge)),
            TextSpan(text: ' / ${t.chSlotsOf('$cap')}'),
          ]), style: baloo(12).copyWith(shadows: KOutline.thin)),
          const SizedBox(height: 3),
          KitBar(cap == 0 ? 0 : used / cap, height: 9),
        ]),
      )),
      // sort
      Positioned(right: 14, top: 14, child: Pressable(
        semantics: t.chSortLabel(_sortName(t)),
        onTap: () {
          g.audio.sfx('ui_toggle');
          setState(() => _sort = _sorts[(_sorts.indexOf(_sort) + 1) % _sorts.length]);
          toast(g, t.chSortedBy(_sortName(t)), sfx: 'ui_tap');
        },
        child: const Medallion(size: 44, child: Glyph(Glyphs.sort, size: 22)),
      )),
      // tabs
      Positioned(left: 14, top: 68, child: TextTabs(selected: _tab, tabs: [
        TextTab(t.chTabGear), TextTab(t.chTabMaterials, fontSize: 12.5), TextTab(t.chTabPills), TextTab(t.chTabEggs),
      ], onSelect: (i) {
        g.audio.sfx('ui_tab');
        setState(() {
          _tab = i;
          _sel = null;
        });
      })),
      // grid
      Positioned(left: 10, right: 10, top: 104, height: _autoTop - charBoxGap - 104, child: Semantics(label: t.chGridLabel('${list.length}'), child: KitWindow(
        child: Transform.translate(offset: const Offset(0, -2), child: _tab == 3 && list.isEmpty
            ? Center(child: bodyText(t.chEggsEmpty('${realms[unlockById('pets').realm].name} 1'), size: 12, align: TextAlign.center))
            // the top padding keeps the first row's E / NEW / lock badges (they sit above their slots) inside the clip
            : SingleChildScrollView(physics: const ClampingScrollPhysics(), padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: _grid(vm, t, list, sel, used, cap))),
      ))),
      // auto-salvage
      Positioned(left: 10, right: 10, top: _autoTop, height: _autoH, child: _autoSalvage(vm, t)),
      // selected item
      if (sel != null) Positioned(left: 10, right: 10, top: _selTop, height: _selH, child: _selected(vm, t, sel)),
    ];
  }

  // bottom up from the sub-nav, charGap between the sections on screen
  static const _selH = 149.0, _autoH = 52.0;
  static const _selTop = charFramedBottom - _selH;
  static const _autoTop = _selTop - charBoxGap - _autoH;

  String _sortName(L10n t) => switch (_sort) { 'rarity' => t.chSortRarity, 'slot' => t.chSortSlot, _ => t.chSortNewest };

  Widget _grid(GearVm vm, L10n t, List<Item> list, Item? sel, int used, int cap) {
    final cells = <Widget>[for (final it in list) _cell(vm, t, it, it == sel)];
    if (_tab == 0) {
      for (var i = used; i < cap; i++) {
        cells.add(Semantics(label: t.chEmptySlot, child: const GearSlot(size: 58, rarity: SlotRarity.empty)));
      }
    }
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 5) {
      if (i > 0) rows.add(const SizedBox(height: 8));
      rows.add(Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        for (var j = i; j < i + 5; j++) j < cells.length ? cells[j] : const SizedBox(width: 58),
      ]));
    }
    if (rows.isEmpty) rows.add(Padding(padding: const EdgeInsets.only(top: 40), child: bodyText(t.chBagEmpty, size: 12, align: TextAlign.center)));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }

  Widget _cell(GearVm vm, L10n t, Item it, bool selected) {
    final eq = vm.equipped(it);
    return Pressable(
      sink: 0,
      semantics: t.chCellLabel(vm.name(it), it.enh > 0 ? ' +${it.enh}' : '', eq ? t.chEquippedWord : '', it.locked ? t.chLockedSuffix : ''),
      onTap: () {
        g.audio.sfx('ui_tap');
        setState(() => _sel = it.uid);
      },
      child: GearSlot(
        size: 58,
        rarity: GearVm.slotRarity(it.rarity),
        icon: it.def.icon,
        chip: it.isGear ? (it.enh > 0 ? '+${it.enh}' : null) : '×${it.count}',
        equipped: eq,
        equippedLabel: t.chEquippedShort,
        isNew: it.isNew && !selected,
        newLabel: t.chNewTag,
        locked: it.locked,
        selected: selected,
        shine: true,
        shineSeed: it.uid,
      ),
    );
  }

  Widget _autoSalvage(GearVm vm, L10n t) {
    final s = g.state;
    final unlocked = sim.autoSalvageUnlocked;
    final on = unlocked && s.autoSalvage['on'] == true;
    final maxR = (s.autoSalvage['maxRarity'] as num? ?? 1).toInt();
    final cur = tierOfRealm(s.realm);
    final tiers = s.autoSalvage['belowTier'] == true ? (cur <= 1 ? t.chTiersNone : cur == 2 ? 'T1' : 'T1–T${cur - 1}') : t.chTiersAll;
    final rule = unlocked ? t.chAutoSalvageRule(rarityNames[maxR], tiers)
        : t.chAutoSalvageLockedLine('${autoSalvageUnlockCount - s.manualSalvages}', '${s.manualSalvages}', '$autoSalvageUnlockCount');
    return Pressable(
      sink: 0,
      semantics: t.chAutoSalvageLabel(on ? t.chOn : t.chOff),
      onTap: () {
        if (!unlocked) {
          toast(g, rule);
          return;
        }
        g.act((sm) => sm.setAutoSalvage(on: !on), sfx: 'ui_toggle');
      },
      child: KitCard(padding: const EdgeInsets.symmetric(horizontal: 2), child: Row(children: [
        KitImage(Art.ui('items/drops/axe_iron'), width: 30, height: 30),
        const SizedBox(width: 8),
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            St.thin(t.chAutoSalvage, size: 12),
            const SizedBox(width: 4),
            if (unlocked)
              on ? Tag.jade(t.chOn, height: 15, fontSize: 9.5, padding: const EdgeInsets.symmetric(horizontal: 6))
                  : Tag(text: t.chOff, height: 15, fontSize: 9.5, padding: const EdgeInsets.symmetric(horizontal: 6))
            else
              Tag(text: t.chLockedWord, height: 15, fontSize: 9.5, padding: const EdgeInsets.symmetric(horizontal: 6), color: K.dim),
          ]),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: bodyText(rule, size: 10, color: K.tanDim2)),
        ])),
        const Glyph(Glyphs.chevronRight, size: 14),
      ])),
    );
  }

  Widget _statLine(GearVm vm, Item it, String k) {
    final v = it.stats[k] ?? it.affixes[k]!;
    final label = isMultStat(k) ? '${vm.compareName(it, k)} ${v.toStringAsFixed(2)}'
        : '${fmtStat(k, v)} ${vm.compareName(it, k).replaceFirst(RegExp(r'^[+−] ?'), '')}';
    final pos = vm.rollPos(it, k);
    final fill = switch (GearVm.rollTone(k)) {
      RollTone.violet => const [K.vio1, K.vio2],
      RollTone.jade => const [K.jade1, K.jade2],
      RollTone.cyan => const [K.qi1, K.qi2],
      RollTone.gold => const [K.goldEdge, K.goldDeep],
    };
    return SizedBox(height: 16, child: Row(children: [
      KitImage(GearVm.statIcon(k), width: 15, height: 15),
      const SizedBox(width: 4),
      Expanded(child: St.thin(label, size: 10.5, color: GearVm.statColor(k))),
      if (pos != null) Pips((pos * 5).round().clamp(0, 5), fill: fill),
    ]));
  }

  Widget _selected(GearVm vm, L10n t, Item it) {
    final eq = vm.equipped(it);
    final gear = it.isGear;
    final keys = gear ? [...it.stats.keys, ...it.affixes.keys].take(3).toList() : const <String>[];
    final top = gear && !eq ? vm.topDeltas(it) : (up: null, down: null);
    String chipText(StatDelta d) => d.status == 'new' ? '${vm.fmtV(d.key, d.next!)} ${vm.shortName(d.key)}'
        : d.status == 'lost' ? '−${vm.fmtV(d.key, d.cur!).replaceFirst(RegExp(r'^[+×]'), '')} ${vm.shortName(d.key)}'
        : '${vm.fmtDelta(d.key, d.delta)} ${vm.shortName(d.key)}';
    final sv = gear ? sim.salvageValue(it) : null;
    final block = gear ? sim.equipBlockReason(it) : null;
    final usable = it.def.hpPct > 0 || it.def.qiPct > 0 || it.defId == 'mending_pill' || it.defId == 'bandit_treasure_map' ||
        sim.isMeal(it.defId); // meals: Use = eat (sim/cooking.dart)
    return Semantics(label: t.chSelectedLabel(vm.name(it)), child: KitCard(
      selected: true,
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GearSlot(size: 56, rarity: GearVm.slotRarity(it.rarity), icon: it.def.icon, chip: gear ? null : '×${it.count}'),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                  child: St(vm.name(it), size: 15, color: gear ? GearVm.rarityColor(it.rarity) : K.cream))),
              if (gear) ...[
                const SizedBox(width: 6),
                Tag(text: t.chTierShort('${it.def.tier}')),
                const SizedBox(width: 6),
                Tag(text: t.chItemLevel('${it.ilvl}')),
              ],
              if (it.isNew) ...[const SizedBox(width: 6), NewTag(t.chNewTag)],
            ]),
            const SizedBox(height: 2),
            if (gear)
              for (final k in keys) ...[_statLine(vm, it, k), const SizedBox(height: 2)]
            else
              bodyText(it.def.desc.isEmpty ? t.chMaterialHint : it.def.desc, size: 10.5, maxLines: 3),
          ])),
          if (gear) ...[
            const SizedBox(width: 4),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              if (top.up != null)
                Tag(text: chipText(top.up!), border: K.jade2, color: K.jadeBar1, icon: const Glyph(Glyphs.arrowUp, size: 10, color: K.jadeBar1)),
              if (top.up != null) const SizedBox(height: 3),
              if (top.down != null)
                Tag(text: chipText(top.down!), border: const Color(0xFFE0533D), color: K.hp1,
                    icon: const Glyph(Glyphs.arrowDown, size: 10, color: K.hp1)),
              if (top.down != null) const SizedBox(height: 3),
              bodyText(eq ? t.chEquippedNote : t.chVsEquipped, size: 9.5, color: K.dim),
            ]),
          ],
        ]),
        const SizedBox(height: 4),
        if (gear)
          Row(children: [
            Expanded(flex: 72, child: BtnBox(height: 44, side: 12, tone: block != null && !eq ? BtnTone.off : BtnTone.primary,
                semantics: eq ? t.chUnequip : t.chEquip,
                onTap: () {
                  if (eq) {
                    g.act((sm) => sm.unequip(it.def.kind), sfx: 'ui_equip');
                  } else if (block != null) {
                    toast(g, t.chReqBlocked(realmNameOf(it.def.reqRealm)));
                  } else {
                    g.act((sm) => sm.equip(it.uid), sfx: 'ui_equip');
                  }
                },
                child: St(eq ? t.chUnequip : t.chEquip, size: 14, color: block != null && !eq ? K.muted : K.white))),
            const SizedBox(width: 5),
            Expanded(flex: 78, child: BtnBox(height: 44, side: 12, tone: BtnTone.dark, semantics: t.chDetails,
                onTap: () {
                  g.audio.sfx('ui_open');
                  setState(() => _card = it.uid);
                },
                child: gapRow([St(t.chDetails, size: 13), const Glyph(Glyphs.chevronRight, size: 12)]))),
            const SizedBox(width: 5),
            Expanded(flex: 133, child: BtnBox(height: 44, side: 12, tone: !eq && !it.locked ? BtnTone.red : BtnTone.off,
                semantics: t.chSalvageLabel(fmtInt(sv!.stones)),
                onTap: () {
                  if (eq || it.locked) {
                    toast(g, eq ? t.chSalvageEquipped : t.chSalvageLocked);
                    return;
                  }
                  g.act((sm) => sm.salvage(it.uid), sfx: 'loot_common');
                  setState(() => _sel = null);
                },
                child: gapRow([
                  St(t.chSalvage, size: 12.5, color: !eq && !it.locked ? K.white : K.muted),
                  KitImage(Art.ui('hub/cur_stone'), width: 18, height: 18),
                  St(fmtInt(sv.stones), size: 12, color: K.goldEdge),
                ], gap: 3))),
            const SizedBox(width: 5),
            Pressable(
              onTap: () => g.act((sm) => sm.toggleLock(it.uid), sfx: 'ui_toggle'),
              semantics: t.chLockItemLabel,
              child: Medallion(size: 44, tone: it.locked ? MedTone.gold : MedTone.dark,
                  child: Glyph(Glyphs.lock, size: 20, color: it.locked ? K.rose : K.goldEdge)),
            ),
          ])
        else
          Row(children: [
            Expanded(child: BtnBox(height: 44, side: 12, tone: usable ? BtnTone.primary : BtnTone.off,
                semantics: t.chUseItem,
                onTap: usable
                    ? () => g.act((sm) {
                          if (!sm.useItem(it.defId)) sm.notice('error', t.chCannotUseNow);
                        }, sfx: 'ui_claim')
                    : null,
                child: St(t.chUseItem, size: 14, color: usable ? K.white : K.muted))),
          ]),
      ]),
    ));
  }

  Widget _buyCard(L10n t) {
    final price = sim.nextBagBuyPrice;
    void close() {
      g.audio.sfx('ui_close');
      setState(() => _buy = false);
    }

    return ModalScroll(
      width: 320,
      onClose: close,
      closeLabel: t.chClose,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        St(t.chBagExpandTitle, size: 17, color: K.goldEdge),
        const SizedBox(height: 8),
        bodyText(price == null ? t.chBagFullyExpanded : t.chBagExpandBody('$bagPerBuy', '${sim.bagCapacity + bagPerBuy}'), size: 12.5,
            align: TextAlign.center, color: K.cream),
        const SizedBox(height: 12),
        if (price != null)
          BtnBox(width: 220, height: 48, semantics: t.chBagExpandBuy('$price'),
              onTap: () {
                if (g.state.jade < price) {
                  toast(g, t.chNeedJade('${price - g.state.jade}'));
                  return;
                }
                g.act((sm) => sm.buyBagSlots(), sfx: 'ui_purchase');
                setState(() => _buy = false);
              },
              child: gapRow([St(t.chBagExpandAction('$bagPerBuy'), size: 15), KitImage(Art.ui('hub/cur_jade'), width: 20, height: 20),
                St('$price', size: 15)], gap: 5)),
      ]),
    );
  }
}
