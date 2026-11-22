// F30 Equipment: a 1:1 port of design/screens/F30_Equipment.dc.html (390 x 844). Power pill, the
// loadout medallions (Meditate · Battle · Tribulation; Loadouts are M2, so Battle and Tribulation are
// drawn locked and the current gear is the Meditate set), the hero in his halo with the Sword /
// Robe / Bracers / Boots slots around him, the accessory cards (Talisman, Ring, Pendant: locked
// until Qi Sea 1) with each stat's roll bar, Prioritise chips and Auto-equip best. The set-bonus
// chip is hidden: gear sets are not in the core yet. Tapping a piece opens the F32 card.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../vm/cosmetics_vm.dart' show heroAuraColor;
import '../kit/kit.dart';
import '../modals/f32_item_compare.dart';
import '../vm/gear_vm.dart';
import 'character_common.dart';
import 'play_common.dart';

class F30Equipment extends StatefulWidget {
  final GameController g;
  /// Opens the F32 card for this item on arrival (`/character/equipment?item=uid`).
  final int? initialItem;
  const F30Equipment(this.g, {super.key, this.initialItem});
  @override
  State<F30Equipment> createState() => _F30EquipmentState();
}

class _F30EquipmentState extends State<F30Equipment> {
  late int? _card = widget.initialItem;
  /// The saved Prioritise choice (GameState.gearPriority, kept through Rebirth).
  String get _priority => g.state.gearPriority;

  GameController get g => widget.g;

  void _open(Item? it) {
    if (it == null) {
      g.audio.sfx('ui_tap');
      return;
    }
    g.audio.sfx('ui_open');
    setState(() => _card = it.uid);
  }

  void _close() {
    final it = _card == null ? null : g.sim.itemByUid(_card!);
    if (it != null && it.isNew) g.sim.markSeen(it.uid);
    g.audio.sfx('ui_close');
    setState(() => _card = null);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return CharacterPage(
      g: g,
      tab: CharTab.equipment,
      title: t.chEquipmentTitle,
      seal: '装备',
      body: (c, vm) => _body(c, vm, t),
      modal: (c, vm) {
        final it = _card == null ? null : g.sim.itemByUid(_card!);
        if (it == null) return null;
        return Positioned.fill(child: ItemCompareCard(g: g, vm: vm, item: it, onClose: _close));
      },
    );
  }

  List<Widget> _body(BuildContext context, GearVm vm, L10n t) {
    final (look: hero, box: heroBox) = placeHero(g, 'stand', const Rect.fromLTWH(105, 136, 180, 270)); // realm robe + dye
    return [
      // power pill
      Positioned(right: 14, top: 20, child: Semantics(label: t.chPowerLabel(vm.power), child: KitPill(children: [
        KitImage(Art.ui('kit/rarity/stat_atk'), width: 18, height: 18),
        Text.rich(TextSpan(children: [
          TextSpan(text: vm.power, style: baloo(12, color: K.goldEdge)),
          TextSpan(text: ' ${t.chPowerWord}'),
        ]), style: baloo(12, color: K.cream)),
      ]))),
      // loadouts (M2: Battle and Tribulation locked)
      Positioned(left: 0, right: 0, top: 66, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _loadout(t.chLoadoutMeditate, Glyphs.loMeditate, active: true, semantics: t.chLoadoutActive(t.chLoadoutMeditate)),
        const SizedBox(width: 34),
        _loadout(t.chLoadoutBattle, Glyphs.loBattle, locked: true, semantics: t.chLoadoutLocked(t.chLoadoutBattle),
            onTap: () => toast(g, t.chLoadoutsLater)),
        const SizedBox(width: 34),
        _loadout(t.chLoadoutTribulation, Glyphs.loTribulation, locked: true, semantics: t.chLoadoutLocked(t.chLoadoutTribulation),
            onTap: () => toast(g, t.chLoadoutsLater)),
      ])),
      // aura, halos, shadow, motes
      Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) {
        final b = Kf.breathe(tm);
        return Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 60, top: 150, child: Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale,
              child: const RadialGlow(width: 270, height: 270, colors: [Color(0x80FFE7A0), Color(0x00FFE7A0)])))),
          Positioned(left: 108, top: 182, child: Transform.rotate(angle: Kf.spin(tm, 18),
              child: const DashedCircle(size: 174, width: 2, color: Color(0xBFFFE7A0)))),
          Positioned(left: 124, top: 198, child: Transform.rotate(angle: -Kf.spin(tm, 26),
              child: const DashedCircle(size: 142, width: 1.5, color: Color(0xCCFFF6D6), dotted: true))),
          const Positioned(left: 105, top: 394, child: RadialGlow(width: 180, height: 22, colors: [Color(0x9914081E), Color(0x0014081E)])),
          for (var i = 0; i < 5; i++)
            Builder(builder: (_) {
              const mx = <double>[150, 236, 196, 126, 262], my = <double>[392, 400, 384, 370, 376];
              final r = Kf.rise(tm, 4.5, i * .9);
              final cyan = i.isOdd;
              return Positioned(left: mx[i], top: my[i] + r.dy, child: Opacity(opacity: r.opacity.clamp(0.0, 1.0), child: Transform.scale(
                  scale: r.scale,
                  child: Container(width: 5, height: 5, decoration: BoxDecoration(shape: BoxShape.circle,
                      color: cyan ? const Color(0xFFB8E8FF) : const Color(0xFFFFF0B8),
                      boxShadow: [BoxShadow(color: cyan ? const Color(0xE66EB4FF) : const Color(0xE6FFE08A), blurRadius: 8, spreadRadius: 2)])))));
            }),
        ]);
      }))),
      // the hero
      Positioned.fromRect(rect: heroBox, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.translate(
          offset: Offset(0, Kf.bob(tm, 4)), child: heroGlow(hero, heroBox, heroAuraColor(g.sim) ?? const Color(0x80FFECBE), 14) /* worn aura (vm/cosmetics_vm.dart) */)))),
      // paper doll
      // the slot columns (board x 10 / 296) sit a little in, and their stat lines stay 12 px inside the
      // screen (rounded phone corners, _line)
      Positioned(left: _leftCol, top: 128, child: _sword(vm, t)),
      Positioned(left: _leftCol, top: 296, child: _armor(vm, t, ItemKind.bracers)),
      Positioned(left: _rightCol, top: 128, child: _armor(vm, t, ItemKind.robe)),
      Positioned(left: _rightCol, top: 296, child: _armor(vm, t, ItemKind.boots)),
      // accessories
      Positioned(left: 10, top: 440, width: 370, child: Semantics(label: t.chAccessories, child: Column(children: [
        _accessory(vm, t, ItemKind.talisman),
        const SizedBox(height: 6),
        _accessory(vm, t, ItemKind.ring),
        const SizedBox(height: 6),
        _accessory(vm, t, ItemKind.pendant),
      ]))),
      // prioritise
      Positioned(left: 14, right: 14, top: 654, child: Row(children: [
        lblSt(t.chPrioritise, color: K.muted),
        const SizedBox(width: 8),
        for (final (id, label, icon) in [
          ('qi', t.chPrioQi, 'stat_qi'), ('body', t.chPrioBody, 'stat_tempering'), ('damage', t.chPrioDamage, 'stat_atk'), ('stones', t.chPrioStones, 'stat_stones'),
        ]) ...[
          Pressable(
            onTap: () {
              g.act((sm) => sm.setGearPriority(id), sfx: 'ui_toggle');
              g.saveSoon();
            },
            sink: 0,
            semantics: t.chPrioritiseLabel(label),
            child: _priority == id
                ? Tag.jade(label, height: 24, padding: const EdgeInsets.symmetric(horizontal: 9), gap: 3,
                    icon: KitImage(Art.ui('kit/rarity/$icon'), width: 14, height: 14))
                : Tag(text: label, height: 24, padding: const EdgeInsets.symmetric(horizontal: 9), gap: 3,
                    icon: KitImage(Art.ui('kit/rarity/$icon'), width: 14, height: 14)),
          ),
          const SizedBox(width: 6),
        ],
      ])),
      // auto-equip best
      Positioned(left: 62, top: 684, child: BtnBox(
        tone: BtnTone.gold,
        width: 266,
        height: 52,
        semantics: t.chAutoEquipLabel(_prioName(t)),
        onTap: () => g.act((sm) => sm.autoEquipBest(), sfx: 'ui_equip'),
        child: gapRow([const Glyph(Glyphs.wand, size: 20, color: goldInk), StInk(t.chAutoEquipBest, size: 17)], gap: 6),
      )),
    ];
  }

  String _prioName(L10n t) => switch (_priority) { 'body' => t.chPrioBody, 'damage' => t.chPrioDamage, 'stones' => t.chPrioStones, _ => t.chPrioQi };

  Widget _loadout(String label, GlyphDef glyph, {bool active = false, bool locked = false, VoidCallback? onTap, required String semantics}) =>
      Pressable(
        onTap: onTap,
        sink: 0,
        semantics: semantics,
        child: SizedBox(width: 72, height: 74, child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
          if (active)
            Positioned(left: 4, top: -8, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
                child: const RadialGlow(width: 64, height: 64, colors: [Color(0xCCA0FFD6), Color(0x003FC79A)]))))),
          Positioned(left: 12, top: 0, child: Stack(clipBehavior: Clip.none, children: [
            Medallion(size: 48, tone: active ? MedTone.jade : MedTone.dark, locked: locked,
                child: Glyph(glyph, size: 24, color: active ? K.white : K.goldEdge)),
            if (locked) Positioned(right: -2, top: -4, child: KitImage(Art.ui('kit/map/lock_badge'), width: 20, height: 20)),
          ])),
          Positioned(left: -10, right: -10, top: 51, child: St(label, size: 11, align: TextAlign.center,
              color: active ? K.tileCultivate : locked ? K.dim : K.cream)),
        ])),
      );

  static const _leftCol = 14.0, _rightCol = 292.0;

  /// A one-line label that may overflow its 84 px column, centred (`.st` is nowrap on the boards), but
  /// never closer than 12 px to the screen edge: a wide line on the [right] column ends at x 378, on
  /// the left one starts at x 12.
  Widget _line(Widget child, double h, {bool right = false}) => SizedBox(width: 84, height: h, child: CustomSingleChildLayout(
      // the right column's lines may run left (toward the hero) as far as they need; they stop 12 px from the screen edge
      delegate: _LineLayout(minX: right ? 12 - _rightCol : 12 - _leftCol, maxRight: right ? 378 - _rightCol : double.infinity), child: child));

  Widget _sword(GearVm vm, L10n t) {
    final it = g.sim.equippedItem(ItemKind.sword);
    return Pressable(
      onTap: () => _open(it),
      sink: 0,
      semantics: it == null ? t.chSlotEmptyLabel(vm.slotName(ItemKind.sword))
          : t.chSwordSlotLabel(vm.name(it), vm.rarityName(it.rarity), it.enh > 0 ? '+${it.enh}' : '', fmtMult(vm.swordDmg(it))),
      child: SizedBox(width: 84, child: Column(children: [
        Stack(clipBehavior: Clip.none, children: [
          // the pulsing glow sits behind the frame (CSS box-shadow is drawn outside the box only)
          if (it != null)
            Positioned(left: -6, top: -6, right: -6, bottom: -6, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(
                opacity: Kf.pulse(tm),
                child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: Color(0xCC8FDCFF), blurRadius: 16)])))))),
          GearSlot(size: 72, rarity: it == null ? SlotRarity.empty : GearVm.slotRarity(it.rarity), icon: it?.def.icon,
              chip: it != null && it.enh > 0 ? '+${it.enh}' : null, chipFont: 11, shine: true, shineSeed: it?.uid ?? 0),
        ]),
        const SizedBox(height: 7),
        if (it == null) ...[
          St.thin(vm.slotName(ItemKind.sword), size: 10.5, color: K.dim),
          const SizedBox(height: 3),
          bodyText(t.chSlotEmpty, size: 9.5, color: K.dim),
        ] else ...[
          _line(St(fmtMult(vm.swordDmg(it)), size: 22, color: K.goldEdge), 22),
          const SizedBox(height: 3),
          _line(St.thin(t.chDamageCaps, size: 9.5, color: K.qi1, spacing: .8), 10),
          const SizedBox(height: 3),
          _line(St.thin(vm.name(it), size: 10.5), 12),
          const SizedBox(height: 5),
          Tag.gold(vm.swordTypeName(it), icon: const Glyph(Glyphs.swordMini, size: 10, color: K.goldEdge)),
          const SizedBox(height: 3),
          bodyText(vm.swordTraitOf(it), size: 9.5, color: K.tileCultivate, height: 1.1, align: TextAlign.center),
        ],
      ])),
    );
  }

  Widget _armor(GearVm vm, L10n t, ItemKind k) {
    final it = g.sim.equippedItem(k);
    return Pressable(
      onTap: () => _open(it),
      sink: 0,
      semantics: it == null ? t.chSlotEmptyLabel(vm.slotName(k)) : t.chArmorSlotLabel(vm.slotName(k), vm.name(it), it.enh > 0 ? '+${it.enh}' : '',
          vm.armorLine(it)),
      child: SizedBox(width: 84, child: Column(children: [
        GearSlot(size: 64, rarity: it == null ? SlotRarity.empty : GearVm.slotRarity(it.rarity), icon: it?.def.icon,
            chip: it != null && it.enh > 0 ? '+${it.enh}' : null, chipFont: 11, shine: true, shineSeed: it?.uid ?? 0),
        const SizedBox(height: 3),
        _line(St.thin(it == null ? vm.slotName(k) : vm.name(it), size: 10.5, color: it == null ? K.dim : K.white), 12, right: k != ItemKind.bracers),
        const SizedBox(height: 3),
        _line(it == null ? bodyText(t.chSlotEmpty, size: 10, color: K.dim) : St.thin(vm.armorLine(it), size: 10, color: K.tileCultivate), 11,
            right: k != ItemKind.bracers),
      ])),
    );
  }

  Widget _accessory(GearVm vm, L10n t, ItemKind k) {
    final sim = g.sim;
    final open = sim.slotOpen(k);
    final it = open ? sim.equippedItem(k) : null;
    final meta = it == null ? '' : [vm.rarityName(it.rarity), t.chTierShort('${it.def.tier}'), if (it.enh > 0) '+${it.enh}'].join(' · ');
    return Pressable(
      onTap: open ? () => _open(it) : () => toast(g, t.chPendantSlotOpens(realms[pendantRealm].name)),
      sink: 0,
      semantics: !open ? t.lockedUntil(vm.slotName(k), '${realms[pendantRealm].name} 1') : it == null ? t.chSlotEmptyLabel(vm.slotName(k))
          : t.chAccessoryLabel(vm.slotName(k), meta, [for (final e in sim.effStats(it).entries) '${fmtStat(e.key, e.value)} ${vm.statName(it, e.key)}'].join(', ')),
      child: KitCard(
        width: 370,
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: GearSlot(size: 42, rarity: it == null ? SlotRarity.empty : GearVm.slotRarity(it.rarity),
              icon: it?.def.icon, locked: !open, lockAt: LockAt.topRight, lockSize: 18, shine: true, shineSeed: it?.uid ?? 0)),
          const SizedBox(width: 8),
          Expanded(child: Transform.translate(offset: const Offset(0, -2), child: Column(mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              St.thin(vm.slotName(k), size: 12.5, color: it == null ? K.dim : _accColor(k, it)),
              const SizedBox(width: 6),
              if (meta.isNotEmpty) Text(meta, maxLines: 1, style: baloo(9.5, color: K.tanDim2)),
              const Spacer(),
              if (it != null) bodyText(t.chStatsOf('${it.stats.length}', '${vm.accessoryMax(it)}'), size: 9, color: K.dim),
            ]),
            const SizedBox(height: 4),
            if (it != null)
              Row(children: [
                for (final e in sim.effStats(it).entries) ...[
                  Tag(height: 20, padding: const EdgeInsets.symmetric(horizontal: 7), gap: 4,
                      icon: KitImage(GearVm.statIcon(e.key), width: 14, height: 14),
                      trailing: RollBar(vm.rollPos(it, e.key) ?? 1, tone: GearVm.rollTone(e.key)),
                      text: fmtStat(e.key, e.value), outlined: true, fontSize: 11, color: K.white),
                  const SizedBox(width: 5),
                ],
              ])
            else
              bodyText(open ? t.chAccessoryEmpty : t.chPendantSlotOpens(realms[pendantRealm].name), size: 10.5, color: K.dim),
          ]))),
        ]),
      ),
    );
  }

  /// The boards colour each accessory's name by its rarity.
  Color _accColor(ItemKind k, Item it) => GearVm.rarityColor(it.rarity);
}

/// Centres a line on its column, kept within [minX, maxRight] of the column (screen-edge clearance).
class _LineLayout extends SingleChildLayoutDelegate {
  final double minX, maxRight;
  const _LineLayout({required this.minX, required this.maxRight});
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) => BoxConstraints(maxWidth: 160, maxHeight: c.maxHeight);
  @override
  Offset getPositionForChild(Size size, Size child) {
    var x = (size.width - child.width) / 2;
    if (x + child.width > maxRight) x = maxRight - child.width;
    if (x < minX) x = minX;
    return Offset(x, (size.height - child.height) / 2);
  }

  @override
  bool shouldRelayout(_LineLayout o) => o.minX != minX || o.maxRight != maxRight;
}
