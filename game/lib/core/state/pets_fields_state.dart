// Saved state of Pets (content/09-Pets) and Spirit Fields (content/10-Spirit-Fields). Plain data with
// JSON round-trips; the rules live in sim/pets.dart and sim/fields.dart. Both are eternal (12-Rebirth
// "Your soul keeps: techniques, pets, fields"). Pure Dart.

/// One owned pet.
class PetState {
  final String id; // p01..p20
  int stage; // 1..3
  int level; // 1..90
  double xp; // into the current level
  int bond; // 0..5
  PetState(this.id, {this.stage = 1, this.level = 1, this.xp = 0, this.bond = 0});

  Map<String, dynamic> toJson() => {'id': id, if (stage != 1) 's': stage, 'l': level, if (xp != 0) 'x': xp, if (bond != 0) 'b': bond};
  factory PetState.fromJson(Map<String, dynamic> j) => PetState(j['id'] as String,
      stage: j['s'] ?? 1, level: j['l'] ?? 1, xp: (j['x'] as num?)?.toDouble() ?? 0, bond: j['b'] ?? 0);
}

/// An egg in the Incubator: its tier and the real-time seconds left.
class IncubatingEgg {
  final int tier;
  double left;
  IncubatingEgg(this.tier, this.left);
  Map<String, dynamic> toJson() => {'t': tier, 'l': left};
  factory IncubatingEgg.fromJson(Map<String, dynamic> j) => IncubatingEgg(j['t'] as int, (j['l'] as num).toDouble());
}

/// The pets part of the save.
class PetsState {
  final List<PetState> owned;
  /// Active pet id (fights beside you, and gives its passive).
  String? active;
  /// Passive slots 1-3 (pet ids).
  final List<String?> passive;
  final List<IncubatingEgg> incubator;
  /// Capture pity per pet id: boss kills since the last capture (kept through Rebirth).
  final Map<String, int> pity;
  PetsState({List<PetState>? owned, this.active, List<String?>? passive, List<IncubatingEgg>? incubator, Map<String, int>? pity})
      : owned = owned ?? [],
        passive = passive ?? [null, null, null],
        incubator = incubator ?? [],
        pity = pity ?? {};

  PetState? pet(String id) {
    for (final p in owned) {
      if (p.id == id) return p;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'o': [for (final p in owned) p.toJson()], if (active != null) 'a': active, 'p': passive,
        if (incubator.isNotEmpty) 'i': [for (final e in incubator) e.toJson()], if (pity.isNotEmpty) 'y': pity,
      };
  factory PetsState.fromJson(Map<String, dynamic> j) {
    final pas = List<String?>.from(j['p'] as List? ?? const [null, null, null]);
    while (pas.length < 3) {
      pas.add(null);
    }
    return PetsState(
      owned: [for (final e in (j['o'] as List? ?? const [])) PetState.fromJson(Map<String, dynamic>.from(e as Map))],
      active: j['a'] as String?,
      passive: pas,
      incubator: [for (final e in (j['i'] as List? ?? const [])) IncubatingEgg.fromJson(Map<String, dynamic>.from(e as Map))],
      pity: Map<String, int>.from(j['y'] as Map? ?? const {}),
    );
  }
}

/// One Spirit Field plot.
class FieldPlot {
  bool owned;
  /// Soil index (0 Common, 1 Fertile, 2 Spirit, 3 Immortal).
  int soil;
  /// The herb growing (herb item id), or null when empty.
  String? herb;
  /// Seconds left until ripe (0 = ready to harvest) and the cycle's full grow time.
  double left, total;
  bool tended;
  /// Fertilizer buried this cycle: a Beast Core (+25% yield) and/or Pill Residue (+15% yield).
  bool core, residue;
  FieldPlot({this.owned = false, this.soil = 0, this.herb, this.left = 0, this.total = 0, this.tended = false, this.core = false,
      this.residue = false});

  bool get empty => herb == null;
  bool get ready => herb != null && left <= 0;
  bool get growing => herb != null && left > 0;

  Map<String, dynamic> toJson() => {
        if (owned) 'o': true, if (soil != 0) 's': soil, if (herb != null) 'h': herb, if (left != 0) 'l': left, if (total != 0) 't': total,
        if (tended) 'td': true, if (core) 'c': true, if (residue) 'r': true,
      };
  factory FieldPlot.fromJson(Map<String, dynamic> j) => FieldPlot(owned: j['o'] ?? false, soil: j['s'] ?? 0, herb: j['h'] as String?,
      left: (j['l'] as num?)?.toDouble() ?? 0, total: (j['t'] as num?)?.toDouble() ?? 0, tended: j['td'] ?? false, core: j['c'] ?? false,
      residue: j['r'] ?? false);
}

/// The fields part of the save: nine plots (3×3), the starter-seed grant flag and the "ripe" notice flag.
class FieldsState {
  final List<FieldPlot> plots;
  bool started;
  bool ripeNoticed;
  FieldsState({List<FieldPlot>? plots, this.started = false, this.ripeNoticed = false})
      : plots = plots ?? [for (var i = 0; i < 9; i++) FieldPlot()];

  Map<String, dynamic> toJson() => {'p': [for (final p in plots) p.toJson()], if (started) 'st': true, if (ripeNoticed) 'rn': true};
  factory FieldsState.fromJson(Map<String, dynamic> j) {
    final ps = [for (final e in (j['p'] as List? ?? const [])) FieldPlot.fromJson(Map<String, dynamic>.from(e as Map))];
    while (ps.length < 9) {
      ps.add(FieldPlot());
    }
    return FieldsState(plots: ps, started: j['st'] ?? false, ripeNoticed: j['rn'] ?? false);
  }
}
