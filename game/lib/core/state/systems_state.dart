// Saved state of the S3 systems: worker slots and their job queues (content/08-Life-Skills,
// 07-Alchemy, boards F40-F45) and the Routine (02-Systems §0b, board F60). Plain data with JSON
// round-trips; the rules live in sim/workers.dart, sim/routines.dart. Pure Dart.

/// One life-skill job on a worker slot: a Mining node, a tree or a fishing spot, an Alchemy, Forge or
/// Cooking recipe.
class Job {
  /// mining | woodcutting | fishing | alchemy | forging | cooking
  final String skill;
  /// Node id (content/mining.dart, content/life_skills.dart) or recipe id (content/recipes.dart, cookRecipes).
  final String id;
  /// Stop after this many actions/crafts; null = forever (gathering) or until the ingredients run out.
  int? target;
  /// Actions/crafts finished so far.
  int done;
  /// Gathering focus (Mining, Woodcutting, Fishing): rare yield (×2 rare drop chance, −40% main yield).
  bool rare;
  /// Alchemy batch size (1 up to the furnace maximum).
  int batch;
  Job(this.skill, this.id, {this.target, this.done = 0, this.rare = false, this.batch = 1});

  bool get finished => target != null && done >= target!;

  Map<String, dynamic> toJson() => {
        'k': skill, 'id': id, if (target != null) 't': target, if (done != 0) 'd': done, if (rare) 'r': true, if (batch != 1) 'b': batch,
      };
  factory Job.fromJson(Map<String, dynamic> j) =>
      Job(j['k'] as String, j['id'] as String, target: j['t'] as int?, done: j['d'] ?? 0, rare: j['r'] ?? false, batch: j['b'] ?? 1);
}

/// A worker slot: a queue of up to 3 jobs (the first one runs) and the progress of its current action.
class WorkerSlot {
  final List<Job> queue;
  /// Seconds of work done on the current action or craft.
  double p;
  /// The current craft's ingredients are already taken (processing jobs).
  bool started;
  /// Whether the current craft burns fuel (decided when it starts).
  int fuelTier;
  /// Fractional ore carried between actions (rare focus yields 0.6 ore per action).
  double carry;
  WorkerSlot({List<Job>? queue, this.p = 0, this.started = false, this.fuelTier = 0, this.carry = 0}) : queue = queue ?? [];

  Job? get job => queue.isEmpty ? null : queue.first;
  bool get idle => queue.isEmpty;

  Map<String, dynamic> toJson() => {
        'q': [for (final j in queue) j.toJson()], if (p != 0) 'p': p, if (started) 's': true, if (fuelTier != 0) 'f': fuelTier,
        if (carry != 0) 'c': carry,
      };
  factory WorkerSlot.fromJson(Map<String, dynamic> j) => WorkerSlot(
        queue: [for (final e in (j['q'] as List? ?? const [])) Job.fromJson(Map<String, dynamic>.from(e as Map))],
        p: (j['p'] as num?)?.toDouble() ?? 0,
        started: j['s'] ?? false,
        fuelTier: j['f'] ?? 0,
        carry: (j['c'] as num?)?.toDouble() ?? 0,
      );
}

/// One Routine step (F60): an activity, where to do it, and until when.
class RoutineStep {
  /// Activity index (Activity.battle / meditate / train).
  int act;
  /// Battle: "mapIdx:zone" (zone 0-2); Meditate/Train: a ground id. Null = where you are / your best ground.
  String? where;
  /// hpBelow (v = HP share) | hpFull | qiFull | minutes (v = minutes).
  String until;
  double v;
  RoutineStep(this.act, this.until, {this.where, this.v = 0});

  RoutineStep copy() => RoutineStep(act, until, where: where, v: v);
  Map<String, dynamic> toJson() => {'a': act, 'u': until, if (where != null) 'w': where, if (v != 0) 'v': v};
  factory RoutineStep.fromJson(Map<String, dynamic> j) =>
      RoutineStep(j['a'] as int, j['u'] as String, where: j['w'] as String?, v: (j['v'] as num?)?.toDouble() ?? 0);
}

/// The saved Routine (kept through Rebirth, 12-Rebirth "Routines, retreat points").
class RoutineDef {
  String name;
  final List<RoutineStep> steps;
  /// Repeat from step 1 after the last step ("Loop · on").
  bool loop;
  RoutineDef(this.name, this.steps, {this.loop = true});

  RoutineDef copy() => RoutineDef(name, [for (final s in steps) s.copy()], loop: loop);
  Map<String, dynamic> toJson() => {'n': name, 's': [for (final s in steps) s.toJson()], if (!loop) 'l': false};
  factory RoutineDef.fromJson(Map<String, dynamic> j) => RoutineDef(j['n'] as String? ?? 'Routine',
      [for (final e in (j['s'] as List? ?? const [])) RoutineStep.fromJson(Map<String, dynamic>.from(e as Map))],
      loop: j['l'] ?? true);
}
