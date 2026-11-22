// Rebirth (content/12-Rebirth, 02-Systems §2c, 03-Economy "Rebirth"; board F23): available from
// Golden Core, two stacking multipliers (Qi rate from the realm, Tempering from the body stage),
// the preview the board shows, and the reset that keeps the save codec's eternal keys and 10% of the
// Spirit Stones (+ Merchant's Memory), and the Karma of the life (perk tree: sim/karma.dart).
part of '../sim.dart';

/// Kept share of Spirit Stones (10%; Merchant's Memory adds +5% per rank: SimKarma.keptStonesShare).
const rebirthKeptStones = 0.10;
/// Advice tag thresholds (12-Rebirth): too early under 15% of the current multiplier; great with a gain
/// of 25%+ and a next level that takes over 4 h.
const rebirthTooEarly = 0.15, rebirthGreatGain = 0.25, rebirthGreatSeconds = 4 * 3600.0;
/// Rebirth opens at Golden Core (realm index 4).
const rebirthRealm = 4;

class RebirthPreview {
  final bool available;
  final String? blocked; // why not ("Reach Golden Core", "A breakthrough is pending", ...)
  final int life; // the current life number (Life 3)
  final double lifeDays; // this life so far, in days (wall clock; play time for older saves)
  final double qiNow, qiNew, qiGain; // Qi rate ×
  final double bodyNow, bodyNew, bodyGain; // Body ×
  final String qiFrom, bodyFrom; // "Nascent Soul peak", "Silver Marrow 3"
  final String advice; // tooEarly | good | great
  final double nextLevelSeconds; // "next level takes 6 h" (infinite at the ceiling)
  final double nextLifeDays; // "Back to Nascent Soul 9 in ~7 days"
  final String backTo; // "Nascent Soul 9"
  final String? teaseRealm; // "Soul Formation would give +2.61×"
  final double teaseGain;
  final double keptShare, stonesKept, stonesLost;
  /// Warnings beside "Not yet" ("A breakthrough is pending").
  final List<String> warnings;
  const RebirthPreview({required this.available, this.blocked, required this.life, required this.lifeDays, required this.qiNow,
      required this.qiNew, required this.qiGain, required this.bodyNow, required this.bodyNew, required this.bodyGain,
      required this.qiFrom, required this.bodyFrom, required this.advice, required this.nextLevelSeconds, required this.nextLifeDays,
      required this.backTo, this.teaseRealm, this.teaseGain = 0, required this.keptShare, required this.stonesKept,
      required this.stonesLost, required this.warnings});
}

/// qiGain = Σ REALM_GAIN of realms passed + REALM_GAIN[R] × (0.5 + 0.5 × L / 9) (03-Economy).
double rebirthQiGainAt(int realm, int level) {
  if (realm < 0) return 0;
  var g = 0.0;
  for (var r = 0; r < realm && r < Balance.realmGain.length; r++) {
    g += Balance.realmGain[r];
  }
  if (realm < Balance.realmGain.length) g += Balance.realmGain[realm] * (0.5 + 0.5 * level / 9);
  return g;
}

/// bodyGain = Σ STAGE_GAIN of stages passed + STAGE_GAIN[S] × (0.5 + 0.5 × layer / 9); Mortal Body = 0.
double rebirthBodyGainAt(int stage, int layer) {
  if (stage < 0) return 0;
  var g = 0.0;
  for (var i = 0; i < stage && i < Balance.stageGain.length; i++) {
    g += Balance.stageGain[i];
  }
  if (stage < Balance.stageGain.length) g += Balance.stageGain[stage] * (0.5 + 0.5 * layer / 9);
  return g;
}

extension SimRebirth on Sim {
  // Heaven's Favor: +10% to rebirth gains per rank (sim/karma.dart)
  double get rebirthQiGain => rebirthQiGainAt(s.realm, s.level) * perkRebirthGainMult;
  double get rebirthBodyGain => rebirthBodyGainAt(s.bodyStage, s.bodyLayer) * perkRebirthGainMult;

  /// The Rebirth rail icon shows from the first Golden Core (deepest realm ever).
  bool get rebirthUnlocked => s.bestLadder >= ladderPos(rebirthRealm, 1);

  String? get rebirthBlocked {
    if (s.realm < rebirthRealm) return ct('why.reachRealm', 'Reach {realm}', {'realm': realms[rebirthRealm].name});
    if (trib != null) return ct('why.heavensStriking', 'The Heavens are striking');
    if (cr.run != null) return ct('why.leaveDungeon', 'Leave the dungeon first');
    return null;
  }

  /// This life so far, in seconds (wall clock since the life began; play time for older saves).
  double get lifeSeconds {
    if (s.lifeStartMs > 0) return math.max(0, (clock() - s.lifeStartMs) / 1000.0);
    return math.max(0, s.playSeconds - s.lifePlay0);
  }

  String _peakLabel(String name, int level) => level >= 9 ? ct('label.peak', '{name} peak', {'name': name}) : '$name $level';

  RebirthPreview get rebirthPreview {
    final qiG = rebirthQiGain, bodyG = rebirthBodyGain;
    final qiNow = s.rebirthQiMult, bodyNow = s.rebirthBodyMult;
    // "next level takes": the next cost at today's Meditate rate (the gate at level 9; none at the ceiling)
    final rate = qiRateNow;
    final next = s.level >= 9 && nextRealm == null ? double.infinity : rate <= 0 ? double.infinity : qiCost / rate;
    final share = qiNow <= 0 ? 0.0 : qiG / qiNow;
    final advice = share < rebirthTooEarly ? 'tooEarly' : share >= rebirthGreatGain && next > rebirthGreatSeconds ? 'great' : 'good';
    final life = lifeSeconds;
    final qiNew = qiNow + qiG;
    // projection: this life's length scaled by the Qi multiplier (meditation time scales 1/×)
    final nextLife = qiNew <= 0 ? 0.0 : life * qiNow / qiNew;
    final tease = s.realm + 1 < realmNames.length ? realmNames[s.realm + 1] : null;
    final warnings = <String>[if (s.tribPending != null) ct('why.btPending', 'A breakthrough is pending')];
    return RebirthPreview(
      available: rebirthBlocked == null,
      blocked: rebirthBlocked,
      life: s.rebirths + 1,
      lifeDays: life / 86400,
      qiNow: qiNow,
      qiNew: qiNew,
      qiGain: qiG,
      bodyNow: bodyNow,
      bodyNew: bodyNow + bodyG,
      bodyGain: bodyG,
      qiFrom: _peakLabel(realms[s.realm].name, s.level),
      bodyFrom: bodyUnlocked ? _peakLabel(bodyStages[s.bodyStage].name, s.bodyLayer) : ct('label.mortalBody', 'Mortal Body'),
      advice: advice,
      nextLevelSeconds: next,
      nextLifeDays: nextLife / 86400,
      backTo: '${realms[s.realm].name} ${s.level}',
      teaseRealm: tease,
      teaseGain: tease == null ? 0 : rebirthQiGainAt(s.realm + 1, 1),
      keptShare: keptStonesShare,
      stonesKept: s.stones * keptStonesShare,
      stonesLost: s.stones * (1 - keptStonesShare),
      warnings: warnings,
    );
  }

  /// Hold to Reincarnate (F23). Keeps the eternal keys (SaveCodec.eternalKeys, checked against
  /// 12-Rebirth "Your soul keeps"), 10% of the Spirit Stones and the RNG; everything else starts over
  /// at Meridian Opening 1 with full starting pools. Returns false when not available.
  bool rebirth() {
    if (rebirthBlocked != null) return false;
    final qiG = rebirthQiGain, bodyG = rebirthBodyGain;
    final from = {'realm': s.realm, 'level': s.level, 'stage': s.bodyStage, 'layer': s.bodyLayer};
    final stones = s.stones * keptStonesShare; // 10% + Merchant's Memory (sim/karma.dart)
    final karma = rebirthKarma;
    final rng = s.rng.s, saved = s.lastSaveMs;
    final flat = s.toJson();
    final fresh = GameState().toJson();
    for (final k in SaveCodec.eternalKeys) {
      if (flat.containsKey(k)) fresh[k] = flat[k];
    }
    // the fresh life's own values
    fresh['rbQi'] = s.rebirthQiMult + qiG;
    fresh['rbBody'] = s.rebirthBodyMult + bodyG;
    fresh['rebirths'] = s.rebirths + 1;
    // Map Memory keeps map unlocks and their grounds; Dungeon Sweeper keeps past tiers sweepable (12-Rebirth)
    if (hasPerk('map_memory')) {
      fresh['bosses'] = flat['bosses'];
      fresh['grounds'] = flat['grounds'];
    }
    if (hasPerk('dungeon_sweeper')) fresh['dunStars'] = flat['dunStars'];
    s.loadJson(jsonRoundTrip(fresh));
    s.stones = stones;
    s.rng = Rng(rng);
    s.lastSaveMs = saved;
    s.km.karma += karma.qi + karma.body; // Karma: Qi Karma + Body Karma, stacked (03-Economy "Karma")
    s.km.earned += karma.qi + karma.body;
    _applyLifeStartPerks(); // Reincarnated Prodigy / Born at the Foundation / Reborn Body (sim/karma.dart)
    s.qi = s.qiMax; // new lives start with the starting pools full (12-Rebirth "Unlock")
    s.hp = hpMaxEff;
    s.lifeStartMs = clock();
    s.lifePlay0 = s.playSeconds;
    s.activity = Activity.meditate;
    s.routineOn = false;
    // runtime: no fight, no run, fresh caches
    enemy = null;
    trib = null;
    cr.run = null;
    cr.est.clear();
    invalidateGear();
    emit('rebirth', {'life': s.rebirths + 1, 'qiMult': s.rebirthQiMult, 'bodyMult': s.rebirthBodyMult, 'qiGain': qiG,
        'bodyGain': bodyG, 'stonesKept': stones, 'karma': karma.qi + karma.body, ...from});
    return true;
  }
}

/// A deep copy through JSON types (lists/maps of the toJson output), so the new life shares nothing.
Map<String, dynamic> jsonRoundTrip(Map<String, dynamic> m) => Map<String, dynamic>.from(_deep(m) as Map);
Object? _deep(Object? v) {
  if (v is Map) return {for (final e in v.entries) e.key as String: _deep(e.value)};
  if (v is List) return [for (final x in v) _deep(x)];
  if (v is WorkerSlot) return _deep(v.toJson());
  return v;
}
