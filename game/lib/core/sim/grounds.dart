// Cultivation Grounds and the equipped cultivation method (content/15-Cultivation-Grounds,
// 06-Techniques; boards F14 Region map · Meditate filter, F70 Ground unlocked).
part of '../sim.dart';

extension SimGrounds on Sim {
  // ------------------------------------------------------------------ cultivation method
  CultivationMethodDef get methodDef => cultivationMethods[s.equippedMethod] ?? cultivationMethods['basic_breathing']!;

  /// The equipped method's element: the attack element and the Meditation Site affinity.
  Elem get methodElement => methodDef.element;

  /// The method's Qi bonus (part of EXT, 06-Techniques), x the second slot's at 50% (VB 1).
  double get methodQiMult => (1 + methodDef.qiBonus) * (1 + method2Share * (method2Def?.qiBonus ?? 0));

  /// The second cultivation-method slot is open (VB 1, by the realm now: it comes with the realm).
  bool get method2Open => s.realm >= methodSlot2Realm;

  /// The method in the second slot while it is open (never the same as the first).
  CultivationMethodDef? get method2Def =>
      method2Open && s.method2 != null && s.method2 != s.equippedMethod ? cultivationMethods[s.method2] : null;

  /// Puts a known method in the second slot (null empties it). The first slot's method can't go there.
  bool equipMethod2(String? id) {
    if (id != null && (!method2Open || !s.knownMethods.contains(id) || id == s.equippedMethod || !cultivationMethods.containsKey(id))) {
      return false;
    }
    s.method2 = id;
    invalidateGear();
    emit('method2', {'id': id});
    return true;
  }

  /// Learns a method (boss drops, D1); returns false if already known.
  bool learnMethod(String id) {
    if (!cultivationMethods.containsKey(id) || s.knownMethods.contains(id)) return false;
    s.knownMethods.add(id);
    emit('methodLearned', {'id': id});
    return true;
  }

  bool equipMethod(String id) {
    if (!s.knownMethods.contains(id) || !cultivationMethods.containsKey(id)) return false;
    if (s.method2 == id) s.method2 = s.equippedMethod == 'basic_breathing' ? null : s.equippedMethod; // swap slots
    s.equippedMethod = id;
    return true;
  }

  // ------------------------------------------------------------------ grounds
  List<GroundDef> groundsOfKind(String kind) => [for (final g in grounds) if (g.kind == kind) g];

  /// Unlocked by its boss's first clear (starting grounds always are).
  bool groundUnlocked(String id) => groundById(id).starting || s.unlockedGrounds.contains(id);

  /// The realm/level gate of a ground (its combat map's start).
  bool groundRealmOk(GroundDef g) => ladderPos(s.realm, s.level) >= ladderPos(g.minRealm, g.minLevel);

  bool groundUsable(String id) {
    final g = groundById(id);
    return groundUnlocked(id) && groundRealmOk(g);
  }

  bool groundElementMatch(GroundDef g) => g.meditate && g.element != Elem.none && g.element == methodElement;

  /// Effective multiplier: base x 1.10 on an element match (F14: "Base x1.50 + Water match +10% = x1.65").
  double groundEffMult(GroundDef g) => g.mult * (groundElementMatch(g) ? 1 + groundElementBonus : 1);

  /// What still seals a ground, for F14/F15: "Defeat Frost Qilin in Frozen Abyss", "Requires GC 8".
  String? groundLockReason(String id) {
    final g = groundById(id);
    if (!groundUnlocked(id)) return ct('why.defeatIn', 'Defeat {boss} in {map}', {'boss': g.bossName, 'map': g.mapName});
    if (!groundRealmOk(g)) return ct('why.requiresLv', 'Requires {realm} {lv}', {'realm': realmAbbr(g.minRealm), 'lv': g.minLevel});
    return null;
  }

  /// The best usable ground of [kind] by effective multiplier (the default choice).
  GroundDef bestGround(String kind) {
    GroundDef? best;
    for (final g in groundsOfKind(kind)) {
      if (!groundUsable(g.id)) continue;
      if (g.upkeep > 0 && s.stones < g.upkeep) continue; // can't pay an hour of upkeep: not the default
      if (best == null || groundEffMult(g) > groundEffMult(best)) best = g;
    }
    return best ?? groundsOfKind(kind).firstWhere((g) => g.starting);
  }

  /// The ground the activity really uses: the chosen one while usable, else the best usable one
  /// (after a rebirth an old ground can be unlocked but below its minimum realm).
  GroundDef activeGround(String kind) {
    final id = kind == 'meditate' ? s.meditateGround : s.trainGround;
    final g = grounds.where((x) => x.id == id && x.kind == kind).firstOrNull;
    if (g != null && groundUsable(g.id)) return g;
    return bestGround(kind);
  }

  /// Chooses where to Meditate / Train ("Meditate here" / "Train here").
  bool selectGround(String id) {
    if (!grounds.any((g) => g.id == id) || !groundUsable(id)) return false;
    final g = groundById(id);
    if (g.meditate) {
      s.meditateGround = id;
    } else {
      s.trainGround = id;
    }
    return true;
  }

  /// Called by a boss's first clear: unlocks its ground, selects it when it beats the current one,
  /// and emits 'groundUnlocked' for the F70 card. Returns false if it was already unlocked.
  bool unlockGround(String id) {
    if (s.unlockedGrounds.contains(id)) return false;
    final g = groundById(id);
    final before = activeGround(g.kind);
    s.unlockedGrounds.add(id);
    final usable = groundUsable(id);
    if (usable && groundEffMult(g) > groundEffMult(before)) selectGround(id);
    emit('groundUnlocked', {'id': id, 'usable': usable, 'from': before.id});
    return true;
  }

  /// Unlocks the ground of combat map [map] (1-based); see [unlockGround].
  bool unlockGroundForMap(int map) {
    final g = groundForMap(map);
    return g != null && unlockGround(g.id);
  }

  /// The best usable ground of [kind] with no upkeep (where an unpaid upkeep moves you).
  GroundDef bestFreeGround(String kind) {
    GroundDef? best;
    for (final g in groundsOfKind(kind)) {
      if (g.upkeep > 0 || !groundUsable(g.id)) continue;
      if (best == null || groundEffMult(g) > groundEffMult(best)) best = g;
    }
    return best ?? groundsOfKind(kind).firstWhere((g) => g.starting);
  }

  /// Upkeep (15-Cultivation-Grounds, from SF): a ground with upkeep costs its Spirit Stones per hour while
  /// you Meditate or Train there, offline too. If you can't pay you're moved to your best free ground.
  void _groundUpkeepTick(double dt) {
    final kind = switch (s.activity) { Activity.meditate => 'meditate', Activity.train => 'train', _ => null };
    if (kind == null) return;
    final g = activeGround(kind);
    if (g.upkeep <= 0) return;
    final cost = g.upkeep * dt / 3600;
    if (s.stones >= cost) {
      s.stones -= cost;
      return;
    }
    final free = bestFreeGround(kind);
    if (kind == 'meditate') {
      s.meditateGround = free.id;
    } else {
      s.trainGround = free.id;
    }
    emit('groundUpkeepUnpaid', {'from': g.id, 'to': free.id});
    notice('upkeep', ct('n.upkeep', 'Upkeep unpaid'), {'detail': ct('n.upkeepDetail', '{ground} · moved to {free}', {'ground': g.name, 'free': free.name})});
  }

  /// Qi/s while meditating at [groundId] (F70 "Humble Hut 12.0/s -> Bamboo Grove 13.2/s").
  double qiRateAt(String groundId) => qiRateNow / groundMult('meditate') * groundEffMult(groundById(groundId));

  /// Tempering/s while training at [groundId].
  double temperAt(String groundId) => temperNow / groundMult('train') * groundEffMult(groundById(groundId));
}
