// Login rewards (content/11-Quests-Achievements §6, boards F72A-F72C, rewards in content/login.dart):
// the one-time Newcomer 7-day calendar, then the Monthly 28-day calendar, repeating. One claim per
// login day at the daily reset (dayIndex, 00:00 UTC like the daily quests). The calendars advance by
// claims, so a missed day never resets them. Day 28 of a Monthly cycle is a choice: a Spirit Beast Egg
// of the current tier, or a robe cosmetic the player does not own yet.
//
// Clock guard: a claim needs today's day index to be later than the last claimed one (the daily reset's
// own day index, kept monotonic). Turning the clock back never opens a claim; a claim made on a clock set
// into the future holds the calendar until the real date passes that day.
part of '../sim.dart';

/// One day of a calendar as the player sees it now (rewards resolved for their realm and tier).
class LoginDay {
  final int day; // 1-based
  final Map<String, double> reward;
  final bool claimed, today, big;
  const LoginDay(this.day, this.reward, {required this.claimed, required this.today, required this.big});
}

extension SimLogin on Sim {
  /// The Newcomer calendar runs until its 7 days are claimed; then the Monthly calendar.
  bool get loginNewcomer => q.lgN < newcomerLength;

  /// Day index of today, at the daily reset.
  int get _lgToday => dayIndex(clock());

  /// A claim is open today (the clock guard: today later than the last claim).
  bool get loginClaimable => _lgToday > q.lgDay;

  /// The calendar's day claimed next (or claimed today), 1-based.
  int get loginDayNumber {
    final claimedToday = !loginClaimable && q.lgDay >= 0;
    if (loginNewcomer) return claimedToday ? q.lgN : q.lgN + 1;
    if (claimedToday) {
      // claimed today: the Monthly day just claimed (0 after a newcomer handover or a finished cycle = 7 / 28)
      if (q.lgLastNewcomer) return newcomerLength;
      return q.lgM == 0 ? monthlyLength : q.lgM;
    }
    return q.lgM + 1;
  }

  /// The calendar the player sees: Newcomer while it runs (and on the day its day 7 was claimed).
  bool get loginShowsNewcomer => loginNewcomer || (!loginClaimable && q.lgLastNewcomer);

  /// Monthly cycles finished (F72B "Cycle 2").
  int get loginCycle => q.lgCycle + 1;

  /// The days of the calendar shown now, with today's cell.
  List<LoginDay> get loginDays {
    final nc = loginShowsNewcomer;
    final table = nc ? newcomerDays : monthlyDays;
    final today = loginDayNumber;
    final open = loginClaimable;
    return [
      for (var i = 0; i < table.length; i++)
        LoginDay(i + 1, _resolve(table[i]),
            claimed: open ? i + 1 < today : i + 1 <= today, today: i + 1 == today, big: nc ? i == newcomerLength - 1 : monthlyBigDay(i + 1)),
    ];
  }

  /// The day-28 choice is due on today's claim.
  bool get loginChoiceDue => loginClaimable && !loginNewcomer && q.lgM + 1 == monthlyChoiceDay;

  /// The egg of the day-28 choice (the Weekly Chest's 'egg' line: Dao Pattern Stone from Void Breaking).
  Map<String, double> get loginEggChoice => _resolve(const [QReward('egg', 1)]);

  /// The robe of the day-28 choice: the first of [monthlyRobes] not owned; null when all are owned
  /// (then the choice pays [monthlyRobeFallbackJade] Jade instead).
  String? get loginRobeChoice => monthlyRobes.where((id) => !owns(id)).firstOrNull;

  Map<String, double> get loginRobeReward {
    final r = loginRobeChoice;
    return r == null ? {'jade': monthlyRobeFallbackJade.toDouble()} : {'cos_$r': 1};
  }

  /// Claims today's login reward. [pick] on day 28 of a Monthly cycle: 'egg' or 'robe' (required then).
  /// Returns what was granted (empty when nothing could be claimed).
  QuestGrant claimLogin({String? pick}) {
    if (!loginClaimable) return QuestGrant.none;
    final Map<String, double> reward;
    if (loginNewcomer) {
      reward = _resolve(newcomerDays[q.lgN]);
      q.lgN++;
      q.lgLastNewcomer = true;
    } else {
      final day = q.lgM + 1;
      final m = _resolve(monthlyDays[q.lgM]);
      if (day == monthlyChoiceDay) {
        if (pick != 'egg' && pick != 'robe') return QuestGrant.none;
        final extra = pick == 'egg' ? loginEggChoice : loginRobeReward;
        extra.forEach((k, v) => m[k] = (m[k] ?? 0) + v);
      }
      reward = m;
      q.lgM++;
      if (q.lgM >= monthlyLength) {
        q.lgM = 0;
        q.lgCycle++;
      }
      q.lgLastNewcomer = false;
    }
    q.lgDay = _lgToday;
    final g = _grant(reward, 'login_reward');
    emit('loginClaimed', {'newcomer': q.lgLastNewcomer, 'day': loginDayNumber, 'pick': ?pick});
    return g;
  }

  /// The calendar should open by itself now: a claim is open and it has not opened today.
  bool get loginAutoOpenDue => loginClaimable && q.lgShown != _lgToday;

  void markLoginShown() => q.lgShown = _lgToday;
}
