// Spirit Fields + Farming (content/10-Spirit-Fields; board F44): plots, planting, real-time growth
// (online, offline and beyond the offline cap: fields ignore it), harvest into the herbs Alchemy uses,
// seed return, cross-pollination, tending, fertilizer, soil, speed-ups and the Farming perks.
// Growth is event-ordered (each ripening is handled at its own moment), so one long step gives
// exactly what many short steps give (offline parity). Rolls use GameState.frng. No worker slot.
part of '../sim.dart';

/// The F44 cross-pollination line: harvesting [plot] next to [beside] can give a [target] seed.
class CrossHint {
  final int plot;
  final String beside, target;
  final double chance;
  final SoilDef soil;
  final SoilDef? nextSoil;
  const CrossHint(this.plot, this.beside, this.target, this.chance, this.soil, this.nextSoil);
}

extension SimFields on Sim {
  /// Spirit Fields + Farming open at GC 1 (00-Registry §1), by the deepest realm ever reached.
  bool get fieldsUnlocked => s.bestLadder >= ladderPos(4, 1);

  FieldsState get fields => s.fields;
  int get farmingLevel => skillLevel('farming');

  /// First visit after the unlock: plots 1-2 and the starter seeds (Spirit Grass ×5, Spirit Rice ×5).
  void _fieldsStart() {
    if (fields.started || !fieldsUnlocked) return;
    fields.started = true;
    fields.plots[0].owned = true;
    fields.plots[1].owned = true;
    for (final h in herbs) {
      if (h.starter) addItem(h.seed, count: starterSeeds);
    }
  }

  void ensureFields() => _fieldsStart();

  // ------------------------------------------------------------------ plots
  /// locked | empty | growing | ready
  String plotState(int i) {
    final p = fields.plots[i];
    if (!p.owned) return 'locked';
    return p.empty ? 'empty' : p.ready ? 'ready' : 'growing';
  }

  int get fieldsReadyCount => fieldsUnlocked ? fields.plots.where((p) => p.owned && p.ready).length : 0;

  /// Why plot [i] can't be bought, or null (the price only shows after a tap: no affordability hint).
  String? buyPlotBlock(int i) {
    final d = fieldPlots[i];
    if (fields.plots[i].owned) return ct('why.owned', 'Owned');
    if (farmingLevel < d.level) return ct('why.needsFarming', 'Needs Farming {lv}', {'lv': d.level});
    if (s.stones < d.price) return ct('why.noStones', 'Not enough Spirit Stones');
    return null;
  }

  bool buyPlot(int i) {
    if (!fieldsUnlocked || buyPlotBlock(i) != null) return false;
    s.stones -= fieldPlots[i].price;
    fields.plots[i].owned = true;
    emit('plotBought', {'plot': i});
    return true;
  }

  /// Grow time of [h] in plot [i] this cycle (soil, Farming 75 perk, Pill Residue, Jade Rabbit's +Farming speed,
  /// Farmer I-IV's +2-5% growth speed).
  double fieldGrowSeconds(HerbDef h, int i, {bool residue = false}) {
    final soil = soils[fields.plots[i].soil];
    var t = h.seconds * soil.grow * (farmingLevel >= farmFastLevel ? 1 - farmFastCut : 1) * (residue ? 1 - fertResidueGrow : 1);
    return t / (petMult('farming') * (1 + honourBonus('growSpeed')));
  }

  String? plantBlock(int i, String herb) {
    final h = herbDef(herb);
    final p = fields.plots[i];
    if (h == null) return ct('why.unknownSeed', 'Unknown seed');
    if (!p.owned) return ct('why.locked', 'Locked');
    if (!p.empty) return ct('why.occupied', 'Occupied');
    if (farmingLevel < h.level) return ct('why.needsFarming', 'Needs Farming {lv}', {'lv': h.level});
    if (count(h.seed) <= 0) return ct('why.noSeeds', 'No {seed} left', {'seed': items[h.seed]!.name});
    return null;
  }

  bool plant(int i, String herb, {bool silent = false}) {
    if (!fieldsUnlocked || plantBlock(i, herb) != null) return false;
    final h = herbDef(herb)!;
    final p = fields.plots[i];
    removeItem(h.seed, 1);
    p
      ..herb = h.id
      ..total = fieldGrowSeconds(h, i)
      ..left = p.total
      ..tended = false
      ..core = false
      ..residue = false;
    fields.ripeNoticed = false;
    _gainSkillXp('farming', h.plantXp);
    if (!silent) emit('planted', {'plot': i, 'herb': h.id});
    return true;
  }

  /// Plants every empty plot with [herb] while seeds last. Returns how many were planted.
  int plantAll(String herb) {
    var n = 0;
    for (var i = 0; i < 9; i++) {
      if (plant(i, herb, silent: true)) n++;
    }
    if (n > 0) emit('planted', {'n': n, 'herb': herb});
    return n;
  }

  /// Tend (water): −10% of the remaining grow time, once per cycle, online only.
  bool tend(int i) {
    final p = fields.plots[i];
    if (!p.growing || p.tended) return false;
    p.left *= 1 - tendCut;
    p.tended = true;
    return true;
  }

  int tendAll() {
    var n = 0;
    for (var i = 0; i < 9; i++) {
      if (tend(i)) n++;
    }
    if (n > 0) emit('tended', {'n': n});
    return n;
  }

  /// Bury Pill Residue: +15% yield and −10% grow time for this cycle (1 per plot).
  bool fertilizeResidue(int i) {
    final p = fields.plots[i];
    if (p.empty || p.ready || p.residue || count('pill_residue') <= 0) return false;
    removeItem('pill_residue', 1);
    p.residue = true;
    final cut = p.total * fertResidueGrow;
    p.total -= cut;
    p.left = math.max(0, p.left - cut);
    return true;
  }

  int fertilizeAll() {
    var n = 0;
    for (var i = 0; i < 9; i++) {
      if (fertilizeResidue(i)) n++;
    }
    if (n > 0) emit('fertilized', {'n': n});
    return n;
  }

  /// The lowest-tier Beast Core owned whose tier is at least [herbTier] (Beast Core fertilizer), or null.
  String? fertCoreFor(int herbTier) {
    for (var t = herbTier; t <= 9; t++) {
      if (count('beast_core_t$t') > 0) return 'beast_core_t$t';
    }
    return null;
  }

  /// Bury a Beast Core of tier ≥ the herb's: +25% yield this cycle (1 per plot; stacks with Residue).
  bool fertilizeCore(int i) {
    final p = fields.plots[i];
    if (p.empty || p.ready || p.core) return false;
    final c = fertCoreFor(herbDef(p.herb!)!.tier);
    if (c == null) return false;
    removeItem(c, 1);
    p.core = true;
    return true;
  }

  /// The next soil of plot [i] and why it can't be laid yet (null when it can).
  SoilDef? nextSoil(int i) => fields.plots[i].soil + 1 < soils.length ? soils[fields.plots[i].soil + 1] : null;

  String? soilBlock(int i) {
    final n = nextSoil(i);
    if (n == null) return ct('why.bestSoil', 'Best soil');
    if (!fields.plots[i].owned) return ct('why.locked', 'Locked');
    if (farmingLevel < n.level) return ct('why.needsFarming', 'Needs Farming {lv}', {'lv': n.level});
    if (s.stones < n.stones) return ct('why.noStones', 'Not enough Spirit Stones');
    for (final e in n.items.entries) {
      if (count(e.key) < e.value) return ct('why.needsItem', 'Needs {item} ×{n}', {'item': petMaterialName(e.key), 'n': e.value});
    }
    return null;
  }

  bool upgradeSoil(int i) {
    if (soilBlock(i) != null) return false;
    final n = nextSoil(i)!;
    s.stones -= n.stones;
    n.items.forEach((k, v) => removeItem(k, v));
    fields.plots[i].soil++;
    emit('soilUpgraded', {'plot': i, 'soil': n.id});
    return true;
  }

  /// Speed-up: −30 min on one plot (rewarded ad on the shared daily cap, or 10 Jade).
  bool speedUpPlot(int i, {bool ad = false}) {
    final p = fields.plots[i];
    if (!p.growing) return false;
    if (!_paySpeedup(ad, 'field_speedup')) return false;
    p.left = math.max(0, p.left - fieldSpeedupSeconds);
    return true;
  }

  // ------------------------------------------------------------------ harvest
  /// Harvests a ripe plot: the yield (soil, fertilizer, Farming 25 perk), a seed back (+20% a 2nd),
  /// cross-pollination seeds from different neighbours, Farming XP. Crops never wither.
  Map<String, int>? harvest(int i, {bool auto = false}) {
    final p = fields.plots[i];
    if (!p.ready) return null;
    final h = herbDef(p.herb!)!;
    final soil = soils[p.soil];
    final rng = s.frng;
    var base = h.minYield + (rng.nextInt() % (h.maxYield - h.minYield + 1));
    if (h.extraChance > 0 && rng.chance(h.extraChance)) base++;
    final y = base * soil.yield * (1 + (p.core ? fertCoreYield : 0) + (p.residue ? fertResidueYield : 0));
    var n = y.floor() + (rng.chance(y - y.floor()) ? 1 : 0);
    if (farmingLevel >= farmExtraLevel && rng.chance(farmExtraChance)) n++;
    final got = <String, int>{h.id: n};
    final seeds = 1 + (rng.chance(seedReturnExtra) ? 1 : 0);
    got[h.seed] = seeds;
    // cross-pollination: each adjacent plot growing a different herb, at this plot's soil chance
    final mult = farmingLevel >= farmMasterLevel ? 2 : 1;
    for (final j in _neighbours(i)) {
      final q = fields.plots[j];
      if (q.empty || q.herb == h.id) continue;
      final target = _crossTarget(h.id, q.herb!);
      if (target != null && rng.chance(soil.cross * mult)) got[target.seed] = (got[target.seed] ?? 0) + 1;
    }
    got.forEach((k, v) => addItem(k, count: v));
    _logOut('farming', h.id, n.toDouble());
    _gainSkillXp('farming', h.harvestXp);
    p
      ..herb = null
      ..left = 0
      ..total = 0
      ..tended = false
      ..core = false
      ..residue = false;
    emit('harvested', {'plot': i, 'herb': h.id, 'items': got, 'auto': auto});
    return got;
  }

  /// Harvests every ripe plot; returns the total gained.
  Map<String, int> harvestAll() {
    final all = <String, int>{};
    for (var i = 0; i < 9; i++) {
      harvest(i)?.forEach((k, v) => all[k] = (all[k] ?? 0) + v);
    }
    return all;
  }

  List<int> _neighbours(int i) {
    final r = i ~/ fieldGridSize, c = i % fieldGridSize;
    return [
      if (r > 0) i - fieldGridSize, if (r < fieldGridSize - 1) i + fieldGridSize,
      if (c > 0) i - 1, if (c < fieldGridSize - 1) i + 1,
    ];
  }

  /// The next-higher herb after the higher of the two (Spirit Grass beside Fire Lotus -> Purple Cloud Grass).
  HerbDef? _crossTarget(String a, String b) {
    final ia = herbs.indexWhere((h) => h.id == a), ib = herbs.indexWhere((h) => h.id == b);
    final k = math.max(ia, ib) + 1;
    return k < herbs.length ? herbs[k] : null;
  }

  /// The F44 hint: the first ripe (else growing) plot with a neighbour growing a different herb.
  CrossHint? get crossHint {
    for (final want in const ['ready', 'growing']) {
      for (var i = 0; i < 9; i++) {
        if (plotState(i) != want) continue;
        for (final j in _neighbours(i)) {
          final q = fields.plots[j];
          if (q.empty || q.herb == fields.plots[i].herb) continue;
          final t = _crossTarget(fields.plots[i].herb!, q.herb!);
          if (t == null) continue;
          final soil = soils[fields.plots[i].soil];
          return CrossHint(i, q.herb!, t.id, soil.cross * (farmingLevel >= farmMasterLevel ? 2 : 1), soil, nextSoil(i));
        }
      }
    }
    return null;
  }

  // ------------------------------------------------------------------ real time
  /// Every step (online and offline) and the time beyond the offline cap: crops grow; with the
  /// Farming 50 perk ripe plots are harvested and replanted with the same seed while seeds last.
  void _fieldsTick(double dt) {
    if (!fieldsUnlocked) return;
    if (!fields.started) _fieldsStart();
    var left = dt;
    final auto = farmingLevel >= farmAutoLevel;
    var guard = 0;
    while (left > 0 && guard++ < 100000) {
      var next = double.infinity;
      var who = -1;
      for (var i = 0; i < 9; i++) {
        final p = fields.plots[i];
        if (p.owned && p.growing && p.left < next) {
          next = p.left;
          who = i;
        }
      }
      if (who < 0) break;
      final step = math.min(left, next);
      for (final p in fields.plots) {
        // snap float dust to 0, so the 100 ms replay ripens plots at the same moments as one long step
        if (p.owned && p.growing) p.left = p.left - step <= 1e-6 ? 0 : p.left - step;
      }
      left -= step;
      if (next > step + 1e-6) break;
      // a plot ripened at this moment (several may ripen together: handle them in plot order)
      for (var i = 0; i < 9; i++) {
        final p = fields.plots[i];
        if (!(p.owned && p.herb != null && p.left <= 0)) continue;
        if (auto) {
          final h = p.herb!;
          harvest(i, auto: true);
          plant(i, h, silent: true);
        }
      }
    }
    _ripeNotice();
  }

  void _ripeNotice() {
    final planted = fields.plots.where((p) => p.owned && p.herb != null).toList();
    if (planted.isEmpty || fields.ripeNoticed) return;
    if (planted.every((p) => p.ready)) {
      fields.ripeNoticed = true;
      notice('fieldsReady', ct('n.fieldsRipe', 'Fields are ripe'));
    }
  }

  /// Real-time systems beyond the offline cap: Spirit Fields and the Incubator.
  void _realTimeTick(double dt) {
    _fieldsTick(dt);
    _incubatorTick(dt);
  }
}
