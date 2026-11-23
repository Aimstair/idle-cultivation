// Heavenly Tribulations I-IV (content/01-Realms "Heavenly Tribulations", boards F21 pre-fight, F22 fight).
// After a successful gate roll from FE 9 on the realm is pending: the gate pill and the Qi are spent, the
// cultivator stays at level 9 (pools refill, Max Qi keeps growing) and may postpone without limit.
// The fight uses the CURRENT pools, counts as Battle (base regen + pills) and is a short auto-sim:
//   I-III  N strikes, damage = power x (1 - resist) x power / (power + DEF). II's last strike hits x2; from
//          III's 4th strike on Paralysis cuts healing (pills, base regen) by 20% until the end.
//   IV     the Heart Demon Trial: no lightning; a mirror copy of you at 90% of your stats (same gear and
//          arts, the current HP and Qi you enter with) fought on the combat engine, its HP in 3 bars. Since the
//          balance pass of 2026-11-23 it carries half your pills and grows fiercer bar by bar (no enrage), and
//          F21 simulates the duel (content/tribulations.dart heartDemonFuryStep, heartDemonPouchShare).
// Win: the new realm (HP stays as the fight left it). Loss: HP 0, +1 Internal Injury, realm stays pending,
// retry in 10 min. Pets don't take part (heaven judges you alone).
part of '../sim.dart';

/// A fight in progress (Sim.trib; not saved).
class TribulationFight {
  final TribulationDef def;
  final bool ward; // a Lightning Ward Pill was used for this fight (lightning tribulations)
  final bool heartWard; // a Heart Demon Ward Pill was used (Tribulation IV: the mirror -25% HP)
  int strike = 0; // strikes landed so far
  double timer = tribIntroSeconds; // seconds until the next strike (the mirror fight: the intro)
  final List<double> damage = [];
  int heals = 0;
  /// Tribulation III: Paralysis is on (healing x def.paralysisHeal until the end).
  bool paralyzed = false;
  /// Tribulation IV: the mirror, its art cooldowns and the HP bar it is on (1..def.phases).
  Enemy? mirror;
  final Map<String, double> mirrorCd = {};
  int phase = 1;
  TribulationFight(this.def, this.ward, {this.heartWard = false});
  bool get lastStrikeNext => strike == def.strikes - 1;
  /// The healing factor now (Paralysis).
  double get healFactor => paralyzed ? def.paralysisHeal : 1.0;
}

enum TribRating { low, fair, good, certain }

const tribRatingNames = {TribRating.low: 'Low', TribRating.fair: 'Fair', TribRating.good: 'Good', TribRating.certain: 'Certain'};

/// Everything the pre-fight screen (F21) shows.
class TribulationPreview {
  final TribulationDef def;
  final double recHp, recDef, recResist; // "Heaven asks" (lightning tribulations)
  final double maxHp, defense, resist; // yours
  final Map<String, double> resistParts; // 'Copper Skin' -> 0.05, 'Lightning Ward Pill' -> 0.20
  final List<double> strikeDamage; // expected damage per strike (with your DEF and resist); empty for IV
  final double hp, qi, qiMax;
  final double survival, survivalAtFull; // 0..1, from current HP / from full HP
  final TribRating rating, ratingAtFull;
  final double expectedEndHp; // HP left after the last strike (expected, heals included)
  final int healingPills;
  final bool bodyWeak; // body stage 2+ behind the realm
  final double cooldown; // seconds before a retry (0 = may fight)
  /// Tribulation IV: the mirror you would face from your current pools (null otherwise).
  final MirrorEstimate? mirror;
  const TribulationPreview({required this.def, required this.recHp, required this.recDef, required this.recResist,
      required this.maxHp, required this.defense, required this.resist, required this.resistParts,
      required this.strikeDamage, required this.hp, required this.qi, required this.qiMax, required this.survival,
      required this.survivalAtFull, required this.rating, required this.ratingAtFull, required this.expectedEndHp,
      required this.healingPills, required this.bodyWeak, required this.cooldown, this.mirror});

  double get totalDamage => strikeDamage.fold(0, (a, b) => a + b);
  bool get hpFull => hp >= maxHp - poolEps;
}

/// The Heart Demon Trial's analytic estimate (F21 for Tribulation IV): the mirror's numbers and both
/// sides' damage per second (basic hits and arts, crits, Dodge, DEF), so the pre-fight screen can say
/// how long each side lasts.
class MirrorEstimate {
  final double hp, hpMax, atk, def, spd, qi;
  final double yourDps, itsDps;
  final double secondsToWin, secondsToFall; // your time to break it / its time to break you (pills included)
  final bool ward; // a Heart Demon Ward Pill will be used
  const MirrorEstimate({required this.hp, required this.hpMax, required this.atk, required this.def, required this.spd,
      required this.qi, required this.yourDps, required this.itsDps, required this.secondsToWin, required this.secondsToFall,
      required this.ward});
}

TribRating tribRatingFor(double p) =>
    p >= 0.99 ? TribRating.certain : p >= 0.80 ? TribRating.good : p >= 0.50 ? TribRating.fair : TribRating.low;

/// The mirror fight's time limit: a stalemate is a loss, as a boss timeout is. Generous (10 min) because the
/// duel lasts about your HP / your ATK (and both pouches), which grows long for a body-heavy build; the mirror
/// doesn't enrage (its fury by bar is the rising threat), so this is the only clock.
const mirrorTimeoutSeconds = 600.0;

/// Headless duels behind F21's Heart Demon win chance (sim/tribulation.dart _mirrorDuelOdds; before 2026-11-23
/// a logistic of the time ratio, which read the close duel badly).
const mirrorDuelSamples = 32;

extension SimTribulation on Sim {
  TribulationDef? get pendingTribulation => s.tribPending == null ? null : tribulations[s.tribPending];

  bool get tribulationActive => trib != null;

  /// Each completed body stage: -5% lightning damage.
  double get bodyLightningResist => tribStageResist * completedBodyStages;

  /// Lightning Tempering mastery: +1% lightning resist per level (02-Body).
  double get masteryLightningResist => masteryBonus('lightningRes');

  Map<String, double> _resistParts(bool ward) => {
        for (var i = 0; i < completedBodyStages && i < bodyStages.length; i++) bodyStages[i].name: tribStageResist,
        if (masteryLightningResist > 0) exercises['lightning_tempering']!.name: masteryLightningResist,
        if (ward) items[lightningWardPill]?.name ?? lightningWardPill: lightningWardResist,
        ...honourParts('resLightning'), // Thunder Walker, the Thunder-Tempered title (sim/honours.dart)
      };

  double _resist(bool ward) =>
      math.min(tribResistCap, bodyLightningResist + masteryLightningResist + (ward ? lightningWardResist : 0) + honourBonus('resLightning'));

  /// Expected damage of strike [i] (0-based) before the +-30% variance. Golden Bell Cover's damage
  /// reduction applies (02-Body "Decisions"), as does Tribulation Scar.
  double tribStrikeDamage(TribulationDef d, int i, {bool ward = false, double? defense}) {
    final p = d.strikePower * (i == d.strikes - 1 ? d.lastStrikeMult : 1);
    final df = defense ?? def;
    return p * (1 - _resist(ward)) * p / (p + df) * perkTribDamageMult * damageTakenMult; // Tribulation Scar (sim/karma.dart)
  }

  /// The recommended DEF: the intended body's DEF plus the robe it wears (TribulationDef.recDef), so
  /// "needed vs yours" compare like with like.
  double tribRecDef(TribulationDef d) => d.recDef;

  /// The F11 combat setting "Healing Pill auto-use" (default 40%), used everywhere, tribulations included.
  double get healPillThreshold => s.healPillPct;

  /// Survival from [startHp] with the Healing Pills owned, auto-used below the threshold (Paralysis
  /// weakens the pills from Tribulation III's 4th strike on). Monte Carlo over the strike variance with a
  /// fixed seed (never touches the game RNG).
  ({double p, double endHp}) _survival(TribulationDef d, double startHp, bool ward) {
    final rng = Rng(0x7A1B);
    const n = 300;
    var ok = 0;
    var endSum = 0.0;
    final maxHp = hpMaxEff;
    final pills0 = count(healingPill);
    final dmg = [for (var i = 0; i < d.strikes; i++) tribStrikeDamage(d, i, ward: ward)];
    for (var k = 0; k < n; k++) {
      var hp = startHp;
      var pills = pills0;
      var alive = true;
      for (var i = 0; i < d.strikes; i++) {
        hp -= dmg[i] * rng.range(1 - tribStrikeVariance, 1 + tribStrikeVariance);
        if (hp <= 0) {
          alive = false;
          break;
        }
        if (i < d.strikes - 1 && pills > 0 && hp < healPillThreshold * maxHp) {
          final heal = d.paralysisFrom > 0 && i + 1 >= d.paralysisFrom ? d.paralysisHeal : 1.0;
          hp = math.min(maxHp, hp + healingPillRestore * maxHp * heal);
          pills--;
        }
      }
      if (alive) {
        ok++;
        endSum += hp;
      }
    }
    return (p: ok / n, endHp: ok == 0 ? 0 : endSum / ok);
  }

  /// The F21 pre-fight numbers for the pending tribulation (or [id]). [hp] overrides current HP.
  TribulationPreview? tribulationPreview({String? id, double? hp}) {
    final d = tribulations[id ?? s.tribPending ?? ''];
    if (d == null) return null;
    final ward = d.lightning && count(lightningWardPill) > 0;
    final cur = hp ?? s.hp;
    MirrorEstimate? m;
    ({double p, double endHp}) now, full;
    if (d.mirror) {
      final hdWard = count(heartDemonWardPill) > 0;
      m = mirrorEstimate(d, cur, s.qi, ward: hdWard);
      now = (p: _mirrorDuelOdds(cur, s.qi), endHp: math.max(0.0, cur - m.itsDps * m.secondsToWin));
      full = (p: _mirrorDuelOdds(hpMaxEff, s.qiMax), endHp: 0);
    } else {
      now = _survival(d, cur, ward);
      full = _survival(d, hpMaxEff, ward);
      // more HP never hurts: the pill threshold can make the fixed-seed estimate from full read a hair lower
      if (cur <= hpMaxEff && full.p < now.p) full = (p: now.p, endHp: math.max(full.endHp, now.endHp));
    }
    return TribulationPreview(
      def: d,
      recHp: d.recHp,
      recDef: d.mirror ? 0 : tribRecDef(d),
      recResist: d.recResist,
      maxHp: hpMaxEff,
      defense: def,
      resist: d.mirror ? 0 : _resist(ward),
      resistParts: d.mirror ? const {} : _resistParts(ward),
      strikeDamage: [for (var i = 0; i < d.strikes; i++) tribStrikeDamage(d, i, ward: ward)],
      hp: cur,
      qi: s.qi,
      qiMax: s.qiMax,
      survival: now.p,
      survivalAtFull: full.p,
      rating: tribRatingFor(now.p),
      ratingAtFull: tribRatingFor(full.p),
      expectedEndHp: now.endHp,
      healingPills: count(healingPill),
      bodyWeak: (d.intoRealm - 3) - s.bodyStage >= 2,
      cooldown: s.tribCooldown,
      mirror: m,
    );
  }

  // ------------------------------------------------------------------ Tribulation IV: the mirror
  /// Average damage multiplier per action of a fighter casting the slotted arts on cooldown (an art
  /// replaces the basic hit of that action; support arts deal none), at [actionsPerSec].
  double _artActionMult(double actionsPerSec) {
    if (actionsPerSec <= 0) return 1;
    var casts = 0.0, extra = 0.0;
    for (var i = 0; i < openArtSlots; i++) {
      final id = i < s.artSlots.length ? s.artSlots[i] : null;
      final a = id == null ? null : arts[id];
      if (a == null || (i < s.artModes.length && s.artModes[i] == artModeOff)) continue;
      final per = 1 / artCooldown(a);
      if (casts + per > actionsPerSec) break;
      casts += per;
      final m = a.support ? 0.0 : (a.mult <= 0 ? 1.0 : a.mult * a.hits * artPower(a));
      extra += per * (m - 1);
    }
    return math.max(0.2, 1 + extra / actionsPerSec);
  }

  /// The Heart Demon Trial from [hp] / [qi] (the mirror copies them at 90%): both sides' damage per
  /// second and how long each lasts. Both pouches count (the mirror carries yours), and its damage carries
  /// its average fury over the fight (its bars break as it loses HP, [_mirrorFuryAvg]).
  MirrorEstimate mirrorEstimate(TribulationDef d, double hp, double qi, {bool ward = false}) {
    final k = d.mirrorShare, cut = ward ? 1 - heartDemonWardHp : 1.0;
    final mHpMax = k * hpMaxEff * cut, mHp = math.max(1.0, k * hp * cut);
    final a = atk, df = def, sp = spd;
    final mAtk = k * a, mDef = k * df, mSpd = k * sp;
    final critF = 1 + crit * (critDmg - 1);
    final yourAps = sp / gaugeFull / combatTick, itsAps = mSpd / gaugeFull / combatTick;
    final yours = a * damageMult * a / (a + mDef) * critF * yourAps * _artActionMult(yourAps);
    // both pouches are spent before the duel ends (the mirror carries part of yours: Tribulation IV, 2026-11-23)
    var share = 0.0, itsShare = 0.0;
    for (final id in heartDemonPills) {
      final per = (items[id]?.hpPct ?? 0) * (1 + gearHealPct);
      share += count(id) * per;
      itsShare += (count(id) * heartDemonPouchShare).floorToDouble() * per;
    }
    final its = mAtk * damageMult * mAtk / (mAtk + df) * critF * itsAps * _artActionMult(itsAps) * (1 - dodge * 0.5) * (1 - bodyElemResist) *
        damageTakenMult * _mirrorFuryAvg(d, mHp / mHpMax, itsShare);
    final tWin = yours <= 0 ? double.infinity : (mHp + itsShare * mHpMax) / yours;
    final tFall = its <= 0 ? double.infinity : (hp + share * hpMaxEff) / its;
    return MirrorEstimate(hp: mHp, hpMax: mHpMax, atk: mAtk, def: mDef, spd: mSpd, qi: k * qi, yourDps: yours, itsDps: its,
        secondsToWin: tWin, secondsToFall: tFall, ward: ward);
  }

  /// The mirror's damage multiplier averaged over the HP you take from it (time spent in each bar): it enters
  /// at [h0] of its Max, drops to the pill threshold, its [pills] (shares of its Max) are burnt in the bar it
  /// reached there, then it falls to 0. A bar never comes back, so entering hurt gives it its fury early.
  double _mirrorFuryAvg(TribulationDef d, double h0, double pills) {
    final n = d.phases, f = heartDemonFuryStep;
    double fury(double x) => 1 + f * (n - (x * n).ceil()).clamp(0, n - 1);
    // the HP burnt between fractions a > b, each bar at its own fury
    double burn(double a, double b) {
      var w = 0.0;
      for (var i = 0; i < n; i++) {
        final lo = i / n, hi = (i + 1) / n;
        final top = math.min(a, hi), bot = math.max(b, lo);
        if (top > bot) w += (top - bot) * fury((lo + hi) / 2);
      }
      return w;
    }

    final h = h0.clamp(0.0, 1.0), m0 = math.min(h, s.healPillPct);
    final total = h + pills;
    if (total <= 0) return 1;
    return (burn(h, m0) + pills * fury(math.max(m0, 1e-9)) + burn(m0, 0)) / total;
  }

  /// F21's win chance for the Heart Demon Trial from [hp] / [qi]: [mirrorDuelSamples] headless duels on a
  /// copy of you (a fixed seed, so it never moves the game's RNG and reads the same each time), as the Power
  /// Check does for bosses. The duel is close and swingy (both sides heal, its fury rises bar by bar), which a
  /// closed form read badly (balance pass 2026-11-23). Cached per situation.
  double _mirrorDuelOdds(double hp, double qi) {
    final key = [
      // HP and Qi in 10% steps (the screen refreshes as the pools refill; each new step costs 32 short duels)
      (hp / math.max(1, hpMaxEff) * 10).round(), (qi / math.max(1, s.qiMax) * 10).round(), for (final id in heartDemonPills) count(id),
      count(heartDemonWardPill) > 0, s.realm, s.level, s.bodyStage, s.bodyLayer, (math.log(math.max(1, hpMaxEff)) * 40).round(),
      cr.gearVersion, s.equippedMethod, s.artSlots.join(','), s.artModes.join(','), s.qiFloor, s.healPillPct, heartDemonFuryStep,
      s.injuries.length, s.pets.active,
    ].join('|');
    final hit = cr.duelOdds[key];
    if (hit != null) return hit;
    var wins = 0;
    for (var k = 0; k < mirrorDuelSamples; k++) {
      final c = Sim(GameState.fromJson(s.toJson()))
        ..offline = true
        ..clock = clock;
      c.s.rng = Rng(0x4D1220 + k * 7919);
      c.s.hp = hp;
      c.s.qi = qi;
      c.s.tribCooldown = 0;
      if (!c.startTribulation(skipCooldown: true)) break;
      var guard = 0;
      while (c.trib != null && guard++ < 20000) {
        c.step(combatTick);
      }
      if (c.s.tribPending == null) wins++;
    }
    final p = wins / mirrorDuelSamples;
    if (cr.duelOdds.length > 32) cr.duelOdds.clear();
    return cr.duelOdds[key] = p;
  }

  Enemy _makeMirror(TribulationDef d, bool ward) {
    final k = d.mirrorShare, cut = ward ? 1 - heartDemonWardHp : 1.0;
    final e = Enemy(heartDemon, true, k * hpMaxEff * cut, k * atk, k * def, k * spd);
    e.hp = math.max(1.0, k * s.hp * cut);
    e.v['qi'] = k * s.qi;
    e.v['qiMax'] = k * s.qiMax;
    for (final id in heartDemonPills) {
      e.v['pill:$id'] = (count(id) * heartDemonPouchShare).floorToDouble(); // part of your pouch (Tribulation IV, 2026-11-23)
    }
    return e;
  }

  /// The mirror's auto-pill: below your F11 threshold it takes a pill from its copy of your pouch, 1 s apart.
  void _mirrorPill(Enemy e, double dt) {
    final cd = math.max(0.0, (e.v['pillCd'] ?? 0) - dt);
    e.v['pillCd'] = cd;
    if (cd > 0 || e.hp <= 0 || e.hp >= s.healPillPct * e.hpMax) return;
    for (final id in heartDemonPills) {
      if ((e.v['pill:$id'] ?? 0) < 1) continue;
      e.v['pill:$id'] = e.v['pill:$id']! - 1;
      e.hp = math.min(e.hpMax, e.hp + (items[id]?.hpPct ?? 0) * (1 + gearHealPct) * e.hpMax);
      e.v['pillCd'] = 1.0;
      emit('mirrorPill', {'id': id, 'hp': e.hp});
      return;
    }
  }

  void _mirrorStep(TribulationFight f, double dt) {
    if (f.timer > 0) {
      f.timer -= dt;
      return;
    }
    final e = f.mirror!;
    fightTime += dt;
    // no boss enrage (balance pass 2026-11-23): with both pouches a prepared duel runs past 60 s, and an
    // enrage there turned every long duel into a loss; its fury (by bar) is the rising threat instead
    _playerDots(dt);
    _enemyDots(e, dt);
    if (e.hp <= 0) return _winTribulation(f);
    if (s.hp <= 0) return _loseTribulation(f);
    if (fightTime >= mirrorTimeoutSeconds) return _loseTribulation(f);
    _tickStatus(e, dt);
    for (final k in f.mirrorCd.keys.toList()) {
      f.mirrorCd[k] = math.max(0, f.mirrorCd[k]! - dt);
    }
    cr.pillCd = math.max(0, cr.pillCd - dt); // your pill cooldown runs in the duel too (it never did: one pill a fight)
    _autoPill();
    _mirrorPill(e, dt);
    if (!_paused(cr.pst)) playerGauge += spd * ((cr.pst['slow'] ?? 0) > 0 ? 0.5 : 1);
    if (!_paused(e.st)) e.gauge += e.spd * ((e.st['root'] ?? 0) > 0 ? 0.75 : 1) * (enraged ? 1.3 : 1);
    if (playerGauge >= gaugeFull) {
      playerGauge -= gaugeFull;
      _playerAct(e);
    }
    if (e.hp > 0 && e.gauge >= gaugeFull) {
      e.gauge -= gaugeFull;
      _mirrorAct(f, e);
    }
    // the HP bars: phase 1 above 2/3, 2 above 1/3, 3 below (F22)
    final ph = (f.def.phases - (e.hp / e.hpMax * f.def.phases).ceil() + 1).clamp(1, f.def.phases);
    if (ph > f.phase) {
      f.phase = ph;
      emit('tribPhase', {'phase': ph, 'of': f.def.phases});
    }
    if (e.hp <= 0) return _winTribulation(f);
    if (s.hp <= 0) return _loseTribulation(f);
  }

  /// The mirror's turn: your arts in your slot order from its own Qi (90% of yours), else a basic hit.
  void _mirrorAct(TribulationFight f, Enemy e) {
    ArtDef? art;
    final qiMax = e.v['qiMax'] ?? 0;
    for (var i = 0; i < openArtSlots; i++) {
      final id = i < s.artSlots.length ? s.artSlots[i] : null;
      final a = id == null ? null : arts[id];
      if (a == null || (f.mirrorCd[a.id] ?? 0) > 0) continue;
      final cost = artCost(a) * qiMax;
      final q = e.v['qi'] ?? 0;
      if (q < cost || (qiMax > 0 && (q - cost) / qiMax < s.qiFloor - 1e-9)) continue; // your Qi floor binds it too
      if (a.effect == 'heal' && e.hp > 0.8 * e.hpMax) continue;
      if (a.effect == 'shield' && e.shield > 0) continue;
      if (a.effect == 'defBuff') continue;
      e.v['qi'] = (e.v['qi'] ?? 0) - cost;
      f.mirrorCd[a.id] = artCooldown(a);
      art = a;
      break;
    }
    if (art != null && art.support) {
      final p = artPower(art);
      if (art.effect == 'heal') e.hp = math.min(e.hpMax, e.hp + art.value * p * e.hpMax);
      if (art.effect == 'shield') e.shield = art.value * p * e.hpMax;
      emit('hit', {'byPlayer': false, 'amount': 0.0, 'art': art.id, 'support': art.effect, 'mirror': true});
      return;
    }
    if (!_paused(cr.pst) && s.rng.chance(dodge * 0.5)) {
      emit('hit', {'byPlayer': false, 'amount': 0.0, 'dodged': true, 'mirror': true});
      return;
    }
    final mult = art == null || art.mult <= 0 ? 1.0 : art.mult * art.hits * artPower(art);
    final isCrit = s.rng.chance(crit);
    // its fury: +heartDemonFuryStep for each bar it has lost (Tribulation IV, balance pass 2026-11-23)
    // your sword and ×Damage pendant are its too (it wears your gear; before 2026-11-23 it struck bare-handed)
    final dmg = _enemyHit(e, mult) * damageMult * (isCrit ? critDmg : 1) * (1 + heartDemonFuryStep * (f.phase - 1));
    _takeDamage(dmg);
    emit('hit', {'byPlayer': false, 'amount': dmg, 'crit': isCrit, 'art': art?.id, 'mirror': true});
  }

  // ------------------------------------------------------------------ the fight
  /// "Face the Heavens" (F21). Uses a Lightning Ward Pill (I-III) or a Heart Demon Ward Pill (IV) if one
  /// is owned. [skipCooldown]: the once-a-day rewarded-ad retry (its daily cap lives with the ad
  /// placements). Never called by Routines or Auto-Breakthrough.
  bool startTribulation({bool skipCooldown = false}) {
    final d = pendingTribulation;
    if (d == null || trib != null) return false;
    if (s.tribCooldown > 0 && !skipCooldown) return false;
    final ward = d.lightning && count(lightningWardPill) > 0;
    if (ward) removeItem(lightningWardPill, 1);
    final hdWard = d.mirror && count(heartDemonWardPill) > 0;
    if (hdWard) removeItem(heartDemonWardPill, 1);
    s.refillPlan = 0;
    final f = TribulationFight(d, ward, heartWard: hdWard);
    trib = f;
    if (d.mirror) {
      _clearFightStatus();
      fightTime = 0;
      enraged = false;
      playerGauge = s.rng.range(0, 300);
      f.mirror = _makeMirror(d, hdWard)..gauge = s.rng.range(0, 200);
    }
    emit('tribStart', {'id': d.id, 'strikes': d.strikes, 'hp': s.hp, 'hpMax': hpMaxEff, 'ward': ward, 'heartWard': hdWard,
        'mirror': d.mirror, if (f.mirror != null) 'mirrorHp': f.mirror!.hp, if (f.mirror != null) 'mirrorHpMax': f.mirror!.hpMax});
    return true;
  }

  /// "Use a Healing Pill now" (F21/F22): +30% of Max HP (x0.8 under Paralysis). Returns the HP restored.
  double tribHeal() {
    if (count(healingPill) == 0 || s.hp >= hpMaxEff) return 0;
    removeItem(healingPill, 1);
    final before = s.hp;
    s.hp = math.min(hpMaxEff, s.hp + healingPillRestore * hpMaxEff * (trib?.healFactor ?? 1));
    trib?.heals++;
    emit('tribHeal', {'amount': s.hp - before, 'hp': s.hp});
    return s.hp - before;
  }

  void _tribulationStep(double dt) {
    final f = trib!;
    if (f.def.mirror) return _mirrorStep(f, dt);
    f.timer -= dt;
    if (f.timer > 0) return;
    f.timer += tribStrikeSeconds;
    final i = f.strike;
    final dmg = tribStrikeDamage(f.def, i, ward: f.ward) * s.rng.range(1 - tribStrikeVariance, 1 + tribStrikeVariance);
    s.hp -= dmg;
    f.damage.add(dmg);
    f.strike++;
    final para = f.def.paralysisFrom > 0 && f.strike >= f.def.paralysisFrom;
    final paraNew = para && !f.paralyzed;
    if (para) f.paralyzed = true;
    emit('tribStrike', {'n': f.strike, 'of': f.def.strikes, 'damage': dmg, 'hp': math.max(0.0, s.hp), 'hpMax': hpMaxEff,
        'resist': _resistParts(f.ward), 'last': f.strike == f.def.strikes, 'paralysis': f.paralyzed, 'paralysisNew': paraNew});
    if (s.hp <= 0) {
      _loseTribulation(f);
      return;
    }
    if (f.strike >= f.def.strikes) {
      _winTribulation(f);
      return;
    }
    if (s.hp < healPillThreshold * hpMaxEff) tribHeal();
  }

  void _winTribulation(TribulationFight f) {
    trib = null;
    s.tribPending = null;
    final d = f.def;
    final first = !s.tribCleared.contains(d.id);
    _cosmeticsOnTribWin(d.id); // Thunder Violet, Ink-Wash Hermit, Thunder Crown (sim/cosmetics.dart)
    if (first) {
      s.tribCleared.add(d.id);
      addItem(thunderEssence, count: d.essence);
      s.jade += d.jade;
      if (d.title != null && !s.titles.contains(d.title)) s.titles.add(d.title!);
    }
    final rewards = {'essence': first ? d.essence : 0, 'jade': first ? d.jade : 0, 'title': first ? d.title : null};
    emit('tribulationWon', {'id': d.id, 'firstClear': first, 'hp': s.hp, ...rewards});
    _enterRealm(d.intoRealm, extra: {'trib': d.id, 'firstClear': first, ...rewards});
  }

  void _loseTribulation(TribulationFight f) {
    trib = null;
    _cosmeticsOnTribLoss(f.def.id);
    s.hp = 0;
    s.injuries.add(Injury(InjuryType.internalInjury, injuryLength(injuryStackSeconds)));
    s.tribCooldown = tribRetrySeconds;
    emit('tribulationLost', {'id': f.def.id, 'strike': f.strike, 'phase': f.phase, 'cooldown': s.tribCooldown});
    final who = f.def.mirror ? ct('trib.yourHeartDemon', 'Your heart demon') : f.def.name;
    notice('defeat', ct('n.struckDown', 'Struck down'), {'detail': ct('n.struckDownDetail', '{who} struck you down · Internal Injury · retry in 10 min', {'who': who})});
  }

  /// "Postpone & refill" (F21): keeps the realm pending and runs the one-tap refill Routine:
  /// Train until HP is full, then Meditate until Qi is full.
  void postponeTribulation() {
    if (s.tribPending == null || trib != null) return;
    s.refillPlan = bodyUnlocked ? 1 : 2;
    s.activity = bodyUnlocked ? Activity.train : Activity.meditate;
    s.routineReturnToBattle = false;
    enemy = null;
    emit('tribPostponed', {'id': s.tribPending});
  }

  /// Runs a whole pending tribulation at once (tests, debug). Returns true on a win.
  bool resolveTribulationNow({bool skipCooldown = true}) {
    if (!startTribulation(skipCooldown: skipCooldown)) return false;
    var guard = 0;
    while (trib != null && guard++ < 20000) {
      step(combatTick);
    }
    return s.tribPending == null;
  }
}
