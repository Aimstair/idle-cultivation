// Bag, gear rolls (main stats, affixes, accessory stats), equip and stat totals, item compare (F32),
// enhancement and transfer (F43), salvage and auto-salvage (F34), pills, and techniques (F33).
// Rules: content/05-Equipment, content/06-Techniques, 03-Combat-Maps A3, 05-Monetization (bag slots).
part of '../sim.dart';

/// One row of the stat-by-stat comparison on the item card (F32). [status]: new | lost | up | down | same.
class StatDelta {
  final String key, label;
  final double? cur, next;
  const StatDelta(this.key, this.label, this.cur, this.next);
  double get delta => (next ?? (isMultStat(key) ? 1 : 0)) - (cur ?? (isMultStat(key) ? 1 : 0));
  String get status => cur == null ? 'new' : next == null ? 'lost' : delta.abs() < 1e-9 ? 'same' : delta > 0 ? 'up' : 'down';
}

class EnhanceQuote {
  final int from, to, cap;
  final double stones, chance;
  final int refining;
  final String? blocked; // why it can't be enhanced now (max, realm cap, not gear)
  const EnhanceQuote(this.from, this.to, this.cap, this.stones, this.refining, this.chance, this.blocked);
}

class SalvageValue {
  final double stones;
  final int refining; // guaranteed Refining Stones (incl. 50% of those spent enhancing)
  final double refiningChance; // Mortal: 30% chance of 1 more
  final String? ore; // Earth: 1 ore of the item's tier
  final double daoChance; // Heaven 10%; Immortal 1 guaranteed (daoChance = 1)
  const SalvageValue(this.stones, this.refining, this.refiningChance, this.ore, this.daoChance);
}

/// Totals of all equipped gear, accessories and the method's stat bias.
class GearTotals {
  double hp = 0, def = 0, atk = 0, spd = 0, crit = 0, dodge = 0, critDmg = 0, pierce = 0;
  double hpPct = 0, defPct = 0, atkPct = 0, spdPct = 0;
  double sword = 1, dmgMult = 1, qiMult = 1, temperMult = 1, stonesMult = 1, lifeMult = 1;
  double btChance = 0, artCostPct = 0, injuryPct = 0, healPct = 0, dropRarity = 0, maxQiPct = 0;
  double petPct = 0; // Ten-Thousand Beast Scripture: +20% pet stats (sim/pets.dart)
  final Map<Elem, double> elemPct = {};
  String? swordType, legendary;
}

int wallClockMs() => DateTime.now().millisecondsSinceEpoch;

extension SimGear on Sim {
  // ------------------------------------------------------------------ bag
  int count(String defId) => s.bag.where((i) => i.defId == defId).fold(0, (a, b) => a + b.count);

  /// Gear bag capacity: 50 + 10 per major realm reached + 10 per Jade expansion (05-Equipment, board F34).
  int get bagCapacity => bagBase + bagPerRealm * s.realm + bagPerBuy * s.bagBuys;

  /// Slots used: gear only (materials and pills go to the unlimited stacking storage).
  int get bagUsed => s.bag.where((i) => i.isGear).length;
  bool get bagFull => bagUsed >= bagCapacity;

  Item? itemByUid(int uid) {
    for (final it in s.bag) {
      if (it.uid == uid) return it;
    }
    return null;
  }

  bool _sameStats(Map<String, double> a, Map<String, double> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  /// Adds an item. Materials and pills stack (pills of different grades stack separately).
  /// Gear goes through the bag limit: a full bag auto-salvages the new piece (nothing is lost).
  Item? addItem(String defId, {int count = 1, Rarity rarity = Rarity.mortal, Map<String, double>? stats,
      Map<String, double>? affixes, int ilvl = 1, String src = ''}) {
    final def = items[defId]!;
    if (def.stacks) {
      final st = stats ?? const <String, double>{};
      for (final it in s.bag) {
        if (it.defId == defId && _sameStats(it.stats, st)) {
          it.count += count;
          return it;
        }
      }
      final it = Item(s.nextUid++, defId, count: count, stats: Map.of(st));
      s.bag.add(it);
      return it;
    }
    final it = Item(s.nextUid++, defId, rarity: rarity, stats: stats, affixes: affixes, ilvl: ilvl, src: src, isNew: true);
    if (bagFull) {
      _salvageGains(it);
      emit('autoSalvaged', {'id': defId, 'r': rarity.index, 'bagFull': true});
      notice('bagFull', ct('n.bagFull', 'Bag full · salvaged'), {'detail': ct('n.bagFullDetail', 'Bag full · {item} salvaged', {'item': displayName(it)})});
      return null;
    }
    s.bag.add(it);
    _gearChanged();
    return it;
  }

  void removeItem(String defId, int n) {
    for (final it in s.bag.toList()) {
      if (it.defId != defId || n <= 0) continue;
      final take = math.min(n, it.count);
      it.count -= take;
      n -= take;
      if (it.count <= 0) s.bag.remove(it);
    }
  }

  /// "Earth Robe", "Iron Jian", "Spirit Ring" (armour and accessories are named by rarity on the boards).
  String displayName(Item it) {
    final d = it.def;
    if (d.isGear && d.kind != ItemKind.sword) return ct('gear.rarityName', '{rarity} {name}', {'rarity': rarityNames[it.rarity.index], 'name': d.name});
    return d.name;
  }

  // ------------------------------------------------------------------ rolls
  double _rr(List<double> r) => s.rng.range(r[0], r[1]);
  double _r3(double v) => (v * 1000).roundToDouble() / 1000;
  /// Rounds a flat HP/DEF/ATK roll to [step] workbook units (x Balance.unit).
  double _ru(double v, double step) => (v / (step * Balance.unit)).roundToDouble() * step * Balance.unit;

  /// Main and secondary stats (05-Equipment "Item Tier, Level & Requirements" and "Swords").
  Map<String, double> rollMain(ItemDef d, Rarity r, int ilvl) {
    final t = math.max(1, d.tier), i = r.index;
    final scale = math.pow(tierStatGrowth, t - 1) * (1 + itemLevelStep * (ilvl - 1));
    switch (d.kind) {
      case ItemKind.sword:
        final dmg = _rr(swordDamage[i]) + swordTierBonus * (t - 1);
        return {'dmg': _r3(dmg), if (d.swordType == 'saber') 'critDmg': _r3(0.20 + 0.05 * (t - 1))};
      case ItemKind.robe:
        // HP, DEF and ATK round at the workbook grain (1 and 0.1 of a unit): "+5,400 HP", not "+5,432"
        return {'hp': _ru(robeBaseHp * scale * _rr(mainRoll[i]), 1), 'def': _ru(robeBaseDef * scale, 0.1)};
      case ItemKind.bracers:
        return {'atk': _ru(bracerBaseAtk * scale * _rr(mainRoll[i]), 0.1), 'crit': bracerBaseCrit};
      case ItemKind.boots:
        final spdScale = bootSpdTierScale(t) * (1 + itemLevelStep * (ilvl - 1));
        return {'spd': (bootBaseSpd * spdScale * _rr(mainRoll[i]) * 10).roundToDouble() / 10, 'dodge': bootBaseDodge};
      case ItemKind.talisman || ItemKind.ring || ItemKind.pendant:
        return rollAccessory(d, r);
      default:
        return {};
    }
  }

  /// 1-3 random stats from the slot's pool, no repeats; values by rarity, shifted by tier.
  Map<String, double> rollAccessory(ItemDef d, Rarity r) {
    final pool = List<AccStat>.of(accessoryPools[d.kind]!);
    final range = accessoryStatCount[r.index];
    final n = range[0] + s.rng.nextInt() % (range[1] - range[0] + 1);
    final t = math.max(1, d.tier);
    final out = <String, double>{};
    for (var k = 0; k < n && pool.isNotEmpty; k++) {
      final st = pool.removeAt(s.rng.nextInt() % pool.length);
      final rg = accessoryRanges[st.kind]![r.index];
      if (st.kind == StatKind.mult) {
        out[st.id] = ((s.rng.range(rg[0], rg[1]) + accMultTierShift * (t - 1)) * 100).roundToDouble() / 100;
      } else {
        out[st.id] = _r3(s.rng.range(rg[0], rg[1]) * (1 + accPctTierShift * (t - 1)));
      }
    }
    return out;
  }

  /// Gear affixes: Mortal 0 · Spirit 1 · Earth 2 · Heaven 3 · Immortal 4, the Jian +1 (max 5).
  Map<String, double> rollAffixes(ItemDef d, Rarity r) {
    if (!d.isGear || d.isAccessory) return {};
    var n = affixCount[r.index] + (d.swordType == 'jian' ? 1 : 0);
    n = math.min(n, 5);
    final pool = gearAffixes.where((a) => !a.robeOnly || d.kind == ItemKind.robe).toList();
    final out = <String, double>{};
    final floor = affixRollFloor[r.index];
    for (var k = 0; k < n && pool.isNotEmpty; k++) {
      final a = pool.removeAt(s.rng.nextInt() % pool.length);
      final rg = a.range(math.max(1, d.tier));
      final v = rg[0] + (rg[1] - rg[0]) * (floor + (1 - floor) * s.rng.next());
      final key = a.id == 'elemPct' ? 'elemPct.${Elem.values[1 + s.rng.nextInt() % 5].name}' : a.id;
      out[key] = a.id == 'spd' ? v.roundToDouble() : _r3(v);
    }
    return out;
  }

  /// A rolled gear piece (not yet in the bag).
  Item makeGear(String defId, Rarity r, {int ilvl = 1, String src = ''}) {
    final d = items[defId]!;
    return Item(0, defId, rarity: r, stats: rollMain(d, r, ilvl), affixes: rollAffixes(d, r), ilvl: ilvl, src: src);
  }

  /// Rolls and adds a gear piece. [drop]: a loot drop, which the auto-salvage rule may salvage at once.
  Item? addGear(String defId, Rarity r, {int ilvl = 1, String src = '', bool drop = false}) {
    final g = makeGear(defId, r, ilvl: ilvl, src: src);
    if (drop && autoSalvageMatches(g)) {
      _salvageGains(g);
      emit('autoSalvaged', {'id': defId, 'r': r.index, 'bagFull': false});
      return null;
    }
    return addItem(defId, rarity: r, stats: g.stats, affixes: g.affixes, ilvl: ilvl, src: src);
  }

  /// M0 signature kept for callers that roll stats directly.
  Map<String, double> rollGearStats(ItemKind k, Rarity r, String? swordType) {
    final def = items.values.firstWhere((d) => d.kind == k && d.tier == 1 && (swordType == null || d.swordType == swordType));
    return rollMain(def, r, 1);
  }

  // ------------------------------------------------------------------ stats of one item
  /// Stats after enhancement: armour main stat +4%...+90%; sword × Damage and accessory stats +2% of the bonus per level.
  Map<String, double> effStats(Item it) {
    final d = it.def, e = it.enh;
    if (!d.isGear || e == 0) return it.stats;
    final out = <String, double>{};
    it.stats.forEach((k, v) {
      if (d.kind == ItemKind.sword && k == 'dmg') {
        out[k] = 1 + (v - 1) * (1 + enhanceSwordStep * e);
      } else if (d.isAccessory) {
        out[k] = isMultStat(k) ? 1 + (v - 1) * (1 + enhanceSwordStep * e) : v * (1 + enhanceSwordStep * e);
      } else if (const {'hp', 'atk', 'spd'}.contains(k)) {
        out[k] = v * (1 + enhanceMainBonus[e - 1]);
      } else {
        out[k] = v;
      }
    });
    return out;
  }

  /// All stats of an item for display and comparison (main + affixes).
  Map<String, double> allStats(Item it) => {...effStats(it), ...it.affixes};

  // ------------------------------------------------------------------ totals
  void _gearChanged() => cr.gearVersion++;
  void invalidateGear() => _gearChanged();

  int get _gearKey {
    var h = Object.hash(s.realm, s.equippedMethod, s.techLevels[s.equippedMethod], cr.gearVersion, s.bag.length, s.method2,
        s.techLevels[s.method2]);
    s.equipped.forEach((k, v) => h = Object.hash(h, k, v));
    return h;
  }

  GearTotals get gearTotals {
    final key = _gearKey;
    if (cr.gearTotals != null && cr.gearTotalsKey == key) return cr.gearTotals!;
    final t = GearTotals();
    for (final k in gearSlots) {
      final it = equippedItem(k);
      if (it == null || !gearWearable(it)) continue;
      final st = effStats(it);
      void add(String key, double v) {
        if (key.startsWith('elemPct.')) {
          final e = Elem.values.byName(key.split('.')[1]);
          t.elemPct[e] = (t.elemPct[e] ?? 0) + v;
          return;
        }
        switch (key) {
          case 'hp': t.hp += v;
          case 'def': t.def += v;
          case 'atk': t.atk += v;
          case 'spd': t.spd += v;
          case 'crit' || 'critPct': t.crit += v;
          case 'dodge' || 'dodgePct': t.dodge += v;
          case 'critDmg' || 'critDmgPct': t.critDmg += v;
          case 'piercePct': t.pierce += v;
          case 'hpPct': t.hpPct += v;
          case 'defPct': t.defPct += v;
          case 'atkPct': t.atkPct += v;
          case 'temperPct': t.temperMult *= 1 + v;
          case 'dmg': t.sword = v;
          case 'qiMult': t.qiMult *= v;
          case 'temperMult': t.temperMult *= v;
          case 'stonesMult': t.stonesMult *= v;
          case 'dmgMult': t.dmgMult *= v;
          case 'lifeMult': t.lifeMult *= v;
          case 'btChance': t.btChance += v;
          case 'artCostPct': t.artCostPct += v;
          case 'injuryPct': t.injuryPct += v;
          case 'healPct': t.healPct += v;
          case 'dropRarity': t.dropRarity += v;
          case 'maxQiPct': t.maxQiPct += v;
        }
      }

      st.forEach(add);
      it.affixes.forEach(add);
      if (k == ItemKind.sword) {
        t.swordType = it.def.swordType;
        if (it.def.swordType == 'legendary') t.legendary = it.defId;
      }
    }
    // the equipped method's stat bias (06-Techniques), +10% of it per Comprehension level; the second
    // method slot (VB 1) adds half of its own
    void bias(String? id, double share) {
      final b = methodStatBias[id];
      if (b == null) return;
      final lv = share * (1 + methodLevelStep * (techLevel(id!) - 1));
      t.hpPct += (b['hpPct'] ?? 0) * lv;
      t.spdPct += (b['spdPct'] ?? 0) * lv;
      t.defPct += (b['defPct'] ?? 0) * lv;
      t.atkPct += (b['atkPct'] ?? 0) * lv;
      t.crit += (b['critPct'] ?? 0) * lv;
      t.dodge += (b['dodgePct'] ?? 0) * lv;
      t.maxQiPct += (b['maxQiPct'] ?? 0) * lv;
      t.petPct += (b['petPct'] ?? 0) * lv;
    }

    bias(s.equippedMethod, 1);
    final m2 = method2Def;
    if (m2 != null) bias(m2.id, method2Share);
    cr.gearTotals = t;
    cr.gearTotalsKey = key;
    return t;
  }

  double gearHpMax(double base) {
    final t = gearTotals;
    return (base + t.hp) * (1 + t.hpPct);
  }

  double gearAtk(double base) {
    final t = gearTotals;
    return (base + t.atk) * (1 + t.atkPct);
  }

  double gearDef(double base) {
    final t = gearTotals;
    return (base + t.def) * (1 + t.defPct);
  }

  double gearSpd(double base) {
    final t = gearTotals;
    var v = (base + t.spd) * (1 + t.spdPct);
    if (t.swordType == 'great') v *= 0.90; // Greatsword −10% SPD
    if (t.swordType == 'twin') v *= 1.05; // Twin Swords +5% SPD
    return v;
  }

  double gearCrit(double base) => math.min(0.75, base + gearTotals.crit); // A3 cap 75%
  double gearCritDmg(double base) => base + gearTotals.critDmg;
  double gearDodge() => math.min(0.40, gearTotals.dodge); // affix cap 40% (A3 cap 60%)
  double get gearPierce => math.min(0.60, gearTotals.pierce); // affix cap 60% (A3 cap 80%)

  /// The equipped sword's × Damage after enhancement (Greatsword +15%).
  double gearSwordMult() {
    final t = gearTotals;
    return t.sword * (t.swordType == 'great' ? 1.15 : 1.0);
  }

  /// All × Damage: sword × Pendant × Damage (F31 "Damage ×1.50 = Iron Jian ×1.38 · Pendant ×1.09").
  double get damageMult => gearSwordMult() * gearTotals.dmgMult;
  double get gearQiMult => gearTotals.qiMult * (schoolActive ? 1 + schoolBonus : 1.0);
  double get gearTemperMult => gearTotals.temperMult;
  double get gearStonesMult => gearTotals.stonesMult;
  double get gearLifeMult => gearTotals.lifeMult;
  double get gearMaxQiPct => gearTotals.maxQiPct;
  double get gearHealPct => gearTotals.healPct;
  /// Injury length after "−Injury duration %" (accessories; floor at 20%).
  double get injurySeconds => injuryLength(injuryStackSeconds * math.max(0.2, 1 - gearTotals.injuryPct) - perkInjuryCut); // Quick Recovery (sim/karma.dart), Bitter Lesson

  /// Combat power (F30/F31): 4 × √(DPS × Max HP), a summary number for the boards.
  double get combatPower {
    final dps = atk * damageMult * (1 + crit * (critDmg - 1)) * spd / playerBaseSpd;
    return 4 * math.sqrt(math.max(0, dps * hpMaxEff));
  }

  // ------------------------------------------------------------------ equip
  /// Realm requirement by tier (T1 MO, T2 FE, T3 GC) and the Pendant slot from Qi Sea 1.
  String? equipBlockReason(Item it) {
    final d = it.def;
    if (!d.isGear) return ct('why.notGear', 'Not gear');
    if (s.realm < d.reqRealm && !(d.kind == ItemKind.sword && bondedWeapon)) return ct('why.requires', 'Requires {realm}', {'realm': realmNameOf(d.reqRealm)});
    if (d.kind == ItemKind.pendant && s.realm < pendantRealm) return ct('why.pendantSlot', 'Pendant slot opens at {realm} {lv}', {'realm': realmNameOf(pendantRealm), 'lv': 1});
    return null;
  }

  bool gearWearable(Item it) => equipBlockReason(it) == null;
  bool slotOpen(ItemKind k) => k != ItemKind.pendant || s.realm >= pendantRealm;

  bool equip(int uid) {
    final it = itemByUid(uid);
    if (it == null || !it.isGear || equipBlockReason(it) != null) return false;
    s.equipped[it.def.kind.name] = uid;
    it.isNew = false;
    _gearChanged();
    s.hp = math.min(s.hp, hpMaxEff);
    emit('equip', {'uid': uid, 'slot': it.def.kind.name});
    return true;
  }

  void unequip(ItemKind k) {
    s.equipped.remove(k.name);
    _gearChanged();
    s.hp = math.min(s.hp, hpMaxEff);
  }

  bool isEquipped(int uid) => s.equipped.values.contains(uid);

  /// F32: stat-by-stat comparison against the equipped item of the same slot.
  List<StatDelta> compare(Item it) {
    final cur = equippedItem(it.def.kind);
    final a = cur == null || cur.uid == it.uid ? <String, double>{} : allStats(cur);
    final b = allStats(it);
    final keys = <String>[...b.keys, ...a.keys.where((k) => !b.containsKey(k))];
    return [for (final k in keys) StatDelta(k, statLabel(k), a[k], b[k])];
  }

  /// Change in combat stats if [it] replaced the equipped item of its slot (for verdicts and Pavilion deltas).
  Map<String, double> equipDelta(Item it) {
    final k = it.def.kind.name;
    final prev = s.equipped[k];
    final before = {'hp': hpMaxEff, 'atk': atk, 'def': def, 'spd': spd, 'dmg': damageMult, 'qi': qiRateNow, 'temper': temperNow, 'power': combatPower};
    final inBag = s.bag.contains(it);
    if (!inBag) s.bag.add(it);
    s.equipped[k] = it.uid;
    _gearChanged();
    final after = {'hp': hpMaxEff, 'atk': atk, 'def': def, 'spd': spd, 'dmg': damageMult, 'qi': qiRateNow, 'temper': temperNow, 'power': combatPower};
    if (prev == null) {
      s.equipped.remove(k);
    } else {
      s.equipped[k] = prev;
    }
    if (!inBag) s.bag.remove(it);
    _gearChanged();
    return {for (final e in after.entries) e.key: e.value - before[e.key]!};
  }

  /// The F30 Prioritise choice (saved; Auto-equip best uses it). Unknown ids are ignored.
  void setGearPriority(String priority) {
    if (gearPriorities.contains(priority)) s.gearPriority = priority;
  }

  /// Equips the best wearable piece per slot for a priority (F30 "Prioritise Qi / Body / Damage / Stones");
  /// without one, the saved choice ([GameState.gearPriority]).
  void autoEquipBest([String? priority]) {
    priority ??= s.gearPriority;
    double score() => switch (priority) {
          'qi' => qiRateNow * 1000 + combatPower * 1e-6,
          'body' => temperNow * 1000 + hpMaxEff * 1e-3,
          'stones' => gearStonesMult * 1000 * Balance.unit + combatPower * 1e-6, // every score is in game units
          _ => combatPower,
        };
    for (final k in gearSlots) {
      if (!slotOpen(k)) continue;
      final cands = s.bag.where((i) => i.def.kind == k && gearWearable(i)).toList();
      if (cands.isEmpty) continue;
      final prev = s.equipped[k.name];
      int? best = prev;
      var bestScore = double.negativeInfinity;
      if (prev != null) bestScore = score();
      for (final c in cands) {
        s.equipped[k.name] = c.uid;
        _gearChanged();
        final sc = score();
        if (sc > bestScore + poolEpsFine) {
          bestScore = sc;
          best = c.uid;
        }
      }
      if (best == null) {
        s.equipped.remove(k.name);
      } else {
        s.equipped[k.name] = best;
      }
      _gearChanged();
    }
    s.hp = math.min(s.hp, hpMaxEff);
  }

  void toggleLock(int uid) {
    final it = itemByUid(uid);
    if (it != null) it.locked = !it.locked;
  }

  void markSeen(int uid) => itemByUid(uid)?.isNew = false;

  // ------------------------------------------------------------------ enhancement (Forge, F43)
  double _tierMult(int tier) => math.pow(tierCostGrowth, math.max(1, tier) - 1).toDouble();

  EnhanceQuote enhanceQuote(int uid) {
    final it = itemByUid(uid);
    if (it == null || !it.isGear) return EnhanceQuote(0, 0, 0, 0, 0, 0, ct('why.notGear', 'Not gear'));
    final lvl = it.enh, cap = enhanceCap(s.realm), t = math.max(1, it.def.tier);
    if (lvl >= 15) return EnhanceQuote(lvl, lvl, cap, 0, 0, 0, ct('why.maxLevel', 'Max level'));
    final stones = enhanceStones[lvl] * _tierMult(t);
    final ref = enhanceRefining[lvl] * t;
    final chance = math.min(1.0, enhanceSuccess[lvl] + enhancePityStep * it.fails + honourBonus('enhance')); // Master Smith +5 points
    String? blocked;
    if (lvl >= cap) {
      blocked = cap == 0
          ? ct('why.forgeOpens', 'The Forge opens at {realm} {lv}', {'realm': realmNameOf(3), 'lv': 1})
          : ct('why.enhanceCap', 'Cap +{cap} · reach {realm}', {'cap': cap, 'realm': realmNameOf(cap == 5 ? 4 : 5)});
    }
    return EnhanceQuote(lvl, lvl + 1, cap, stones, ref, chance, blocked);
  }

  /// One strike: 'success', 'fail', 'short' (not enough stones or Refining Stones) or 'blocked'.
  /// A failure never lowers the level: the Refining Stones are used and half the stones come back.
  String enhance(int uid) {
    final q = enhanceQuote(uid);
    if (q.blocked != null) return 'blocked';
    if (s.stones < q.stones - 1e-9 || count('refining_stone') < q.refining) return 'short';
    final it = itemByUid(uid)!;
    removeItem('refining_stone', q.refining);
    it.refSpent += q.refining;
    if (s.rng.chance(q.chance)) {
      s.stones -= q.stones;
      it.enh++;
      it.fails = 0;
      _gearChanged();
      emit('enhance', {'uid': uid, 'ok': true, 'lvl': it.enh});
      return 'success';
    }
    s.stones -= q.stones * (1 - enhanceFailRefund);
    it.fails++;
    emit('enhance', {'uid': uid, 'ok': false, 'lvl': it.enh});
    return 'fail';
  }

  /// "To +10": strikes until [target], the realm cap, or out of materials. Returns the strikes made.
  int enhanceTo(int uid, int target) {
    var n = 0;
    while (n < 200) {
      final it = itemByUid(uid);
      if (it == null || it.enh >= target) break;
      final r = enhance(uid);
      if (r == 'blocked' || r == 'short') break;
      n++;
    }
    return n;
  }

  /// Enhancement Transfer: 20% of the total original stone cost at the new item's tier.
  double transferCost(int fromUid, int toUid) {
    final a = itemByUid(fromUid), b = itemByUid(toUid);
    if (a == null || b == null) return double.infinity;
    var total = 0.0;
    for (var i = 0; i < a.enh; i++) {
      total += enhanceStones[i];
    }
    return enhanceTransferShare * total * _tierMult(b.def.tier);
  }

  bool transferEnhance(int fromUid, int toUid) {
    final a = itemByUid(fromUid), b = itemByUid(toUid);
    if (a == null || b == null || a.uid == b.uid || a.def.kind != b.def.kind || a.enh <= b.enh) return false;
    final cost = transferCost(fromUid, toUid);
    if (s.stones < cost) return false;
    s.stones -= cost;
    b.enh = math.min(a.enh, math.max(enhanceCap(s.realm), b.enh));
    b.refSpent += a.refSpent;
    a.enh = 0;
    a.refSpent = 0;
    _gearChanged();
    emit('enhanceTransfer', {'from': fromUid, 'to': toUid, 'lvl': b.enh});
    return true;
  }

  // ------------------------------------------------------------------ salvage
  SalvageValue salvageValue(Item it) {
    final r = it.rarity.index, t = math.max(1, it.def.tier);
    final refund = (it.refSpent * salvageEnhanceRefund).floor();
    return SalvageValue(
      salvageStones[r] * _tierMult(t) * (1 + honourBonus('salvage')), // Recycler: +5% salvage yield (Spirit Stones)
      salvageRefining[r] + refund,
      r == 0 ? salvageMortalRefiningChance : 0,
      r == 2 ? oreByTier[t] : null,
      r == 3 ? salvageHeavenDaoChance : r == 4 ? 1 : 0,
    );
  }

  void _salvageGains(Item it) {
    final v = salvageValue(it);
    s.stones += v.stones;
    var ref = v.refining;
    if (v.refiningChance > 0 && s.rng.chance(v.refiningChance)) ref++;
    if (ref > 0) addItem('refining_stone', count: ref);
    if (v.ore != null) addItem(v.ore!);
    if (v.daoChance > 0 && s.rng.chance(v.daoChance)) addItem('dao_pattern_stone');
  }

  /// Manual salvage. Locked and equipped items (and pieces saved in a loadout) can't be salvaged.
  bool salvage(int uid) {
    final it = itemByUid(uid);
    if (it == null || !it.isGear || it.locked || isKept(uid)) return false;
    s.bag.remove(it);
    _salvageGains(it);
    s.manualSalvages++;
    _gearChanged();
    emit('salvage', {'uid': uid, 'id': it.defId});
    if (s.manualSalvages == autoSalvageUnlockCount) {
      emit('autoSalvageUnlocked');
      notice('unlock', ct('n.autoSalvage', 'Auto-salvage unlocked'),
          {'detail': ct('n.autoSalvageDetail', '{ach} · Auto-salvage unlocked', {'ach': achievements.where((a) => a.nameEn == "Hoarder's Regret").firstOrNull?.name ?? "Hoarder's Regret"})});
    }
    return true;
  }

  // ------------------------------------------------------------------ auto-salvage
  bool get autoSalvageUnlocked => s.manualSalvages >= autoSalvageUnlockCount;

  /// Auto-salvage rule (F34 strip): rarity at or below X · tier below your current one · keeps locked items,
  /// items with a whitelisted affix, and pieces better than the equipped one.
  bool autoSalvageMatches(Item it) {
    final a = s.autoSalvage;
    if (!autoSalvageUnlocked || a['on'] != true || !it.isGear || it.locked) return false;
    if (it.rarity.index > (a['maxRarity'] as num? ?? 1).toInt()) return false;
    if (a['belowTier'] == true && it.def.tier >= tierOfRealm(s.realm)) return false;
    final keep = List<String>.from(a['keepAffix'] as List? ?? const []);
    if (it.affixes.keys.any((k) => keep.contains(k.split('.').first)) || it.stats.keys.any(keep.contains)) return false;
    if (a['keepBetter'] == true && gearWearable(it)) {
      final cur = equippedItem(it.def.kind);
      if (cur == null || equipDelta(it)['power']! > 0) return false;
    }
    return true;
  }

  void setAutoSalvage({bool? on, int? maxRarity, bool? belowTier, List<String>? keepAffix, bool? keepBetter}) {
    final a = s.autoSalvage;
    if (on != null) a['on'] = on && autoSalvageUnlocked;
    if (maxRarity != null) a['maxRarity'] = maxRarity.clamp(0, 4);
    if (belowTier != null) a['belowTier'] = belowTier;
    if (keepAffix != null) a['keepAffix'] = keepAffix;
    if (keepBetter != null) a['keepBetter'] = keepBetter;
  }

  // ------------------------------------------------------------------ bag expansions (Jade)
  int? get nextBagBuyPrice => s.bagBuys < bagBuyJade.length ? bagBuyJade[s.bagBuys] : null;

  bool buyBagSlots() {
    final p = nextBagBuyPrice;
    if (p == null || s.jade < p) return false;
    s.jade -= p;
    s.bagBuys++;
    emit('bagExpanded', {'slots': bagCapacity});
    return true;
  }

  // ------------------------------------------------------------------ pills and usable items
  /// Uses a restoration, healing or injury pill by hand (or from auto-use in battle).
  /// Other pills (gate, chance, buff pills, baths) belong to their own systems and return false here.
  bool usePill(String defId) {
    if (count(defId) == 0) return false;
    final d = items[defId]!;
    if (defId == 'mending_pill') {
      if (s.injuries.isEmpty) return false;
      s.injuries.clear();
      removeItem(defId, 1);
      notice('heal', ct('n.healed', 'Injuries healed'), {'detail': ct('n.healedDetail', 'Meridians mended · all injuries cleared')});
      return true;
    }
    if (d.hpPct > 0) {
      if (s.hp >= hpMaxEff - poolEpsFine) return false;
      final heal = d.hpPct * hpMaxEff * healFactor * honourPillEffectMult; // Pill Encyclopedia
      s.hp = math.min(hpMaxEff, s.hp + heal);
      removeItem(defId, 1);
      emit('pillUsed', {'id': defId, 'hp': heal});
      return true;
    }
    if (d.qiPct > 0) {
      if (s.qi >= s.qiMax - poolEpsFine) return false;
      final q = d.qiPct * s.qiMax * honourPillEffectMult; // Pill Encyclopedia
      s.qi = math.min(s.qiMax, s.qi + q);
      removeItem(defId, 1);
      emit('pillUsed', {'id': defId, 'qi': q});
      return true;
    }
    return false;
  }

  /// Healing received: +Healing received % (Ring), −30% while Poisoned (A6).
  double get healFactor => (1 + gearHealPct) * (poison.isNotEmpty ? 0.7 : 1.0) * (1 - cr.healCut); // Demonic Aura (Demon General)

  /// Usable materials: the Bandit Treasure Map opens for 50× map stone value (map 2's T2 zone pays 5/kill).
  bool useItem(String defId) {
    if (count(defId) == 0) return false;
    if (defId == 'bandit_treasure_map') {
      removeItem(defId, 1);
      final v = 50 * tierStones[maps[1].bossTier];
      s.stones += v;
      emit('treasureMap', {'stones': v});
      notice('loot', '', {'gains': {'stones': v}, 'detail': ct('n.treasureMap', 'Treasure map · +{n} Spirit Stones', {'n': v.round()})});
      return true;
    }
    if (isMeal(defId)) return eatMeal(defId); // meals (sim/cooking.dart)
    return usePill(defId);
  }

  // ------------------------------------------------------------------ techniques (F33)
  int techLevel(String id) => s.techLevels[id] ?? 1;

  /// Learns a manual (art or method). A duplicate turns into 10 Comprehension. Returns true if new.
  bool learnTechnique(String id) {
    if (arts.containsKey(id)) {
      if (s.knownArts.contains(id)) {
        _addComprehension(id);
        return false;
      }
      s.knownArts.add(id);
      s.techLevels.putIfAbsent(id, () => 1);
      for (var i = 0; i < openArtSlots; i++) {
        if (s.artSlots[i] == null) {
          s.artSlots[i] = id;
          break;
        }
      }
      emit('artLearned', {'id': id});
      return true;
    }
    if (cultivationMethods.containsKey(id)) {
      if (s.knownMethods.contains(id)) {
        _addComprehension(id);
        return false;
      }
      s.techLevels.putIfAbsent(id, () => 1);
      return learnMethod(id);
    }
    return false;
  }

  void _addComprehension(String id) {
    // Scholar: +2% Comprehension gain. Comprehension is whole points, so the fraction (10 × 2% = 0.2) is a
    // chance of +1 point: the expected gain is exactly +2%.
    final raw = duplicateComprehension * (1 + honourBonus('comprehension'));
    var gain = raw.floor();
    if (raw - gain > 1e-9 && s.rng.chance(raw - gain)) gain++;
    s.comprehension[id] = (s.comprehension[id] ?? 0) + gain;
    emit('comprehension', {'id': id, 'gain': gain});
  }

  /// Cost of the next Comprehension level: (comprehension, stones), or null at level 10.
  (int, double)? levelUpCost(String id) {
    final l = techLevel(id);
    if (l >= 10) return null;
    return (comprehensionCost[l - 1], comprehensionStones[l - 1] * _tierMult(techniqueTier(id)));
  }

  bool levelUpTechnique(String id) {
    final c = levelUpCost(id);
    if (c == null || !(s.knownArts.contains(id) || s.knownMethods.contains(id))) return false;
    if ((s.comprehension[id] ?? 0) < c.$1 || s.stones < c.$2) return false;
    s.comprehension[id] = s.comprehension[id]! - c.$1;
    s.stones -= c.$2;
    s.techLevels[id] = techLevel(id) + 1;
    _gearChanged();
    emit('techLevel', {'id': id, 'lvl': techLevel(id)});
    return true;
  }

  /// Manual fragments held (an Elder's Manual Fragment counts as 3).
  int get fragments => count('manual_fragment') + 3 * count('elders_manual_fragment');

  /// 10 fragments -> 1 random manual of your current tier or lower. Returns the technique id.
  String? combineFragments() {
    if (fragments < fragmentsPerManual) return null;
    var need = fragmentsPerManual;
    final plain = math.min(need, count('manual_fragment'));
    removeItem('manual_fragment', plain);
    need -= plain;
    if (need > 0) removeItem('elders_manual_fragment', (need / 3).ceil());
    // the realm's tier (00-Registry: NS T4, SF T5, VB T6), so v1.0 arts come from fragments too
    final tier = math.max(tierOfRealm(s.realm), s.realm - 1);
    final pool = <String>[
      for (final a in arts.values) if (a.tier <= tier) a.id,
      for (final m in cultivationMethods.values) if (m.id != 'basic_breathing' && m.tier <= tier) m.id,
    ];
    final id = pool[s.rng.nextInt() % pool.length];
    learnTechnique(id);
    emit('manualCombined', {'id': id});
    return id;
  }

  void slotArt(int slot, String? artId) {
    if (slot < 0 || slot >= openArtSlots) return;
    if (artId != null && !s.knownArts.contains(artId)) return;
    for (var i = 0; i < s.artSlots.length; i++) {
      if (s.artSlots[i] == artId) s.artSlots[i] = null;
    }
    s.artSlots[slot] = artId;
  }

  void setArtMode(int slot, int mode) {
    if (slot < 0 || slot >= s.artModes.length) return;
    s.artModes[slot] = mode.clamp(0, 2);
  }

  /// Effective Qi cost (share of Max Qi) after "−Combat art Qi cost %".
  double artCost(ArtDef a) => a.qiCost * math.max(0.0, 1 - gearTotals.artCostPct);
  double artCooldown(ArtDef a) => a.cooldown * (techLevel(a.id) >= 5 ? artLv5Cooldown : 1.0);
  double artPower(ArtDef a) => 1 + artLevelStep * (techLevel(a.id) - 1);

  /// School bonus: the method and every equipped art share one element (+10% damage and Qi).
  bool get schoolActive {
    final e = methodElement;
    if (e == Elem.none) return false;
    var any = false;
    for (var i = 0; i < openArtSlots; i++) {
      final id = s.artSlots[i];
      if (id == null) continue;
      if (arts[id]!.element != e) return false;
      any = true;
    }
    return any;
  }
}
