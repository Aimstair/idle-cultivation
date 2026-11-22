// Saved state of the Loadouts (content/05-Equipment "Loadouts", 02-Systems "Loadouts (v1.0)"; board F30):
// 3 one-tap gear sets. Each saves the Sword, the 3 armour pieces, the 3 accessories and the pill pouch
// (the Healing Pill auto-use threshold, F11), plus its Prioritise choice for Auto-equip best. An item
// can sit in several loadouts; swapping never moves enhancement levels. Save key 'lo' (eternal: gear and
// the equipped map are kept through Rebirth). Pure Dart; JSON round-trip with defaults, so older saves
// load. The rules live in sim/loadouts.dart.

/// One gear set. [saved] is false until the set has been used once (switched to or overwritten):
/// an unsaved set has no gear of its own yet.
class Loadout {
  /// The player's name for it (null = the default name: Meditate · Battle · Tribulation).
  String? name;
  /// Gear slot name -> item uid (as GameState.equipped).
  Map<String, int> gear;
  /// The Prioritise choice (qi | body | damage | stones) Auto-equip best uses while this set is worn.
  String prio;
  /// The pill pouch: Healing Pill auto-use below this HP share (GameState.healPillPct).
  double healPill;
  bool saved;
  Loadout({this.name, Map<String, int>? gear, required this.prio, this.healPill = .40, this.saved = false}) : gear = gear ?? {};

  Map<String, dynamic> toJson() => {if (name != null) 'n': name, 'g': gear, 'p': prio, 'h': healPill, if (saved) 's': true};
  factory Loadout.fromJson(Map<String, dynamic> j, String defPrio) => Loadout(
      name: j['n'] as String?,
      gear: (j['g'] as Map? ?? const {}).map((k, v) => MapEntry(k as String, (v as num).toInt())),
      prio: j['p'] as String? ?? defPrio,
      healPill: (j['h'] as num?)?.toDouble() ?? .40,
      saved: j['s'] == true);
}

class LoadoutsState {
  /// The Prioritise choice each set starts with (F30 example sets: Meditate = Qi, Battle = Damage,
  /// Tribulation = Body: Max HP and Tempering).
  static const defaultPrios = ['qi', 'damage', 'body'];

  /// The worn set (0 Meditate, 1 Battle, 2 Tribulation): the live gear is this set's gear.
  int active;
  final List<Loadout> sets;
  /// Prepared Mind (Karma perk): activity name (meditate | train | battle) -> the set it wears.
  final Map<String, int> byActivity;
  LoadoutsState({this.active = 0, List<Loadout>? sets, Map<String, int>? byActivity})
      : sets = sets ?? [for (final p in defaultPrios) Loadout(prio: p)],
        byActivity = byActivity ?? {'meditate': 0, 'battle': 1, 'train': 2};

  Map<String, dynamic> toJson() => {'a': active, 'l': [for (final x in sets) x.toJson()], 'b': byActivity};
  factory LoadoutsState.fromJson(Map<String, dynamic> j) {
    final raw = j['l'] as List? ?? const [];
    return LoadoutsState(
      active: ((j['a'] as num?)?.toInt() ?? 0).clamp(0, defaultPrios.length - 1),
      sets: [
        for (var i = 0; i < defaultPrios.length; i++)
          i < raw.length && raw[i] is Map
              ? Loadout.fromJson(Map<String, dynamic>.from(raw[i] as Map), defaultPrios[i])
              : Loadout(prio: defaultPrios[i]),
      ],
      byActivity: {
        'meditate': 0, 'battle': 1, 'train': 2,
        ...(j['b'] as Map? ?? const {}).map((k, v) => MapEntry(k as String, ((v as num).toInt()).clamp(0, defaultPrios.length - 1))),
      },
    );
  }
}
