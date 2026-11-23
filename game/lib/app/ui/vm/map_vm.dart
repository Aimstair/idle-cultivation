// View model of the map screens: World map (F12), Region map + filters (F13/F14), Stage map (F15) and
// the boss-defeat storyboard (F16). Layout anchors come from art/bg/MAPSCREENS-BRIEF.md (world region
// centres, region island slots S1-S6, stage anchors) and the boards' hand placement of plates, pins
// and beads. Places the M1 core does not model (D2, the Trial Tower, region 4) are listed here from
// content/00-Registry and shown locked ("Coming soon") outside board fixtures.

import 'dart:math' as math;
import 'dart:ui';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import '../kit/art.dart';
import 'm1_fixture.dart';

// ------------------------------------------------------------------ world (F12)

class WorldRegion {
  final int n; // 1-based
  final String name, band, seal, sealArt;
  final Offset at; // centre in the 390 x 1688 scroll (MAPSCREENS-BRIEF §1)
  final double bannerW;
  const WorldRegion(this.n, this.name, this.band, this.seal, this.sealArt, this.at, this.bannerW);

  /// The shown name and realm band in the player's language: regions 1-6 from content/maps.dart `regions`,
  /// the sealed region 7 from its own line. [name] / [band] are the English keys (F12 reads realm ids from [band]).
  String get label => n <= regions.length ? regions[n - 1].name : ct('region.7.name', 'Sword Tomb Abyss');
  String get bandLabel => n <= regions.length ? regions[n - 1].band : realmAbbr(8);
}

/// Regions 1-6 are in the core (content/maps.dart `regions`, v1.0 tops out at Void Breaking); region 7
/// is the next, locked one past them (00-Registry §3b: Sword Tomb Abyss · MA, M3). Centres from
/// MAPSCREENS-BRIEF §1.
const worldRegions = <WorldRegion>[
  WorldRegion(1, 'Mortal Valley', 'MO–QS', '开脉', 'kit/status/seal_01_mo', Offset(200, 1540), 184),
  WorldRegion(2, 'Azure Lake Province', 'FE', '筑基', 'kit/status/seal_04_fe', Offset(120, 1330), 212),
  WorldRegion(3, 'Thunder Spine Mountains', 'GC', '金丹', 'kit/status/seal_05_gc', Offset(270, 1120), 234),
  WorldRegion(4, 'Ghost Mist Wilds', 'NS', '元婴', 'kit/status/seal_06_ns', Offset(110, 910), 196),
  WorldRegion(5, 'Sky Bridge Heights', 'SF', '化神', 'kit/status/seal_07_sf', Offset(280, 700), 206),
  WorldRegion(6, 'Shattered Void Expanse', 'VB', '破虚', 'kit/status/seal_08_vb', Offset(120, 490), 232),
  WorldRegion(7, 'Sword Tomb Abyss', 'MA', '大乘', 'kit/status/seal_09_ma', Offset(270, 300), 206),
];

/// The trail between region centres (board F12 path data, in scroll units; regions 5-7 follow the
/// board's S-curve between the brief's centres).
const worldTrail = <String>[
  'M196 1620 C212 1582 206 1556 200 1540',
  'M200 1540 C180 1490 118 1410 120 1330',
  'M120 1330 C122 1250 268 1200 270 1120',
  'M270 1120 C272 1040 112 990 110 910',
  'M110 910 C108 830 278 780 280 700',
  'M280 700 C282 620 118 570 120 490',
  'M120 490 C122 410 268 380 270 300',
];

/// The Mortal Plane has 8 regions (00-Registry §3b).
const worldRegionCount = 8;

/// The highest region shown on the World map: the one after the last open region (the rest sit in
/// clouds above it, "Regions above your next one stay hidden in clouds").
int worldShownMax(bool Function(int r) unlocked) {
  var last = 0;
  for (var r = 0; r < worldRegions.length; r++) {
    if (unlocked(r)) last = r;
  }
  return math.min(worldRegions.length - 1, last + 1);
}

// ------------------------------------------------------------------ region (F13 / F14)

enum PlaceKind { map, dungeon, tower }

class Place {
  final PlaceKind kind;
  final int map; // map index for kind == map
  final String? dungeon; // 'd1', 'd2'
  final int slot; // 0-based island slot S1..S6
  const Place.map(this.map, this.slot) : kind = PlaceKind.map, dungeon = null;
  const Place.dungeon(this.dungeon, this.slot) : kind = PlaceKind.dungeon, map = -1;
  const Place.tower(this.slot) : kind = PlaceKind.tower, map = -1, dungeon = null;
  Offset get at => islandSlots[slot];
  String get art => switch (kind) {
        PlaceKind.map => Art.bg('maps/islands/${maps[map].island}'),
        PlaceKind.dungeon => Art.bg('maps/islands/island_dun0${dungeon!.substring(1)}'),
        PlaceKind.tower => Art.bg('maps/islands/island_tower'),
      };
}

/// Island slot centres, bottom to top (MAPSCREENS-BRIEF §2).
const islandSlots = <Offset>[Offset(110, 1480), Offset(280, 1250), Offset(110, 1020), Offset(280, 790), Offset(110, 560), Offset(280, 330)];

/// The places of each region in slot order (MAPSCREENS-BRIEF §2 table).
const regionPlaces = <List<Place>>[
  [Place.map(0, 0), Place.map(1, 1)],
  [Place.map(2, 0), Place.dungeon('d1', 1), Place.map(3, 2), Place.map(4, 3)],
  [Place.map(5, 0), Place.dungeon('d2', 1), Place.map(6, 2), Place.tower(3), Place.map(7, 4)],
  [Place.map(8, 0), Place.dungeon('d3', 1), Place.map(9, 2), Place.map(10, 3)],
  [Place.map(11, 0), Place.dungeon('d4', 1), Place.map(12, 2), Place.map(13, 3)],
  [Place.map(14, 0), Place.dungeon('d5', 1), Place.map(15, 2), Place.map(16, 3)],
];

/// Where a map's Cultivation Ground pin sits relative to its island (F13: Thunderstruck Summit
/// (-74, -64), Venom-Steeped Pools (+94, +26); F14: Glacial Cave (+108, -24); the others follow the
/// side of their slot).
const groundPinOffset = <int, Offset>{
  0: Offset(-74, -64), 1: Offset(-96, -60), 2: Offset(-74, -64), 3: Offset(94, 26), 4: Offset(-96, 26),
  5: Offset(-74, -64), 6: Offset(94, 26), 7: Offset(108, -24),
  // regions 4-6: S1, S3, S4 like region 2
  8: Offset(-74, -64), 9: Offset(94, 26), 10: Offset(-96, 26),
  11: Offset(-74, -64), 12: Offset(94, 26), 13: Offset(-96, 26),
  14: Offset(-74, -64), 15: Offset(94, 26), 16: Offset(-96, 26),
};

/// Region dungeons not built yet (00-Registry §4: D4, D5 are M2 but not in this build): shown locked.
Map<String, String> get unbuiltDungeons => {'d4': ct('dungeon.d4.name', "Herb King's Garden"), 'd5': ct('dungeon.d5.name', 'Void Labyrinth')};

/// A dungeon place's name ("Tomb of Sword Saints" short on the plates).
String dungeonPlaceName(String id, {bool short = false}) {
  if (id == 'd2') return short ? ct('place.tombShort', 'Tomb of Sword Saints') : dungeonById('d2').name;
  return dungeons.where((d) => d.id == id).firstOrNull?.name ?? unbuiltDungeons[id] ?? id;
}

/// Six path beads from island [a] to the next island [b] (board F13 bead positions as offsets).
List<Offset> beadsBetween(Offset a, Offset b) {
  final rightward = b.dx > a.dx;
  final s = a + (rightward ? const Offset(42, -36) : const Offset(-28, -34));
  final e = b + (rightward ? const Offset(-22, 60) : const Offset(38, 54));
  return [for (var i = 0; i < 6; i++) Offset.lerp(s, e, i / 5)!];
}

/// Static facts of the M2 places shown on the region-3 boards (00-Registry §4).
class M2Place {
  static String get towerName => ct('place.tower', 'Trial Tower');
}

// ------------------------------------------------------------------ stage (F15)

/// Stage anchors (MAPSCREENS-BRIEF §4), identical on every stage map.
const stageGate = Offset(195, 1600), stageLair = Offset(195, 380), stageGround = Offset(305, 470);
const stageZones = <Offset>[Offset(120, 1310), Offset(270, 1020), Offset(130, 730)];

/// The dotted trail between the anchors (board F15 path data, scroll units): gate → Z1, Z1 → Z2,
/// Z2 → Z3, Z3 → lair.
const stageTrail = <String>[
  'M195 1580 C188 1500 130 1420 120 1338',
  'M120 1284 C126 1230 236 1190 250 1150 C262 1120 280 1090 270 1050',
  'M270 1015 C262 960 212 900 180 850 C160 818 140 790 130 756',
  'M130 728 C128 670 170 600 192 532 C198 510 198 470 196 440',
];

// ------------------------------------------------------------------ helpers

class MapVm {
  final GameController g;
  final M1Fixture? fx;
  MapVm(this.g) : fx = M1Fixture.of(g);
  GameState get s => g.state;
  Sim get sim => g.sim;

  /// "GC 2–6", "FE 8 – GC 3" (realm band chip of a map).
  String rangeChip(MapDef m) => m.minRealm == m.maxRealm
      ? '${realmAbbr(m.minRealm)} ${m.minLevel}–${m.maxLevel}'
      : '${realmAbbr(m.minRealm)} ${m.minLevel} – ${realmAbbr(m.maxRealm)} ${m.maxLevel}';

  String elemIcon(Elem e) => Art.ui('kit/rarity/el_${e.name}');

  int get curRegion => math.max(0, sim.regionOf(s.mapIdx));
  bool regionUnlocked(int r) => r < regions.length && sim.regionUnlocked(r);
  bool regionCleared(int r) => r < regions.length && sim.regionCleared(r);

  /// DERIVED: first uncleared zone of map [i] (3 = all cleared).
  int frontier(int i) {
    final w = sim.winsOn(i);
    for (var z = 0; z < 3; z++) {
      if (w[z] < winsToClear) return z;
    }
    return 3;
  }

  /// The zone you stand in on map [i] (current map: your zone; others: the frontier).
  int hereZone(int i) => i == s.mapIdx ? math.min(s.zone, 2) : math.min(frontier(i), 2);

  /// "Defeat Thunder Hawk" / "Reach Meridian Opening 5".
  String? lockReason(int i) => sim.mapLockReason(i);

  GroundDef? groundOf(int i) => groundForMap(maps[i].n);

  bool m2Shown() => fx?.showM2 ?? false;

  /// The best usable ground of [kind] and its region's short name ("Azure Lake").
  (GroundDef, String) best(String kind) {
    final b = sim.bestGround(kind);
    if (b.map == 0) return (b, '');
    final r = regions[sim.regionOf(b.map - 1)];
    return (b, r.name.replaceAll(' Province', '').replaceAll(' Mountains', ''));
  }

  /// Respawn text "m:ss" of map [i]'s boss.
  String respawn(int i) {
    final secs = sim.bossRespawnOn(i).ceil();
    return '${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}';
  }

  /// First-clear reward text of map [i] ("Jade ×120 · Manual Fragment ×5").
  List<(String icon, String text)> firstClearParts(int i) {
    final f = maps[i].firstClear;
    final out = <(String, String)>[];
    if (f.jade > 0) out.add((Art.ui('hub/cur_jade'), 'Jade ×${f.jade}'));
    if (f.stones > 0) out.add((Art.ui('hub/cur_stone'), 'Spirit Stones ×${f.stones.round()}'));
    f.items.forEach((id, n) => out.add((Art.ui(items[id]?.icon ?? 'items/materials/manual_fragment'), '${items[id]?.name ?? id} ×$n')));
    for (final id in f.manuals) {
      if (f.fragmentsIfKnown > 0 && (s.knownArts.contains(id) || s.knownMethods.contains(id))) {
        out.add((Art.ui('items/materials/manual_fragment'), 'Manual Fragment ×${f.fragmentsIfKnown}'));
      } else {
        out.add((Art.ui(arts[id]?.icon ?? 'items/materials/manual_fragment'), techniqueName(id)));
      }
    }
    if (f.gear != null) out.add((Art.ui(items[f.gear]?.icon ?? 'items/armor/talisman_t3'), items[f.gear]?.name ?? f.gear!));
    return out;
  }
}
