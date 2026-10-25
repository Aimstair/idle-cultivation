// Karma and the Past-Life perks (content/12-Rebirth, 03-Economy "Karma (M2)", board F24), and the
// Memory Fragments journal (01-GDD "Story", board F65).
//
// Karma: earned on every rebirth (Qi Karma by the realm reached + Body Karma by the stage reached,
// both stacked), spent per rank; a perk needs its prerequisite at the listed rank. Respec refunds
// everything: free once, then a Rebirth Token if owned, else 200 Jade. The perk effects are read by
// the systems through the getters below (tap gain, Qi rate / Tempering, the offline cap, the kept
// stones share, Routine steps, the starting realm of a new life, Bonded Weapon, ...).
//
// Memory Fragments: fragment N is remembered once the deepest realm ever reached is realm N (QC = I);
// that record is eternal (GameState.bestLadder), so a fragment unlocks once and stays through Rebirth.
part of '../sim.dart';

/// Why a perk can't be learned (null = it can).
enum PerkBlock { maxed, locked, karma }

extension SimKarma on Sim {
  int perkRank(String id) => s.km.rank(id);
  bool hasPerk(String id) => perkRank(id) > 0;

  /// The prerequisite is met (roots always are).
  bool perkUnlocked(PerkDef p) => p.needs == null || perkRank(p.needs!) >= p.needsRank;

  PerkBlock? perkBlock(String id) {
    final p = perkById(id);
    if (perkRank(id) >= p.maxRank) return PerkBlock.maxed;
    if (!perkUnlocked(p)) return PerkBlock.locked;
    if (s.km.karma < p.cost) return PerkBlock.karma;
    return null;
  }

  /// Learn one rank of [id]. Returns null on success, else why not.
  PerkBlock? learnPerk(String id) {
    final why = perkBlock(id);
    if (why != null) return why;
    final p = perkById(id);
    s.km.karma -= p.cost;
    s.km.perks[id] = perkRank(id) + 1;
    invalidateGear(); // Bonded Weapon and the combat multipliers change derived stats
    emit('perkLearned', {'id': id, 'rank': perkRank(id), 'cost': p.cost});
    return null;
  }

  /// Ranks owned in [b] (the F24 tab chips).
  int branchRanks(PerkBranch b) => perks.where((p) => p.branch == b).fold(0, (a, p) => a + perkRank(p.id));
  int branchTotal(PerkBranch b) => perks.where((p) => p.branch == b).fold(0, (a, p) => a + p.totalCost);

  // ------------------------------------------------------------------ respec
  /// What the next respec costs: 'free', 'token' (a Rebirth Token is owned) or 'jade'.
  String get respecPrice {
    if (s.km.respecs == 0) return 'free';
    if (items.containsKey(rebirthTokenId) && count(rebirthTokenId) > 0) return 'token';
    return 'jade';
  }

  /// Refunds every rank. Returns the Karma refunded, or null when it can't be paid (or nothing to refund).
  int? respecPerks() {
    final refund = s.km.perks.entries.fold<int>(0, (a, e) => a + e.value * perkById(e.key).cost);
    if (refund == 0) return null;
    switch (respecPrice) {
      case 'token':
        removeItem(rebirthTokenId, 1);
      case 'jade':
        if (!spendJade(respecJade, 'Karma respec')) return null;
      default:
        break;
    }
    s.km.respecs++;
    s.km.karma += refund;
    s.km.perks.clear();
    invalidateGear();
    emit('perkRespec', {'refund': refund});
    return refund;
  }

  // ------------------------------------------------------------------ Karma per rebirth
  /// Karma this life would give if you reincarnated now: Qi Karma (realm) and Body Karma (stage).
  ({int qi, int body}) get rebirthKarma => (qi: qiKarmaFor(s.realm), body: bodyKarmaFor(s.bodyStage));

  // ------------------------------------------------------------------ perk effects read by the systems
  /// Qi rate ×: Lingering Qi +5% per rank; Still Waters +15% per rank while the pool is below max.
  double get perkQiMult {
    var m = 1 + perkById('lingering_qi').per * perkRank('lingering_qi');
    final sw = perkRank('still_waters');
    if (sw > 0 && s.qi < s.qiMax - poolEpsFine) m *= 1 + perkById('still_waters').per * sw;
    return m;
  }

  /// Tempering ×: Iron Will +5% per rank; Still Waters +15% per rank while HP is below max.
  double get perkTemperMult {
    var m = 1 + perkById('iron_will').per * perkRank('iron_will');
    final sw = perkRank('still_waters');
    if (sw > 0 && s.hp < hpMaxEff - poolEpsFine) m *= 1 + perkById('still_waters').per * sw;
    return m;
  }

  /// Steady Palm: each tap gives 1 s of rate, +25% per rank (2 s at rank 4).
  double get perkTapMult => 1 + perkById('steady_palm').per * perkRank('steady_palm');
  /// Dao Heart: +5% Qi breakthrough chance per rank.
  double get perkBtChance => perkById('dao_heart').per * perkRank('dao_heart');
  /// Tribulation Scar: −10% tribulation damage per rank.
  double get perkTribDamageMult => 1 - perkById('tribulation_scar').per * perkRank('tribulation_scar');
  /// Heaven's Favor: +10% to future rebirth gains per rank.
  double get perkRebirthGainMult => 1 + perkById('heavens_favor').per * perkRank('heavens_favor');
  /// Muscle Memory+: +5% mastery XP per rank.
  double get perkMasteryXpMult => 1 + perkById('muscle_memory').per * perkRank('muscle_memory');
  /// Battle Instinct: +5% ATK and DEF in combat per rank.
  double get perkCombatMult => 1 + perkById('battle_instinct').per * perkRank('battle_instinct');
  /// Quick Recovery: each injury stack lasts 1 min less per rank.
  double get perkInjuryCut => perkById('quick_recovery').per * perkRank('quick_recovery');
  /// Bloodline Awakening: Beast Blood bursts +50%.
  double get perkBloodMult => 1 + perkById('bloodline_awakening').per * perkRank('bloodline_awakening');
  /// Merchant's Memory: the kept share of Spirit Stones, 10% + 5% per rank.
  double get keptStonesShare => rebirthKeptStones + perkById('merchants_memory').per * perkRank('merchants_memory');
  /// Disciplined Routine: Routine steps 3 -> 4 -> 5.
  int get routineStepsMax => routineMaxSteps + perkRank('disciplined_routine');
  /// Lucky Star: +3% rare drop chance per rank (relative).
  double get perkRareMult => 1 + perkById('lucky_star').per * perkRank('lucky_star');
  /// Long Meditation: +2 h offline cap.
  double get perkOfflineCap => hasPerk('long_meditation') ? perkById('long_meditation').per : 0;
  /// Extra Hands: +1 worker slot.
  int get perkWorkerSlots => perkRank('extra_hands');
  /// Bigger Queue: the life-skill job queue grows to 5.
  int get jobQueueMax => workerQueueMax + (hasPerk('bigger_queue') ? perkById('bigger_queue').per.toInt() : 0);
  /// Bonded Weapon: the equipped weapon ignores its realm requirement.
  bool get bondedWeapon => hasPerk('bonded_weapon');

  /// The start of a new life (12-Rebirth): Born at the Foundation (FE 1) replaces Reincarnated Prodigy
  /// (Qi Sea 9); Reborn Body starts at Iron Bone layer 1 (Copper Skin complete). Pools start full.
  void _applyLifeStartPerks() {
    final r0 = s.realm, l0 = s.level;
    if (hasPerk('born_at_foundation')) {
      s.realm = 3;
      s.level = 1;
    } else if (hasPerk('reincarnated_prodigy')) {
      s.realm = 2;
      s.level = 9;
    }
    if (s.realm > 0) {
      _rescaleQiPool(r0, l0); // out of MO 1's ramped units (content/realms.dart)
      s.qiMax = math.max(s.qiMax, qiCap(s.realm, s.level));
      if (s.bodyStage < 0) {
        s.bodyStage = 0; // the body track opens at Qi Condensation 1
        s.bodyLayer = 1;
        s.hpMax = math.max(s.hpMax, hpStartMax(0));
      }
    }
    if (hasPerk('reborn_body') && s.bodyStage < 1) {
      s.bodyStage = 1;
      s.bodyLayer = 1;
      s.hpMax = math.max(s.hpMax, hpStartMax(1));
    }
    s.qi = s.qiMax;
    final p = ladderPos(s.realm, s.level);
    if (p > s.bestLadder) s.bestLadder = p;
  }

  // ------------------------------------------------------------------ Memory Fragments
  /// Fragment [n] (1 = Qi Condensation ... 9 = Great Ascension) is remembered once that realm was reached.
  bool memoryUnlocked(int n) => n >= 1 && s.bestLadder >= ladderPos(n, 1);
  int get memoriesRemembered => memories.where((m) => memoryUnlocked(m.n)).length;
  /// The newest remembered fragment (0 = none yet).
  int get newestMemory => memories.lastWhere((m) => memoryUnlocked(m.n), orElse: () => const MemoryDef(0, '')).n;
  /// Fragments remembered since the journal was last opened (the Menu's Journal badge).
  int get memoriesNew => math.max(0, newestMemory - s.km.memSeen);
  void markMemoriesSeen() => s.km.memSeen = math.max(s.km.memSeen, newestMemory);
}
