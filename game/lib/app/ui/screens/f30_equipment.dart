// F30 Equipment: a 1:1 port of design/screens/F30_Equipment.dc.html (390 x 844). Power pill, the
// loadout medallions (Meditate · Battle · Tribulation, 3 one-tap gear sets from FE 1: tap to wear,
// long-press or tap the worn one to rename / overwrite / assign; before FE 1 the gear is the Meditate
// set and the other two are locked; sim/loadouts.dart), the hero in his halo with the Sword /
// Robe / Bracers / Boots slots around him, the accessory cards (Talisman, Ring, Pendant: locked
// until Qi Sea 1) with each stat's roll bar, Prioritise chips and Auto-equip best. The set-bonus
// chip is hidden: gear sets are not in the core yet. Tapping a piece opens the F32 card.

import 'package:flutter/material.dart' show Material, MaterialType, TextField, InputDecoration, InputBorder, TextCapitalization, Navigator;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../vm/cosmetics_vm.dart' show heroAuraColor;
import '../kit/kit.dart';
import '../modals/f32_item_compare.dart';
import '../sheets.dart' show showKitPanel, kitPanelButton;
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
      // loadouts: 3 one-tap gear sets from FE 1 (sim/loadouts.dart); tap to wear, long-press (or tap the
      // worn one) to rename / overwrite / assign
      Positioned(left: 0, right: 0, top: 66, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 34),
          _loadoutAt(context, t, i),
        ],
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
      // (the top slots start under the loadouts' tap areas, which end at y 140; the lower ones clear the sword's trait line)
      Positioned(left: _leftCol, top: _slotsTop, child: _sword(vm, t)),
      Positioned(left: _leftCol, top: _slots2Top, child: _armor(vm, t, ItemKind.bracers)),
      Positioned(left: _rightCol, top: _slotsTop, child: _armor(vm, t, ItemKind.robe)),
      Positioned(left: _rightCol, top: _slots2Top, child: _armor(vm, t, ItemKind.boots)),
      // accessories
      Positioned(left: 10, top: _accTop, width: 370, child: Semantics(label: t.chAccessories, child: Column(children: [
        _accessory(vm, t, ItemKind.talisman),
        const SizedBox(height: charBoxGap),
        _accessory(vm, t, ItemKind.ring),
        const SizedBox(height: charBoxGap),
        _accessory(vm, t, ItemKind.pendant),
      ]))),
      // prioritise
      Positioned(left: 14, right: 14, top: _prioTop, height: 24, child: FitRow(children: [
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
      Positioned(left: 62, top: _autoTop, child: BtnBox(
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

  static const _loGlyphs = [Glyphs.loMeditate, Glyphs.loBattle, Glyphs.loTribulation];

  /// A loadout's name: the player's, else Meditate · Battle · Tribulation.
  String _loName(L10n t, int i) => g.state.lo.sets[i].name ?? [t.chLoadoutMeditate, t.chLoadoutBattle, t.chLoadoutTribulation][i];

  Widget _loadoutAt(BuildContext context, L10n t, int i) {
    final sim = g.sim;
    final open = sim.loadoutsUnlocked;
    final active = sim.activeLoadout == i;
    final name = _loName(t, i);
    final at = unlockById('loadouts').at;
    if (!open) {
      // before FE 1 the worn gear is the first set; the other two are locked
      return _loadout(name, _loGlyphs[i], active: active, locked: !active,
          semantics: active ? t.chLoadoutActive(name) : t.chLoadoutLocked(name, at), onTap: active ? null : () => toast(g, t.chLoadoutsLater(at)));
    }
    return GestureDetector(
      onLongPress: () => _loadoutSheet(context, i),
      child: _loadout(name, _loGlyphs[i], active: active,
          semantics: active ? t.chLoadoutActive(name) : t.chLoadoutLabel(name),
          onTap: active
              ? () => _loadoutSheet(context, i)
              : () {
                  final first = !g.state.lo.sets[i].saved;
                  g.act((sm) => sm.switchLoadout(i), sfx: 'ui_equip');
                  g.act((sm) => sm.notice('info', first ? t.chLoadoutNew(name) : t.chLoadoutWorn(name)));
                  g.saveSoon();
                }),
    );
  }

  /// Long-press: rename, overwrite with what you wear, wear it, and (Prepared Mind) the activities it follows.
  void _loadoutSheet(BuildContext context, int i) {
    final t = L10n.of(context);
    final ctl = TextEditingController(text: g.state.lo.sets[i].name ?? '');
    void rename() {
      g.act((sm) => sm.renameLoadout(i, ctl.text));
      g.saveSoon();
    }

    showKitPanel(context, g, t.chLoadoutSheetTitle(_loName(t, i)), (c) {
      final sim = g.sim, l = g.state.lo.sets[i];
      final active = sim.activeLoadout == i;
      final defName = [t.chLoadoutMeditate, t.chLoadoutBattle, t.chLoadoutTribulation][i];
      final prio = switch (active ? g.state.gearPriority : l.prio) { 'body' => t.chPrioBody, 'damage' => t.chPrioDamage, 'stones' => t.chPrioStones, _ => t.chPrioQi };
      final pieces = active ? g.state.equipped.length : l.gear.values.where((u) => sim.itemByUid(u) != null).length;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.chLoadoutName.toUpperCase(), style: lbl()),
        const SizedBox(height: 4),
        FrameBox(Frame.field, height: 46, padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Material(type: MaterialType.transparency, child: Semantics(label: t.chLoadoutName, child: TextField(
              controller: ctl,
              maxLength: SimLoadouts.nameMax,
              maxLines: 1,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => rename(),
              onSubmitted: (_) => rename(),
              cursorColor: K.ink,
              style: baloo(16, color: K.ink, height: 1.2),
              decoration: InputDecoration(isDense: true, counterText: '', border: InputBorder.none, hintText: t.chLoadoutNameHint(defName),
                  hintStyle: baloo(16, color: K.ink2, height: 1.2), contentPadding: const EdgeInsets.only(top: 7, bottom: 3)),
            )))),
        const SizedBox(height: 10),
        Text(active ? t.chLoadoutWornNote : l.saved ? t.chLoadoutHolds('$pieces', prio) : t.chLoadoutEmpty,
            style: nunito(12, color: K.muted, height: 1.3)),
        const SizedBox(height: 10),
        if (!active) ...[
          kitPanelButton(t.chLoadoutWear, () {
            Navigator.of(c).pop();
            g.act((sm) => sm.switchLoadout(i), sfx: 'ui_equip');
            g.saveSoon();
          }, color: K.jade2),
          const SizedBox(height: 8),
          kitPanelButton(t.chLoadoutOverwrite, () {
            g.act((sm) => sm.overwriteLoadout(i), sfx: 'ui_claim');
            g.act((sm) => sm.notice('info', t.chLoadoutSaved));
            g.saveSoon();
          }),
          const SizedBox(height: 10),
        ],
        if (sim.preparedMind) ...[
          Text(t.chLoadoutAuto.toUpperCase(), style: lbl()),
          const SizedBox(height: 6),
          Row(children: [
            for (final (act, label) in [('meditate', t.chLoadoutMeditate), ('train', t.tileTrain), ('battle', t.chLoadoutBattle)]) ...[
              if (act != 'meditate') const SizedBox(width: 6),
              Expanded(child: Pressable(
                sink: 0,
                semantics: label,
                onTap: () {
                  g.act((sm) => sm.assignLoadout(act, i), sfx: 'ui_toggle');
                  g.saveSoon();
                },
                child: g.state.lo.byActivity[act] == i
                    ? Tag.jade(label, height: 28, padding: const EdgeInsets.symmetric(horizontal: 6))
                    : Tag(text: label, height: 28, padding: const EdgeInsets.symmetric(horizontal: 6)),
              )),
            ],
          ]),
        ] else
          Text(t.chLoadoutAutoOff, style: nunito(11, color: K.dim, height: 1.3)),
        const SizedBox(height: 12),
        kitPanelButton(t.chLoadoutDone, () => Navigator.of(c).pop(), color: K.rose1),
      ]);
    }).whenComplete(() {
      rename();
      ctl.dispose();
    });
  }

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
          // a player's name (up to 16 letters) shrinks to the medallion's column
          Positioned(left: -8, right: -8, top: 51, child: FittedBox(fit: BoxFit.scaleDown, child: St(label, size: 11, align: TextAlign.center,
              color: active ? K.tileCultivate : locked ? K.dim : K.cream))),
        ])),
      );

  static const _leftCol = 14.0, _rightCol = 292.0;
  // the column, bottom up from the sub-nav with charGap between the sections on screen
  static const _slotsTop = 144.0, _slots2Top = 330.0;
  static const _autoTop = charContentBottom - 52;
  static const _prioTop = _autoTop - charGap - 24;
  static const _accTop = _prioTop - charGap + charFrameFoot - (3 * 66 + 2 * charBoxGap);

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
          // "Greatsword" is wider than the 84 px column: the chip shrinks to fit
          FittedBox(fit: BoxFit.scaleDown, child: Tag.gold(vm.swordTypeName(it), icon: const Glyph(Glyphs.swordMini, size: 10, color: K.goldEdge))),
          const SizedBox(height: 3),
          // up to two lines, allowed 10 px past each side of the column (x 4-108, short of the hero) before it
          // shrinks: "+15% Damage, -10% SPD" drew at 6 px on one line in 84; the Bracers slot starts under it
          SizedBox(width: 84, height: 22, child: OverflowBox(maxWidth: 104, alignment: Alignment.topCenter, child: FittedBox(fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter, child: SizedBox(width: 104, child: bodyText(vm.swordTraitOf(it), size: 9.5, color: K.tileCultivate,
                  height: 1.1, align: TextAlign.center, maxLines: 2))))),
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
