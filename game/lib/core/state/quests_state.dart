// Saved state of quests, achievements, titles and mail (content/11-Quests-Achievements, boards F54,
// F55, F68). One eternal save key ('qst', SaveCodec.eternalKeys): daily and weekly quests reset by the
// clock, not by Rebirth; the Path never resets; achievements, titles and letters are kept in every life.
// Plain data with JSON round-trips; the rules live in sim/quests.dart, sim/honours.dart, sim/mail.dart.

/// One drawn daily / weekly quest: its target, progress, and the reward resolved when it was drawn.
class QuestSlot {
  final String id;
  final int target;
  double p;
  bool claimed;
  /// The completion toast was shown.
  bool told;
  /// Resolved reward: 'stones' | 'jade' | 'insight' | item id -> amount ('temper10m' -> seconds of Tempering).
  final Map<String, double> reward;
  QuestSlot(this.id, this.target, this.reward, {this.p = 0, this.claimed = false, this.told = false});

  bool get done => p >= target;
  bool get claimable => done && !claimed;

  Map<String, dynamic> toJson() => {'id': id, 't': target, 'r': reward, if (p != 0) 'p': p, if (claimed) 'c': true, if (told) 'k': true};
  factory QuestSlot.fromJson(Map<String, dynamic> j) => QuestSlot(j['id'] as String, j['t'] as int,
      (j['r'] as Map? ?? const {}).map((k, v) => MapEntry(k as String, (v as num).toDouble())),
      p: (j['p'] as num?)?.toDouble() ?? 0, claimed: j['c'] ?? false, told: j['k'] ?? false);
}

/// A letter (F68): a template id plus its own title/body when it differs, gifts, dates.
class Letter {
  final int id;
  final String tpl;
  final String? title, body;
  final Map<String, double> gifts;
  final int sentMs;
  int expiresMs;
  bool read, claimed;
  int claimedMs;
  Letter(this.id, this.tpl, this.gifts, {required this.sentMs, required this.expiresMs, this.title, this.body, this.read = false,
      this.claimed = false, this.claimedMs = 0});

  bool get hasGifts => gifts.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'i': id, 'tp': tpl, 'g': gifts, 's': sentMs, 'e': expiresMs, if (title != null) 'ti': title, if (body != null) 'b': body,
        if (read) 'rd': true, if (claimed) 'c': true, if (claimedMs != 0) 'cm': claimedMs,
      };
  factory Letter.fromJson(Map<String, dynamic> j) => Letter(j['i'] as int, j['tp'] as String,
      (j['g'] as Map? ?? const {}).map((k, v) => MapEntry(k as String, (v as num).toDouble())),
      sentMs: j['s'] as int, expiresMs: j['e'] as int, title: j['ti'] as String?, body: j['b'] as String?, read: j['rd'] ?? false,
      claimed: j['c'] ?? false, claimedMs: j['cm'] ?? 0);
}

class QuestState {
  // ---- daily / weekly (reset at 00:00 UTC; the week on Monday)
  int day = -1, week = -1;
  List<QuestSlot> daily = [];
  List<QuestSlot> weekly = [];
  int rerolls = 0, adRerolls = 0;
  bool merit3 = false, merit5 = false;
  int weekPts = 0;
  List<int> weekClaimed = []; // chest tiers (points) opened this week
  /// The draw seed of the day (rerolls draw from it), so a draw is reproducible.
  int seed = 0;
  // ---- the Path (never resets)
  List<String> pathDone = []; // step keys 'c1.3' completed
  List<String> pathClaimed = []; // step rewards claimed
  List<int> chapClaimed = []; // chapter rewards claimed
  // ---- lifetime counters for quests and achievements ('kill.map01', 'medSec', 'btFail' ...)
  Map<String, double> c = {};
  int killsSeen = -1; // GameState.kills already counted (offline extrapolated kills arrive as a delta)
  // ---- achievements and titles
  List<String> achDone = [], achClaimed = [];
  String? title; // equipped title id or name
  List<String> titlesSeen = []; // titles already announced
  // ---- mail
  List<Letter> mail = [];
  int mailSeq = 0;
  bool welcomed = false;
  // ---- login days (Faithful), ranks baseline for "▲ today"
  int loginDays = 0, lastLoginDay = -1;
  Map<String, double> rank0 = {};
  // ---- login rewards (11-Quests §6, sim/login.dart): Newcomer days claimed (0-7), Monthly days claimed in
  // the cycle (0-27), cycles finished, the day index of the last claim, the day the calendar last opened by
  // itself, and whether the last claim was a Newcomer day. All optional in the save (older saves start fresh).
  int lgN = 0, lgM = 0, lgCycle = 0, lgDay = -1, lgShown = -1;
  bool lgLastNewcomer = false;

  QuestState();

  Map<String, dynamic> toJson() => {
        'day': day, 'week': week, 'daily': [for (final q in daily) q.toJson()], 'weekly': [for (final q in weekly) q.toJson()],
        'rr': rerolls, 'arr': adRerolls, 'm3': merit3, 'm5': merit5, 'wp': weekPts, 'wc': weekClaimed, 'seed': seed,
        'pd': pathDone, 'pc': pathClaimed, 'cc': chapClaimed, 'c': c, 'ks': killsSeen,
        'ad': achDone, 'ac': achClaimed, if (title != null) 'ti': title, 'ts': titlesSeen,
        'mail': [for (final m in mail) m.toJson()], 'ms': mailSeq, 'wel': welcomed,
        'ld': loginDays, 'll': lastLoginDay, 'r0': rank0,
        if (lgN != 0) 'lgn': lgN, if (lgM != 0) 'lgm': lgM, if (lgCycle != 0) 'lgc': lgCycle,
        if (lgDay != -1) 'lgd': lgDay, if (lgShown != -1) 'lgs': lgShown, if (lgLastNewcomer) 'lgl': true,
      };

  static List<String> _ls(Object? v) => List<String>.from(v as List? ?? const []);
  static Map<String, double> _dm(Object? m) => (m as Map? ?? const {}).map((k, v) => MapEntry(k as String, (v as num).toDouble()));

  factory QuestState.fromJson(Map<String, dynamic> j) => QuestState()
    ..day = j['day'] ?? -1
    ..week = j['week'] ?? -1
    ..daily = [for (final e in (j['daily'] as List? ?? const [])) QuestSlot.fromJson(Map<String, dynamic>.from(e as Map))]
    ..weekly = [for (final e in (j['weekly'] as List? ?? const [])) QuestSlot.fromJson(Map<String, dynamic>.from(e as Map))]
    ..rerolls = j['rr'] ?? 0
    ..adRerolls = j['arr'] ?? 0
    ..merit3 = j['m3'] ?? false
    ..merit5 = j['m5'] ?? false
    ..weekPts = j['wp'] ?? 0
    ..weekClaimed = List<int>.from(j['wc'] as List? ?? const [])
    ..seed = j['seed'] ?? 0
    ..pathDone = _ls(j['pd'])
    ..pathClaimed = _ls(j['pc'])
    ..chapClaimed = List<int>.from(j['cc'] as List? ?? const [])
    ..c = _dm(j['c'])
    ..killsSeen = j['ks'] ?? -1
    ..achDone = _ls(j['ad'])
    ..achClaimed = _ls(j['ac'])
    ..title = j['ti'] as String?
    ..titlesSeen = _ls(j['ts'])
    ..mail = [for (final e in (j['mail'] as List? ?? const [])) Letter.fromJson(Map<String, dynamic>.from(e as Map))]
    ..mailSeq = j['ms'] ?? 0
    ..welcomed = j['wel'] ?? false
    ..loginDays = j['ld'] ?? 0
    ..lastLoginDay = j['ll'] ?? -1
    ..rank0 = _dm(j['r0'])
    ..lgN = j['lgn'] ?? 0
    ..lgM = j['lgm'] ?? 0
    ..lgCycle = j['lgc'] ?? 0
    ..lgDay = j['lgd'] ?? -1
    ..lgShown = j['lgs'] ?? -1
    ..lgLastNewcomer = j['lgl'] ?? false;
}
