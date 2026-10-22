import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

void main() {
  const h6 = 6 * 3600 * 1000;
  final t0 = (1760000000000 ~/ h6) * h6 + 1000; // just after a stock turn

  test('Sword Pavilion: MO 5 base stock (Mortal Jian, Saber, Greatsword of your tier), rotating from QS 1', () {
    var now = t0;
    final mo4 = Sim(GameState()..level = 4)..clock = () => now;
    expect(mo4.pavilionUnlocked, false);
    expect(mo4.pavilionStock, isEmpty);
    final sim = Sim(GameState()..level = 5)..clock = () => now;
    final stock = sim.pavilionStock;
    expect(stock.length, 3, reason: 'rotating stock opens at Qi Sea 1');
    expect([for (final o in stock) o.item.def.swordType], ['jian', 'saber', 'great']);
    expect(stock.every((o) => o.always && o.item.rarity == Rarity.mortal && o.price == 100), true);
    sim.s.realm = 2;
    final s2 = sim.pavilionStock;
    expect(s2.length, 6);
    for (final o in s2.skip(3)) {
      expect(o.always, false);
      expect(o.item.rarity == Rarity.spirit || o.item.rarity == Rarity.earth, true);
      expect(['jian', 'saber'], contains(o.item.def.swordType));
      expect(o.item.affixes.length, greaterThanOrEqualTo(1), reason: 'affixes rolled before buying');
      expect(o.price, o.item.rarity == Rarity.spirit ? 600 : 3000);
    }
    // prices at T3 (×49; doubled 2026-10-22): Mortal 4,900 · Spirit 29,400 · Earth 147,000
    sim.s.realm = 4;
    final s3 = sim.pavilionStock;
    expect(s3.first.item.defId, 'thunder_crystal_jian');
    expect(s3.first.price, 4900);
    for (final o in s3.skip(3)) {
      expect(o.price, o.item.rarity == Rarity.spirit ? 29400 : 147000);
    }
  });

  test('Rotation every 6 h; Refresh now costs 20 Jade, 3 a day; buying', () {
    var now = t0;
    final sim = Sim(GameState()
      ..realm = 2
      ..level = 1)
      ..clock = () => now;
    final a = [for (final o in sim.pavilionStock) o.item.stats['dmg']];
    now += 3600 * 1000;
    expect([for (final o in sim.pavilionStock) o.item.stats['dmg']], a, reason: 'same stock within the period');
    expect(sim.pavilionNextRefreshMs, (t0 ~/ h6 + 1) * h6);
    now = (t0 ~/ h6 + 1) * h6 + 5;
    final b = [for (final o in sim.pavilionStock) o.item.stats['dmg']];
    expect(b, isNot(equals(a)), reason: 'new stock after 6 h');
    sim.s.jade = 100;
    final rot = [for (final o in sim.pavilionStock.skip(3)) o.item.affixes.toString()];
    expect(sim.refreshPavilion(), true);
    expect(sim.s.jade, 80);
    expect([for (final o in sim.pavilionStock.skip(3)) o.item.affixes.toString()], isNot(equals(rot)));
    expect(sim.refreshPavilion(), true);
    expect(sim.refreshPavilion(), true);
    expect(sim.refreshPavilion(), false, reason: 'max 3 a day');
    expect(sim.pavilionRefreshesToday, 3);
    // buy a rotating sword: it sells out; an always-in-stock one is replaced
    final o = sim.pavilionStock[3];
    expect(sim.buyPavilion(3), false, reason: 'not enough stones');
    expect(sim.pavilionShort(o), o.price);
    sim.s.stones = 10000;
    expect(sim.buyPavilion(3), true);
    expect(sim.pavilionStock[3].sold, true);
    expect(sim.buyPavilion(3), false);
    expect(sim.s.bag.last.affixes, o.item.affixes, reason: 'you get what the card showed');
    expect(sim.s.bag.last.src, 'Sword Pavilion');
    expect(sim.buyPavilion(0), true);
    expect(sim.pavilionStock[0].sold, false);
    expect(sim.s.stones, closeTo(10000 - o.price - 100, 1e-6));
  });
}
