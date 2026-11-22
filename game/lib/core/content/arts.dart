// Techniques: the combat arts tagged M1 and M2 (v1.0), art slots, Comprehension and the methods' combat stat bias
// (content/06-Techniques, content/00-Registry §1, 03-Combat-Maps A5).
// Icons: assets/m1/ui/items/techniques/<icon>; VFX: art/vfx/recipes/<id>.json.
part of '../data.dart';

class ArtDef {
  final String id, nameEn, icon;
  final Elem element;
  final int tier;
  final double mult; // × ATK per hit (0 = no damage)
  final int hits;
  /// Qi cost per cast as a share of Max Qi, and the cooldown in seconds. Retuned 2026-10-25 (user: at
  /// 0.015-0.05% a cast cost ~1 Qi and arts never needed replenishing): 2% of Max Qi for T1 arts, 3% for T2,
  /// 4% for T3 (old per-art offsets kept: Water Mirror Shield and Flame Palm 2.25%, Thousand Blades 5%,
  /// T4 Tidal Wave 6%), with the default Qi floor raised to 25% (balance/player.dart qiFloorDefault), so
  /// arts on Auto drain the pool to the floor and a Meditate step refills it. (The 2026-10-22 costs were
  /// the old 3-10% / 200.)
  final double qiCost, cooldown;
  /// root | stun | freeze | burn | poison | heal | shield | defBuff (null = damage only), and the v1.0 arts'
  /// pushback (enemy action bar -[value]) | bleed (enemy Bleed, [value] x ATK per second) | refund ([value] of
  /// Max Qi back) | hpCost ([value] of current HP paid on cast) | pierce (ignores [value] of DEF)
  final String? effect;
  final double chance, duration, value; // effect chance, seconds, strength (heal/shield share, DEF buff, poison ATK/s)
  final String sourceEn, descEn;
  final bool m2; // M2 art (v1.0): its source boss or dungeon is in the M2 world content
  const ArtDef(this.id, this.nameEn, this.element, this.tier, this.mult, this.qiCost, this.cooldown,
      {this.hits = 1, this.effect, this.chance = 1, this.duration = 0, this.value = 0, required String source, required String desc, this.m2 = false})
      : icon = 'items/techniques/art_$id', sourceEn = source, descEn = desc;
  String get name => ContentText.t('art.$id.name', nameEn);
  String get source => ContentText.t('art.$id.source', sourceEn);
  String get desc => ContentText.t('art.$id.desc', descEn);
  /// M0 field kept for the app.
  double get rootChance => effect == 'root' ? chance : 0;
  bool get support => effect == 'heal' || effect == 'shield' || effect == 'defBuff';
}

const arts = <String, ArtDef>{
  // Metal
  'flying_sword': ArtDef('flying_sword', 'Flying Sword', Elem.metal, 1, 1.5, 0.02, 4,
      source: 'Bandit Chief Zhao', desc: '150% ATK, single target. +30% with a Flying Sword equipped.'),
  'golden_bell_guard': ArtDef('golden_bell_guard', 'Golden Bell Guard', Elem.metal, 2, 0, 0.03, 14, effect: 'defBuff', duration: 6, value: 0.40,
      source: 'Fallen Elder', desc: '+40% DEF for 6 s'),
  'lightning_spear': ArtDef('lightning_spear', 'Lightning Spear', Elem.metal, 3, 2.2, 0.04, 6, effect: 'stun', chance: 0.20, duration: 1,
      source: 'Thunder Hawk', desc: '220% ATK, 20% chance to Stun 1 s'),
  // Wood
  'vine_bind': ArtDef('vine_bind', 'Vine Bind', Elem.wood, 1, 1.0, 0.02, 6, effect: 'root', chance: 0.25, duration: 3,
      source: 'Bamboo Viper King', desc: '100% ATK, 25% chance to Root'),
  'verdant_heal': ArtDef('verdant_heal', 'Verdant Heal', Elem.wood, 2, 0, 0.03, 12, effect: 'heal', value: 0.20,
      source: 'Manual Fragments (Maps 1–3)', desc: 'Heal 20% max HP'),
  'poison_mist': ArtDef('poison_mist', 'Poison Mist', Elem.wood, 3, 0, 0.04, 10, effect: 'poison', duration: 6, value: 0.04,
      source: 'Thousand-Year Toad', desc: 'Poison all enemies: 4% ATK/s for 6 s'),
  // Water
  'water_mirror_shield': ArtDef('water_mirror_shield', 'Water Mirror Shield', Elem.water, 2, 0, 0.0225, 10, effect: 'shield', duration: 8, value: 0.20,
      source: 'Lake Serpent', desc: 'Shield 20% max HP'),
  'frost_needle': ArtDef('frost_needle', 'Frost Needle', Elem.water, 3, 1.8, 0.04, 7, effect: 'freeze', chance: 0.30, duration: 1.5,
      source: 'Frost Qilin', desc: '180% ATK, 30% chance to Freeze 1.5 s'),
  // Fire
  'flame_palm': ArtDef('flame_palm', 'Flame Palm', Elem.fire, 2, 1.2, 0.0225, 5, effect: 'burn', duration: 4, value: 0.03,
      source: 'Flame Ape', desc: '120% ATK + Burn'),
  // Earth
  'mountain_fist': ArtDef('mountain_fist', 'Mountain Fist', Elem.earth, 2, 2.0, 0.03, 7, effect: 'stun', chance: 0.15, duration: 1,
      source: 'Fallen Elder', desc: '200% ATK, 15% chance to Stun 1 s'),
  // M2 (v1.0, 06-Techniques): sources are maps 9-17 bosses and D2. Qi costs as the doc table (T4+ follow
  // the T3 step: old cost x 200). Multi-hit arts deal mult x hits as one blow (A1 has one target; "to all"
  // also reaches a boss's adds and summons first, sim/combat.dart _hurtEnemy).
  'thousand_blades': ArtDef('thousand_blades', 'Thousand Blades', Elem.metal, 3, 0.8, 0.05, 8, hits: 3,
      source: 'Sword Saints D2', desc: '80% ATK × 3, all enemies', m2: true),
  'thorn_storm': ArtDef('thorn_storm', 'Thorn Storm', Elem.wood, 5, 1.3, 0.06, 10, hits: 2, effect: 'bleed', duration: 5, value: 0.04,
      source: 'Ancient Ape Sovereign', desc: '130% ATK × 2 to all, applies Bleed', m2: true),
  'tidal_wave': ArtDef('tidal_wave', 'Tidal Wave', Elem.water, 4, 2.0, 0.06, 10, effect: 'pushback', value: 0.20,
      source: 'Kraken Matriarch', desc: '200% ATK to all, pushes back enemy action bars 20%', m2: true),
  'star_sea_torrent': ArtDef('star_sea_torrent', 'Star Sea Torrent', Elem.water, 6, 0.7, 0.06, 12, hits: 6, effect: 'refund', value: 0.03,
      source: 'Star-Eater Leviathan', desc: '70% ATK × 6 hits, refunds 3% Max Qi', m2: true),
  'fire_crow_strike': ArtDef('fire_crow_strike', 'Fire Crow Strike', Elem.fire, 4, 1.1, 0.04, 7, hits: 3, effect: 'burn', chance: 0.657,
      duration: 4, value: 0.03, source: 'Sand Wyrm', desc: '3 crows × 110% ATK, each 30% chance to Burn', m2: true),
  'lava_eruption': ArtDef('lava_eruption', 'Lava Eruption', Elem.fire, 5, 2.8, 0.07, 12, effect: 'burn', duration: 4, value: 0.03,
      source: 'Lava Salamander Lord', desc: '280% ATK to all + Burn', m2: true),
  'demon_flame': ArtDef('demon_flame', 'Demon Flame', Elem.fire, 6, 4.0, 0.06, 10, effect: 'hpCost', value: 0.10,
      source: 'Demon General', desc: '400% ATK single target, also costs 10% of current HP', m2: true),
  'earth_wall': ArtDef('earth_wall', 'Earth Wall', Elem.earth, 4, 0, 0.05, 14, effect: 'shield', duration: 8, value: 0.35,
      source: 'Corpse King', desc: 'Shield 35% HP + Taunt (protects your pet)', m2: true),
  'void_collapse': ArtDef('void_collapse', 'Void Collapse', Elem.earth, 6, 3.0, 0.08, 12, effect: 'pierce', value: 0.50,
      source: 'Void Golem', desc: '300% ATK to all, ignores 50% DEF', m2: true),
};

/// Combat stat bias of the cultivation methods (06-Techniques "Stat bias"; the methods themselves are
/// in content/methods.dart). Keys: hpPct, spdPct, defPct, atkPct, critPct.
const methodStatBias = <String, Map<String, double>>{
  'verdant_spring': {'hpPct': 0.05},
  'azure_cloud': {'spdPct': 0.05},
  'golden_bell': {'defPct': 0.15},
  'nine_suns': {'atkPct': 0.10},
  'thunder_sovereign': {'critPct': 0.04},
  // M2 (v1.0): '+20% Max Qi' (Endless Sea) raises the pool (sim/gear.dart gearQiMaxMult), '+20% pet stats'
  // (Ten-Thousand Beast) the pet passives and assist, '+4% Dodge' (Void Heart) Dodge.
  'yellow_springs_yin': {'hpPct': 0.15},
  'endless_sea': {'maxQiPct': 0.20},
  'golden_roc_wing': {'spdPct': 0.10},
  'ten_thousand_beast': {'petPct': 0.20},
  'void_heart': {'dodgePct': 0.04},
};

/// Totals named on board F33 ("7 of 26 learned").
const artsInGame = 26, methodsInGame = 15;

/// Combat-art slots open at: slot 1 with combat (MO 5), slot 2 at FE 1, slot 3 at SF 1 (00-Registry).
const artSlotRealm = [0, 3, 6];
/// Art slot modes (A5): Auto / Hold for Boss / Off.
const artModeAuto = 0, artModeBoss = 1, artModeOff = 2;

// ---- Comprehension (06-Techniques "Comprehension"): levels 1-10
const comprehensionCost = [10, 10, 20, 20, 30, 30, 40, 50, 60]; // to reach levels 2..10
const comprehensionStones = [100.0, 200, 400, 800, 1400, 2200, 3200, 4600, 6400]; // T1, ×7 per tier (doubled 2026-10-22)
const duplicateComprehension = 10;
const artLevelStep = 0.08; // arts: +8% damage or effect strength per level
const methodLevelStep = 0.10; // methods: +10% of the base Qi bonus and stat bias per level
const artLv5Cooldown = 0.85; // level 5: −15% cooldown
const fragmentsPerManual = 10;
/// School bonus (06-Techniques "Element Schools"): method + all equipped arts of one element.
const schoolBonus = 0.10;
const generateBonus = 0.10; // A4: the method's element generates the art's

bool isTechnique(String id) => arts.containsKey(id) || cultivationMethods.containsKey(id);
String techniqueName(String id) => arts[id]?.name ?? cultivationMethods[id]?.name ?? id;
int techniqueTier(String id) => arts[id]?.tier ?? cultivationMethods[id]?.tier ?? 1;
