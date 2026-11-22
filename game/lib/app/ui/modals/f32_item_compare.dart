// F32 Item compare: a 1:1 port of design/screens/F32_ItemCompare.dc.html. The item card over
// Equipment, the Bag or the Sword Pavilion: name, slot / tier / level / rarity tags, NEW, where it
// dropped, the realm requirement; the rolled stats with where each landed in the rarity range; the
// stat-by-stat comparison with the equipped piece (gained "new" and "lost" stats included); a plain
// verdict; Equip · Enhance +1 (price) · Salvage (what it returns) with the Lock and Reforge icons.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../screens/character_common.dart';
import '../vm/gear_vm.dart';

/// `.lbl.st.thin`: uppercase outlined small caps.
Widget lblSt(String text, {double size = 10, Color color = K.muted}) => St.thin(text.toUpperCase(), size: size, color: color, spacing: 1);

class ItemCompareCard extends StatelessWidget {
  final GameController g;
  final GearVm vm;
  final Item item;
  final VoidCallback onClose;
  /// Replaces the Equip / Enhance / Salvage rows (the Pavilion's preview shows a Buy row instead).
  final Widget? actions;
  const ItemCompareCard({super.key, required this.g, required this.vm, required this.item, required this.onClose, this.actions});

  L10n get t => vm.t;
  Sim get sim => g.sim;

  @override
  Widget build(BuildContext context) {
    final it = item;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: GestureDetector(onTap: () => KitSound.tap(onClose, 'ui_close'), child: const Bleed(child: ColoredBox(color: Color(0xB8100608))))), // the whole phone (kit/bleed.dart)
      Positioned(left: 12, top: 96, width: 366, height: 606, child: Semantics(
        container: true,
        label: t.chCompareLabel(vm.name(it)),
        child: KitWindow(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Transform.translate(offset: const Offset(0, -4), child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: _content(context, it),
          )),
        ),
      )),
      Positioned(left: 338, top: 92, child: RoundButton(RoundKind.close, onTap: onClose, semantics: t.chClose)),
    ]);
  }

  Widget _content(BuildContext context, Item it) {
    final acc = it.def.isAccessory;
    final eq = sim.equippedItem(it.def.kind);
    final isEq = sim.isEquipped(it.uid);
    final block = sim.equipBlockReason(it);
    final req = realmNameOf(it.def.reqRealm);
    final rolled = vm.rolledKeys(it);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // ---- header
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GearSlot(size: 72, rarity: GearVm.slotRarity(it.rarity), icon: it.def.icon, chip: it.enh > 0 ? '+${it.enh}' : null, chipFont: 11),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: St(vm.name(it), size: 19, color: GearVm.rarityColor(it.rarity))),
          const SizedBox(height: 4),
          Wrap(spacing: 4, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Tag(text: it.def.kind == ItemKind.sword ? vm.swordTypeName(it) : vm.slotName(it.def.kind)),
            Tag(text: t.chTierShort('${it.def.tier}')),
            Tag(text: t.chItemLevel('${it.ilvl}')),
            if (acc) Tag.gold(t.chStatsCount('${it.stats.length}')),
            if (it.isNew) NewTag(t.chNewTag),
          ]),
          const SizedBox(height: 4),
          if (it.src.isNotEmpty) bodyText(it.isNew ? t.chDroppedJustNow(it.src) : it.src, color: K.tanDim2),
          if (it.src.isNotEmpty) const SizedBox(height: 4),
          Row(children: [
            if (block == null) const Glyph(Glyphs.check, size: 12, color: K.jadeBar1),
            if (block == null) const SizedBox(width: 4),
            Flexible(child: bodyText(block == null ? t.chReqOk(req) : (it.def.kind == ItemKind.pendant && sim.s.realm >= it.def.reqRealm
                ? t.chPendantSlotOpens(realms[pendantRealm].name) : t.chReqBlocked(req)), color: block == null ? K.jadeBar1 : K.hp1)),
          ]),
        ])),
      ]),
      // ---- rolled stats
      const SizedBox(height: 10),
      lblSt(t.chRolledStats(vm.rarityName(it.rarity))),
      for (final k in rolled) ...[
        const SizedBox(height: 7),
        Row(children: [
          KitImage(GearVm.statIcon(k), width: 20, height: 20),
          const SizedBox(width: 6),
          Expanded(child: bodyText(vm.statName(it, k), size: 12.5, color: K.cream, maxLines: 1)),
          St(vm.fmtV(k, it.stats[k] ?? it.affixes[k]!), size: 15, color: GearVm.statColor(k)),
        ]),
        const SizedBox(height: 4),
        Padding(padding: const EdgeInsets.only(left: 26), child: Row(children: [
          Expanded(child: RangeBar(vm.rollPos(it, k) ?? 1, tone: GearVm.rollTone(k))),
          const SizedBox(width: 8),
          SizedBox(width: 86, child: bodyText(vm.range(it, k) == null ? '' : vm.fmtRange(k, vm.range(it, k)!), size: 10, color: K.dim,
              align: TextAlign.right, maxLines: 1)),
        ])),
      ],
      if (rolled.isEmpty) ...[const SizedBox(height: 7), bodyText(t.chNoRolledStats, color: K.dim)],
      // ---- comparison
      Padding(padding: const EdgeInsets.fromLTRB(0, 10, 0, 6), child: Center(child: KitImage(Art.ui('kit/controls/divider_small'), width: 300, height: 10))),
      Row(children: [
        Expanded(child: lblSt(t.chComparedWithEquipped)),
        if (eq != null && !isEq) ...[
          GearSlot(size: 30, rarity: GearVm.slotRarity(eq.rarity), icon: eq.def.icon, chip: eq.enh > 0 ? '+${eq.enh}' : null, chipFont: 10),
          const SizedBox(width: 8),
          St.thin(eq.enh > 0 ? '${vm.name(eq)} +${eq.enh}' : vm.name(eq), size: 11.5, color: GearVm.rarityColor(eq.rarity)),
        ] else
          St.thin(isEq ? t.chThisIsEquipped : t.chNothingEquipped, size: 11.5, color: K.dim),
      ]),
      const SizedBox(height: 4),
      if (!isEq) for (final d in sim.compare(it)) _deltaRow(it, d),
      // ---- verdict
      if (!isEq && block == null) ...[
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(color: const Color(0x991A0804), borderRadius: BorderRadius.circular(9), border: Border.all(color: K.roseRim, width: 1.5)),
          child: Row(children: [
            KitImage(GearVm.statIcon(rolled.isEmpty ? 'atk' : rolled.first), width: 16, height: 16),
            const SizedBox(width: 6),
            Expanded(child: Text.rich(TextSpan(children: [
              for (final (s, hi) in vm.verdict(it))
                TextSpan(text: s, style: hi ? nunito(11, color: K.jadeBar1, weight: FontWeight.w800, height: 1.25) : null),
            ]), style: nunito(11, color: K.muted, height: 1.25))),
          ]),
        ),
      ],
      ...[actions ?? _actions(context, it, isEq, block)],
    ]);
  }

  Widget _deltaRow(Item it, StatDelta d) {
    final good = d.status == 'new' || d.status == 'up';
    final txt = switch (d.status) {
      'new' => t.chDeltaNew(vm.fmtV(d.key, d.next!)),
      'lost' => t.chDeltaLost(vm.fmtV(d.key, d.cur!).replaceFirst(RegExp(r'^[+×]'), '−')),
      'same' => '=',
      _ => vm.fmtDelta(d.key, d.delta),
    };
    return SizedBox(height: 24, child: Row(children: [
      KitImage(GearVm.statIcon(d.key), width: 16, height: 16),
      const SizedBox(width: 6),
      Expanded(child: Text(vm.compareName(it, d.key), maxLines: 1, softWrap: false, overflow: TextOverflow.fade,
          style: nunito(10.5, color: K.muted, weight: FontWeight.w800, height: 1))),
      const SizedBox(width: 6),
      SizedBox(width: 40, child: Text(d.cur == null ? '—' : vm.fmtV(d.key, d.cur!), textAlign: TextAlign.right, maxLines: 1,
          style: nunito(11, color: K.dim, weight: FontWeight.w800, height: 1))),
      const SizedBox(width: 6),
      const Glyph(Glyphs.arrowRight, size: 12, color: K.dim),
      const SizedBox(width: 6),
      SizedBox(width: 42, child: Text(d.next == null ? '—' : vm.fmtV(d.key, d.next!), textAlign: TextAlign.right, maxLines: 1,
          style: nunito(11, color: K.cream, weight: FontWeight.w800, height: 1))),
      const SizedBox(width: 6),
      SizedBox(width: 74, child: Text(txt, textAlign: TextAlign.right, maxLines: 1, softWrap: false,
          style: baloo(12.5, color: d.status == 'same' ? K.dim : good ? K.jadeBar1 : K.hp1))),
    ]));
  }

  Widget _actions(BuildContext context, Item it, bool isEq, String? block) {
    final q = sim.enhanceQuote(it.uid);
    final sv = sim.salvageValue(it);
    final canSalvage = !isEq && !it.locked;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 10),
      Row(children: [
        Expanded(flex: 100, child: BtnBox(height: 50, tone: block != null && !isEq ? BtnTone.off : BtnTone.primary,
            semantics: isEq ? t.chUnequip : t.chEquip,
            onTap: () {
              if (isEq) {
                g.act((sm) => sm.unequip(it.def.kind), sfx: 'ui_equip');
              } else if (block != null) {
                toast(g, t.chReqBlocked(realmNameOf(it.def.reqRealm)));
              } else {
                g.act((sm) => sm.equip(it.uid), sfx: 'ui_equip');
                onClose();
              }
            },
            child: St(isEq ? t.chUnequip : t.chEquip, size: 16, color: block != null && !isEq ? K.muted : K.white))),
        const SizedBox(width: 8),
        Expanded(flex: 115, child: BtnBox(height: 50, tone: q.blocked == null ? BtnTone.gold : BtnTone.off,
            semantics: t.chEnhanceLabel(fmtInt(q.stones)),
            onTap: () => _enhance(it, q),
            child: gapRow([
              q.blocked == null ? StInk(t.chEnhanceOne, size: 14) : St(t.chEnhanceOne, size: 14, color: K.muted),
              KitImage(Art.ui('hub/cur_stone'), width: 20, height: 20),
              q.blocked == null ? StInk(fmtInt(q.stones), size: 13) : St(fmtInt(q.stones), size: 13, color: K.muted),
            ]))),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        Expanded(child: BtnBox(height: 48, tone: canSalvage ? BtnTone.red : BtnTone.off,
            semantics: t.chSalvageLabel(fmtInt(sv.stones)),
            onTap: () {
              if (!canSalvage) {
                toast(g, isEq ? t.chSalvageEquipped : t.chSalvageLocked);
                return;
              }
              g.act((sm) => sm.salvage(it.uid), sfx: 'loot_common');
              onClose();
            },
            child: gapRow([
              St(t.chSalvage, size: 14, color: canSalvage ? K.white : K.muted),
              KitImage(Art.ui('hub/cur_stone'), width: 20, height: 20),
              St('+${fmtInt(sv.stones)}', size: 13, color: K.goldEdge),
              if (sv.refining > 0) St.thin(t.chSalvageRefining('${sv.refining}'), size: 10.5, color: K.hpText),
            ]))),
        const SizedBox(width: 8),
        Pressable(
          onTap: () => g.act((sm) => sm.toggleLock(it.uid), sfx: 'ui_toggle'),
          semantics: t.chLockItemLabel,
          child: Medallion(size: 48, tone: it.locked ? MedTone.gold : MedTone.dark,
              child: Glyph(Glyphs.lock, size: 22, color: it.locked ? K.rose : K.goldEdge)),
        ),
        const SizedBox(width: 8),
        Pressable(
          onTap: () => _reforge(context, it),
          semantics: t.chReforgeLabel,
          child: Medallion(size: 48, child: KitImage(Art.ui('items/materials/dao_pattern_stone'), width: 30, height: 30)),
        ),
      ]),
    ]);
  }

  void _enhance(Item it, EnhanceQuote q) {
    if (q.blocked != null) {
      toast(g, q.blocked!);
      return;
    }
    String? msg;
    var sfx = 'forge_hammer';
    g.act((sm) {
      final r = sm.enhance(it.uid);
      switch (r) {
        case 'success':
          msg = t.chEnhanceSuccess('${it.enh}');
          sfx = 'forge_success';
        case 'fail':
          msg = t.chEnhanceFail('${it.enh}');
          sfx = 'forge_fail';
        default:
          msg = t.chEnhanceShort;
          sfx = 'ui_error';
      }
      sm.notice('forge', msg!, {if (r != 'success') 'tone': 'error'});
    });
    g.audio.sfx(sfx);
  }

  void _reforge(BuildContext context, Item it) {
    // Reforge lives in the Forge (F46); its route is built with the Forge boards.
    if (hasRoute(context, '/life/forge')) {
      g.audio.sfx('ui_tap');
      GoRouter.of(context).push('/life/forge?item=${it.uid}&tab=reforge');
    } else {
      toast(g, t.chReforgeAtForge);
    }
  }
}
