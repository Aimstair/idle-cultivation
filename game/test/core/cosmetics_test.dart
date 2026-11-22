// M2 cosmetics, the Mountain Gate event, the Fortune Wheel and the timed Jade boosts (05-Monetization
// "Cosmetics at launch", "Fortune Wheel", "Jade prices", "Guardrails"; content/13-Sect-Events §2).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

const day = 86400000;
const t0 = 20000 * day + 3600000; // 01:00 UTC

int now = t0;

Sim player({int realm = 4, int level = 4, int jade = 0}) {
  now = t0;
  final sim = Sim(GameState()
    ..realm = realm
    ..level = level
    ..bestLadder = ladderPos(realm, level)
    ..playSeconds = 3600
    ..jade = jade)
    ..clock = () => now;
  sim.onLogin();
  sim.step(0.1); // the event starts on the install day: today's login token
  return sim;
}

void main() {
  group('cosmetics', () {
    test('free and creation dyes are owned; Jade items are bought through the ledger and kept', () {
      final sim = player(jade: 500);
      expect(sim.owns('royal_blue'), true);
      expect(sim.owns('vermilion'), true);
      expect(sim.owns('plum_blossom'), false);
      expect(sim.ownedCount(CosmeticType.dye), 3); // F35 "3 of 8 owned"
      sim.s.dye = 'ink_black'; // picked at creation (F63)
      expect(sim.owns('ink_black'), true);
      expect(sim.cosmeticPrice('sunset_gold'), 120);
      expect(sim.buyCosmetic('sunset_gold'), true);
      expect(sim.s.jade, 380);
      expect(sim.s.jadeLog.last['why'], 'cosmetic.sunset_gold');
      expect(sim.cosmeticPrice('sunset_gold'), isNull);
      expect(sim.buyCosmetic('opening_ceremony'), false); // event-only: never sold for Jade
      expect(sim.cosmeticPrice('starfall'), 300);
    });

    test('equip: a dye takes off a robe set; event and earned items need owning first', () {
      final sim = player(jade: 2000);
      expect(sim.equipCosmetic('scholar_azure'), false);
      sim.buyCosmetic('scholar_azure');
      expect(sim.equipCosmetic('scholar_azure'), true);
      expect(sim.isWorn('scholar_azure'), true);
      expect(sim.isWorn('royal_blue'), false); // dyes don't apply while a set is worn
      sim.equipCosmetic('vermilion');
      expect(sim.wornRobeSet, isNull);
      expect(sim.wornDye, 'vermilion');
      expect(sim.equipCosmetic('dawn_sect'), false);
      expect(sim.wornAura, 'realm');
    });

    test('cosmetics never change stats', () {
      final sim = player(jade: 5000);
      sim.addGear('iron_jian', Rarity.spirit);
      sim.equip(sim.s.bag.last.uid);
      final before = [sim.atk, sim.def, sim.hpMaxEff, sim.qiRateNow, sim.temperNow, sim.spd, sim.crit, sim.dodge];
      for (final c in cosmetics) {
        sim.s.cosm.owned.add(c.id);
        sim.equipCosmetic(c.id);
      }
      expect([sim.atk, sim.def, sim.hpMaxEff, sim.qiRateNow, sim.temperNow, sim.spd, sim.crit, sim.dodge], before);
    });

    test('tribulation achievements: Thunder Violet at 7 wins, Thunder Crown at 3 first tries', () {
      final sim = player();
      expect(sim.owns('thunder_violet'), false);
      sim.s.cosm.tribWins = 7;
      expect(sim.owns('thunder_violet'), true);
      sim.s.cosm.tribFirstTry = 3;
      expect(sim.owns('thunder_crown'), true);
    });
  });

  group('event', () {
    test('window: 14 days from the install day, a login token each day, top-ups only in the last 3 days', () {
      final sim = player(jade: 200);
      expect(sim.eventActive, true);
      expect(sim.eventDay, 1);
      expect(sim.s.ev.tokens, 1);
      sim.step(0.1);
      expect(sim.s.ev.tokens, 1); // once a day
      now += day;
      sim.step(0.1);
      expect(sim.s.ev.tokens, 2);
      expect(sim.topUpBlock(), 'locked');
      now = sim.eventEndMs - 2 * day;
      expect(sim.eventTopUp(), true);
      expect(sim.s.ev.lanterns, 100);
      expect(sim.s.jade, 180);
      expect(sim.topUpBlock(region: 'BE'), 'region');
      for (var i = 1; i < topUpPerDay; i++) {
        expect(sim.eventTopUp(), true);
      }
      expect(sim.topUpBlock(), 'capped');
    });

    test('the launch day and length come from Remote Config (event_start_yyyymmdd, event_days)', () {
      addTearDown(Tunables.reset);
      int ymd(int d) {
        final x = DateTime.fromMillisecondsSinceEpoch(d * day, isUtc: true);
        return x.year * 10000 + x.month * 100 + x.day;
      }

      // launch two days after this player installed: no event yet, then day 1 on launch day
      Tunables.apply({'event_start_yyyymmdd': ymd(20002), 'event_days': 14});
      final sim = player();
      expect(sim.s.ev.startDay, 20002);
      expect(sim.eventActive, false);
      now = t0 + 2 * day;
      sim.step(0.1);
      expect(sim.eventActive, true);
      expect(sim.eventDay, 1);
      expect(sim.eventMsLeft, 14 * day - 3600000);
      // a window fixed from the install day moves to the configured launch day, progress kept
      Tunables.reset();
      final early = player();
      early.s.ev.lanterns = 300;
      expect(early.s.ev.startDay, 20000);
      Tunables.apply({'event_start_yyyymmdd': ymd(19999), 'event_days': 7});
      expect(early.eventDay, 2);
      expect(early.s.ev.startDay, 19999);
      expect(early.s.ev.lanterns, 300);
      expect(early.eventEndMs, (19999 + 7) * day);
      // a malformed date is ignored
      Tunables.apply({'event_start_yyyymmdd': 20270231});
      expect(configuredEventStartDay(), isNull);
      expect(configuredEventDays(), 14);
    });

    test('Lanterns from battle (boss always), dailies (+20, all five +50 and a token) and offline hours', () {
      final sim = player();
      sim.eventOnDailyQuest();
      sim.eventOnDailyQuest(allFive: true);
      expect(sim.s.ev.lanterns, 20 + 20 + 50);
      expect(sim.s.ev.tokens, 2);
      expect(sim.dailiesDoneToday, 2);
      final before = sim.s.ev.lanterns;
      sim.simulateOffline(6 * 3600 + 600);
      expect(sim.s.ev.lanterns - before, 61); // 10 an hour, pro rata (6 h 10 min)
      expect(sim.lanternsToday('offline'), 61);
    });

    test('event shop: prices, limits, robe set and frame owned and tagged never returns', () {
      final sim = player();
      sim.s.ev.lanterns = 3300;
      expect(sim.eventShopBuy('opening_ceremony'), true);
      expect(sim.owns('opening_ceremony'), true);
      expect(cosmeticById('opening_ceremony')!.neverReturns, true);
      expect(sim.eventShopBlock('opening_ceremony'), 'sold');
      expect(sim.eventShopBuy('founder'), true);
      expect(sim.s.ev.lanterns, 300);
      expect(sim.eventShopBuy('token'), true);
      expect(sim.eventShopBuy('stones'), true);
      expect(sim.s.ev.lanterns, 100);
      expect(sim.eventShopBuy('materials'), true);
      expect(sim.count('thunder_crystal'), 5);
      sim.s.ev.lanterns = 1000;
      sim.eventShopBuy('token');
      sim.eventShopBuy('token');
      expect(sim.eventShopBlock('token'), 'sold'); // 3 a day
      now += day;
      expect(sim.eventShopBlock('token'), isNull);
    });

    test('end of the event: tokens count 150 Lanterns, Lanterns turn into Spirit Stones', () {
      final sim = player();
      sim.s.ev
        ..lanterns = 350
        ..tokens = 2;
      final stones0 = sim.s.stones;
      now = sim.eventEndMs + 1000;
      sim.step(0.1);
      expect(sim.s.ev.converted, true);
      expect(sim.s.ev.lanterns, 0);
      expect(sim.s.ev.tokens, 0);
      expect(sim.s.stones - stones0, closeTo((350 + 300) / 50 * stoneUnitS(4), 1e-6));
      expect(sim.spinWheel(1).why, 'inactive');
    });
  });

  group('Fortune Wheel', () {
    test('odds sum to 100%, chase items 0.5% each, prizes never power', () {
      final sim = player();
      expect(sim.wheelOddsTotal, closeTo(100, 1e-9));
      expect(openingWheel.where((w) => w.kind == 'chase').map((w) => w.pct), [0.5, 0.5]);
      for (final w in openingWheel) {
        expect(['chase', 'lanterns', 'stones', 'materials', 'jade'], contains(w.kind));
      }
      expect(stoneUnitS(4), 2500); // F59 "Stones ×2.5K" at Golden Core
    });

    test('measured odds are close to the table', () {
      final sim = player(jade: 0);
      final n = List.filled(8, 0);
      sim.s.ev.tokens = 20000;
      final r = sim.spinWheel(20000);
      for (final p in r.prizes) {
        n[p.segment]++;
      }
      for (var i = 0; i < 8; i++) {
        expect(n[i] / 200, closeTo(openingWheel[i].pct, openingWheel[i].pct * .25 + .3));
      }
    });

    test('milestones: 500 Lanterns at 10, Jade + Stones at 25, chase of choice at 50, the other at 100', () {
      final sim = player();
      sim.setWheelChase('firework');
      sim.s.ev.tokens = 100;
      final j0 = sim.s.jade;
      sim.s.ev.rng = 12345;
      var r = sim.spinWheel(49);
      expect(sim.s.ev.claimed, [10, 25]);
      expect(r.milestones.first.amount, 500);
      expect(sim.s.jade - j0, greaterThanOrEqualTo(50));
      final hadFirework = sim.owns('firework');
      r = sim.spinWheel(1);
      expect(sim.s.ev.claimed, [10, 25, 50]);
      expect(sim.owns('firework'), true); // guaranteed by spin 50
      if (!hadFirework) expect(r.milestones.single.cosmetic, 'firework');
      sim.spinWheel(50);
      expect(sim.owns('dawn_sect'), true); // and the other by 100
      expect(sim.s.ev.spins, 100);
    });

    test('a chase item already owned lands as 1,000 Lanterns', () {
      final sim = player();
      sim.s.cosm.owned.addAll(['dawn_sect', 'firework']);
      sim.s.ev
        ..tokens = 50
        ..spins = 49;
      sim.s.ev.claimed.addAll([10, 25]);
      final l0 = sim.s.ev.lanterns;
      final r = sim.spinWheel(1);
      expect(r.milestones.single.duplicate, true);
      expect(sim.s.ev.lanterns - l0, greaterThanOrEqualTo(1000));
    });

    test('Jade tops up only after tokens: 20 a spin, 30 a day; spin 50 from zero costs at most 1,000 Jade', () {
      final sim = player(jade: 5000);
      expect(sim.s.ev.tokens, 1);
      final plan = sim.spinPlan(10);
      expect((plan.tokens, plan.jadeSpins, plan.jade), (1, 9, 180));
      final r = sim.spinWheel(10);
      expect(r.tokensUsed, 1);
      expect(r.jadeSpins, 9);
      expect(sim.wheelJadeSpinsToday, 9);
      sim.spinWheel(25);
      expect(sim.wheelJadeSpinsToday, 30);
      expect(sim.spinWheel(1).why, 'capped');
      now += day;
      sim.step(0.1); // a new day: one login token, the cap resets
      final jade0 = sim.s.jade;
      sim.spinWheel(50 - sim.s.ev.spins);
      expect(sim.s.ev.spins, 50);
      expect(sim.s.ev.claimed, contains(50));
      // 49 Jade spins over two days (≤ 50 × 20), plus whatever Jade the wheel itself paid out
      expect(sim.s.jadeLog.where((e) => e['why'] == 'wheel' && (e['n'] as int) < 0).fold<int>(0, (a, e) => a - (e['n'] as int)),
          lessThanOrEqualTo(1000));
      expect(sim.s.jade, lessThan(jade0 + 1000));
    });

    test('Belgium and the Netherlands: no Jade spins, free tokens only', () {
      final sim = player(jade: 5000);
      expect(paidSpinsAllowed('BE'), false);
      expect(paidSpinsAllowed('nl'), false);
      expect(paidSpinsAllowed('DE'), true);
      expect(sim.wheelJadeSpinsLeft(region: 'NL'), 0);
      final r = sim.spinWheel(10, region: 'BE');
      expect(r.tokensUsed, 1);
      expect(r.jadeSpins, 0);
      expect(sim.spinWheel(1, region: 'BE').why, 'region');
      expect(sim.s.jadeLog.where((e) => e['why'] == 'wheel' && (e['n'] as int) < 0), isEmpty);
    });
  });

  group('Jade conveniences', () {
    test('boosts: 30 Jade, 1 h, 3 a day shared with the Qi Surge ad, stacking to 6 h; the multipliers apply', () {
      final sim = player(jade: 1000);
      expect(sim.grantAd('qi_surge').ok, true); // the ad uses one of the 3
      expect(sim.boostLeftToday('qi_surge'), 2);
      expect(sim.buyBoost('qi_surge'), true);
      expect(sim.buffLeft('qi_surge'), qiSurgeSeconds + 3600);
      expect(sim.buyBoost('qi_surge'), true);
      expect(sim.boostBlock('qi_surge'), 'capped');
      final t0 = sim.temperNow, h0 = sim.boostStonesMult;
      expect(sim.buyBoost('temper_surge'), true);
      expect(sim.temperNow, closeTo(t0 * 2, 1e-9));
      expect(h0, 1);
      sim.buyBoost('fortune_charm');
      sim.buyBoost('artisan_focus');
      expect(sim.boostStonesMult, 2);
      expect(sim.boostLifeMult, 2);
      expect(sim.s.jade, 1000 - 30 * 5);
      sim.s.buffs['temper_surge'] = boostMaxSeconds;
      expect(sim.boostBlock('temper_surge'), 'full');
    });

    test('Jade instead of an ad shares the ad cap; injury cure; finish now costs 10 per 30 min', () {
      final sim = player(jade: 500);
      for (var i = 0; i < 3; i++) {
        expect(sim.grantAdWithJade('qi_surge').ok, true);
      }
      expect(sim.grantAdWithJade('qi_surge').why, 'capped');
      expect(sim.s.jade, 440);
      sim.s.injuries.add(Injury(InjuryType.qiDeviation, 200));
      expect(sim.cureInjuries(), true);
      expect(sim.s.injuries, isEmpty);
      expect(sim.s.jade, 410);
      expect(sim.finishNowCost(0), isNull); // no job running
    });
  });

  test('save round-trip keeps cosmetics and event progress (eternal), old saves load with defaults', () {
    final sim = player(jade: 1000);
    sim.buyCosmetic('starfall');
    sim.equipCosmetic('starfall');
    sim.s.ev
      ..lanterns = 1240
      ..spins = 18;
    sim.s.ev.claimed.add(10);
    sim.s.cosm.tribWins = 4;
    final raw = SaveCodec.encode(sim.s, savedAt: now);
    final back = SaveCodec.decode(raw);
    expect(back.cosm.owned, contains('starfall'));
    expect(back.cosm.aura, 'starfall');
    expect(back.cosm.tribWins, 4);
    expect(back.ev.lanterns, 1240);
    expect(back.ev.spins, 18);
    expect(back.ev.claimed, [10]);
    expect(back.ev.startDay, sim.s.ev.startDay);
    expect(SaveCodec.eternalKeys, containsAll(['cosm', 'ev']));
    // an M1 save without the keys
    final old = sim.s.toJson()
      ..remove('cosm')
      ..remove('ev');
    final s = GameState.fromJson(old);
    expect(s.cosm.owned, isEmpty);
    expect(s.cosm.aura, 'realm');
    expect(s.ev.id, '');
  });
}
