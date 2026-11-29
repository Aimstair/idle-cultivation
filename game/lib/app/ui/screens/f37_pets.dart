// F37 Pets: a port of design/screens/F37_Pets.dc.html (390 x 844). The Primal Spirit Spring, dimmed;
// header chips (Beast Cores, Spirit Beast Eggs); the active pet on its spring stone (aura, halos,
// motes, name plate, Lv · rarity · stage · element · Bond chips); the three passive slots (SF 1 /
// VB 1 locks); the active pet's role card (a healer: % Max HP, HP/min, "pushes back your retreat
// point"); the roster ("7 of 20", Active / Passive / Evolve! tags, silhouettes of undiscovered pets
// with their source); the Incubator chip; the capture pity strip; the Character sub-nav.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart';
import 'character_common.dart';
import 'life_common.dart';
import 'pets_common.dart';
import 'play_common.dart';

class F37Pets extends StatelessWidget {
  final GameController g;
  const F37Pets(this.g, {super.key});

  Sim get sim => g.sim;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final active = sim.activePet;
          final ad = active == null ? null : petDef(active.id);
          final core = _bestCore();
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            ...lifeBackdrop(petsBg, dim: const Color(0x8016121A), bband: 0),
            Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => leaveScreen(context, g), semantics: t.lfBack)),
            const Positioned(left: 60, top: 11, child: Seal('灵兽', size: 44, fontSize: 17)),
            Positioned(left: 112, top: 22, child: St(t.ptTitle, size: 21)),
            Positioned(right: 14, top: 14, child: pill([KitImage(Art.ui('items/materials/beast_core'), width: 20, height: 20),
              pillText(fmtInt(sim.count(core).toDouble()), color: K.goldEdge)], height: 22)),
            Positioned(right: 14, top: 40, child: pill([KitImage(Art.ui('items/materials/beast_egg'), width: 16, height: 16),
              pillText('${sim.eggsOwned()}', color: K.goldEdge)], height: 22)),
            // the slot board: the active pet on its spring stone
            ...springStone(aura: const Offset(14, 84), auraSize: 236, halo: const Offset(48, 118), haloSize: 168, halo2: const Offset(64, 134),
                halo2Size: 136, stone: const Offset(4, 262), stoneW: 250,
                motes: const [Mote.jade(70, 270, 0), Mote.jade(150, 276, 1.2), Mote(110, 266, 2.4), Mote.jade(196, 272, 3.4)]),
            Positioned(left: 14, top: 74, child: mini(t.ptActiveChip, kind: MiniKind.jade, icon: const Glyph(pawGlyph, size: 11, color: K.tileCultivateChip))),
            if (ad != null) ...[
              Positioned(left: 51, top: 134, child: Pressable(sink: 0, onTap: () => _open(context, ad.id),
                  semantics: t.ptActiveLabel(ad.name(active!.stage), '${active.level}'),
                  child: bobbingPet(petArt(ad), 156, 160))),
              Positioned(left: 92, top: 272, child: stonePulse(72, 26)),
              Positioned(left: 206, top: 130, child: KitImage(Art.ui('kit/rarity/el_${ad.element.name}'), width: 30, height: 30,
                  dropShadow: const Offset(0, 2), dropColor: K.shadow50)),
              Positioned(left: 62, top: 296, child: _namePlate(ad, active)),
              // centred under the plate (x 130); four live chips run ~225 wide
              Positioned(left: 8, top: 324, width: 244, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
                mini(t.ptLv('${active.level}'), kind: MiniKind.gold),
                const SizedBox(width: 4),
                rarityMini(ad.rarity),
                const SizedBox(width: 4),
                mini(t.ptStageEl('${active.stage}', elemNames[ad.element]!)),
                const SizedBox(width: 4),
                mini(t.ptBond('${active.bond}'), kind: MiniKind.violet),
              ])))),
            ] else
              Positioned(left: 30, top: 186, width: 200, child: Text(sim.petsOwned == 0 ? t.ptNoPets : t.ptNoActive, textAlign: TextAlign.center,
                  style: nunito(12, color: K.muted))),
            // passive slots
            Positioned(left: 256, top: 78, child: St.thin(t.ptPassiveSlots.toUpperCase(), size: 10, color: K.muted, spacing: 1)),
            for (var i = 0; i < 3; i++) Positioned(left: 256, top: 96 + 70.0 * i, width: 122, height: 60, child: _passiveSlot(context, t, i)), // board x 262
            // the active pet's role
            if (ad != null) Positioned(left: 10, right: 10, top: _roleTop, height: _roleH, child: _roleCard(t, ad, active!)),
            // roster
            // the count follows the (translated) title 8 px after it instead of a fixed x 78 ("Danh sách" ran under it)
            Positioned(left: 14, top: _rosterTop, height: 28, child: Row(children: [
              St(t.ptRoster, size: 15),
              const SizedBox(width: 8),
              pill([Text.rich(TextSpan(children: [
                TextSpan(text: '${sim.petsOwned}', style: const TextStyle(color: K.goldEdge)),
                TextSpan(text: ' ${t.ptOfTotal('$petRosterSize')}'),
              ]), style: baloo(11, color: K.cream, height: 1.2))], height: 22),
            ])),
            Positioned(right: 14, top: _rosterTop, child: _incubator(context, t)),
            const Positioned(left: 10, right: 10, top: _winTop, height: _winH, child: KitWindow(child: SizedBox.expand())),
            // the grid scrolls inside the window's rim (past 12 pets), clear of its frame
            Positioned(left: 26, width: 338, top: _winTop + charWinRim, height: _winH - 2 * charWinRim, child: _roster(context, t)),
            Positioned(left: 14, right: 14, top: _pityTop, height: 24, child: _pity(t)),
            Positioned(left: 0, bottom: 0, child: characterNav(context, g, t, CharTab.pets)),
            toastLane(g, top: 120),
          ]));
        },
      );

  // the column under the spring stone: charGap between the sections on screen
  static const _roleTop = 342 + charGap - charFrameTop, _roleH = 64.0; // under the chips (y 342)
  static const _rosterTop = _roleTop + _roleH - charFrameFoot + charGap;
  static const _winTop = _rosterTop + 28 + charGap - charFrameTop;
  static const _pityTop = charContentBottom - 24; // a plaque: its art fills the box
  static const _winH = _pityTop - charGap + charFrameFoot - _winTop;

  /// The Beast Cores the header counts: the highest tier owned (the feed grid's core).
  String _bestCore() {
    for (var t = 9; t >= 1; t--) {
      if (sim.count('beast_core_t$t') > 0) return 'beast_core_t$t';
    }
    return 'beast_core_t1';
  }

  void _open(BuildContext context, String id) {
    g.audio.sfx('ui_tap');
    GoRouter.of(context).push(LifeRoutes.pet(id));
  }

  Widget _namePlate(PetDef d, PetState p) => SizedBox(width: 132, height: 24, child: Stack(children: [
        Positioned.fill(child: KitImage(Art.ui('hub/plate_name'))),
        Positioned(left: 10, top: 0, bottom: 0, child: Row(children: [
          if (d.hanzi.isNotEmpty && p.stage == 1) ...[
            Text(d.hanzi, style: brush(14, color: K.goldEdge).copyWith(shadows: const [Shadow(offset: Offset(0, 2), color: K.rose)])),
            const SizedBox(width: 6),
          ],
          SizedBox(width: d.hanzi.isNotEmpty && p.stage == 1 ? 88 : 112,
              child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(d.name(p.stage), size: 12, color: K.tan))),
        ])),
      ]));

  Widget _passiveSlot(BuildContext context, L10n t, int i) {
    final open = sim.petSlotOpen(i + 1);
    final id = sim.s.pets.passive[i];
    final p = id == null || !open ? null : sim.ownedPet(id);
    final d = p == null ? null : petDef(p.id);
    final at = '${realmAbbr(petSlotRealm[i + 1])} 1';
    Widget med(Widget child, {bool lock = false, Color? c1, Color? c2}) => Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(center: const Alignment(-.24, -.44), radius: .95, stops: const [0, .6, 1],
                colors: lock ? const [Color(0xFF5A4A40), Color(0xFF2A1A12), Color(0xFF120804)] : [c1 ?? const Color(0xFF3A5A80), c2 ?? const Color(0xFF16233E), const Color(0xFF0A1020)]),
            border: Border.all(color: K.rose, width: 2.5),
            boxShadow: const [BoxShadow(color: K.shadow, offset: Offset(0, 3))],
          ),
          foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xCCFFE7A0), width: 2)),
          child: ClipOval(child: Center(child: child)),
        );
    if (!open) {
      return Pressable(sink: 0, onTap: () => g.audio.sfx('ui_error'), semantics: t.ptSlotLockedLabel('${i + 1}', at),
          child: Row(children: [
            med(Glyph(CraftGlyphs.lock, size: 20, color: K.tanDim2), lock: true),
            const SizedBox(width: 7),
            Flexible(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              St.thin(t.ptSlotN('${i + 1}'), size: 10.5, color: K.tanDim2),
              const SizedBox(height: 2),
              // the slot is 122 wide: a long realm shrinks the chip rather than run off the screen edge
              FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: mini(t.ptReach(at), color: K.dim)),
            ])),
          ]));
    }
    if (p == null || d == null) {
      return Pressable(sink: 0, onTap: () => _pickPassive(context, t, i), semantics: t.ptSlotEmptyLabel('${i + 1}'), child: Row(children: [
        med(Glyph(CraftGlyphs.plus, size: 18, color: K.goldEdge)),
        const SizedBox(width: 7),
        Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          St.thin(t.ptSlotN('${i + 1}'), size: 10.5),
          const SizedBox(height: 2),
          mini(t.ptEmpty, color: K.dim),
        ]),
      ]));
    }
    final line = petPassiveLine(t, sim.petPassive(p));
    return Pressable(sink: 0, onTap: () => _open(context, p.id), semantics: t.ptPassiveLabel('${i + 1}', d.name(p.stage), '${p.level}', line),
        child: Row(children: [
          Stack(clipBehavior: Clip.none, children: [
            med(KitImage(petArt(d), width: 46, height: 46, fit: BoxFit.contain), c1: const Color(0xFF5A9AE0), c2: const Color(0xFF1A3A7E)),
            Positioned(right: -4, bottom: -3, child: countChip('${p.level}', size: 9.5)),
          ]),
          const SizedBox(width: 7),
          Expanded(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(d.name(p.stage), maxLines: 2, style: baloo(10.5, height: 1.05).copyWith(shadows: KOutline.thin)),
            const SizedBox(height: 2),
            Text(line, maxLines: 2, style: baloo(10, color: K.jade1, height: 1.1).copyWith(shadows: KOutline.thin)),
          ])),
        ]));
  }

  void _pickPassive(BuildContext context, L10n t, int slot) {
    final rest = [for (final p in sim.s.pets.owned) if (sim.petRole(p.id) == 'rest') p];
    actionSheet(context, title: t.ptSlotN('${slot + 1}'), body: rest.isEmpty ? t.ptNoRestingPets : null, actions: [
      for (final p in rest.take(4))
        SheetAction('${petDef(p.id)!.name(p.stage)} · ${t.ptLv('${p.level}')}', () => g.act((sm) => sm.setPetRole(p.id, 'passive', slot: slot),
            sfx: 'ui_confirm'), note: petPassiveLine(t, sim.petPassive(p))),
    ]);
  }

  Widget _roleCard(L10n t, PetDef d, PetState p) {
    final heal = d.assist.kind == 'heal';
    return KitCard(padding: const EdgeInsets.fromLTRB(2, 3, 2, 0), child: Row(children: [
      Transform.translate(offset: const Offset(-2, 0), child: SizedBox(width: 40, height: 40, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: -6, top: -6, right: -6, bottom: -6, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
            child: const RadialGlow(width: 52, height: 52, colors: [Color(0xB39AFFD8), Color(0x009AFFD8)]))))),
        KitImage(Art.ui(petAssistIcon(d)), width: 40, height: 40, dropShadow: const Offset(0, 2), dropColor: K.shadow),
      ]))),
      const SizedBox(width: 8),
      Expanded(child: CenterCol(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          St(petRoleTitle(t, d), size: 14, color: K.jade1),
          const SizedBox(width: 6),
          mini(t.ptAssistStage(stageMultText(sim.petStageMultOf(p)), '${p.stage}'), kind: MiniKind.jade),
          const SizedBox(width: 6),
          mini(petEvery(t, d)),
        ]),
        const SizedBox(height: 2),
        RichLineLite(petAssistLine(t, sim, p) + (heal ? t.ptPushesBack : ''), maxLines: 2,
            style: nunito(10.5, color: K.muted, height: 1.25)),
      ])),
    ]));
  }

  Widget _incubator(BuildContext context, L10n t) {
    final inc = sim.s.pets.incubator;
    final chip = inc.isNotEmpty
        ? mini('T${inc.first.tier} · ${fmtSpan(t, inc.first.left)}', kind: MiniKind.gold, height: 16)
        : mini(sim.eggsOwned() > 0 ? t.ptIncubatorPlace : t.ptEmpty, height: 16, color: K.dim);
    return Pressable(
      sink: 0,
      onTap: () => _incubatorTap(context, t),
      semantics: inc.isNotEmpty ? t.ptIncubatorLabel('${inc.first.tier}', fmtSpan(t, inc.first.left)) : t.ptIncubator,
      child: pill([
        Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm, 1.6)),
            child: KitImage(Art.ui('items/materials/beast_egg'), width: 24, height: 24))),
        St.thin(t.ptIncubator, size: 11),
        chip,
      ], height: 28, padding: const EdgeInsets.fromLTRB(6, 0, 8, 0)),
    );
  }

  void _incubatorTap(BuildContext context, L10n t) {
    final inc = sim.s.pets.incubator;
    if (!sim.petsUnlocked) return lifeToast(g, t.ptLockedToast);
    if (inc.isEmpty) {
      if (sim.eggsOwned() == 0) return lifeToast(g, t.ptNoEggs);
      g.act((sm) => sm.incubate(), sfx: 'ui_confirm');
      return;
    }
    final left = sim.adLeftToday('speedup');
    actionSheet(context, title: t.ptIncubator, body: t.ptIncubatorBody('${inc.first.tier}', fmtSpan(t, inc.first.left)), actions: [
      SheetAction(t.ptSpeedAd, left != null && left <= 0 ? null : () => g.act((sm) => sm.speedUpIncubator(ad: true), sfx: 'ui_claim'),
          note: left == null ? null : t.ptAdsLeft('$left')),
      SheetAction(t.ptSpeedJade('$speedupJade'), sim.s.jade < speedupJade ? null : () => g.act((sm) => sm.speedUpIncubator(), sfx: 'ui_claim'),
          gold: true),
    ]);
  }

  Widget _roster(BuildContext context, L10n t) {
    final s = sim.s.pets;
    int rank(PetState p) => s.active == p.id ? 0 : s.passive.contains(p.id) ? 1 : 2;
    final owned = [...s.owned]..sort((a, b) {
        final r = rank(a).compareTo(rank(b));
        return r != 0 ? r : b.level.compareTo(a.level);
      });
    final undiscovered = [for (final d in pets) if (sim.ownedPet(d.id) == null) d];
    final tiles = <Widget>[for (final p in owned) _ownedTile(context, t, p), for (final d in undiscovered) _lockedTile(t, d)];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 3 + _nameH + 6), // room for the first row's Evolve! / Active tags (9 above) and the last row's names
      // a name (3 + two lines under its tile) charGap above the next row's tags (9 over)
      child: Wrap(spacing: (314 - 4 * 64) / 3, runSpacing: 3 + _nameH + charGap + 9, children: tiles),
    );
  }

  Widget _ownedTile(BuildContext context, L10n t, PetState p) {
    final d = petDef(p.id)!;
    final role = sim.petRole(p.id);
    return Pressable(sink: 2, onTap: () => _open(context, p.id), semantics: t.ptTileLabel(d.name(p.stage), '${p.level}', rarityNames[d.rarity.index]),
        child: SizedBox(width: 64, height: 64, child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: KitImage(rarityFrame(petFrame(d.rarity)))),
          Positioned(left: 9, top: 8, child: KitImage(petArt(d), width: 46, height: 46, fit: BoxFit.contain, dropShadow: const Offset(0, 2), dropColor: K.shadow50)),
          if (role == 'active') Positioned(left: -4, top: -4, child: cornerFlag(t.ptTagActive)),
          if (role == 'passive') Positioned(left: -4, top: -4, child: _violetFlag(t.ptTagPassive)),
          if (sim.petEvolveReady(p)) Positioned(left: 0, right: 0, top: -9, child: Center(child: Transform.rotate(angle: -6 * 3.14159 / 180,
              child: PlaqueBox(
                tone: ShapeTone.gold,
                height: 17,
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(t.ptTagEvolve, style: baloo(9.5, height: 13 / 9.5).copyWith(shadows: const [Shadow(offset: Offset(0, 1), color: K.rose)])),
              )))),
          Positioned(right: -4, bottom: -4, child: countChip(t.ptLv('${p.level}'), size: 10.5)),
          // 80 of the 85 px column pitch, a second line before it shrinks: neighbouring names ran into each other
          Positioned(left: -8, right: -8, top: 64 + 3, child: _tileName(petShortName(d.name(p.stage)), K.white)),
        ])));
  }

  /// A tile's name under it: up to two lines in the 80 px column, shrinking only past that.
  static Widget _tileName(String s, Color c) => SizedBox(height: _nameH, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
      child: SizedBox(width: 80, child: Text(s, maxLines: 2, textAlign: TextAlign.center,
          style: baloo(9, color: c, height: 1.0).copyWith(shadows: KOutline.thin))))));
  static const _nameH = 18.0;

  Widget _violetFlag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: K.rose, width: 1.5),
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.vio1, K.vio2])),
        child: Text(text, style: baloo(10, color: const Color(0xFF2A1048), height: 1.4)),
      );

  Widget _lockedTile(L10n t, PetDef d) => Semantics(
        label: t.ptUndiscoveredLabel(d.name(1), petSourceShort(d)),
        child: SizedBox(width: 64, height: 64, child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: KitImage(rarityFrame(SlotRarity.mortal))),
          Positioned(left: 9, top: 8, child: KitImage(petArt(d), width: 46, height: 46, fit: BoxFit.contain, filter: silhouette)),
          Positioned(right: -5, top: -5, child: KitImage(Art.ui('kit/map/lock_badge'), width: 22, height: 22)),
          Positioned(left: -8, right: -8, top: 64 + 3, child: _tileName(petSourceShort(d), K.muted)),
        ])),
      );

  Widget _pity(L10n t) {
    final p = sim.capturePityShown;
    return PlaqueBox(
      tone: ShapeTone.well,
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(children: [
        KitImage(Art.ui('kit/map/node_boss'), width: 16, height: 16),
        const SizedBox(width: 6),
        Text(t.ptPity(p == null ? '—' : petSourceShort(p.pet)), style: nunito(10, color: K.muted)),
        const SizedBox(width: 6),
        Expanded(child: thinBar(p == null ? 0 : p.kills / p.rule.guaranteedBy, height: 6, fill: const [K.hp1, K.hp2, K.hp3])),
        const SizedBox(width: 6),
        St.thin(p == null ? '—' : '${p.kills} / ${p.rule.guaranteedBy}', size: 10.5, color: K.goldEdge),
        const SizedBox(width: 6),
        Text(p == null ? '' : t.ptDoubleAt('${p.rule.doubleAfter}'), style: nunito(9.5, color: K.dim)),
      ]),
    );
  }
}

