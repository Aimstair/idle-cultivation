// F13 Region map and F14 its Meditate / Train filters (design/screens/F13_Region.dc.html,
// F14_RegionMeditate.dc.html): the region's maps, dungeon and Trial Tower as floating islands on the
// scroll, linked by path beads; name plates with element, zone beads and progress, red 击败 seals,
// locked conditions; Cultivation Ground pins beside the island whose boss unlocks them; filter chips
// All · Battle · Meditate · Train; the island preview sheet (Enter ›) and the ground sheet.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../info_sheets.dart';
import '../kit/kit.dart';
import '../vm/hero_look.dart';
import '../vm/map_vm.dart';
import '../vm/portraits.dart';

enum MapFilter { all, battle, meditate, train }

class F13Region extends StatefulWidget {
  final GameController g;
  final int region; // 0-based
  final MapFilter filter;
  final String? select; // 'map06' or a ground id
  const F13Region(this.g, {super.key, required this.region, this.filter = MapFilter.all, this.select});
  @override
  State<F13Region> createState() => _F13RegionState();
}

class _F13RegionState extends State<F13Region> {
  late final MapVm vm = MapVm(widget.g);
  late MapFilter filter = widget.filter;
  int? selMap; // map index with the preview sheet open
  GroundDef? selGround;
  late final ScrollController _scroll;
  double _offset = 0;

  GameController get g => widget.g;
  Sim get sim => g.sim;
  List<Place> get places => regionPlaces[widget.region];

  @override
  void initState() {
    super.initState();
    final sel = widget.select;
    double focusY;
    if (sel != null && sel.startsWith('map')) {
      selMap = mapIndexById(sel);
      focusY = places.firstWhere((p) => p.map == selMap, orElse: () => places.first).at.dy - 630;
    } else if (sel != null && grounds.any((x) => x.id == sel)) {
      selGround = groundById(sel);
      focusY = _pinAt(selGround!).dy - 176;
    } else {
      final here = places.where((p) => p.kind == PlaceKind.map && p.map == g.state.mapIdx).firstOrNull ?? places.first;
      focusY = here.at.dy - 630;
    }
    _offset = focusY.clamp(0.0, 1700 - 844.0);
    _scroll = ScrollController(initialScrollOffset: _offset)..addListener(() => setState(() => _offset = _scroll.offset));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Offset _pinAt(GroundDef gd) {
    final i = gd.map - 1;
    final p = places.firstWhere((p) => p.map == i, orElse: () => places.first);
    final at = p.at + (groundPinOffset[i] ?? const Offset(-74, -64));
    // pins and their chips stay 12+ px inside the screen (rounded phone corners)
    return Offset(at.dx.clamp(38.0, 352.0), at.dy);
  }

  bool _placeOpen(Place p) => switch (p.kind) {
        PlaceKind.map => sim.mapUnlocked(p.map),
        PlaceKind.dungeon => sim.dungeonUnlocked(p.dungeon!) || (p.dungeon == 'd2' && vm.m2Shown()),
        PlaceKind.tower => sim.towerUnlocked || vm.m2Shown(), // Trial Tower (GC 1, sim/tower.dart)
      };

  /// The path from a place to the next one is lit once the next place is open.
  bool _beadsLit(int i) => _placeOpen(places[i + 1]);

  void _tap(Place p) {
    switch (p.kind) {
      case PlaceKind.map:
        g.audio.sfx('ui_tap');
        setState(() {
          selGround = null;
          selMap = selMap == p.map ? null : p.map;
        });
      case PlaceKind.dungeon:
        // F17 with this dungeon's card selected: its tiers and entries, or what it needs to open
        if (unbuiltDungeons.containsKey(p.dungeon)) {
          g.act((sm) => sm.notice('info', L10n.of(context).mpComingSoonLabel(dungeonPlaceName(p.dungeon!)), {'tone': 'error'}), sfx: 'ui_error'); // D4 / D5 are not built yet
        } else {
          g.audio.sfx('ui_tap');
          context.push('/dungeons?sel=${p.dungeon}');
        }
      case PlaceKind.tower:
        if (sim.towerUnlocked) {
          g.audio.sfx('ui_tap');
          context.push('/tower'); // F19
        } else {
          g.act((sm) => sm.notice('info', sm.towerBlocked ?? '', {'tone': 'error'}), sfx: 'ui_error');
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final r = regions[widget.region];
    final dimmed = filter != MapFilter.all;
    final grnds = [for (final p in places) if (p.kind == PlaceKind.map && vm.groundOf(p.map) != null) vm.groundOf(p.map)!];
    final kind = filter == MapFilter.meditate ? 'meditate' : filter == MapFilter.train ? 'train' : null;
    final lit = kind == null ? const <GroundDef>[] : [for (final gd in grnds) if (gd.kind == kind) gd];
    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
          // full bleed (kit/bleed.dart): the map scrolls under the whole phone, its edges mirrored past the art
          const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
          Positioned.fill(child: BleedMapScroll(
            controller: _scroll,
            height: 1700,
            art: Art.bg('maps/${r.art}'),
            artHeight: 1688,
            shade: dimmed ? const Color(0xA80E0814) : mapEdgeShade, // a filter dims the land beyond too
            child: SizedBox(width: 390, height: 1700, child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, top: 0, width: 390, height: 1688, child: KitImage(Art.bg('maps/${r.art}'), width: 390, height: 1688)),
              // path beads
              for (var i = 0; i + 1 < places.length; i++)
                for (final b in beadsBetween(places[i].at, places[i + 1].at))
                  Positioned(left: b.dx, top: b.dy, child: IgnorePointer(child: KitImage(Art.ui(_beadsLit(i) ? 'kit/map/bead_gold' : 'kit/map/bead_grey'), width: 12, height: 12))),
              for (final p in places) ..._place(t, p, highlight: filter == MapFilter.battle),
              for (final gd in grnds) if (!lit.contains(gd)) ..._smallPin(t, gd),
              if (dimmed) const Positioned.fill(child: IgnorePointer(child: ColoredBox(color: Color(0x990E0814)))),
              if (filter == MapFilter.battle) for (final p in places) if (p.kind == PlaceKind.map) ..._place(t, p, highlight: true, onlyIsland: true),
              for (final gd in lit) ..._bigPin(t, gd),
            ])),
          )),
          // fog over the storm eye, places further up (F14 keeps only the top puffs)
          if (dimmed)
            const Positioned(left: 0, right: 0, top: 0, height: 200, child: FogLayer([
              FogSpec(-60, -50, 230, 134, .9), FogSpec(150, -66, 250, 146, .9, reverse: true), FogSpec(260, -30, 200, 116, .85),
            ]))
          else
          const Positioned(left: 0, right: 0, top: 0, height: 320, child: FogLayer([
            FogSpec(-60, -36, 230, 134, .95), FogSpec(110, -56, 250, 146, .95, reverse: true), FogSpec(230, -26, 230, 134, .95),
            FogSpec(-40, 40, 200, 116, .9, reverse: true), FogSpec(240, 48, 190, 110, .9), FogSpec(90, 70, 170, 100, .7, reverse: true),
          ])),
          if (!dimmed && _above().isNotEmpty)
            Positioned(left: 0, right: 0, top: 112, child: Center(child: Pressable(
              onTap: () => _scroll.animateTo(math.max(0, _offset - 460), duration: const Duration(milliseconds: 500), curve: Curves.easeOut),
              semantics: _above().join(' · '),
              child: _dimChip([const PictIcon(Pict.up, size: 10, color: K.muted), St.thin(_above().join(' · '), size: 10.5, color: K.muted)]),
            ))),
          // header
          const Positioned(left: 0, right: 0, top: 0, height: 120, child: IgnorePointer(child: EdgeBand.top(outer: Color(0x990E0814), child: DecoratedBox(decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x990E0814), Color(0x000E0814)])))))),
          Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => _back(context), semantics: t.mpBackToPlane)),
          Positioned(left: 70, top: 10, width: 266, height: 44, child: Stack(clipBehavior: Clip.none, children: [
            RegionBanner(width: 266, height: 44, child: Padding(padding: const EdgeInsets.only(left: 16), child: Column(mainAxisSize: MainAxisSize.min, children: [
              FittedBox(fit: BoxFit.scaleDown, child: St(r.name, size: 15)),
              const SizedBox(height: 1),
              FittedBox(fit: BoxFit.scaleDown, child: St.thin(_subtitle(t, r), size: 9.5, spacing: filter == MapFilter.all || filter == MapFilter.battle ? .2 : .5,
                  color: kind == 'meditate' ? K.jade1 : kind == 'train' ? K.vioText : K.goldEdge)),
            ]))),
            Positioned(left: -14, top: 2, child: Seal(r.seal, size: 40, fontSize: 15)),
          ])),
          Positioned(right: 12, top: 12, child: Pressable(onTap: () => showRegionInfo(context, g, widget.region), semantics: t.mpAbout,
              child: Medallion(size: 44, child: KitImage(Art.ui('kit/controls/btn_info'), width: 30, height: 30)))),
          // filters
          Positioned(left: 0, right: 0, top: 54, child: Semantics(label: t.mpShow, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (final f in MapFilter.values) ...[
              if (f != MapFilter.all) const SizedBox(width: 6),
              _filterChip(t, f),
            ],
          ]))),
          if (kind != null) Positioned(left: 0, right: 0, top: 98, child: Center(child: _bestChip(t, kind))),
          // sheets
          if (selMap != null && selGround == null) Positioned.fill(child: _islandSheet(t, selMap!)),
          if (selGround != null) Positioned.fill(child: _groundSheet(t, selGround!)),
        ]),
    );
  }

  void _back(BuildContext context) {
    g.audio.sfx('ui_tap');
    if (selMap != null || selGround != null) {
      setState(() {
        selMap = null;
        selGround = null;
      });
      return;
    }
    context.canPop() ? context.pop() : context.go('/map');
  }

  /// Names of the places hidden above the visible area ("Trial Tower · Frozen Abyss").
  List<String> _above() => [
        for (final p in places)
          if (p.at.dy < _offset + 150) _placeName(p, short: true),
      ];

  String _placeName(Place p, {bool short = false}) => switch (p.kind) {
        PlaceKind.map => maps[p.map].name,
        PlaceKind.dungeon => dungeonPlaceName(p.dungeon!, short: short),
        PlaceKind.tower => M2Place.towerName,
      };

  String _subtitle(L10n t, RegionDef r) {
    if (filter == MapFilter.meditate || filter == MapFilter.train) {
      final k = filter == MapFilter.meditate ? 'meditate' : 'train';
      final n = places.where((p) => p.kind == PlaceKind.map && vm.groundOf(p.map)?.kind == k).length;
      return (k == 'meditate' ? t.mpSitesHere('$n') : t.mpGroundsHere('$n')).toUpperCase();
    }
    final band = r.band.split('–').map((id) => realmNameOf(Balance.realmIds.indexOf(id))).join(' – ');
    final nMaps = places.where((p) => p.kind == PlaceKind.map).length;
    return [
      band,
      t.mpMapsCount('$nMaps'),
      for (final p in places)
        if (p.kind == PlaceKind.dungeon)
          switch (p.dungeon) { 'd1' => t.mpCave, 'd2' => t.mpTomb, 'd3' => t.mpValley, 'd4' => t.mpGarden, _ => t.mpLabyrinth },
      if (places.any((p) => p.kind == PlaceKind.tower)) t.mpTower,
    ].join(' · ').toUpperCase();
  }

  Widget _filterChip(L10n t, MapFilter f) {
    final on = filter == f;
    final (label, icon, grad, txt, glow) = switch (f) {
      MapFilter.all => (t.mpFilterAll, null, MapFilterChip.gold, K.rose, const Color(0xB3FFD45A)),
      MapFilter.battle => (t.mpFilterBattle, PictIcon(Pict.kills, size: 13, color: on ? K.white : const Color(0xFFFF8A72), strokeWidth: 2.8), MapFilterChip.red, K.white,
          const Color(0xB3E0533D)),
      MapFilter.meditate => (t.mpFilterMeditate, PictIcon(Pict.lotus, size: 13, color: on ? const Color(0xFF0A2E22) : const Color(0xFF5FE0B0)), MapFilterChip.jade,
          const Color(0xFF0A2E22), const Color(0xCC3FC79A)),
      MapFilter.train => (t.mpFilterTrain, PictIcon(Pict.mountain, size: 13, color: on ? const Color(0xFF1E1440) : const Color(0xFFB8A8F0)), MapFilterChip.violet,
          const Color(0xFF1E1440), const Color(0xCC8C7BD9)),
    };
    return MapFilterChip(label: label, icon: icon, on: on, onGradient: grad, onText: txt, onGlow: glow, onTap: () {
      g.audio.sfx('ui_tap');
      setState(() {
        filter = f;
        selGround = null;
      });
    });
  }

  Widget _dimChip(List<Widget> kids) => Container(
        padding: const EdgeInsets.fromLTRB(10, 2.5, 10, 2.5),
        decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.dim, width: 1.5),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [kids[0], const SizedBox(width: 5), kids[1]]),
      );

  Widget _bestChip(L10n t, String kind) {
    final (b, where) = vm.best(kind);
    final text = where.isEmpty ? t.mpBestNoRegion(b.name, fmtMult(sim.groundEffMult(b))) : t.mpBest(b.name, fmtMult(sim.groundEffMult(b)), where);
    return Pressable(
      onTap: () {
        g.audio.sfx('ui_tap');
        if (b.map == 0) return;
        final r = sim.regionOf(b.map - 1);
        if (r == widget.region) {
          setState(() {
            selMap = null;
            selGround = b;
          });
        } else {
          context.pushReplacement('/map/region/${r + 1}?f=$kind&sel=${b.id}');
        }
      },
      semantics: kind == 'meditate' ? t.mpBestSiteLabel(b.name, fmtMult(sim.groundEffMult(b)), where) : t.mpBestGroundLabel(b.name, fmtMult(sim.groundEffMult(b)), where),
      child: Container(
        height: 26,
        padding: const EdgeInsets.fromLTRB(8, 0, 10, 0),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jade3, Color(0xFF0A3F30)]),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: K.jade2, width: 1.5),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1)],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const PictIcon(Pict.star, size: 13, color: K.gold2, outline: K.rose),
          const SizedBox(width: 6),
          St.thin(text, size: 11, color: K.jade1),
          const SizedBox(width: 6),
          const PictIcon(Pict.chevronRight, size: 10, color: K.jade1),
        ]),
      ),
    );
  }

  // ------------------------------------------------------------------ islands
  List<Widget> _place(L10n t, Place p, {bool highlight = false, bool onlyIsland = false}) {
    final at = p.at;
    final open = _placeOpen(p);
    final isMap = p.kind == PlaceKind.map;
    final here = isMap && p.map == g.state.mapIdx;
    final beaten = isMap && sim.bossClearedOn(p.map);
    final selected = isMap && selMap == p.map;
    final out = <Widget>[];
    if (!onlyIsland && (selected || (here && selMap == null))) {
      out.add(Positioned(left: at.dx - 120, top: at.dy - 120, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
          child: const RadialGlow(width: 240, height: 240, colors: [Color(0xBFFFE7A0), Color(0x4DFFD45A), Color(0x00FFD45A)], stops: [0, .55, 1]))))));
    }
    Widget island = KitImage(p.art, width: 180, height: 162, filter: open ? null : _lockFilter);
    if (open) {
      final img = island;
      island = Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm, 5, 4)), child: img));
    }
    out.add(Positioned(left: at.dx - 90, top: at.dy - 81, width: 180, height: 162, child: Pressable(
        onTap: () => _tap(p), sink: 0, semantics: _placeLabel(t, p), child: island)));
    if (onlyIsland) return out;
    if (!open) {
      out.add(Positioned(left: at.dx - 17, top: at.dy - 32, child: IgnorePointer(child: KitImage(Art.ui('kit/map/lock_badge'), width: 34, height: 34,
          dropShadow: const Offset(0, 2), dropColor: K.shadow50))));
    }
    if (beaten) {
      out.add(Positioned(left: at.dx - 32, top: at.dy - 56, child: const IgnorePointer(child: BeatSeal(size: 64))));
    }
    // the plate
    final name = _placeName(p, short: true);
    final w = (name.length * 7.5 + 70).clamp(140.0, 230.0);
    final right = isMap && p.slot == 0;
    final plateAt = right
        ? at + const Offset(170, -44)
        : p.kind == PlaceKind.tower
            ? at + const Offset(0, -112) // F14: the tower's plate floats above its pagoda
            : at + Offset(0, (p.slot.isOdd ? 76 : 64) + (_pinAbove(p) ? 14 : 0));
    // the plate keeps 12 px from the screen edges (rounded phone corners); its sub chip follows
    final plateX = plateAt.dx.clamp(12 + w / 2, 378 - w / 2);
    out.add(Positioned(left: plateX - 120, top: plateAt.dy, width: 240, child: IgnorePointer(child: Column(children: [
      NamePlate(name, width: w, fontSize: right ? 12.5 : 12, color: open ? K.white : K.muted, elemIcon: isMap ? vm.elemIcon(maps[p.map].element) : null),
      const SizedBox(height: 3),
      _sub(t, p, open),
    ]))));
    if (here) {
      out.add(Positioned(left: at.dx - 20, top: at.dy - 128, child: IgnorePointer(child: PlayerPin(portrait: heroLook(g.sim, 'portrait').path))));
    }
    return out;
  }

  static final _lockFilter = ColorFilter.matrix(<double>[
    for (final row in [
      [.213 + .787 * .45, .715 - .715 * .45, .072 - .072 * .45],
      [.213 - .213 * .45, .715 + .285 * .45, .072 - .072 * .45],
      [.213 - .213 * .45, .715 - .715 * .45, .072 + .928 * .45],
    ]) ...[for (final v in row) v * .62, 0, 0],
    0, 0, 0, 1, 0,
  ]);

  String _placeLabel(L10n t, Place p) {
    switch (p.kind) {
      case PlaceKind.map:
        final m = maps[p.map];
        final lock = vm.lockReason(p.map);
        return lock != null
            ? t.mpIslandLocked(m.name, elemNames[m.element]!, vm.rangeChip(m), lock)
            : t.mpIsland(m.name, elemNames[m.element]!, vm.rangeChip(m), '${vm.frontier(p.map).clamp(0, 2) + 1}');
      case PlaceKind.dungeon:
        final id = p.dungeon!;
        return unbuiltDungeons.containsKey(id)
            ? t.mpComingSoonLabel(dungeonPlaceName(id))
            : t.mpDungeonLabel(dungeonPlaceName(id), '${sim.dungeonEntriesLeft(id)}', '$dungeonFreeEntries');
      case PlaceKind.tower:
        return '${M2Place.towerName}, ${t.mpTowerFloor('${sim.towerFloorNow}')}';
    }
  }

  Widget _sub(L10n t, Place p, bool open) {
    switch (p.kind) {
      case PlaceKind.map:
        final i = p.map;
        if (!open) {
          return MapSub(gradient: MapSub.red, border: K.rose, children: [
            const PictIcon(Pict.lock, size: 10, color: K.goldEdge),
            St.thin(vm.lockReason(i) ?? '', size: 10.5, color: K.hpText),
          ]);
        }
        final f = vm.frontier(i);
        final txt = sim.bossClearedOn(i) ? t.mpBossDefeated : f >= 3 ? t.bvBossAwaits : t.mpZoneProgress('${f + 1}', '${sim.winsOn(i)[f]}', '$winsToClear');
        return MapSub(padding: const EdgeInsets.fromLTRB(8, 2.5, 8, 2.5), children: [Beads(sim.zonesCleared(i)), St.thin(txt, size: 10.5, color: K.goldEdge)]);
      case PlaceKind.dungeon:
        final id = p.dungeon!;
        final txt = unbuiltDungeons.containsKey(id)
            ? t.mpComingSoon
            : open
                ? t.mpDungeonEntries('${sim.dungeonEntriesLeft(id)}', '$dungeonFreeEntries')
                : (sim.dungeonLockReason(id) ?? t.mpComingSoon);
        return MapSub(children: [KitImage(Art.ui('kit/map/node_dungeon'), width: 14, height: 14), St.thin(txt, size: 10.5, color: K.muted)]);
      case PlaceKind.tower:
        return MapSub(children: [KitImage(Art.ui('kit/map/node_tower'), width: 14, height: 14),
          St.thin(t.mpTowerFloor('${sim.towerFloorNow}'), size: 10.5, color: K.muted)]);
    }
  }

  // ------------------------------------------------------------------ ground pins
  String _groundIcon(GroundDef gd) => Art.ui(gd.meditate ? 'kit/map/node_ground_meditate' : 'kit/map/node_ground_train');

  String _groundLabel(L10n t, GroundDef gd) {
    final kind = gd.meditate ? t.mpSite : t.mpGround;
    final lock = sim.groundLockReason(gd.id);
    return lock == null ? t.mpGroundPin(gd.name, kind, fmtMult(sim.groundEffMult(gd))) : t.mpGroundPinSealed(gd.name, kind, fmtMult(sim.groundEffMult(gd)), lock);
  }

  List<Widget> _smallPin(L10n t, GroundDef gd) {
    final at = _pinAt(gd);
    final sealed = !sim.groundUsable(gd.id);
    final isBest = sim.bestGround(gd.kind).id == gd.id;
    return [
      Positioned(left: at.dx - 22, top: at.dy - 22, width: 44, height: 64, child: Pressable(
        onTap: () {
          g.audio.sfx('ui_tap');
          setState(() {
            selMap = null;
            selGround = gd;
          });
        },
        sink: 0,
        semantics: _groundLabel(t, gd),
        child: Stack(clipBehavior: Clip.none, children: [
          KitImage(_groundIcon(gd), width: 44, height: 44, dropShadow: const Offset(0, 2), dropColor: K.shadow50, filter: sealed ? grayBright(.6, .7) : null),
          if (sealed) Positioned(right: -8, top: -6, child: KitImage(Art.ui('kit/map/lock_badge'), width: 20, height: 20)),
          if (isBest && !sealed) const Positioned(left: -6, top: -6, child: PictIcon(Pict.star, size: 14, color: K.gold2, outline: K.rose)),
          Positioned(left: -20, right: -20, top: 44, child: Center(child: KitChip(fmtMult(sim.groundEffMult(gd)), size: 10.5, thin: true,
              color: gd.meditate ? K.jade1 : K.vioText))),
        ]),
      )),
    ];
  }

  /// F14: the island's own ground is lit (Meditate / Train filter) and its big pin sits just above the
  /// island, so the pin's name plate and requirement chip come down to the island's plate: that plate drops 14 px
  /// to stay clear of them (Glacial Cave over Frozen Abyss, as on the board).
  bool _pinAbove(Place p) {
    if (p.kind != PlaceKind.map) return false;
    final gd = vm.groundOf(p.map);
    final kind = filter == MapFilter.meditate ? 'meditate' : filter == MapFilter.train ? 'train' : null;
    final dy = groundPinOffset[p.map]?.dy ?? -64;
    return gd != null && gd.kind == kind && dy < 0 && dy > -40; // a pin 60+ px up clears the plate anyway
  }

  List<Widget> _bigPin(L10n t, GroundDef gd) {
    final at = _pinAt(gd);
    final sealed = !sim.groundUsable(gd.id);
    final jade = gd.meditate;
    final plateW = (gd.name.length * 7.6 + 50).clamp(150.0, 250.0);
    final plateX = at.dx.clamp(12 + plateW / 2, 378 - plateW / 2); // 12 px from the screen edges
    final reqs = [
      if (!sim.groundRealmOk(gd)) t.mpRequires('${realmAbbr(gd.minRealm)} ${gd.minLevel}'),
      if (!sim.groundUnlocked(gd.id)) gd.bossName ?? '',
    ];
    return [
      Positioned(left: at.dx - 70, top: at.dy - 70, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
          child: RadialGlow(width: 140, height: 140, stops: const [0, .55, 1],
              colors: jade ? const [Color(0xD9A0FFD6), Color(0x593FC79A), Color(0x003FC79A)] : const [Color(0xD9E6DCFF), Color(0x598C7BD9), Color(0x008C7BD9)]))))),
      Positioned(left: at.dx - 40, top: at.dy - 40, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 12),
          child: DashedCircle(size: 80, width: 2.5, color: jade ? const Color(0xF2C8FFE6) : const Color(0xF2E6DCFF)))))),
      Positioned(left: at.dx - 30, top: at.dy - 30, width: 60, height: 60, child: Pressable(
        onTap: () => setState(() => selGround = gd),
        sink: 0,
        semantics: _groundLabel(t, gd),
        child: KitImage(_groundIcon(gd), width: 60, height: 60, dropShadow: const Offset(0, 3), dropColor: K.shadow50),
      )),
      if (sealed) Positioned(left: at.dx + 14, top: at.dy - 30, child: IgnorePointer(child: KitImage(Art.ui('kit/map/lock_badge'), width: 24, height: 24))),
      Positioned(left: at.dx - 30, top: at.dy + 26, child: IgnorePointer(child: Container(
        padding: const EdgeInsets.fromLTRB(8, 1.5, 8, 1.5),
        decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: jade ? K.jade2 : K.vio2, width: 1.5),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
        child: St(fmtMult(sim.groundEffMult(gd)), size: 13, color: jade ? K.jade1 : K.vioText),
      ))),
      Positioned(left: plateX - 140, top: at.dy + 54, width: 280, child: IgnorePointer(child: Column(children: [
        NamePlate(gd.name, width: plateW),
        if (reqs.isNotEmpty) ...[
          const SizedBox(height: 3),
          MapSub(gradient: MapSub.red, border: K.rose, children: [St.thin(reqs.join(' · '), size: 10.5, color: K.hpText)]),
        ],
      ]))),
    ];
  }

  // ------------------------------------------------------------------ the island preview sheet (F13)
  Widget _islandSheet(L10n t, int i) {
    final m = maps[i];
    final open = sim.mapUnlocked(i);
    final f = vm.frontier(i);
    final boss = monsters[m.boss]!;
    final next = m.n < maps.length ? maps[m.n] : null;
    final gd = vm.groundOf(i);
    final beaten = sim.bossClearedOn(i);
    final kpm = vm.fx?.kpm ?? (open ? sim.combatEstimate(i, math.min(f, 2)).killsPerMin.toStringAsFixed(1) : null);
    final zoneLine = !open
        ? (vm.lockReason(i) ?? '')
        : f >= 3
            ? (beaten ? t.mpBossDefeated : t.bvBossAwaits)
            : t.mpZoneLine('${f + 1}', m.zones[f].name, '${sim.winsOn(i)[f]}', '$winsToClear');
    return Stack(children: [
      Positioned.fill(child: GestureDetector(onTap: () => KitSound.tap(() => setState(() => selMap = null), 'ui_close'), behavior: HitTestBehavior.translucent)),
      MapSheet(top: 690, height: 174, child: Semantics(label: t.mpPreviewLabel(m.name), child: Stack(children: [
        Positioned(left: 16, top: 12, right: 140, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            KitImage(vm.elemIcon(m.element), width: 30, height: 30),
            const SizedBox(width: 7),
            Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: St(m.name, size: 18))),
            const SizedBox(width: 7),
            KitChip(vm.rangeChip(m), size: 10.5, thin: true),
          ]),
          const SizedBox(height: 7),
          Row(children: [
            Beads(sim.zonesCleared(i)),
            const SizedBox(width: 7),
            Flexible(child: Text(zoneLine, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(11.5, color: K.muted, height: 1.2))),
          ]),
          const SizedBox(height: 7),
          Row(children: [
            CropCircle(img: MonsterArt.path(boss), size: 28, imgRect: portraitCrop(MonsterArt.sprite(boss), 28)),
            const SizedBox(width: 7),
            Flexible(child: Text.rich(TextSpan(style: nunito(11.5, color: K.muted, height: 1.2), children: [
              TextSpan(text: '${t.mpBoss} '),
              TextSpan(text: boss.name, style: baloo(12.5, color: K.hp1).copyWith(shadows: KOutline.thin)),
              TextSpan(text: ' · ${elemNames[boss.element]}, ${boss.archetype}'),
            ]), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 7),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 1), child: PictIcon(beaten ? Pict.checkSmall : Pict.lock, size: 14, color: K.goldEdge)),
            const SizedBox(width: 6),
            Expanded(child: Text.rich(TextSpan(style: nunito(11, color: K.tanDim2, height: 1.25), children: [
              if (beaten) TextSpan(text: t.mpUnlocked)
              else ...[
                TextSpan(text: '${t.mpDefeatUnlocks} '),
                if (next != null) TextSpan(text: next.name, style: const TextStyle(color: K.cream)),
                if (next != null && gd != null) TextSpan(text: ' ${t.mpAnd} '),
                if (gd != null) TextSpan(text: gd.name, style: TextStyle(color: gd.meditate ? K.jade1 : K.vioText)),
                if (gd != null) TextSpan(text: ' (${gd.meditate ? t.tileCultivate : t.tileTrain} ${fmtMult(sim.groundEffMult(gd))})'),
              ],
            ]))),
          ]),
        ])),
        Positioned(right: 16, top: 30, width: 118, height: 58, child: KitButton(
          tone: BtnTone.red,
          height: 58,
          onTap: open
              ? () {
                  g.audio.sfx('ui_tap');
                  context.push('/map/stage/${m.n}');
                }
              : null,
          semantics: t.mpEnterLabel(m.name),
          child: Padding(padding: const EdgeInsets.only(left: 5), child: Row(mainAxisSize: MainAxisSize.min, children: [
            St(t.mpEnter, size: 18, color: open ? K.white : K.muted),
            const SizedBox(width: 6),
            PictIcon(Pict.chevronRight, size: 16, color: open ? K.white : K.muted),
          ])),
        )),
        if (kpm != null) Positioned(right: 16, width: 118, top: 96, child: Center(child: St.thin(t.mpKpm(kpm), size: 10.5, color: K.tanDim2))),
      ]))),
    ]);
  }

  // ------------------------------------------------------------------ the ground sheet (F14)
  Widget _groundSheet(L10n t, GroundDef gd) {
    final usable = sim.groundUsable(gd.id);
    final unlocked = sim.groundUnlocked(gd.id);
    final realmOk = sim.groundRealmOk(gd);
    final eff = sim.groundEffMult(gd);
    final (best, _) = vm.best(gd.kind);
    final bestEff = sim.groundEffMult(best);
    final match = sim.groundElementMatch(gd);
    final current = sim.activeGround(gd.kind).id == gd.id;
    final mapIdx = gd.map - 1;
    final elemGlyph = elemHanzi[gd.element] ?? '';
    final kindLbl = gd.meditate ? t.mpSiteKind(elemNames[gd.element]!) : t.mpGround;
    final sealedLine = !unlocked ? t.mpSealedDefeat(gd.bossName ?? '', gd.mapName ?? '') : !realmOk ? t.mpRequires('${realmAbbr(gd.minRealm)} ${gd.minLevel}') : null;
    final diff = bestEff <= 0 ? 0 : ((eff / bestEff - 1) * 100).round();
    Widget fact(String k, Widget v) => Expanded(child: DarkBox(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(k.toUpperCase(), maxLines: 1, style: baloo(9.5, color: K.tanDim2, spacing: .8, height: 1.1)),
          const SizedBox(height: 2),
          v,
        ])));
    Widget box(Widget child, {Gradient? grad, Color border = K.roseRim, EdgeInsets pad = const EdgeInsets.fromLTRB(9, 4.5, 9, 4.5)}) =>
        DarkBox(padding: pad, gradient: grad, border: border, child: child);
    Widget k(String s, [Color c = K.tanDim2]) => Text(s.toUpperCase(), maxLines: 1, style: baloo(9, color: c, spacing: .6, height: 1.1));
    final action = gd.meditate ? t.mpMeditateHere : t.mpTrainHere;
    return Stack(children: [
      Positioned.fill(child: GestureDetector(onTap: () => KitSound.tap(() => setState(() => selGround = null), 'ui_close'), behavior: HitTestBehavior.translucent)),
      MapSheet(top: 536, height: 320, child: Semantics(label: gd.name, child: Stack(children: [
        Positioned(left: 16, right: 16, top: 12, child: Row(children: [
          Container(
            width: 112,
            height: 78,
            decoration: BoxDecoration(color: const Color(0xFF0E1626), borderRadius: BorderRadius.circular(12), border: Border.all(color: K.rose, width: 2.5),
                boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 3))]),
            foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(9.5), border: Border.all(color: const Color(0xFFD6A443), width: 2)),
            child: ClipRRect(borderRadius: BorderRadius.circular(9.5), child: Stack(clipBehavior: Clip.hardEdge, children: [
              Positioned(left: -46.5, top: -152.5, width: 200, height: 433, child: KitImage(Art.bg(gd.art.replaceFirst('bg/', '')), width: 200, height: 433)),
              if (elemGlyph.isNotEmpty)
                Positioned(right: 6, bottom: 6, child: Text(elemGlyph, style: brush(20, color: K.qiText).copyWith(
                    shadows: const [Shadow(color: Color(0xFF0E1626), blurRadius: 3), Shadow(color: K.rose, offset: Offset(0, 2))]))),
            ])),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(kindLbl.toUpperCase(), style: lbl(color: gd.meditate ? const Color(0xFF5FE0B0) : K.vioText)),
            const SizedBox(height: 3),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(gd.name, size: 16.5)),
            if (sealedLine != null) ...[
              const SizedBox(height: 3),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(padding: EdgeInsets.only(top: 1), child: PictIcon(Pict.lock, size: 12, color: K.hp1)),
                const SizedBox(width: 5),
                Expanded(child: Text(sealedLine, style: nunito(11, color: K.hp1, weight: FontWeight.w800, height: 1.2))),
              ]),
            ],
          ])),
        ])),
        Positioned(left: 16, right: 16, top: 102, child: Row(children: [
          fact(t.mpUnlockedBy, Text(gd.bossName ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: baloo(12, color: unlocked ? K.cream : K.hp1))),
          const SizedBox(width: 6),
          fact(t.mpMinRealm, Text.rich(TextSpan(children: [
            TextSpan(text: '${realmAbbr(gd.minRealm)} ${gd.minLevel} '),
            TextSpan(text: t.mpYou('${realmAbbr(g.state.realm)} ${g.state.level}'), style: baloo(10.5, color: realmOk ? K.jade1 : K.hp1)),
          ]), maxLines: 1, style: baloo(12, color: K.cream))),
          const SizedBox(width: 6),
          fact(t.mpUpkeep, Text(gd.upkeep <= 0 ? t.mpFree : t.mpUpkeepPerHour(fmtNum(gd.upkeep)), style: baloo(12, color: K.jade1))),
        ])),
        Positioned(left: 16, right: 16, top: 152, child: Row(children: [
          box(Column(children: [k(t.mpBase), const SizedBox(height: 1), St(fmtMult(gd.mult), size: 15)])),
          const SizedBox(width: 6),
          Text('+', style: baloo(16, color: K.goldRim)),
          const SizedBox(width: 6),
          box(pad: const EdgeInsets.symmetric(horizontal: 9, vertical: 7), Row(mainAxisSize: MainAxisSize.min, children: [
            if (gd.meditate) KitImage(vm.elemIcon(gd.element), width: 22, height: 22)
            else KitImage(Art.ui('screens/${exercises[gd.focus]?.icon ?? 'ex_stone_lifting'}'), width: 22, height: 22),
            const SizedBox(width: 5),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              k(gd.meditate ? t.mpElemMatch(elemNames[gd.element]!) : t.mpFocus),
              const SizedBox(height: 1),
              gd.meditate
                  ? St.thin(match ? '+${(groundElementBonus * 100).round()}%' : '+0%', size: 13, color: match ? K.qiText : K.dim)
                  : St.thin(exercises[gd.focus]?.name ?? '', size: 11, color: K.vioText),
            ]),
          ])),
          const SizedBox(width: 6),
          Text('=', style: baloo(16, color: K.goldRim)),
          const SizedBox(width: 6),
          Expanded(child: box(
            grad: gd.meditate
                ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jade3, Color(0xFF0A3F30)])
                : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.vio3, Color(0xFF2E2266)]),
            border: gd.meditate ? K.jade2 : K.vio2,
            Column(children: [k(t.mpEffective, gd.meditate ? K.jade1 : K.vioText), const SizedBox(height: 1), St(fmtMult(eff), size: 22, color: gd.meditate ? K.jade1 : K.vioText)]),
          )),
        ])),
        Positioned(left: 16, right: 16, top: 206, child: Row(children: [
          PictIcon(diff >= 0 ? Pict.upShort : Pict.down, size: 14, color: const Color(0xFF5FE0B0)),
          const SizedBox(width: 6),
          Expanded(child: Text.rich(TextSpan(style: nunito(11.5, color: K.muted, height: 1.2), children: best.id == gd.id
              ? [TextSpan(text: gd.meditate ? t.mpYourBestSite : t.mpYourBestGround)]
              : [
                  TextSpan(text: '${diff >= 0 ? '+' : '−'}${diff.abs()}%', style: const TextStyle(color: K.jade1, fontWeight: FontWeight.w800)),
                  TextSpan(text: ' ${diff >= 0 ? t.mpOverBest(best.name, fmtMult(bestEff)) : t.mpUnderBest(best.name, fmtMult(bestEff))}'),
                ]), maxLines: 1, overflow: TextOverflow.ellipsis)),
        ])),
        Positioned(left: 16, right: 16, top: 232, child: Row(children: [
          Expanded(flex: 100, child: KitButton(
            tone: BtnTone.primary,
            height: 54,
            onTap: usable && !current
                ? () {
                    g.act((s) => s.selectGround(gd.id), sfx: 'ui_tap');
                    g.setActivity(gd.meditate ? Activity.meditate : Activity.train);
                    context.go('/');
                  }
                : null,
            semantics: action,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (!usable) ...[const PictIcon(Pict.lock, size: 16, color: K.tanDim2, strokeWidth: 3), const SizedBox(width: 6)],
              St(current ? (gd.meditate ? t.mpMeditatingHere : t.mpTrainingHere) : action, size: 15, color: usable && !current ? K.white : K.tanDim2),
            ]),
          )),
          if (!usable && gd.mapName != null) ...[
            const SizedBox(width: 10),
            Expanded(flex: 115, child: KitButton(
              tone: BtnTone.red,
              height: 54,
              onTap: () {
                g.audio.sfx('ui_tap');
                if (sim.mapUnlocked(mapIdx)) {
                  context.push('/map/stage/${gd.map}');
                } else {
                  final p = places.where((p) => p.map == mapIdx).firstOrNull;
                  setState(() {
                    selGround = null;
                    selMap = mapIdx;
                  });
                  if (p != null) _scroll.animateTo((p.at.dy - 630).clamp(0.0, 844.0), duration: const Duration(milliseconds: 500), curve: Curves.easeOut);
                }
              },
              semantics: t.mpGoTo(gd.mapName!),
              child: Padding(padding: const EdgeInsets.only(left: 4), child: Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: St(t.mpGoTo(gd.mapName!), size: 15))),
                const SizedBox(width: 6),
                const PictIcon(Pict.chevronRight, size: 14, color: K.white),
              ])),
            )),
          ],
        ])),
      ]))),
    ]);
  }
}

/// The red 击败 seal of a cleared map (shared with F15/F16) (F16 frame 3: 64 px, 3 px rim, radius 9, rotated -12°).
class BeatSeal extends StatelessWidget {
  final double size;
  const BeatSeal({super.key, required this.size});
  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -12 * math.pi / 180,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const RadialGradient(center: Alignment(-.2, -.3), radius: .9, colors: [K.seal1, K.seal2]),
            borderRadius: BorderRadius.circular(size * .14),
            border: Border.all(color: K.goldEdge, width: 3),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 3), BoxShadow(color: Color(0xCCF04A30), blurRadius: 34)],
          ),
          child: Text('击\n败', textAlign: TextAlign.center, style: brush(size * .4, color: K.goldEdge, height: .9)),
        ),
      );
}

