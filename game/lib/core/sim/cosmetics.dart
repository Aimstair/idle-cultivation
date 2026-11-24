// Cosmetics, the running event (Lanterns, missions, event shop, top-ups, end-of-event conversion), the
// Fortune Wheel, the timed Jade boosts and the other Jade conveniences of v1.0 (05-Monetization
// "Cosmetics at launch", "Fortune Wheel", "Jade prices", "Guardrails"; content/13-Sect-Events §2;
// boards F35, F57, F58, F59). Every Jade purchase goes through the ledger (sim/economy.dart).
// Never power: cosmetics carry no stat, the wheel never gives gear, Qi, realms or Karma.
part of '../sim.dart';

class WheelPrize {
  /// Segment index on the wheel (0-7, clockwise from the top), or -1 for a milestone grant.
  final int segment;
  final String kind; // chase | lanterns | stones | materials | jade
  final String? cosmetic;
  final int amount;
  final double stones;
  final String? item;
  /// A chase item already owned: landed as 1,000 Lanterns.
  final bool duplicate;
  const WheelPrize(this.segment, this.kind, {this.cosmetic, this.amount = 0, this.stones = 0, this.item, this.duplicate = false});
}

class SpinResult {
  final bool ok;
  /// 'inactive' | 'no_tokens' | 'region' | 'capped' | 'short'
  final String? why;
  final List<WheelPrize> prizes;
  final List<WheelPrize> milestones;
  final int tokensUsed, jadeSpins;
  const SpinResult(this.ok, {this.why, this.prizes = const [], this.milestones = const [], this.tokensUsed = 0, this.jadeSpins = 0});
}

extension SimCosmetics on Sim {
  CosmeticsState get cos => s.cosm;

  // ================================================================== cosmetics
  /// The dye picked at creation (F63), kept owned for free.
  String get creationDye => creationDyes[s.dye] ?? defaultDye;

  bool owns(String id) {
    final d = cosmeticById(id);
    if (d == null) return false;
    if (d.source == CosmeticSource.free && d.live) return true;
    if (d.type == CosmeticType.dye && id == creationDye) return true;
    if (cos.owned.contains(id)) return true;
    return switch (id) {
      'thunder_violet' => cos.tribWins >= thunderVioletWins,
      'ink_wash_hermit' => cos.tribWins >= inkWashWins,
      'thunder_crown' => cos.tribFirstTry >= thunderCrownFirstTries,
      'awakened' => s.knownMethods.any((m) => m != 'basic_breathing' && techLevel(m) >= awakenedMethodLevel),
      'heavenly_cloud' => s.bestLadder >= ladderPos(voidBreakingRealm, 1),
      _ => false,
    };
  }

  int ownedCount(CosmeticType t) => cosmeticsOf(t).where((c) => owns(c.id)).length;

  /// Jade price when it can be bought now; null when owned or not for sale.
  int? cosmeticPrice(String id) {
    final d = cosmeticById(id);
    if (d == null || d.source != CosmeticSource.jade || owns(id)) return null;
    return d.jade;
  }

  bool buyCosmetic(String id) {
    final price = cosmeticPrice(id);
    if (price == null) return false;
    if (!spendJade(price, 'cosmetic.$id')) return false;
    cos.owned.add(id);
    emit('cosmeticOwned', {'id': id, 'how': 'jade'});
    return true;
  }

  /// Worn items (falling back to the defaults if one is no longer owned).
  String get wornDye => cos.dye != null && owns(cos.dye!) ? cos.dye! : creationDye;
  String? get wornRobeSet => cos.robeSet != null && owns(cos.robeSet!) ? cos.robeSet : null;
  String get wornAura => owns(cos.aura) ? cos.aura : defaultAura;
  String get wornTrail => owns(cos.trail) ? cos.trail : defaultTrail;
  String get wornFrame => owns(cos.frame) ? cos.frame : defaultFrame;

  bool isWorn(String id) => switch (cosmeticById(id)?.type) {
        CosmeticType.dye => wornRobeSet == null && wornDye == id,
        CosmeticType.robeSet => wornRobeSet == id,
        CosmeticType.aura => wornAura == id,
        CosmeticType.trail => wornTrail == id,
        CosmeticType.frame => wornFrame == id,
        null => false,
      };

  /// Wears an owned cosmetic. A dye takes off a robe set (so the dye shows); [id] null on a robe set
  /// toggles back to the realm robe.
  bool equipCosmetic(String id) {
    final d = cosmeticById(id);
    if (d == null || !owns(id)) return false;
    switch (d.type) {
      case CosmeticType.dye:
        cos.dye = id;
        cos.robeSet = null;
      case CosmeticType.robeSet:
        cos.robeSet = id;
      case CosmeticType.aura:
        cos.aura = id;
      case CosmeticType.trail:
        cos.trail = id;
      case CosmeticType.frame:
        cos.frame = id;
    }
    emit('cosmeticEquipped', {'id': id});
    return true;
  }

  /// Back to the realm robe (05-Monetization: a robe set has a toggle back to the realm robe).
  void wearRealmRobe() => cos.robeSet = null;

  void _grantCosmetic(String id, String how) {
    if (cos.owned.add(id)) emit('cosmeticOwned', {'id': id, 'how': how});
  }

  // tribulation achievements (Thunder Violet, Ink-Wash Hermit, Thunder Crown), called by sim/tribulation.dart
  void _cosmeticsOnTribWin(String tribId) {
    cos.tribWins++;
    // tribLost doubles as "attempted before": a later win of the same tribulation is never a first try
    if (!cos.tribLost.contains(tribId)) cos.tribFirstTry++;
    cos.tribLost.add(tribId);
  }

  void _cosmeticsOnTribLoss(String tribId) => cos.tribLost.add(tribId);

  // ================================================================== the running event
  EventState get ev => s.ev;
  EventDef get eventDef => currentEvent;

  /// Fixes this player's event window the first time it is seen (a new event starts a fresh state). A
  /// launch day from Remote Config (content/cosmetics.dart configuredEventStartDay) wins over the install
  /// day, also for a window fixed earlier (progress is kept; an ended window that reopens converts again).
  void _ensureEvent() {
    final cfg = configuredEventStartDay(eventDef);
    if (ev.id == eventDef.id && ev.startDay >= 0) {
      if (cfg == null || ev.startDay == cfg) return;
      ev.startDay = cfg;
      if (ev.converted && clock() < eventEndMs) ev.converted = false;
      return;
    }
    s.ev = EventState(id: eventDef.id, startDay: cfg ?? (s.installDay >= 0 ? s.installDay : today));
  }

  /// The event's length in days (Remote Config `event_days`, default 14).
  int get eventDays => configuredEventDays(eventDef);

  int get eventStartMs {
    _ensureEvent();
    return ev.startDay * 86400000 + dailyResetHourUtc * 3600000;
  }

  int get eventEndMs => eventStartMs + eventDays * 86400000;
  bool get eventActive {
    final now = clock();
    return now >= eventStartMs && now < eventEndMs;
  }

  /// The launch event's lanterns hang on the Hub (F01) exactly while the event runs (13-Sect-Events §2).
  bool get hubLanterns => eventActive;

  /// Day N of the event (1-based; F58 "Day 4 of 14").
  int get eventDay => ((clock() - eventStartMs) ~/ 86400000) + 1;
  int get eventMsLeft => math.max(0, eventEndMs - clock());

  /// Event top-ups open only in the last 3 days.
  bool get topUpOpen => eventActive && eventMsLeft <= topUpLastDays * 86400000;

  /// Every step: the daily login token, and the end-of-event conversion.
  void _eventTick() {
    _ensureEvent();
    if (eventActive) {
      if (ev.loginDay != today) {
        ev.loginDay = today;
        ev.tokens += wheelLoginTokens;
        emit('eventToken', {'n': wheelLoginTokens, 'why': 'login'});
      }
    } else if (clock() >= eventEndMs && !ev.converted) {
      _eventConvert();
    }
  }

  /// End of the event: unused tokens count as 150 Lanterns each, then Lanterns turn into Spirit Stones
  /// at the event-shop rate (50 Lanterns -> ×S).
  double _eventConvert() {
    ev.converted = true;
    final lanterns = ev.lanterns + ev.tokens * tokenLanternValue;
    final stones = lanterns / eventShopItem('stones').lanterns * stoneUnitS(s.realm);
    ev.lanterns = 0;
    ev.tokens = 0;
    if (stones > 0) {
      s.stones += stones;
      notice('event', ct('n.eventEnded', 'Event ended'),
          {'gains': {'stones': stones}, 'detail': ct('n.eventEndedDetail', '{event} has ended · +{n} Spirit Stones', {'event': eventDef.name, 'n': stones.round()})});
    }
    emit('eventEnded', {'id': eventDef.id, 'lanterns': lanterns, 'stones': stones});
    return stones;
  }

  void _earnLanterns(int n, String src) {
    if (n <= 0) return;
    ev.lanterns += n;
    ev.earned += n;
    if (src.isNotEmpty) daily['ev.l.$src'] = _dn('ev.l.$src') + n;
    emit('lanterns', {'n': n, 'src': src, 'balance': ev.lanterns});
  }

  Rng get _evRng => Rng(ev.rng);

  /// A map win: a chance of Lanterns, a boss always some (online only; offline gives Lanterns per hour).
  void _eventOnWin(bool boss) {
    if (offline || !eventActive) return;
    var n = 0;
    if (boss) {
      n = lanternPerBoss;
    } else {
      final r = _evRng;
      if (r.chance(lanternWinChance)) n = lanternPerWin;
      ev.rng = r.s;
    }
    if (n > 0) {
      _dinc('ev.wins');
      _earnLanterns(n, 'battle');
    }
  }

  /// Offline return: +10 Lanterns per offline hour (the away time is already clamped to the offline cap).
  int _eventOnOffline(double seconds) {
    if (!eventActive) return 0;
    final n = (seconds / 3600 * lanternPerOfflineHour).floor();
    daily['ev.offS'] = (daily['ev.offS'] as num? ?? 0) + seconds;
    _earnLanterns(n, 'offline');
    return n;
  }

  /// For the daily quests (content/11-Quests-Achievements): +20 Lanterns per quest done; [allFive] adds
  /// +50 and one wheel token.
  void eventOnDailyQuest({bool allFive = false}) {
    _ensureEvent();
    if (!eventActive) return;
    _dinc('ev.dq');
    _earnLanterns(lanternPerDaily, 'daily');
    if (allFive) {
      _earnLanterns(lanternAllDailies, 'daily');
      ev.tokens += wheelDailiesTokens;
    }
  }

  /// Today's Lanterns by source (F58 "Earn Lanterns": battle, dailies, offline) and the counts beside them.
  int lanternsToday(String src) => _dn('ev.l.$src');
  int get lanternWinsToday => _dn('ev.wins');
  int get dailiesDoneToday => _dn('ev.dq');
  double get offlineHoursToday => ((daily['ev.offS'] as num?) ?? 0) / 3600;
  int get lanternsTodayTotal => lanternsToday('battle') + lanternsToday('daily') + lanternsToday('offline');

  // ------------------------------------------------------------------ event shop
  int eventShopBought(String id) {
    final it = eventShopItem(id);
    if (it.perDay) return _dn('ev.shop.$id');
    return owns(id) || cos.owned.contains(id) ? 1 : 0;
  }

  int eventShopLeft(String id) => math.max(0, eventShopItem(id).limit - eventShopBought(id));

  /// Why an event-shop item can't be bought now: 'inactive' | 'sold' | 'short', or null.
  String? eventShopBlock(String id) {
    if (!eventActive) return 'inactive';
    if (eventShopLeft(id) <= 0) return 'sold';
    if (ev.lanterns < eventShopItem(id).lanterns) return 'short';
    return null;
  }

  bool eventShopBuy(String id) {
    if (eventShopBlock(id) != null) return false;
    final it = eventShopItem(id);
    ev.lanterns -= it.lanterns;
    switch (id) {
      case 'opening_ceremony' || 'founder':
        _grantCosmetic(id, 'event');
      case 'token':
        ev.tokens++;
      case 'materials':
        addItem(eventMaterial, count: eventMaterialCount);
      case 'stones':
        s.stones += stoneUnitS(s.realm);
    }
    if (it.perDay) _dinc('ev.shop.$id');
    emit('eventShopBuy', {'id': id, 'lanterns': it.lanterns});
    return true;
  }

  String get eventMaterial => eventMaterialByTier[tierOfRealm(s.realm) - 1];

  // ------------------------------------------------------------------ top-ups (last 3 days, capped)
  int get topUpsToday => _dn('ev.topup');

  /// Why a Jade -> Lanterns top-up can't run now. In BE/NL the top-up stays shut too, so Jade can't
  /// reach the wheel through Lanterns (assumption, see 05-Monetization "no Jade spins").
  String? topUpBlock({String? region}) {
    if (!topUpOpen) return 'locked';
    if (!paidSpinsAllowed(region)) return 'region';
    if (topUpsToday >= topUpPerDay) return 'capped';
    if (s.jade < topUpJade) return 'short';
    return null;
  }

  bool eventTopUp({String? region}) {
    if (topUpBlock(region: region) != null) return false;
    if (!spendJade(topUpJade, 'event_topup')) return false;
    _dinc('ev.topup');
    ev.lanterns += topUpLanterns;
    emit('lanterns', {'n': topUpLanterns, 'src': 'topup', 'balance': ev.lanterns});
    return true;
  }

  // ================================================================== Fortune Wheel
  /// The odds table must sum to 100%.
  double get wheelOddsTotal => openingWheel.fold(0.0, (a, w) => a + w.pct);

  int get wheelJadeSpinsToday => _dn('wheel.jade');

  /// Jade spins left today (0 in BE/NL).
  int wheelJadeSpinsLeft({String? region}) =>
      paidSpinsAllowed(region) ? math.max(0, wheelJadeSpinsPerDay - wheelJadeSpinsToday) : 0;

  /// How [n] spins would be paid: tokens first, then Jade (only once tokens run out, within the cap
  /// and what you can afford).
  ({int spins, int tokens, int jadeSpins, int jade}) spinPlan(int n, {String? region}) {
    final tokens = math.min(n, ev.tokens);
    final canJade = math.min(wheelJadeSpinsLeft(region: region), s.jade ~/ wheelJadePerSpin);
    final jadeSpins = math.min(n - tokens, canJade);
    return (spins: tokens + jadeSpins, tokens: tokens, jadeSpins: jadeSpins, jade: jadeSpins * wheelJadePerSpin);
  }

  /// The Jade a full [n]-spin would cost after the tokens (F59 "3 tokens + 140 Jade"), ignoring caps.
  int spinJadeNeeded(int n) => math.max(0, n - ev.tokens) * wheelJadePerSpin;

  /// Spins the wheel up to [n] times. Tokens first; Jade tops up (20 a spin, 30 a day) only where paid
  /// spins are allowed ([region] = the store country).
  SpinResult spinWheel(int n, {String? region}) {
    if (!eventActive) return const SpinResult(false, why: 'inactive');
    final plan = spinPlan(n, region: region);
    if (plan.spins == 0) {
      if (ev.tokens == 0 && !paidSpinsAllowed(region)) return const SpinResult(false, why: 'region');
      if (wheelJadeSpinsLeft(region: region) == 0) return const SpinResult(false, why: 'capped');
      return const SpinResult(false, why: 'short');
    }
    if (plan.jade > 0 && !spendJade(plan.jade, 'wheel')) return const SpinResult(false, why: 'short');
    ev.tokens -= plan.tokens;
    for (var i = 0; i < plan.jadeSpins; i++) {
      _dinc('wheel.jade');
    }
    final prizes = <WheelPrize>[], ms = <WheelPrize>[];
    for (var i = 0; i < plan.spins; i++) {
      final r = _evRng;
      final seg = r.weighted([for (final w in openingWheel) w.pct]);
      ev.rng = r.s;
      prizes.add(_wheelGrant(seg));
      ev.spins++;
      ms.addAll(_wheelMilestones());
    }
    emit('wheelSpun', {'n': plan.spins, 'tokens': plan.tokens, 'jadeSpins': plan.jadeSpins, 'spins': ev.spins});
    return SpinResult(true, prizes: prizes, milestones: ms, tokensUsed: plan.tokens, jadeSpins: plan.jadeSpins);
  }

  WheelPrize _wheelGrant(int seg) {
    final w = openingWheel[seg];
    switch (w.kind) {
      case 'chase':
        return _chase(w.cosmetic!, seg);
      case 'lanterns':
        _earnLanterns(w.amount, '');
        return WheelPrize(seg, 'lanterns', amount: w.amount);
      case 'stones':
        final st = stoneUnitS(s.realm) * w.amount;
        s.stones += st;
        return WheelPrize(seg, 'stones', stones: st);
      case 'materials':
        addItem(eventMaterial, count: w.amount);
        return WheelPrize(seg, 'materials', amount: w.amount, item: eventMaterial);
      default:
        grantJade(w.amount, 'wheel');
        return WheelPrize(seg, 'jade', amount: w.amount);
    }
  }

  /// A chase item: yours, or 1,000 Lanterns if you already own it.
  WheelPrize _chase(String id, int seg) {
    if (owns(id)) {
      _earnLanterns(duplicateChaseLanterns, '');
      return WheelPrize(seg, 'chase', cosmetic: id, amount: duplicateChaseLanterns, duplicate: true);
    }
    _grantCosmetic(id, 'wheel');
    return WheelPrize(seg, 'chase', cosmetic: id);
  }

  /// Grants every milestone the spin count has reached: 10 Lanterns, 25 Jade + Stones, 50 the chosen
  /// chase item, 100 the other one (the "pity" guarantees).
  List<WheelPrize> _wheelMilestones() {
    final out = <WheelPrize>[];
    for (final m in wheelMilestones) {
      if (ev.spins < m || ev.claimed.contains(m)) continue;
      ev.claimed.add(m);
      switch (m) {
        case 10:
          _earnLanterns(milestone10Lanterns, '');
          out.add(const WheelPrize(-1, 'lanterns', amount: milestone10Lanterns));
        case 25:
          grantJade(milestone25Jade, 'wheel_milestone');
          final st = stoneUnitS(s.realm) * milestone25S;
          s.stones += st;
          out.add(const WheelPrize(-1, 'jade', amount: milestone25Jade));
          out.add(WheelPrize(-1, 'stones', stones: st));
        default:
          final pick = m == 50 ? ev.chase : chaseItems.firstWhere((c) => c != ev.chase);
          final other = chaseItems.firstWhere((c) => c != pick);
          out.add(_chase(!owns(pick) ? pick : other, -1));
      }
      emit('wheelMilestone', {'spin': m});
    }
    return out;
  }

  /// Picks the chase item for spin 50 (the other one comes at 100).
  void setWheelChase(String id) {
    if (chaseItems.contains(id) && !ev.claimed.contains(50)) ev.chase = id;
  }

  // ================================================================== timed Jade boosts
  int boostUsedToday(String id) => _dn(boosts[id]!.counter);
  int boostLeftToday(String id) => math.max(0, boostPerDay - boostUsedToday(id));

  /// 'capped' (3 today, shared with the ad) | 'full' (6 h stacked) | 'short' | null.
  String? boostBlock(String id) {
    if (boostLeftToday(id) <= 0) return 'capped';
    if (buffLeft(id) >= boostMaxSeconds - 1e-6) return 'full';
    if (s.jade < boostJade) return 'short';
    return null;
  }

  bool buyBoost(String id) {
    final b = boosts[id];
    if (b == null || boostBlock(id) != null) return false;
    if (!spendJade(boostJade, 'boost.$id')) return false;
    s.buffs[id] = math.min(boostMaxSeconds, buffLeft(id) + boostSeconds);
    _dinc(b.counter);
    emit('buffStarted', {'id': id, 'seconds': s.buffs[id]});
    return true;
  }

  double _boostMult(String id) => buffLeft(id) > 0 ? boosts[id]!.mult : 1;
  /// ×2 Tempering (Tempering Surge), ×2 battle Spirit Stones (Fortune Charm), ×2 life-skill speed (Artisan's Focus).
  double get boostTemperMult => _boostMult('temper_surge');
  double get boostStonesMult => _boostMult('fortune_charm');
  double get boostLifeMult => _boostMult('artisan_focus');

  // ================================================================== other Jade conveniences
  /// Jade instead of an ad: 20 (speed-up 10), same daily cap as the ad, shared with it.
  int adSkipPrice(String placement) => placement == 'speedup' ? adSkipSpeedupJade : adSkipJade;
  int get adSkipsToday => _dn('adJade');

  GrantResult grantAdWithJade(String placement, {String? dungeon, int? slot, OfflineSummary? offline}) {
    final why = adBlockReason(placement, dungeon: dungeon, slot: slot, offline: offline);
    if (why != null) return GrantResult(false, why: why);
    final price = adSkipPrice(placement);
    if (!spendJade(price, 'adskip.$placement')) return const GrantResult(false, why: 'short');
    final r = grantAd(placement, dungeon: dungeon, slot: slot, offline: offline);
    if (!r.ok) {
      grantJade(price, 'refund'); // nothing granted: give the Jade back
      return r;
    }
    _dinc('adJade');
    return r;
  }

  /// Seconds left on worker [slot]'s timer: the whole job when it has a target, else the current action.
  double? finishNowSeconds(int slot) {
    if (slot < 0 || slot >= workerSlots || s.workers.length <= slot || s.workers[slot].idle) return null;
    final w = s.workers[slot];
    final j = w.job!;
    final secs = jobActionSeconds(j);
    final cur = math.max(0.0, secs - w.p);
    return j.target == null ? cur : cur + math.max(0, j.target! - j.done - 1) * secs;
  }

  /// "Finish now": 10 Jade per 30 min left, rounded up.
  int? finishNowCost(int slot) {
    final left = finishNowSeconds(slot);
    if (left == null) return null;
    return math.max(1, (left / finishNowStepSeconds).ceil()) * finishNowJadePer30;
  }

  bool finishNow(int slot) {
    final left = finishNowSeconds(slot), cost = finishNowCost(slot);
    if (left == null || cost == null) return false;
    if (!spendJade(cost, 'finish_now')) return false;
    return advanceWorker(slot, left + 1e-6);
  }

  /// Instant injury cure: 30 Jade, every Qi Deviation and Internal Injury stack.
  bool cureInjuries() {
    if (s.injuries.isEmpty) return false;
    if (!spendJade(injuryCureJade, 'injury_cure')) return false;
    s.injuries.clear();
    emit('injuryHealed', {'all': true});
    return true;
  }
}
