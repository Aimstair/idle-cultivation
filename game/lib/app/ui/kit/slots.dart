// `.slot` item slot: the kit rarity frame (`kit/rarity/rarity_*.svg`, never redrawn) with the item
// icon centred at 66%, an optional `.n` count / "+N" chip, an "E" (equipped) or NEW tag, a lock.

import 'package:flutter/widgets.dart';
import 'art.dart';
import 'tokens.dart';

enum SlotRarity { mortal, spirit, earth, heaven, immortal, empty }

String rarityFrame(SlotRarity r) => r == SlotRarity.empty ? Art.ui('kit/rarity/slot_empty') : Art.ui('kit/rarity/rarity_${r.name}');

class ItemSlot extends StatelessWidget {
  final SlotRarity rarity;
  /// Icon path under ui/ (e.g. `items/swords/jian_t1_iron`), or null for an empty slot.
  final String? icon;
  final double size;
  final String? count;
  final bool locked, dim;
  const ItemSlot({super.key, this.rarity = SlotRarity.mortal, this.icon, this.size = 56, this.count, this.locked = false, this.dim = false});

  @override
  Widget build(BuildContext context) {
    Widget w = SizedBox(
      width: size,
      height: size,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: KitImage(rarityFrame(icon == null ? SlotRarity.empty : rarity))),
        if (icon != null) Positioned(left: size * .17, top: size * .17, width: size * .66, height: size * .66, child: KitImage(Art.ui(icon!))),
        if (count != null)
          Positioned(right: -4, bottom: -4, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(color: K.rose, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5)),
            child: Text(count!, style: baloo(11, color: K.cream, height: 16 / 11)),
          )),
        if (locked) Positioned(right: -4, top: -4, child: KitImage(Art.ui('kit/map/lock_badge'), width: 20, height: 20)),
      ]),
    );
    if (dim) w = Opacity(opacity: .55, child: w);
    return w;
  }
}
