// Economy (05-Monetization, M1-PLAN §5): Jade ledger, rewarded-ad grants and daily caps, entitlements,
// IAP grants (dedupe, first buy ×2, Starter Pack), the M1 Jade shop.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

const day = 86400000;
const t0 = 20000 * day + 3600000; // 01:00 UTC

Sim player({int realm = 3, int level = 1}) {
  var now = t0;
  final sim = Sim(GameState()
    ..realm = realm
    ..level = level
    ..bestLadder = ladderPos(realm, level)
    ..playSeconds = 3600)
    ..clock = () => now;
  sim.onLogin();
  return sim;
}

void main() {
  test('Jade: spends and grants are logged with reasons; a short balance spends nothing', () {
    final sim = player();
    sim.grantJade(50, 'test');
    expect(sim.spendJade(80, 'x'), false);
    expect(sim.spendJade(20, 'speedup'), true);
    expect(sim.s.jade, 30);
    expect([for (final e in sim.s.jadeLog) e['n']], [50, -20]);
    expect(sim.events.where((e) => e.type == 'jadeSpent').single.d['why'], 'speedup');
  });

  test('ads: 10-minute guardrail, daily caps per placement, reset at 00:00 UTC', () {
    final fresh = Sim(GameState()..playSeconds = 300);
    expect(fresh.adBlockReason('qi_surge'), 'locked');
    var now = t0;
    final sim = player()..clock = () => now;
    for (var i = 0; i < 3; i++) {
      expect(sim.grantAd('qi_surge').ok, true);
    }
    expect(sim.buffLeft('qi_surge'), 6 * 3600, reason: '2 h each, stacking to 6 h');
    expect(sim.grantAd('qi_surge').why, 'capped');
    expect(sim.adLeftToday('qi_surge'), 0);
    now += day; // next day after 00:00 UTC
    expect(sim.adLeftToday('qi_surge'), 3);
    expect(sim.adBlockReason('qi_surge'), 'full', reason: 'already 6 h of surge');
    expect(adPlacements.length, 6);
    expect({for (final p in adPlacements.values) p.id: p.dailyCap},
        {'offline_x2': 3, 'bt_bonus': null, 'dungeon_entry': 2, 'qi_surge': 3, 'speedup': 5, 'daily_chest': 1});
  });

  test('Qi Surge doubles Qi; the Monthly Card adds 10% and pays 100 Jade once per login day', () {
    var now = t0;
    final sim = player()..clock = () => now;
    final base = sim.qiRateNow;
    sim.grantAd('qi_surge');
    expect(sim.qiRateNow, closeTo(base * 2, 1e-9));
    sim.advance(2 * 3600 + 1);
    expect(sim.qiRateNow, closeTo(base, 1e-9));
    final r = sim.grantPurchase('monthly_card', 'GPA.1', expiresMs: now + 30 * day);
    expect(r.ok, true);
    expect(r.jade, 100);
    expect(sim.qiRateNow, closeTo(base * 1.1, 1e-9));
    expect(sim.claimMonthlyCard(), 0, reason: 'once a day');
    now += 2 * day; // a missed day is lost
    expect(sim.onLogin(), 100);
    expect(sim.s.jade, 200);
    expect(sim.monthlyDaysLeft, 28);
    now += 40 * day;
    expect(sim.monthlyActive, false);
    expect(sim.onLogin(), 0);
  });

  test('IAP: transaction dedupe, first buy ×2 on the base (never the bonus), Remove Ads instant', () {
    final sim = player();
    expect(sim.jadeForPack('jade_360'), 2 * 330 + 30);
    expect(sim.grantPurchase('jade_360', 'GPA.A').jade, 690);
    expect(sim.grantPurchase('jade_360', 'GPA.A').why, 'duplicate');
    expect(sim.grantPurchase('jade_360', 'GPA.B').jade, 360);
    expect(sim.firstBuyAvailable('jade_360'), false);
    expect(sim.firstBuyAvailable('jade_4600'), true);
    expect(sim.s.jade, 1050);
    expect(products.keys, containsAll(['remove_ads', 'immortal_cave', 'starter_pack', 'monthly_card', ...jadePackIds]));
    expect(sim.adsInstant, false);
    sim.grantPurchase('remove_ads', 'GPA.C');
    expect(sim.adsInstant, true);
    expect(sim.grantPurchase('nope', 'GPA.D').ok, false);
  });

  test('Starter Pack: Spirit robe, bracers and boots at your tier, 3 Mid Qi Gathering Pills, 300 Jade, once', () {
    final sim = player(realm: 4, level: 2);
    final r = sim.grantPurchase('starter_pack', 'GPA.S');
    expect(r.ok, true);
    expect(r.jade, 300);
    final gear = [for (final uid in r.gear) sim.itemByUid(uid)!];
    expect([for (final g in gear) g.defId], ['robe_t3', 'bracers_t3', 'boots_t3']);
    expect(gear.every((g) => g.rarity == Rarity.spirit), true);
    expect(sim.pillGrades('qi_gathering_pill'), [0, 3, 0, 0]);
    expect(sim.grantPurchase('starter_pack', 'GPA.S2').why, 'owned');
    // a restore on a fresh save grants the contents once
    final fresh = player();
    fresh.syncEntitlements(starterPack: true, immortalCave: true);
    expect(fresh.s.starterBought, true);
    expect(fresh.s.jade, 300);
    fresh.syncEntitlements(starterPack: true);
    expect(fresh.s.jade, 300);
  });

  test('Immortal Cave: offline cap 12 h and +1 worker; the offer guardrails', () {
    final sim = player(realm: 0);
    expect(sim.offlineCapNow, 8 * 3600);
    expect(sim.workerSlots, 1);
    sim.grantPurchase('immortal_cave', 'GPA.I');
    expect(sim.offlineCapNow, 12 * 3600);
    expect(sim.workerSlots, 2);
    expect(sim.simulateOffline(20 * 3600).seconds, 12 * 3600);
    var now = t0;
    final o = player()..clock = () => now;
    expect(o.starterOfferDue, false, reason: 'shown from day 2');
    now += day;
    expect(o.starterOfferDue, true);
    o.markStarterOfferShown();
    expect(o.starterOfferDue, false, reason: 'once a day');
    expect(o.offerPopupAllowed, false, reason: 'no other offer in the first 3 days');
    now += 3 * day;
    expect(o.offerPopupAllowed, true);
  });

  test('ad rewards: speed-up, dungeon entry, daily chest (day 2), +10% roll check, offline ×2 once', () {
    var now = t0;
    final sim = player()..clock = () => now;
    sim.startMining(0, 'copper_vein');
    expect(sim.grantAd('speedup', slot: 0).ok, true);
    expect(sim.count('copper_ore'), greaterThanOrEqualTo(180));
    expect(sim.grantAd('speedup', slot: 1).why, 'locked');
    expect(sim.grantAd('dungeon_entry', dungeon: 'd1').ok, true);
    expect(sim.dungeonEntriesLeft('d1'), dungeonFreeEntries + 1);
    expect(sim.adLeftToday('dungeon_entry'), 1);
    expect(sim.grantAd('daily_chest').why, 'locked', reason: 'day 2');
    now += day;
    final chest = sim.grantAd('daily_chest');
    expect(chest.ok, true);
    expect(chest.stones, 2000, reason: 'an hour of FE stone flow');
    expect(sim.grantAd('bt_bonus').why, 'locked', reason: 'no roll at FE 1');
    final gate = player(realm: 2, level: 9);
    expect(gate.grantAd('bt_bonus').ok, true);
    // offline ×2: spoils again (stones and stackables), once per summary
    final off = player(realm: 0);
    off.startMining(0, 'copper_vein');
    final sum = off.simulateOffline(3600);
    final ore = off.count('copper_ore'), st = off.s.stones;
    expect(off.grantAd('offline_x2', offline: sum).ok, true);
    expect(off.count('copper_ore'), ore + sum.itemsGained['copper_ore']!);
    expect(off.s.stones, st + sum.stonesGained);
    expect(off.grantAd('offline_x2', offline: sum).why, 'locked');
  });

  test('Jade shop (M1): Auto-Breakthrough 300, bag slots, dungeon entry, Pavilion refresh, speed-up 10', () {
    final sim = player(realm: 3, level: 1);
    sim.grantJade(1000, 'test');
    expect(sim.jadeShopPrice('auto_breakthrough'), 300);
    expect(sim.jadeShopBuy('auto_breakthrough'), true);
    expect(sim.s.autoBtOwned, true);
    expect(sim.jadeShopPrice('auto_breakthrough'), isNull);
    expect(sim.jadeShopBuy('bag_slots'), true);
    expect(sim.jadeShopBuy('dungeon_entry', dungeon: 'd1'), true);
    sim.startMining(0, 'copper_vein');
    expect(sim.jadeShopBuy('speedup', slot: 0), true);
    expect(sim.s.jade, 1000 - 300 - 100 - 20 - 10);
    expect([for (final e in sim.s.jadeLog) e['why']], ['test', 'auto_breakthrough', 'bag_slots', 'dungeon_entry', 'speedup']);
    expect(sim.jadeShopBuy('speedup', slot: 1), false);
  });
}
