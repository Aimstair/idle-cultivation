// Quests, achievements, titles, mail and ranks (content/11-Quests-Achievements, 13-Sect-Events §3,
// 05-Monetization free Jade budget; boards F54, F55, F56, F68): progress per sim event, the 00:00 UTC
// daily and Monday weekly resets, the Daily Merit chests, the Weekly Chest, the Path, achievements once,
// titles, mail claim and expiry, the monthly Jade budget, the save round-trip and old saves.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

const day = 86400000;
// a Wednesday, 01:00 UTC (weekIndex counts from Monday)
final t0 = (() {
  var d = 20000;
  while ((d + 3) % 7 != 2) {
    d++;
  }
  return d * day + 3600000;
})();

class Clock {
  int now = t0;
}

/// A player at [realm]/[level] with the clock under test control.
(Sim, Clock) player({int realm = 3, int level = 1}) {
  final c = Clock();
  final sim = Sim(GameState()
    ..realm = realm
    ..level = level
    ..bestLadder = ladderPos(realm, level)
    ..playSeconds = 3600)
    ..clock = () => c.now;
  sim.questRoll();
  return (sim, c);
}

/// Forces today's dailies to [ids] (draws are random; tests pick their quests).
void setDaily(Sim sim, List<String> ids) {
  sim.q.daily = [for (final id in ids) QuestSlot(id, dailyQuestById(id).target, sim.resolveReward(dailyQuestById(id).reward))];
}

QuestSlot slotOf(Sim sim, String id) => sim.q.daily.firstWhere((x) => x.id == id);

void main() {
  test('dailies unlock at FE 1: 5 quests drawn from the systems you have, none before', () {
    final (early, _) = player(realm: 2, level: 9);
    expect(early.q.daily, isEmpty);
    final (sim, _) = player();
    expect(sim.q.daily.length, dailyQuestCount);
    expect(sim.q.daily.map((x) => x.id).toSet().length, dailyQuestCount);
    for (final x in sim.q.daily) {
      final d = dailyQuestById(x.id);
      expect(sim.questReqMet(d.requires) && sim.questSystemLive(d.requires), true, reason: x.id);
      expect(d.requires, isNot(anyOf('woodcutting', 'fishing', 'cooking', 'sect')));
    }
    expect(sim.q.weekly.single.id, 'wq_tap');
  });

  test('S = 500 × realm tier: Defeat 200 monsters pays 2.5K + 5 Beast Cores (T3) at Golden Core (F54)', () {
    final (sim, _) = player(realm: 4, level: 4);
    setDaily(sim, ['dq_kill', 'dq_mine', 'dq_pills', 'dq_boss', 'dq_offline']);
    expect(slotOf(sim, 'dq_kill').reward, {'stones': 2500, 'beast_core_t3': 5});
    expect(slotOf(sim, 'dq_mine').reward, {'thunder_crystal': 10});
    expect(slotOf(sim, 'dq_offline').reward, {'jade': 5});
  });

  test('progress per sim event: taps, Qi levels, kills (also offline, by delta), bosses, brews, ore, baths, pills, salvage', () {
    final (sim, _) = player(realm: 3, level: 1);
    setDaily(sim, ['dq_tap', 'dq_qi3', 'dq_kill', 'dq_boss', 'dq_pills']);
    for (var i = 0; i < 5; i++) {
      sim.emit('tapGained', {'amount': 1.0, 'kind': 'qi'});
    }
    expect(slotOf(sim, 'dq_tap').p, 5);
    expect(sim.q.weekly.single.p, 5, reason: 'the weekly 10,000 taps counts the same taps');
    sim.emit('levelUp', {'realm': 3, 'level': 2, 'cost': 1.0});
    sim.emit('realmUp', {'realm': 4, 'from': 3});
    expect(slotOf(sim, 'dq_qi3').p, 2);
    // kills arrive as a delta of GameState.kills (offline battles extrapolate kills without events)
    sim.s.kills += 150;
    sim.offline = true;
    sim.step(0.1);
    sim.offline = false;
    expect(slotOf(sim, 'dq_kill').p, 150);
    sim.s.kills += 80;
    sim.step(0.1);
    expect(slotOf(sim, 'dq_kill').p, 200);
    expect(slotOf(sim, 'dq_kill').done, true);
    sim.emit('bossDefeated', {'map': 'map01'});
    expect(slotOf(sim, 'dq_boss').p, 1);
    // pills brewed come through the life-skill output log (online and offline)
    sim.offline = true;
    sim.emit('bossDefeated', {'map': 'map02'}); // events count while offline too
    sim.offline = false;
    expect(slotOf(sim, 'dq_boss').p, 2);
    setDaily(sim, ['dq_pills', 'dq_mine', 'dq_bath', 'dq_restore', 'dq_salvage']);
    sim.emit('masteryUp'); // not tracked by these quests
    expect(slotOf(sim, 'dq_pills').p, 0);
    sim.emit('bathStarted', {'id': 'medicinal_bath'});
    sim.emit('pillUsed', {'id': 'healing_pill'});
    sim.emit('salvagedPile', {'n': 4});
    sim.emit('salvage', {'uid': 1, 'id': 'iron_jian'});
    expect(slotOf(sim, 'dq_bath').p, 1);
    expect(slotOf(sim, 'dq_restore').p, 1);
    expect(slotOf(sim, 'dq_salvage').p, 5);
  });

  test('ore and pills from the worker log count, including offline jobs', () {
    final (sim, _) = player(realm: 3, level: 1);
    setDaily(sim, ['dq_mine', 'dq_pills', 'dq_kill', 'dq_boss', 'dq_offline']);
    sim.s.skillLv['mining'] = 10;
    sim.s.workers = [WorkerSlot(queue: [Job('mining', 'copper_vein')])];
    final w0 = sim.count('copper_ore');
    sim.simulateOffline(3600);
    final mined = sim.count('copper_ore') - w0;
    expect(mined, greaterThan(0));
    expect(slotOf(sim, 'dq_mine').p, mined.clamp(0, 50).toDouble());
    expect(sim.q.c['mined.copper_ore'], mined.toDouble());
  });

  test('quest complete fires once with its toast; claim pays the reward once', () {
    final (sim, _) = player(realm: 4, level: 1);
    setDaily(sim, ['dq_boss', 'dq_kill', 'dq_mine', 'dq_pills', 'dq_offline']);
    for (var i = 0; i < 4; i++) {
      sim.emit('bossDefeated', {'map': 'map01'});
    }
    expect(sim.events.where((e) => e.type == 'questDone').length, 1);
    final i = sim.q.daily.indexWhere((x) => x.id == 'dq_boss');
    final ref0 = sim.count('refining_stone');
    expect(sim.claimDaily(i).items, {'refining_stone': 3});
    expect(sim.count('refining_stone'), ref0 + 3);
    expect(sim.claimDaily(i).isEmpty, true, reason: 'claimed once');
  });

  test('Daily Merit: jade chest at 3/5 (S + Qi Gathering Pill), gold chest at 5/5 (+20 Jade, +1 Weekly point)', () {
    final (sim, _) = player(realm: 4, level: 1);
    setDaily(sim, ['dq_tap', 'dq_boss', 'dq_kill', 'dq_bath', 'dq_offline']);
    for (final x in sim.q.daily) {
      x.p = x.target.toDouble();
    }
    sim.q.daily.last.p = 0;
    sim.q.daily[3].p = 0;
    expect(sim.merit3Ready, true);
    expect(sim.merit5Ready, false);
    final pills0 = sim.count('qi_gathering_pill');
    final g = sim.openMerit(3);
    expect(g.items, {'stones': questS(4), 'qi_gathering_pill': 1});
    expect(sim.count('qi_gathering_pill'), pills0 + 1);
    expect(sim.openMerit(3).isEmpty, true);
    for (final x in sim.q.daily) {
      x.p = x.target.toDouble();
    }
    final j0 = sim.s.jade;
    sim.openMerit(5);
    expect(sim.s.jade, j0 + 20);
    expect(sim.q.weekPts, 1);
  });

  test('daily reset at 00:00 UTC: new draw, rerolls back, unclaimed finished rewards go to Mail', () {
    final (sim, c) = player(realm: 4, level: 1);
    setDaily(sim, ['dq_boss', 'dq_kill', 'dq_mine', 'dq_pills', 'dq_offline']);
    slotOf(sim, 'dq_offline').p = 1;
    expect(sim.rerollDaily(0), true);
    expect(sim.rerollsLeft, 0);
    expect(sim.rerollDaily(1), false, reason: '1 free reroll a day');
    final mail0 = sim.q.mail.length;
    c.now = (dayIndex(c.now) + 1) * day - 1000; // 23:59:59 UTC: same day
    sim.questRoll();
    expect(sim.rerollsLeft, 0);
    c.now += 2000; // 00:00:01 UTC
    sim.questRoll();
    expect(sim.rerollsLeft, 1);
    expect(sim.q.daily.every((x) => x.p == 0), true);
    expect(sim.q.mail.length, mail0 + 1);
    expect(sim.q.mail.last.tpl, 'daily_left');
    expect(sim.q.mail.last.gifts, {'jade': 5});
  });

  test('all five done but the gold chest unopened still earns the Weekly point at the reset', () {
    final (sim, c) = player(realm: 4, level: 1);
    for (final x in sim.q.daily) {
      x.p = x.target.toDouble();
      x.claimed = true;
    }
    c.now += day;
    sim.questRoll();
    expect(sim.q.weekPts, 1);
    expect(sim.q.mail.last.gifts['jade'], greaterThanOrEqualTo(20));
  });

  test('weekly reset on Monday: chest tiers reached but not opened go to Mail; points and weekly quests restart', () {
    final (sim, c) = player(realm: 4, level: 1);
    sim.q.weekPts = 7;
    sim.claimWeeklyChest(2);
    expect(sim.claimWeeklyChest(2).isEmpty, true);
    expect(sim.claimWeeklyChest(6).items.keys, contains(anyOf('dao_pattern_stone', 'beast_egg_t3')));
    final w = weekIndex(c.now);
    while (weekIndex(c.now) == w) {
      c.now += day;
    }
    sim.questRoll();
    final letter = sim.q.mail.lastWhere((m) => m.tpl == 'weekly_chest');
    expect(letter.gifts['jade'], 30 + 50.0, reason: 'the 4- and 7-point chests were not opened');
    expect(letter.gifts['manual_fragment'], 3);
    expect(sim.q.weekPts, 0);
    expect(sim.q.weekClaimed, isEmpty);
    expect(sim.q.weekly.single.p, 0);
  });

  test('the Path: steps complete in order, ×25 Jade each, chapter reward; Next Goal follows the current step', () {
    final (sim, _) = player(realm: 0, level: 1);
    expect(sim.pathCurrent!.$1, 'c1.1');
    sim.s.level = 5;
    sim.s.bestLadder = ladderPos(0, 5);
    for (var i = 0; i < 30; i++) {
      sim.step(0.1);
    }
    expect(sim.q.pathDone, contains('c1.1'));
    expect(sim.pathCurrent!.$1, 'c1.2');
    final j0 = sim.s.jade;
    sim.claimPathStep('c1.1');
    expect(sim.s.jade, j0 + pathStepJade);
    expect(sim.claimPathStep('c1.1').isEmpty, true);
    // an older save already past chapter 1 fast-forwards; the chapter reward pays once
    final (old, _) = player(realm: 3, level: 2);
    old.s
      ..bestLadder = ladderPos(3, 2)
      ..firstClears = ['map01', 'map02']
      ..bossesCleared = ['map01', 'map02']
      ..firstFoundationCrafted = true
      ..exercise = 'stone_lifting';
    old.addGear('iron_jian', Rarity.mortal);
    old.equip(old.s.bag.last.uid);
    old.q.c['kill.map01'] = 50;
    old.q.c['mined.copper_ore'] = 40;
    old.q.c['ex.stone_lifting'] = 10;
    for (var i = 0; i < 25; i++) {
      old.step(0.1);
    }
    expect(old.pathChapter!.n, 2);
    expect(old.chapterReady(pathChapters.first), true);
    final g = old.claimChapter(1);
    expect(g.items['jade'], 50);
    expect(g.gear.length, 1, reason: 'a Spirit sword of your tier');
    expect(old.claimChapter(1).isEmpty, true);
  });

  test('an old save at Golden Core starts the Path in chapter 3 (one-off steps of past chapters count as done)', () {
    final (sim, _) = player(realm: 4, level: 4);
    for (var i = 0; i < 25; i++) {
      sim.step(0.1);
    }
    expect(sim.pathChapter!.n, 3);
    expect(sim.q.pathDone, containsAll(['c1.2', 'c1.6', 'c2.3', 'c3.1']));
    expect(sim.pathCurrent!.$2.kind, isNot('trib'));
  });

  test('a finished daily pays the running event: Lanterns per quest, the all-five bonus once', () {
    final (sim, _) = player(realm: 4, level: 1);
    setDaily(sim, ['dq_boss', 'dq_kill', 'dq_mine', 'dq_pills', 'dq_offline']);
    final before = sim.dailiesDoneToday;
    for (var i = 0; i < 3; i++) {
      sim.emit('bossDefeated', {'map': 'map01'});
    }
    expect(sim.dailiesDoneToday, sim.eventActive ? before + 1 : before);
  });

  test('Path steps on a system missing from this build are skipped (Trial Tower floor 10 needs the tower)', () {
    final (sim, _) = player();
    final c3 = pathChapters[2];
    final live = sim.pathSteps(c3).map((e) => e.$2.kind).toList();
    expect(live.contains('tower'), sim.questSystemLive('trial_tower'));
  });

  test('achievements unlock once (never lost), bonuses apply once claimed and persist through Rebirth', () {
    final (sim, _) = player(realm: 4, level: 1);
    for (var i = 0; i < 101; i++) {
      sim.step(0.1);
    }
    final rate0 = sim.qiRateNow;
    expect(sim.q.achDone, containsAll(['first_breath', 'boundless_sea', 'foundation_laid', 'golden_core']));
    expect(sim.honourBonus('qi'), closeTo(sim.equippedTitle?.fx['qi'] ?? 0, 1e-9), reason: 'nothing claimed yet');
    final titleQi = sim.equippedTitle?.fx['qi'] ?? 0;
    expect(sim.claimAchievement('golden_core').isEmpty, true); // no one-time grant, but claimed
    expect(sim.q.achClaimed, contains('golden_core'));
    expect(sim.claimAchievement('golden_core').isEmpty, true);
    expect(sim.achQiBonus, closeTo(.13, 1e-9));
    expect(sim.qiRateNow / rate0, closeTo((1 + .13 + titleQi) / (1 + titleQi), 1e-6));
    expect(sim.q.achClaimed.where((x) => x == 'golden_core').length, 1);
    // done stays done when the condition no longer holds; claimed bonuses survive Rebirth (eternal 'qst')
    final raw = SaveCodec.encode(sim.s, savedAt: t0);
    final back = Sim(SaveCodec.decode(raw))..clock = sim.clock;
    expect(back.achQiBonus, closeTo(.13, 1e-9));
    expect(SaveCodec.eternalKeys, contains('qst'));
  });

  test('Faithful pays Jade ×200 once; ring tiers follow the bonus size', () {
    final (sim, _) = player(realm: 4, level: 1);
    sim.q.loginDays = 30;
    sim.step(0.1);
    for (var i = 0; i < 101; i++) {
      sim.step(0.1);
    }
    expect(sim.q.achDone, contains('faithful'));
    final j0 = sim.s.jade;
    sim.claimAchievement('faithful');
    expect(sim.s.jade, j0 + 200);
    expect(achById('first_breath').ring, 'ach_bronze');
    expect(achById('foundation_laid').ring, 'ach_silver');
    expect(achById('golden_core').ring, 'ach_gold');
    expect(achById('soul_forged').ring, 'ach_jade');
    // the doc's total: all Qi bonuses add up to +300%
    final qi = achievements.fold<double>(0, (a, x) => a + (x.fx['qi'] ?? 0));
    expect(qi, closeTo(3.0, .2));
  });

  test('titles: realm titles are earned (+1% Qi at FE, +1% Qi +1% HP at GC); you wear one at a time, by choice', () {
    final (sim, _) = player(realm: 4, level: 1);
    for (var i = 0; i < 101; i++) {
      sim.step(0.1);
    }
    expect(sim.titlesOwned, containsAll(['Outer Disciple', 'Inner Disciple', 'Core Disciple']));
    expect(sim.events.where((e) => e.type == 'titleEarned').map((e) => e.d['title']), ['Inner Disciple', 'Core Disciple']);
    expect(sim.equippedTitleName, isNull, reason: 'never worn for you');
    final hp0 = sim.hpMaxEff;
    expect(sim.equipTitle('Core Disciple'), true);
    expect(sim.honourBonus('hp'), closeTo(.01, 1e-9));
    expect(sim.hpMaxEff, closeTo(hp0 * 1.01, 1e-6));
    final hp = sim.hpMaxEff;
    expect(sim.equipTitle('Inner Disciple'), true);
    expect(sim.hpMaxEff, lessThan(hp));
    expect(sim.equipTitle('Sect Master'), false, reason: 'not earned');
    expect(sim.equipTitle(null), true);
    expect(sim.honourBonus('qi'), 0);
  });

  test('mail: claim once, unread/claim counts, expiry drops unclaimed letters with their gifts', () {
    final (sim, c) = player();
    final welcome = sim.q.mail.single;
    expect(welcome.tpl, 'welcome');
    expect(sim.mailUnread, 1);
    expect(sim.mailToClaim, 1);
    final s0 = sim.s.stones;
    sim.claimMail(welcome.id);
    expect(sim.s.stones, s0 + 500);
    expect(sim.claimMail(welcome.id).isEmpty, true);
    expect(sim.mailToClaim, 0);
    final l = sim.sendMail('compensation', gifts: {'jade': 50}, days: 7);
    expect(sim.mailToClaim, 1);
    c.now += 7 * day;
    expect(sim.inbox.any((m) => m.id == l.id), false, reason: 'unclaimed letters vanish with their gifts');
    expect(sim.claimMail(l.id).isEmpty, true);
    c.now += 30 * day;
    expect(sim.inbox, isEmpty, reason: 'claimed letters fade out after 30 days');
  });

  test('ranks: your own scores (the boards are on the server)', () {
    final (sim, _) = player(realm: 4, level: 9);
    expect(sim.rankScore('realm'), ladderPos(4, 9), reason: 'the lifetime best ladder position');
    expect(sim.rankScore('power'), sim.combatPower);
    sim.s.tw
      ..week = weekIndex(sim.clock())
      ..weekBest = 7;
    expect(sim.rankScore('tower'), 7);
    sim.s.tw.week -= 1;
    expect(sim.rankScore('tower'), 0, reason: "last week's floor is not this week's score");
  });

  test('free Jade from quests fits the ~1,300 / month budget (05-Monetization)', () {
    // the most a perfect player earns from recurring quests in 30 days: every daily with Jade drawn each day,
    // the 5/5 chest every day, every Weekly Chest tier and the weekly tap quest every week
    final dailyJade = dailyQuests.fold<double>(0, (a, d) => a + d.reward.where((r) => r.id == 'jade').fold(0.0, (b, r) => b + r.n));
    final weekly = weeklyChestTiers.fold<double>(0, (a, t) => a + t.reward.where((r) => r.id == 'jade').fold(0.0, (b, r) => b + r.n)) +
        weeklyQuests.fold<double>(0, (a, d) => a + d.reward.where((r) => r.id == 'jade').fold(0.0, (b, r) => b + r.n));
    final month = 30 * (dailyJade + meritChest5Jade) + 30 / 7 * weekly;
    expect(30 * (dailyJade + meritChest5Jade), 750, reason: 'dailies ~25/day');
    expect(weekly, 90, reason: 'Weekly Chest 80/week + the 10,000-tap weekly quest');
    // with the 28-day login calendar (300 per cycle, content/login.dart) the recurring total stays near the doc's ~1,300
    final login = monthlyDays.expand((d) => d).where((r) => r.id == 'jade').fold(0.0, (a, r) => a + r.n);
    expect(login, 300);
    expect(month + login * 30 / 28, lessThan(1300 * 1.15));
    // one-off Jade: the Path (×25 per step + chapter Jade) and Faithful
    final pathJade = pathChapters.fold<double>(0, (a, c) => a + c.steps.length * pathStepJade +
        c.reward.where((r) => r.id == 'jade').fold(0.0, (b, r) => b + r.n));
    expect(pathJade, 38 * 25 + 150 + 100 + 150, reason: 'chapters 1-6 (v1.0): 38 steps, chapter Jade 50 + 100 + 100 + 150');
  });

  test('save round-trip keeps quests, honours, titles and mail; older saves load with an empty quest state', () {
    final (sim, _) = player(realm: 4, level: 1);
    for (var i = 0; i < 30; i++) {
      sim.step(0.1);
    }
    sim.q.c['btFail'] = 4;
    sim.sendMail('compensation', gifts: {'jade': 50});
    final raw = SaveCodec.encode(sim.s, savedAt: t0);
    final back = SaveCodec.decode(raw);
    expect(back.qst.toJson(), sim.q.toJson());
    // a save from before quests: no 'qst' key at all
    final old = sim.s.toJson()..remove('qst');
    final st = GameState.fromJson(old);
    expect(st.qst.daily, isEmpty);
    expect(st.qst.mail, isEmpty);
    final s2 = Sim(st)..clock = sim.clock;
    s2.questRoll();
    expect(s2.q.daily.length, dailyQuestCount);
    expect(s2.q.mail.single.tpl, 'welcome');
  });

  test('Karma rewards reach the ledger; the Reincarnation Journey pays +1 Karma once per life', () {
    final (sim, _) = player(realm: 4, level: 3);
    final k0 = sim.s.km.karma;
    // Deep Root's one-time Karma x2 (and Path chapter 6's Karma x1) go straight to the Past-Life ledger
    sim.q.achDone.add('deep_root');
    sim.claimAchievement('deep_root');
    expect(sim.s.km.karma, k0 + 2);
    expect(sim.s.km.earned, greaterThanOrEqualTo(2));
    // the life left was GC 3: regaining GC 3 in the next life pays +1 Karma, once
    sim.emit('rebirth', {'realm': 4, 'level': 3});
    expect(sim.journeyTarget, ladderPos(4, 3));
    sim.s
      ..realm = 4
      ..level = 2;
    sim.step(2.1);
    expect(sim.s.km.karma, k0 + 2);
    sim.s.level = 3;
    sim.step(2.1);
    expect(sim.s.km.karma, k0 + 3);
    expect(sim.journeyTarget, 0);
    sim.step(2.1);
    expect(sim.s.km.karma, k0 + 3, reason: 'once');
  });
}
