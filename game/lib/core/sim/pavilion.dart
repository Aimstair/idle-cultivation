// Sword Pavilion (board F53, content/05-Equipment "Sword Pavilion", 14-UI-Tutorial §2.7):
// Mortal Jian, Saber and Greatsword of your tier always in stock (MO 5), plus 3 rotating Spirit (80%) or
// Earth (20%) Jian/Saber from Qi Sea 1, with their affixes rolled before you buy. Stock turns every 6 h;
// Refresh now costs 20 Jade, 3 a day. Spirit Stones only.
part of '../sim.dart';

class PavilionOffer {
  final int index; // slot index for buyPavilion
  final Item item; // pre-rolled (stats and affixes shown before buying)
  final double price;
  final bool always, sold;
  const PavilionOffer(this.index, this.item, this.price, this.always, this.sold);
}

extension SimPavilion on Sim {
  bool get pavilionUnlocked => s.realm > pavilionRealm || s.level >= pavilionLevel;
  bool get pavilionRotatingUnlocked => s.realm >= pavilionRotatingRealm;

  int get _pavPeriodNow => clock() ~/ (pavilionPeriodSeconds * 1000);

  /// When the rotating stock next turns (ms since epoch).
  int get pavilionNextRefreshMs => (_pavPeriodNow + 1) * pavilionPeriodSeconds * 1000;

  double pavilionPriceOf(Item it) => pavilionPrice[it.rarity]! * math.pow(tierCostGrowth, math.max(1, it.def.tier) - 1);

  Item _pavRoll(String type, Rarity r, int tier) {
    final id = switch (type) { 'saber' => saberByTier, 'great' => greatswordByTier, _ => jianByTier }[tier - 1];
    return makeGear(id, r, src: ct('src.pavilion', 'Sword Pavilion'));
  }

  Item _pavRotating(int tier) {
    final r = s.rng.chance(pavilionEarthShare) ? Rarity.earth : Rarity.spirit;
    return _pavRoll(s.rng.chance(0.5) ? 'jian' : 'saber', r, tier);
  }

  void _pavRollAll() {
    final tier = tierOfRealm(s.realm);
    s.pavTier = tier;
    s.pavPeriod = _pavPeriodNow;
    s.pavStock = [for (final t in pavilionAlwaysTypes) _pavRoll(t, Rarity.mortal, tier)];
    if (pavilionRotatingUnlocked) {
      for (var i = 0; i < pavilionRotatingSlots; i++) {
        s.pavStock.add(_pavRotating(tier));
      }
    }
    s.pavSold = List.filled(s.pavStock.length, false, growable: true);
  }

  void _ensurePavilion() {
    final want = pavilionAlwaysTypes.length + (pavilionRotatingUnlocked ? pavilionRotatingSlots : 0);
    if (s.pavPeriod != _pavPeriodNow || s.pavTier != tierOfRealm(s.realm) || s.pavStock.length != want || s.pavSold.length != want) {
      _pavRollAll();
    }
  }

  /// The current stock: 3 always-in-stock Mortal swords, then the rotating slots (from QS 1).
  List<PavilionOffer> get pavilionStock {
    if (!pavilionUnlocked) return const [];
    _ensurePavilion();
    return [
      for (var i = 0; i < s.pavStock.length; i++)
        PavilionOffer(i, s.pavStock[i], pavilionPriceOf(s.pavStock[i]), i < pavilionAlwaysTypes.length, s.pavSold[i]),
    ];
  }

  /// "25.3K short": Spirit Stones missing for an offer (0 if affordable).
  double pavilionShort(PavilionOffer o) => math.max(0, o.price - s.stones);

  /// Buys an offer. Always-in-stock swords are re-rolled after a sale; rotating ones sell out until the stock turns.
  bool buyPavilion(int index) {
    final stock = pavilionStock;
    if (index < 0 || index >= stock.length) return false;
    final o = stock[index];
    if (o.sold || s.stones < o.price || bagFull) return false;
    s.stones -= o.price;
    final got = addItem(o.item.defId, rarity: o.item.rarity, stats: Map.of(o.item.stats), affixes: Map.of(o.item.affixes), src: ct('src.pavilion', 'Sword Pavilion'));
    if (o.always) {
      s.pavStock[index] = _pavRoll(pavilionAlwaysTypes[index], Rarity.mortal, s.pavTier);
    } else {
      s.pavSold[index] = true;
    }
    emit('pavilionBuy', {'uid': got?.uid, 'id': o.item.defId, 'price': o.price});
    return got != null;
  }

  int get pavilionRefreshesToday => _dn('pavRefresh');
  bool get canRefreshPavilion =>
      pavilionRotatingUnlocked && pavilionRefreshesToday < pavilionRefreshPerDay && s.jade >= pavilionRefreshJade;

  /// Refresh now · 20 Jade (max 3 a day): new rotating stock.
  bool refreshPavilion() {
    if (!canRefreshPavilion) return false;
    _ensurePavilion();
    s.jade -= pavilionRefreshJade;
    _dinc('pavRefresh');
    for (var i = pavilionAlwaysTypes.length; i < s.pavStock.length; i++) {
      s.pavStock[i] = _pavRotating(s.pavTier);
      s.pavSold[i] = false;
    }
    emit('pavilionRefresh', {'left': pavilionRefreshPerDay - pavilionRefreshesToday});
    return true;
  }
}
