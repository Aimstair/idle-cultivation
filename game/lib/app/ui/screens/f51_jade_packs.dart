// F51 Shop · Jade: a 1:1 port of design/screens/F51_JadePacks.dc.html inside the shop shell
// (f50_shop.dart): the Remove Ads strip, the "First purchase of every pack ×2" ribbon, four packs
// 2 × 2 and the best-value pack wide. The ×2 FIRST BUY tag shows while a pack's first buy is unused
// (`Sim.firstBuyAvailable`); the pack grants `Sim.jadeForPack` through the store.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/shop_vm.dart';
import 'f50_shop.dart';

class F51JadePacks extends StatelessWidget {
  final GameController g;
  final ShopChrome c;
  const F51JadePacks(this.g, this.c, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = c.t;
    // art per pack (board): coin, two coins, three coins, jade chest, open jade chest
    final art = <String, List<(String, double, double, double)>>{
      'jade_60': [('hub/cur_jade', 48, 52, 6)],
      'jade_360': [('hub/cur_jade', 40, 48, 14), ('hub/cur_jade', 48, 76, 4)],
      'jade_800': [('hub/cur_jade', 38, 44, 16), ('hub/cur_jade', 38, 96, 16), ('hub/cur_jade', 48, 66, 2)],
      'jade_1800': [('kit/rewards/chest_jade', 62, 46, -2)],
    };
    const pos = [(12.0, 272.0), (201.0, 272.0), (12.0, 448.0), (201.0, 448.0)];
    final small = jadePackIds.take(4).toList();
    final big = products[jadePackIds.last]!;
    Widget packTag(String id, {bool mirror = false}) =>
        g.sim.firstBuyAvailable(id) ? ShopTag(t.shFirstBuyTag, colors: ShopTag.red, mirror: mirror) : const SizedBox();
    return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
      ...c.header(context),
      ...c.tabs(),
      shopCard(12, 130, 366, 76, removeAdsCard(g, t)),
      Positioned(left: 28, top: 214, child: KitRibbon(t.shFirstBuyRibbon, width: 334, fontSize: 14)),
      for (final (i, id) in small.indexed)
        shopCard(pos[i].$1, pos[i].$2, 177, 166, [
          // art, amount and bonus sit as one block centred above the price; without a bonus line the block
          // drops by half its height. The first-buy tag hangs on the card's top edge, clear of the art.
          for (final a in art[id]!)
            Positioned(left: a.$3, top: -4 + a.$4 + _drop(id), child: KitImage(Art.ui(a.$1), width: a.$2, height: a.$2, dropShadow: const Offset(0, 3), dropColor: K.shadow50)),
          Positioned(left: -4, top: -13, child: packTag(id)),
          Positioned(left: 0, right: 0, top: 50 + _drop(id), child: _amount(fmtInt(products[id]!.jade), t.shJadeWord, 21, 11)),
          if (products[id]!.bonus > 0)
            Positioned(left: 0, right: 0, top: 75, child: Center(child: KitChip(t.shBonus(fmtInt(products[id]!.bonus)), color: K.jade1, size: 10.5))),
          Positioned(left: 10, right: 10, bottom: 0, child: priceButton(ShopActions.price(id), () => ShopActions.buy(g, t, id), width: 133, height: 42,
              size: 15, semantics: t.shPackLabel(fmtInt(g.sim.jadeForPack(id)), ShopActions.price(id)))),
        ]),
      // best value, wide
      shopCard(12, 624, 366, 120, sel: true, [
        Positioned(left: 4, top: -10, child: pulseGlow(120, 120, const Color(0xB39AFFD8), period: 3)),
        Positioned(left: 14, top: 4, child: Looping(builder: (ctx, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm)),
            child: KitImage(Art.ui('kit/rewards/chest_jade_open'), width: 92, height: 92, dropShadow: const Offset(0, 3), dropColor: K.shadow50)))),
        Positioned.fill(child: sparks(const [(20, 10, 0), (104, 22, .8), (92, 0, 1.4)])),
        Positioned(left: 118, top: -22, child: bestValueTag(t.tagBestValue, -4, size: 11)),
        Positioned(right: -4, top: 8, child: packTag(big.id, mirror: true)),
        Positioned(left: 124, top: 30, child: _amount(fmtInt(big.jade), t.shJadeWord, 24, 12, center: false)),
        Positioned(left: 124, top: 62, child: KitChip(t.shBonus(fmtInt(big.bonus)), color: K.jade1, size: 10.5)),
        Positioned(right: 0, top: 30, child: priceButton(ShopActions.price(big.id), () => ShopActions.buy(g, t, big.id), width: 112, height: 46,
            semantics: t.shPackLabel(fmtInt(g.sim.jadeForPack(big.id)), ShopActions.price(big.id)))),
      ]),
      Positioned(left: 24, top: 752, width: 342, child: c.promise(icon: 24, size: 10.5)),
      Positioned(left: 95, top: 780, child: c.restore(context, height: 44)),
      Positioned(left: 0, top: 820, child: c.footer(c.billed)),
    ]));
  }

  double _drop(String id) => products[id]!.bonus > 0 ? 0 : 12;

  Widget _amount(String n, String word, double size, double small, {bool center = true}) => Row(
        mainAxisAlignment: center ? MainAxisAlignment.center : MainAxisAlignment.start,
        mainAxisSize: center ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [St(n, size: size), SizedBox(width: size * .25), St(word, size: small, color: K.jade1)],
      );
}
