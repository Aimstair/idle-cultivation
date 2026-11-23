// The Hub's status features (2026-11-23): the Active buffs list (14-UI-Tutorial §1.10), the launch event's
// lanterns window (13-Sect-Events §2) and the rename rule (05-Monetization "Name Talisman": the first rename
// after creation is free, then each uses one Name Talisman, only once the server took the name).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

const day = 86400000;
const t0 = 20000 * day + 3600000; // 01:00 UTC
int now = t0;

Sim player({int jade = 0}) {
  now = t0;
  return Sim(GameState()
    ..realm = 4
    ..level = 4
    ..bestLadder = ladderPos(4, 4)
    ..jade = jade)
    ..clock = () => now;
}

void main() {
  group('active buffs', () {
    test('nothing running: no buffs, no debuffs', () {
      final sim = player();
      expect(sim.activeBuffs, isEmpty);
      expect(sim.activeDebuffs, isEmpty);
    });

    test('pill, meal, boost, bath and Monthly Card, soonest to end first, with their effects', () {
      final sim = player();
      sim.s.buffs
        ..['qi_gathering_pill'] = 12 * 60
        ..['meal:eel_soup'] = 48 * 60
        ..['qi_surge'] = 2 * 3600
        ..['fortune_charm'] = 30 * 60;
      sim.s.buffPow['meal:eel_soup'] = 1;
      sim.s
        ..bath = 'medicinal_bath'
        ..bathLeft = 18 * 60
        ..monthlyUntilMs = now + 21 * day;
      final b = sim.activeBuffs;
      expect([for (final x in b) x.id], ['qi_gathering_pill', 'medicinal_bath', 'fortune_charm', 'eel_soup', 'qi_surge', 'monthly_card']);
      expect([for (final x in b) x.source], [BuffSource.pill, BuffSource.bath, BuffSource.boost, BuffSource.meal, BuffSource.boost, BuffSource.card]);
      final pill = b.first.effects.single;
      expect((pill.stat, pill.value, pill.mult), ('qi', .5, false));
      final bath = b[1].effects.single;
      expect((bath.stat, bath.value, bath.mult), ('temper', 3.0, true));
      expect(b[2].effects.single.stat, 'stones');
      expect(b[3].effects.single.stat, 'atk');
      expect(b[3].effects.single.value, closeTo(.15, 1e-9));
      expect((b[4].effects.single.stat, b[4].effects.single.value), ('qi', qiSurgeMult));
      expect(b.last.secondsLeft, closeTo(21 * 86400, 1));
      expect(b.last.effects.single.value, monthlyCardQi);
      expect(b.every((x) => !x.debuff), true);
    });

    test('a pill taken from the bag shows with its grade-scaled power; ended buffs drop out', () {
      final sim = player();
      sim.addItem('strength_pill');
      expect(sim.useConsumable('strength_pill'), true);
      final b = sim.activeBuffs.single;
      expect((b.id, b.source, b.effects.single.stat), ('strength_pill', BuffSource.pill, 'atk'));
      expect(b.secondsLeft, 3600);
      sim.s.buffs['strength_pill'] = 0;
      expect(sim.activeBuffs, isEmpty);
      sim.s.monthlyUntilMs = now - 1; // the card ran out
      expect(sim.activeBuffs, isEmpty);
    });

    test('injuries are a separate debuff list, one row per type with its stacks and the last to heal', () {
      final sim = player();
      sim.s.injuries
        ..add(Injury(InjuryType.qiDeviation, 184))
        ..add(Injury(InjuryType.qiDeviation, 241))
        ..add(Injury(InjuryType.internalInjury, 90));
      expect(sim.activeBuffs, isEmpty);
      final d = sim.activeDebuffs;
      expect([for (final x in d) (x.id, x.stacks, x.secondsLeft)], [('qiDeviation', 2, 241.0), ('internalInjury', 1, 90.0)]);
      expect(d.every((x) => x.debuff), true);
    });
  });

  group('event lanterns on the Hub', () {
    test('hang from the first event day to the last, not before or after', () {
      addTearDown(Tunables.reset);
      final start = DateTime.fromMillisecondsSinceEpoch((20002) * day, isUtc: true);
      Tunables.apply({'event_start_yyyymmdd': start.year * 10000 + start.month * 100 + start.day, 'event_days': 14});
      final sim = player();
      expect(sim.hubLanterns, false); // two days before launch
      now = 20002 * day + dailyResetHourUtc * 3600000; // the launch day's reset
      expect(sim.hubLanterns, true);
      now = (20002 + 14) * day - 1; // the last moment of day 14
      expect(sim.hubLanterns, true);
      now = (20002 + 14) * day; // the event is over
      expect(sim.hubLanterns, false);
    });
  });

  group('rename rule', () {
    test('the first rename is free, the next needs a Name Talisman', () {
      final sim = player(jade: 400);
      sim.s.name = 'Lin Yue';
      expect(sim.renameCost, RenameCost.free);
      expect(sim.applyRename('Bai Lan'), true);
      expect((sim.s.name, sim.s.freeRenameUsed, sim.s.nameTalismans, sim.s.jade), ('Bai Lan', true, 0, 400));
      // no free rename left and no talisman: refused, nothing changes
      expect(sim.renameCost, RenameCost.buy);
      expect(sim.canRename, false);
      expect(sim.applyRename('Mo Chen'), false);
      expect(sim.s.name, 'Bai Lan');
      // the same name again costs nothing
      expect(sim.applyRename('Bai Lan'), true);
      expect(sim.s.freeRenameUsed, true);
    });

    test('a Name Talisman costs 150 Jade in the Jade shop and is used by one rename', () {
      final sim = player(jade: 320);
      sim.s
        ..name = 'Lin Yue'
        ..freeRenameUsed = true;
      expect(sim.jadeShopPrice('name_talisman'), nameTalismanJade);
      expect(nameTalismanJade, 150);
      expect(sim.jadeShopBuy('name_talisman'), true);
      expect((sim.s.jade, sim.s.nameTalismans), (170, 1));
      expect(sim.jadeShopBuy('name_talisman'), true);
      expect(sim.jadeShopBuy('name_talisman'), false); // 20 Jade left
      expect((sim.s.jade, sim.s.nameTalismans), (20, 2));
      expect(sim.renameCost, RenameCost.talisman);
      expect(sim.applyRename('Mo Chen', hanzi: '墨尘'), true);
      expect((sim.s.name, sim.s.nameHanzi, sim.s.nameTalismans), ('Mo Chen', '墨尘', 1));
    });

    test('the item is used only on success: a refused name keeps the free rename and the talismans', () {
      // the app calls applyRename only after the server accepted the name (f56_leaderboards.dart _saveName);
      // a refused or offline answer never reaches it, so nothing is spent
      final sim = player();
      sim.s.name = 'Lin Yue';
      Future<String?> server(String n) async => n == 'Bad Word' ? 'blocked' : null;
      Future<void> rename(String n) async {
        if (!sim.canRename) return;
        if (await server(n) == null) sim.applyRename(n);
      }

      return () async {
        await rename('Bad Word');
        expect((sim.s.name, sim.s.freeRenameUsed), ('Lin Yue', false));
        await rename('Bai Lan');
        expect((sim.s.name, sim.s.freeRenameUsed), ('Bai Lan', true));
        sim.s.nameTalismans = 1;
        await rename('Bad Word');
        expect(sim.s.nameTalismans, 1);
        await rename('Mo Chen');
        expect((sim.s.name, sim.s.nameTalismans), ('Mo Chen', 0));
      }();
    });

    test('the free-rename flag and the talismans are saved, kept through Rebirth, optional in old saves', () {
      final sim = player();
      sim.s
        ..freeRenameUsed = true
        ..nameTalismans = 3;
      expect(SaveCodec.eternalKeys, containsAll(['rnFree', 'nameTal']));
      final back = SaveCodec.decode(SaveCodec.encode(sim.s, savedAt: now));
      expect((back.freeRenameUsed, back.nameTalismans), (true, 3));
      final old = sim.s.toJson()
        ..remove('rnFree')
        ..remove('nameTal');
      final s = GameState.fromJson(old);
      expect((s.freeRenameUsed, s.nameTalismans), (false, 0));
    });
  });
}
