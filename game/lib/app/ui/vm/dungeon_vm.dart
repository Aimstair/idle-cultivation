// View model of F17 Dungeons and F18 Dungeon cleared. D1 Spirit Vein Cave comes from the core
// (sim/dungeon.dart); the M2 dungeons on the boards (D2 Ancient Tomb of Sword Saints, D3 Beast Valley)
// are static rows from 00-Registry §4 and the boards, shown locked outside board fixtures.

import 'dart:math' as math;
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/art.dart';
import '../kit/tokens.dart';
import 'm1_fixture.dart';

enum TierState { done, open, locked }

class TierVm {
  final String roman;
  final TierState state;
  final int stars;
  final String? req; // "GC 5" on locked tiers
  final String rewardMult; // "×6 loot"
  const TierVm(this.roman, this.state, this.stars, this.req, this.rewardMult);
}

class LootSlotVm {
  final String frame, icon, count, title;
  const LootSlotVm(this.frame, this.icon, this.count, this.title);
}

class DungeonCardVm {
  final String id, name, thumb, realmChip, bossLine, desc;
  final List<String> elems;
  final String? surge; // "Surge +30% ATK" when this week's Surge element matches
  final List<TierVm> tiers;
  final bool live, locked;
  final List<(bool ok, String text)> conditions;
  final String? lockedLoot;
  const DungeonCardVm({required this.id, required this.name, required this.thumb, required this.realmChip, required this.bossLine,
      required this.desc, required this.elems, this.surge, this.tiers = const [], this.live = false, this.locked = false,
      this.conditions = const [], this.lockedLoot});
}

String _roman(int i) => const ['I', 'II', 'III', 'IV', 'V'][i];

class DungeonVm {
  final GameController g;
  final L10n t;
  final M1Fixture? fx;
  DungeonVm(this.g, this.t) : fx = M1Fixture.of(g);
  Sim get sim => g.sim;

  bool get showM2 => fx?.showM2 ?? false;

  // ------------------------------------------------------------------ header + modifier
  String get regionLine {
    final r = math.max(0, sim.regionOf(g.state.mapIdx));
    return t.dnRegionLine(regions[r].name, '${r + 1}');
  }

  DungeonModifier get mod => sim.weeklyModifier;
  Elem get surge => sim.surgeElement;
  String get modTitle => mod.id == 'surge' ? '${mod.name} · ${elemNames[surge]}' : mod.name;
  String get adsText => t.dnAds('${sim.dungeonAdEntriesToday}', '$dungeonAdEntriesPerDay');
  String jadeText(String id) => t.dnJadeEntry('$dungeonEntryJade', '${sim.dungeonJadeEntriesToday(id)}', '$dungeonJadeEntriesPerDay');

  String get resetLine {
    final reset = DateTime.utc(2000, 1, 1, dailyResetHourUtc).toLocal();
    final hhmm = fx != null ? '04:00' : '${reset.hour.toString().padLeft(2, '0')}:${reset.minute.toString().padLeft(2, '0')}';
    return t.dnResetLine(hhmm);
  }

  // ------------------------------------------------------------------ cards
  List<DungeonCardVm> get cards => [
        _d1(),
        _d2(),
        DungeonCardVm(
          id: 'd3', name: 'Beast Valley', thumb: Art.bg('battle/dun03_mid'), realmChip: 'NS 1', bossLine: t.dnD3Loot, desc: '',
          elems: [Art.ui('kit/rarity/el_wood'), Art.ui('kit/rarity/el_earth')], locked: true,
          conditions: [(showM2, t.dnCondTomb), (false, t.dnCondReach('NS 1'))], lockedLoot: t.dnEggChance('30'),
        ),
      ];

  DungeonCardVm _d1() {
    final d = d1;
    final stars = sim.dungeonStars(d.id);
    return DungeonCardVm(
      id: d.id,
      name: d.name,
      thumb: Art.bg('battle/${d.bg}_far'),
      realmChip: '${realms[d.unlockRealm].id} 1',
      bossLine: t.dnBoss(monsters[d.boss]!.name),
      desc: t.dnD1Desc('$dungeonWaves', '${(dungeonTimeLimit / 60).round()}', '$dungeonEliteWave'),
      elems: [for (final e in d.elements) Art.ui('kit/rarity/el_${e.name}')],
      surge: mod.id == 'surge' && d.elements.first == surge ? t.dnSurgeChip('30') : null,
      live: true,
      tiers: [
        for (var i = 0; i < d.tiers.length; i++)
          TierVm(_roman(i), stars[i] > 0 ? TierState.done : sim.dungeonTierOpen(d.id, i) ? TierState.open : TierState.locked, stars[i],
              '${realms[d.tiers[i].realm].id} ${d.tiers[i].level}', t.dnLootMult(_mult(d.tiers[i].rewardMult))),
      ],
    );
  }

  DungeonCardVm _d2() {
    if (!showM2) {
      return DungeonCardVm(id: 'd2', name: 'Ancient Tomb of Sword Saints', thumb: Art.bg('battle/dun02_mid'), realmChip: 'GC 1', bossLine: t.dnBoss("Sword Saint's Shade"),
          desc: t.dnComingSoon, elems: [Art.ui('kit/rarity/el_metal')], locked: true, conditions: [(false, t.dnComingSoon)]);
    }
    // board F17: the Tomb's tiers as drawn (Tier I 3 stars, II 3 stars, III-V at GC 5 / 7 / 9)
    return DungeonCardVm(
      id: 'd2', name: 'Ancient Tomb of Sword Saints', thumb: Art.bg('battle/dun02_mid'), realmChip: 'GC 1', bossLine: t.dnBoss("Sword Saint's Shade"),
      desc: t.dnD2Desc, elems: [Art.ui('kit/rarity/el_metal')], surge: t.dnSurgeChip('30'), live: false,
      tiers: [
        TierVm('I', TierState.done, 3, null, t.dnLootMult('1')),
        TierVm('II', TierState.done, 3, null, t.dnLootMult('1.6')),
        TierVm('III', TierState.locked, 0, 'GC 5', t.dnLootMult('2.5')),
        TierVm('IV', TierState.locked, 0, 'GC 7', t.dnLootMult('4')),
        TierVm('V', TierState.locked, 0, 'GC 9', t.dnLootMult('6')),
      ],
    );
  }

  static String _mult(double m) => m == m.roundToDouble() ? m.toStringAsFixed(0) : m.toString();

  int defaultTier(DungeonCardVm c) {
    if (c.id == 'd1' && fx?.d1Tier != null) return fx!.d1Tier!;
    if (c.id == 'd2') return 1;
    var best = 0;
    for (var i = 0; i < c.tiers.length; i++) {
      if (c.tiers[i].state != TierState.locked) best = i;
    }
    return best;
  }

  /// Loot icons at [tier] with the tier multiplier (F17: Loot ×6 · Spirit Crystal 18+ ...).
  List<LootSlotVm> loot(DungeonCardVm c, int tier) {
    if (c.id == 'd2') {
      return [
        LootSlotVm(Art.ui('kit/rarity/rarity_spirit'), Art.ui('items/materials/manual_fragment'), '5+', 'Manual Fragment 5–10'),
        LootSlotVm(Art.ui('kit/rarity/rarity_earth'), Art.ui('items/swords/flying_t4_ghost_light'), '×1', 'Ghost-Light Flying Sword'),
        LootSlotVm(Art.ui('kit/rarity/rarity_mortal'), Art.ui('hub/cur_stone'), '12K', 'Spirit Stones'),
        LootSlotVm(Art.ui('kit/rarity/rarity_heaven'), Art.ui('items/techniques/method_golden_bell'), '5%', 'Technique manual'),
        LootSlotVm(Art.ui('kit/rarity/rarity_immortal'), Art.ui('items/swords/leg_sword_saints_last_intent'), '.5%', "Sword Saint's Last Intent"),
      ];
    }
    final p = sim.dungeonLootPreview(c.id, tier);
    String plus(List r) => '${(r[0] as num).round()}+';
    final out = <LootSlotVm>[
      LootSlotVm(Art.ui('kit/rarity/rarity_spirit'), Art.ui(items['spirit_crystal']!.icon), plus(p['spirit_crystal'] as List), items['spirit_crystal']!.name),
      LootSlotVm(Art.ui('kit/rarity/rarity_mortal'), Art.ui(items['refining_stone']!.icon), plus(p['refining_stone'] as List), items['refining_stone']!.name),
      LootSlotVm(Art.ui('kit/rarity/rarity_mortal'), Art.ui(items[d1.ores.last]!.icon), plus(p['ore'] as List), items[d1.ores.last]!.name),
    ];
    if (p['thunder_crystal'] != null) {
      final r = p['thunder_crystal'] as List;
      out.add(LootSlotVm(Art.ui('kit/rarity/rarity_earth'), Art.ui(items['thunder_crystal']!.icon), '${r[0]}–${r[1]}', items['thunder_crystal']!.name));
    }
    if (p['spirit_pearl'] != null) {
      out.add(LootSlotVm(Art.ui('kit/rarity/rarity_heaven'), Art.ui(items['spirit_pearl']!.icon), '${((p['spirit_pearl'] as double) * 100).round()}%',
          items['spirit_pearl']!.name));
    }
    return out;
  }

  String lootMult(DungeonCardVm c, int tier) => c.id == 'd2' ? '1.6' : _mult(d1.tiers[tier].rewardMult);

  /// First-clear Jade of the selected tier, or of the next uncleared tier ("50 · Tier III first").
  (String jade, String label)? firstClear(DungeonCardVm c, int tier) {
    if (c.id == 'd2') return ('50', t.dnTierFirst('III'));
    final stars = sim.dungeonStars(c.id);
    for (var i = tier; i < d1.tiers.length; i++) {
      if (stars[i] == 0) return ('${d1.tiers[i].firstClearJade}', i == tier ? t.dnFirstClear : t.dnTierFirst(_roman(i)));
    }
    return null;
  }

  int entriesLeft(String id) => id == 'd2' ? 1 : sim.dungeonEntriesLeft(id);
  int get entriesMax => dungeonFreeEntries;

  // ------------------------------------------------------------------ pools
  double get hp => math.max(0, g.state.hp);
  double get hpMax => sim.hpMaxEff;
  double get qi => g.state.qi;
  double get qiMax => g.state.qiMax;
}

/// One loot entry of the F18 result.
class ClearItem {
  final String frame, icon, count, name;
  final bool isNew;
  const ClearItem(this.frame, this.icon, this.count, this.name, {this.isNew = false});
}

/// F18: the last run (or the board's D2 sample in the fixture).
class ClearVm {
  final String name, tier, time, hp, mod, entries;
  final bool won, first, under90, overHalf;
  final int stars, waves, jade;
  final double hpShare, qiShare;
  final List<ClearItem> loot;
  final String? firstItem;
  final String? dungeonId;
  final int tierIndex;
  final String bg;
  final List<String> elems;
  const ClearVm({required this.name, required this.tier, required this.time, required this.hp, required this.mod, required this.entries,
      required this.won, required this.first, required this.under90, required this.overHalf, required this.stars, required this.waves,
      required this.jade, required this.hpShare, required this.qiShare, required this.loot, this.firstItem, this.dungeonId, this.tierIndex = 0,
      required this.bg, required this.elems});

  static ClearVm? of(GameController g, L10n t) {
    final fx = M1Fixture.of(g);
    if (fx?.board == 'F18') {
      const r = M1Fixture.tombRun;
      return ClearVm(
        name: r.name, tier: r.tier, time: r.time, hp: r.hp, mod: r.modifier, entries: r.entries, won: true, first: true, under90: true,
        overHalf: true, stars: 3, waves: 11, jade: 30, hpShare: r.hpShare, qiShare: r.qiShare, bg: 'dun02', elems: [Art.ui('kit/rarity/el_metal')],
        firstItem: 'Ghost-Light Flying Sword', tierIndex: 1,
        loot: [
          ClearItem(Art.ui('kit/rarity/rarity_spirit'), Art.ui('items/materials/manual_fragment'), '×6', 'Manual Fragment'),
          ClearItem(Art.ui('kit/rarity/rarity_earth'), Art.ui('items/swords/flying_t4_ghost_light'), '×1', 'Ghost-Light Sword', isNew: true),
          ClearItem(Art.ui('kit/rarity/rarity_mortal'), Art.ui('hub/cur_stone'), '12.4K', 'Spirit Stones'),
          ClearItem(Art.ui('kit/rarity/rarity_mortal'), Art.ui('hub/cur_jade'), '+30', t.dnJadeFirstClear),
        ],
      );
    }
    final res = g.sim.lastDungeonResult;
    if (res == null) return null;
    final d = dungeonById(res.id);
    final s = g.sim;
    final m = s.weeklyModifier;
    final loot = <ClearItem>[];
    for (final uid in res.gear) {
      final it = g.state.bag.where((x) => x.uid == uid).firstOrNull;
      if (it != null) {
        loot.add(ClearItem(Art.ui('kit/rarity/rarity_${it.rarity.name}'), Art.ui(it.def.icon), '×1', it.def.name, isNew: true));
      }
    }
    final mats = res.items.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    for (final e in mats) {
      final def = items[e.key];
      if (def == null) continue;
      loot.add(ClearItem(Art.ui(e.key == 'spirit_pearl' ? 'kit/rarity/rarity_heaven' : 'kit/rarity/rarity_mortal'), Art.ui(def.icon), '×${e.value}', def.name));
    }
    loot.add(ClearItem(Art.ui('kit/rarity/rarity_mortal'), Art.ui('hub/cur_stone'), fmtNum(res.stones), t.dnSpiritStones));
    if (res.jade > 0) loot.add(ClearItem(Art.ui('kit/rarity/rarity_mortal'), Art.ui('hub/cur_jade'), '+${res.jade}', t.dnJadeFirstClear));
    // keep the gear, the stones and the jade; fill the rest with the biggest stacks (4 fit)
    final keep = loot.where((x) => x.isNew || x.icon.endsWith('cur_stone') || x.icon.endsWith('cur_jade')).toList();
    final rest = loot.where((x) => !keep.contains(x)).take(math.max(0, 4 - keep.length)).toList();
    final shown = [...rest, ...keep].take(4).toList();
    final secs = res.seconds.round();
    return ClearVm(
      name: d.name, tier: _roman(res.tier), time: '${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}',
      hp: '${(res.hpShare * 100).round()}% HP', mod: m.id == 'surge' ? '${elemNames[s.surgeElement]} Surge · ${m.bonus}' : '${m.name} · ${m.bonus}',
      entries: '${s.dungeonEntriesLeft(d.id)}/$dungeonFreeEntries', won: res.won, first: res.firstClear,
      under90: res.seconds < dungeonStar3Seconds && res.won, overHalf: res.hpShare >= dungeonStar2Hp, stars: res.stars, waves: res.waves, jade: res.jade,
      hpShare: res.hpShare, qiShare: res.qiShare, loot: shown, firstItem: res.firstClear ? items['spirit_pearl']!.name : null,
      dungeonId: d.id, tierIndex: res.tier, bg: d.bg, elems: [for (final e in d.elements) Art.ui('kit/rarity/el_${e.name}')],
    );
  }
}
