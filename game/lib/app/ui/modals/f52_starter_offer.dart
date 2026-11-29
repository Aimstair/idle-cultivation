// F52 Starter Pack offer: a 1:1 port of the modal of design/screens/F52_StarterOffer.dc.html over the
// dimmed screen. Opened from the Starter rail icon, or once a day by the shell (`Sim.starterOfferDue`:
// not bought, after day 1 and 10 min of play, at most once a day). Buying goes through the store
// (services/store.dart) and `Sim.grantPurchase('starter_pack', tx)`.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../screens/f50_shop.dart';
import '../vm/shop_vm.dart';
import 'modal_common.dart';
import 'modal_queue.dart';

class F52StarterOffer extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F52StarterOffer(this.g, this.e, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final tier = tierOfRealm(g.state.realm);
    final gear = [for (final k in starterGearKinds) items[armorByTier[k]![tier - 1]]];
    final pill = items[starterPills.keys.first];
    final pills = starterPills.values.first;
    final jade = products['starter_pack']!.jade;
    final price = ShopActions.price('starter_pack');
    final names = [t.soRobe, t.soBracers, t.soBoots];
    Widget slot(String frame, String? icon, String name, {String? n}) => SizedBox(width: 52, child: Column(children: [
          SizedBox(width: 52, height: 52, child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: KitImage(Art.ui('kit/rarity/$frame'))),
            if (icon != null) Positioned(left: 52 * .17, top: 52 * .17, width: 52 * .66, height: 52 * .66, child: KitImage(Art.ui(icon))),
            if (n != null) Positioned(right: -4, bottom: -4, child: CountChip(n)),
          ])),
          const SizedBox(height: 6),
          // up to 56 px (4 px short of the next slot's name), then it shrinks ("Linh Pháp Bào")
          SizedBox(width: 52, height: 12, child: OverflowBox(maxWidth: 56, child: FittedBox(fit: BoxFit.scaleDown, child: St.thin(name, size: 10)))),
        ]));

    return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
      const ModalDim(Color(0xB3100608)),
      Positioned(left: 20, top: 168, width: 350, height: 470, child: Semantics(label: t.soDialog, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 85, top: -110, child: pulseGlow(180, 180, const Color(0xCCFFE08A), period: 3)),
        Positioned(left: 75, top: -120, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 24),
            child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 200, height: 200, opacity: .9))))),
        Positioned.fill(child: KitWindow(width: 350, height: 470, child: const SizedBox())),
        Positioned(left: 119, top: -74, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.wobble(tm),
            alignment: const Alignment(0, .8),
            child: KitImage(Art.ui('hub/starter'), width: 112, height: 112, dropShadow: const Offset(0, 4), dropColor: K.shadow50))))),
        Positioned.fill(child: sparks(const [(112, -50, 0), (236, -62, .6), (250, -10, 1.2), (96, -8, 1.6)])),
        Positioned(right: -10, top: -10, child: RoundButton(RoundKind.close, onTap: () => closeModal(g, e), semantics: t.mClose)),
        const Positioned(left: -8, top: -8, child: Seal('礼包', size: 44, fontSize: 17)),

        Positioned(left: 38, top: 44, child: KitRibbon(t.shStarterName, width: 274, fontSize: 19)),
        Positioned(left: 0, right: 0, top: 100, child: St.thin(t.soOneTime, size: 10.5, color: K.hpText, align: TextAlign.center, spacing: 1)),
        Positioned(left: 30, right: 30, top: 118, child: Text(t.soLine, textAlign: TextAlign.center, style: nunito(12, color: K.muted, height: 1.3))),

        // contents
        Positioned(left: 29, top: 160, child: Row(children: [
          for (final (i, it) in gear.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            slot('rarity_spirit', it?.icon, names[i]),
          ],
          const SizedBox(width: 8),
          slot('rarity_mortal', pill?.icon, t.soPills, n: '$pills'),
          const SizedBox(width: 8),
          slot('rarity_mortal', 'hub/cur_jade', t.shJadeWord, n: '$jade'),
        ])),
        Positioned(left: 0, right: 0, top: 238, child: Text(t.soDetail('$tier', '$pills'), textAlign: TextAlign.center,
            style: nunito(11, color: K.dim, height: 1.2))),

        // value + price
        Positioned(left: 30, top: 268, width: 290, height: 62, child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose, K.rose3]),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: K.roseRim, width: 1.5),
          ),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.5),
                border: Border.all(color: const Color(0x40FFE7A0), width: 1)))),
            Positioned(left: 14, top: 9, child: St.thin(t.soValue, size: 10.5, color: K.muted, spacing: 1)),
            Positioned(left: 14, top: 27, child: St(t.soWorth, size: 16, color: K.muted)),
            Positioned(left: 100, top: -12, child: Transform.rotate(angle: -0.1047, child: Container(
              padding: const EdgeInsets.fromLTRB(8, 2.5, 8, 2.5),
              decoration: BoxDecoration(gradient: KGrad.badge, borderRadius: BorderRadius.circular(10), border: Border.all(color: K.white, width: 2),
                  boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
              child: St(t.soDiscount, size: 12.5),
            ))),
            Positioned(right: 8, top: 7, child: g.state.starterBought
                ? offButton(t.shOwnedBtn, width: 132, height: 48)
                : priceButton(price, () async {
                    if (await ShopActions.buy(g, t, 'starter_pack')) {
                      g.modals.close(e);
                      g.act((_) {});
                    }
                  }, width: 132, height: 48, size: 20, semantics: '${t.shStarterName} $price')),
          ]),
        )),

        Positioned(left: 95, top: 344, child: BtnBox(tone: BtnTone.dark, width: 160, height: 44, onTap: () => closeModal(g, e), semantics: t.soNotNow,
            child: St(t.soNotNow, size: 14, color: K.muted))),
        Positioned(left: 30, right: 30, top: 398, child: Text(t.soFoot, textAlign: TextAlign.center, style: nunito(10.5, color: K.dim, height: 1.3))),
      ]))),
    ]));
  }
}

