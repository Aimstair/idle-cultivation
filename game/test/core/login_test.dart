// Login rewards (content/11-Quests-Achievements §6, boards F72A-F72C, sim/login.dart): the Newcomer
// 7-day calendar, the handover to the Monthly 28-day calendar, advancing by login days (missed days never
// reset it), the day-28 choice, one claim per day, the clock guard, the Jade per cycle and the save keys.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

const day = 86400000;
final t0 = 20400 * day + 5 * 3600000; // 05:00 UTC

class Clock {
  int now = t0;
}

(Sim, Clock) player({int realm = 4, int level = 4}) {
  final c = Clock();
  final sim = Sim(GameState()
    ..realm = realm
    ..level = level
    ..bestLadder = ladderPos(realm, level))
    ..clock = () => c.now;
  return (sim, c);
}

/// Claims today and moves the clock one day on.
QuestGrant claimDay(Sim sim, Clock c, {String? pick}) {
  final g = sim.claimLogin(pick: pick);
  c.now += day;
  return g;
}

void main() {
  test('Newcomer: 7 days with the exact doc rewards, one claim per day', () {
    final (sim, c) = player();
    expect(sim.loginNewcomer, isTrue);
    expect(sim.loginClaimable, isTrue);
    expect(sim.loginDayNumber, 1);
    final stones0 = sim.s.stones;
    final g1 = sim.claimLogin();
    expect(g1.items['stones'], 1000);
    expect(g1.items['qi_gathering_pill'], 3);
    expect(sim.s.stones - stones0, 1000);
    expect(sim.count('qi_gathering_pill'), 3);
    // once per day: a second claim the same day gives nothing
    expect(sim.loginClaimable, isFalse);
    expect(sim.claimLogin().isEmpty, isTrue);
    expect(sim.loginDayNumber, 1, reason: 'today stays day 1 after its claim');
    expect(sim.loginDays.first.claimed && sim.loginDays.first.today, isTrue);
    // later the same day (before the reset) still closed
    c.now += 18 * 3600000;
    expect(sim.loginClaimable, isFalse);
    c.now += 2 * 3600000; // past 00:00 UTC
    expect(sim.loginClaimable, isTrue);
    expect(sim.loginDayNumber, 2);
    expect(claimDay(sim, c).items, {'medicinal_bath': 2});
    final jade0 = sim.s.jade;
    expect(claimDay(sim, c).items, {'jade': 50});
    expect(sim.s.jade - jade0, 50);
    expect(claimDay(sim, c).items, {'refining_stone': 10});
    final boots = claimDay(sim, c);
    expect(boots.gear, hasLength(1));
    final b = sim.s.bag.firstWhere((it) => it.uid == boots.gear.first);
    expect(b.def.kind, ItemKind.boots);
    expect(b.rarity, Rarity.spirit);
    expect(b.def.id, armorByTier[ItemKind.boots]![tierOfRealm(4) - 1]);
    final ins0 = sim.s.insight;
    claimDay(sim, c);
    expect(sim.s.insight - ins0, 3);
    final j7 = claimDay(sim, c);
    expect(j7.items['jade'], 100);
    final jian = sim.s.bag.firstWhere((it) => it.uid == j7.gear.first);
    expect(jian.def.id, jianByTier[tierOfRealm(4) - 1]);
    expect(jian.rarity, Rarity.earth);
  });

  test('missed days never reset the calendar: it advances by login days', () {
    final (sim, c) = player();
    claimDay(sim, c);
    claimDay(sim, c);
    c.now += 9 * day; // away for 9 days
    expect(sim.loginDayNumber, 3);
    expect(sim.claimLogin().items, {'jade': 50});
    c.now += 40 * day; // a month away
    expect(sim.loginDayNumber, 4);
    expect(sim.claimLogin().items, {'refining_stone': 10});
    expect(sim.q.lgN, 4);
  });

  test('Newcomer to Monthly handover: day 7, then Monthly day 1 the next login day', () {
    final (sim, c) = player();
    for (var i = 0; i < 6; i++) {
      claimDay(sim, c);
    }
    expect(sim.loginNewcomer, isTrue);
    sim.claimLogin(); // Newcomer day 7
    expect(sim.loginNewcomer, isFalse);
    // the same day the Newcomer calendar still shows, all 7 claimed
    expect(sim.loginShowsNewcomer, isTrue);
    expect(sim.loginDays, hasLength(7));
    expect(sim.loginDays.every((d) => d.claimed), isTrue);
    expect(sim.loginDayNumber, 7);
    c.now += day;
    expect(sim.loginShowsNewcomer, isFalse);
    expect(sim.loginDays, hasLength(28));
    expect(sim.loginDayNumber, 1);
    expect(sim.loginCycle, 1);
    final stones0 = sim.s.stones;
    final g = sim.claimLogin();
    expect(g.items['stones'], 2 * questS(4));
    expect(sim.s.stones - stones0, 2 * questS(4));
    expect(sim.loginDayNumber, 1);
    expect(sim.loginDays.first.claimed, isTrue);
    expect(sim.loginDays[1].claimed, isFalse);
  });

  test('day 28: the choice of an egg or a robe, then a new cycle', () {
    final (sim, c) = player();
    sim.q.lgN = newcomerLength; // past the Newcomer calendar
    sim.q.lgM = 27;
    expect(sim.loginChoiceDue, isTrue);
    expect(sim.loginDays[27].big && sim.loginDays[27].today, isTrue);
    // no pick, no claim
    expect(sim.claimLogin().isEmpty, isTrue);
    expect(sim.loginClaimable, isTrue);
    final eggId = sim.loginEggChoice.keys.single;
    expect(eggId, 'beast_egg_t${tierOfRealm(4)}');
    final jade0 = sim.s.jade;
    final g = sim.claimLogin(pick: 'egg');
    expect(g.items[eggId], 1);
    expect(sim.count(eggId), 1);
    expect(sim.s.jade - jade0, 60);
    expect(sim.q.lgM, 0);
    expect(sim.loginCycle, 2);
    expect(sim.loginDayNumber, 28, reason: 'today shows the day just claimed');
    c.now += day;
    expect(sim.loginDayNumber, 1);

    // the robe: the first Jade robe the player does not own, owned after the claim
    final (sim2, _) = player();
    sim2.q.lgN = newcomerLength;
    sim2.q.lgM = 27;
    expect(sim2.loginRobeChoice, 'plum_blossom');
    sim2.claimLogin(pick: 'robe');
    expect(sim2.owns('plum_blossom'), isTrue);
    expect(sim2.loginRobeChoice, 'ink_black');
    // all owned: the robe choice pays Jade instead
    final (sim3, _) = player();
    sim3.q.lgN = newcomerLength;
    sim3.q.lgM = 27;
    sim3.s.cosm.owned.addAll(monthlyRobes);
    expect(sim3.loginRobeChoice, isNull);
    final j0 = sim3.s.jade;
    sim3.claimLogin(pick: 'robe');
    expect(sim3.s.jade - j0, 60 + monthlyRobeFallbackJade);
  });

  test('a cycle pays ~300 Jade, Spirit Stones, pills, Refining Stones and Manual Fragments; big days 7/14/21/28', () {
    expect(monthlyDays, hasLength(monthlyLength));
    expect(newcomerDays, hasLength(newcomerLength));
    final jade = monthlyDays.expand((d) => d).where((r) => r.id == 'jade').fold(0.0, (a, r) => a + r.n);
    expect(jade, 300);
    final ids = monthlyDays.expand((d) => d).map((r) => r.id).toSet();
    expect(ids, containsAll(['S', 'jade', 'qi_gathering_pill', 'refining_stone', 'manual_fragment']));
    for (final r in [...monthlyDays.expand((d) => d), ...newcomerDays.expand((d) => d)]) {
      expect(const {'S', 'stones', 'jade', 'insight', 'boots_spirit', 'jian_earth'}.contains(r.id) || items.containsKey(r.id), isTrue,
          reason: '${r.id} must be a real item');
    }
    for (final id in monthlyRobes) {
      expect(cosmeticById(id), isNotNull);
    }
    expect([for (var d = 1; d <= 28; d++) if (monthlyBigDay(d)) d], [7, 14, 21, 28]);
  });

  test('clock guard: turning the clock back never opens another claim', () {
    final (sim, c) = player();
    sim.claimLogin();
    c.now -= 3 * day; // back three days
    expect(sim.loginClaimable, isFalse);
    expect(sim.claimLogin().isEmpty, isTrue);
    // a claim on a clock set into the future holds the calendar until the real date passes it
    c.now += 3 * day + 5 * day;
    sim.claimLogin();
    expect(sim.q.lgN, 2);
    c.now -= 5 * day; // back to the real date: closed through the day of that claim
    for (var i = 0; i <= 5; i++) {
      expect(sim.loginClaimable, isFalse);
      c.now += day;
    }
    expect(sim.loginClaimable, isTrue);
  });

  test('auto-open once a day while a claim is open', () {
    final (sim, c) = player();
    expect(sim.loginAutoOpenDue, isTrue);
    sim.markLoginShown();
    expect(sim.loginAutoOpenDue, isFalse);
    c.now += day;
    expect(sim.loginAutoOpenDue, isTrue);
    sim.claimLogin();
    expect(sim.loginAutoOpenDue, isFalse);
  });

  test('save round-trip; the keys are optional', () {
    final (sim, c) = player();
    claimDay(sim, c);
    sim.claimLogin();
    sim.markLoginShown();
    final back = QuestState.fromJson(sim.q.toJson());
    expect(back.lgN, 2);
    expect(back.lgDay, sim.q.lgDay);
    expect(back.lgShown, sim.q.lgShown);
    expect(back.lgLastNewcomer, isTrue);
    final empty = QuestState.fromJson({});
    expect(empty.lgN, 0);
    expect(empty.lgM, 0);
    expect(empty.lgDay, -1);
    final fresh = QuestState().toJson();
    expect(fresh.keys.where((k) => k.startsWith('lg')), isEmpty, reason: 'a fresh state writes no login keys');
  });
}
