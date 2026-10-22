// Saved state of the M2 cosmetics slice: what the player owns and wears (05-Monetization "Cosmetics
// at launch", board F35) and their progress in the running event (13-Sect-Events §2, boards F58/F59:
// Lanterns, wheel tokens, the milestone track). Both are eternal (kept through Rebirth: Jade cosmetics
// are "yours for every life", and an event runs on the calendar, not on a life). Plain data with JSON
// round-trips; the rules live in sim/cosmetics.dart. Pure Dart.

class CosmeticsState {
  /// Cosmetic ids bought, earned or won (free ones and the creation dye are implied, not listed).
  final Set<String> owned;
  /// Worn: dye (null = the creation dye), robe set (null = the realm robe), aura, sword trail, frame.
  String? dye, robeSet;
  String aura, trail, frame;
  /// Tribulation wins over all lives, first-try wins, and the tribulations lost at least once (for
  /// Thunder Violet, Ink-Wash Hermit and Thunder Crown).
  int tribWins, tribFirstTry;
  final Set<String> tribLost;

  CosmeticsState({Set<String>? owned, this.dye, this.robeSet, this.aura = 'realm', this.trail = 'default', this.frame = 'ink_scroll',
      this.tribWins = 0, this.tribFirstTry = 0, Set<String>? tribLost})
      : owned = owned ?? {},
        tribLost = tribLost ?? {};

  Map<String, dynamic> toJson() => {
        'o': owned.toList()..sort(),
        if (dye != null) 'd': dye,
        if (robeSet != null) 'r': robeSet,
        'a': aura, 't': trail, 'f': frame,
        if (tribWins != 0) 'tw': tribWins,
        if (tribFirstTry != 0) 'tf': tribFirstTry,
        if (tribLost.isNotEmpty) 'tl': tribLost.toList()..sort(),
      };

  factory CosmeticsState.fromJson(Map<String, dynamic> j) => CosmeticsState(
        owned: {for (final e in (j['o'] as List? ?? const [])) e as String},
        dye: j['d'] as String?,
        robeSet: j['r'] as String?,
        aura: j['a'] as String? ?? 'realm',
        trail: j['t'] as String? ?? 'default',
        frame: j['f'] as String? ?? 'ink_scroll',
        tribWins: j['tw'] as int? ?? 0,
        tribFirstTry: j['tf'] as int? ?? 0,
        tribLost: {for (final e in (j['tl'] as List? ?? const [])) e as String},
      );
}

class EventState {
  /// The event this progress belongs to (a new event starts a fresh state).
  String id;
  /// First day of the event for this player (UTC day index), fixed the first time it is seen.
  int startDay;
  int lanterns, tokens;
  /// Fortune Wheel spins so far (free and Jade): the milestone track.
  int spins;
  /// Milestones already granted (10, 25, 50, 100).
  final List<int> claimed;
  /// The chase item picked for spin 50 ('dawn_sect' or 'firework').
  String chase;
  /// Day index of the last login token; the end-of-event conversion has run.
  int loginDay;
  bool converted;
  /// Lanterns earned in total (lifetime stat for the event).
  int earned;
  /// Wheel RNG state (xorshift32, saved so spins replay exactly).
  int rng;

  EventState({this.id = '', this.startDay = -1, this.lanterns = 0, this.tokens = 0, this.spins = 0, List<int>? claimed,
      this.chase = 'dawn_sect', this.loginDay = -1, this.converted = false, this.earned = 0, this.rng = 0x5EED2026})
      : claimed = claimed ?? [];

  Map<String, dynamic> toJson() => {
        'id': id, 'sd': startDay, 'l': lanterns, 'tk': tokens, 'sp': spins, 'c': claimed, 'ch': chase, 'ld': loginDay,
        if (converted) 'cv': true, 'e': earned, 'rng': rng,
      };

  factory EventState.fromJson(Map<String, dynamic> j) => EventState(
        id: j['id'] as String? ?? '',
        startDay: j['sd'] as int? ?? -1,
        lanterns: j['l'] as int? ?? 0,
        tokens: j['tk'] as int? ?? 0,
        spins: j['sp'] as int? ?? 0,
        claimed: [for (final e in (j['c'] as List? ?? const [])) e as int],
        chase: j['ch'] as String? ?? 'dawn_sect',
        loginDay: j['ld'] as int? ?? -1,
        converted: j['cv'] as bool? ?? false,
        earned: j['e'] as int? ?? 0,
        rng: j['rng'] as int? ?? 0x5EED2026,
      );
}
