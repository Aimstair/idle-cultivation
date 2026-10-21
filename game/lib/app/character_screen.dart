// The Character board: back + name + power, gear slots around the hero (sword, bracers,
// talisman | robe, boots, ring | pendant), multiplier chips, stats line, and the bag below.

import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/sim.dart';
import 'controller.dart';
import 'sheets.dart';
import 'ui.dart';

class CharacterScreen extends StatelessWidget {
  final GameController g;
  const CharacterScreen(this.g, {super.key});

  /// M0 stand-in until the combat-power formula is specified (14-UI-Tutorial §Overview).
  double get power => g.sim.atk * g.sim.swordMult * 10 + g.sim.def * 6 + g.sim.hpMaxEff;

  @override
  Widget build(BuildContext context) {
    final s = g.state, sim = g.sim;
    Widget slot(ItemKind? k, String lockedIcon, String label) {
      final it = k == null ? null : sim.equippedItem(k);
      return GestureDetector(
        onTap: k == null
            ? () => showSoon(context, g, label, 'Talisman, Ring and Pendant slots open with the M1 gear set.')
            : it != null ? () => showItem(context, g, it) : () => g.audio.sfx('ui_error'),
        child: SizedBox(width: 72, height: 84, child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
          if (k == null)
            Container(width: 66, height: 66, decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: const Color(0x66000000),
                border: Border.all(color: kDim, width: 2)), padding: const EdgeInsets.all(12),
                child: Opacity(opacity: 0.35, child: img(lockedIcon)))
          else
            itemSlot(it, size: 66),
          if (k == null) const Positioned(right: 6, top: 4, child: Icon(Icons.lock, size: 14, color: Color(0xFFC9B49A))),
          if (k == null || it == null) Positioned(top: 52, child: Chip2(k == null ? 'M1' : label, color: kMuted)),
          if (it != null && it.def.kind == ItemKind.sword) Positioned(top: 54, child: Chip2('×${sim.swordMult.toStringAsFixed(2)}', color: kGoldLight)),
        ])),
      );
    }

    final mults = <(String, String)>[
      ('stat_qi', '×${(sim.qiRateNow / qiRate(s.realm, s.level)).toStringAsFixed(2)}'),
      if (sim.bodyUnlocked) ('stat_tempering', '×${(sim.temperNow / temperRate(s.bodyStage, s.bodyLayer)).toStringAsFixed(2)}'),
      ('stat_atk', '×${realms[s.realm].atkMult.toStringAsFixed(2)}'),
    ];
    final stats = <(String, String)>[
      ('stat_hp', fmt(sim.hpMaxEff)), ('stat_atk', fmt(sim.atk)), ('stat_def', fmt(sim.def)),
      ('stat_spd', sim.spd.toStringAsFixed(0)), ('stat_crit', '${(sim.crit * 100).toStringAsFixed(0)}%'),
    ];
    final gear = s.bag.where((i) => gearSlots.contains(i.def.kind)).toList();
    final other = s.bag.where((i) => !gearSlots.contains(i.def.kind)).toList();

    return Stack(children: [
      Positioned.fill(child: img(groundById(s.meditateGround).image!, fit: BoxFit.cover)),
      Positioned.fill(child: ColoredBox(color: const Color(0xFF1E1014).withValues(alpha: 0.72))),
      // header
      Positioned(left: 10, top: 10, child: GestureDetector(onTap: () => g.openOverlay(null), child: img('btn_back', w: 50, h: 50))),
      Positioned(left: 68, top: 12, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        St(s.name, size: 20),
        Row(children: [img('stat_atk', w: 16, h: 16), const SizedBox(width: 3), St('${fmt(power)} power', size: 13, color: const Color(0xFFFF9A86))]),
      ])),
      Positioned(right: 12, top: 14, child: RosePill(child: Text(realmLabel(s), style: baloo(12, color: kGoldLight)))),
      // hero and slots
      Positioned(left: 100, top: 84, child: Container(width: 190, height: 190, decoration: BoxDecoration(shape: BoxShape.circle,
          border: Border.all(color: kGold.withValues(alpha: 0.35), width: 1.5),
          gradient: RadialGradient(colors: [kGoldLight.withValues(alpha: 0.25), Colors.transparent])))),
      Positioned(left: 133, top: 66, child: img(s.female ? 'hero_f_battle' : 'hero_m_stand', w: 124, h: 262)),
      Positioned(left: 22, top: 80, child: Column(children: [
        slot(ItemKind.sword, '', 'Sword'), const SizedBox(height: 8),
        slot(ItemKind.bracers, '', 'Bracers'), const SizedBox(height: 8),
        slot(null, 'item_talisman_t1', 'Talisman'),
      ])),
      Positioned(right: 22, top: 80, child: Column(children: [
        slot(ItemKind.robe, '', 'Robe'), const SizedBox(height: 8),
        slot(ItemKind.boots, '', 'Boots'), const SizedBox(height: 8),
        slot(null, 'item_ring_t1', 'Ring'),
      ])),
      Positioned(left: 159, top: 334, child: slot(null, 'item_pendant_t1', 'Pendant')),
      // multipliers + stats
      Positioned(left: 0, right: 0, top: 424, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (final m in mults) Container(
          margin: const EdgeInsets.symmetric(horizontal: 3), padding: const EdgeInsets.fromLTRB(4, 2, 9, 2),
          decoration: BoxDecoration(color: kRoseDark.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(14), border: Border.all(color: kGold, width: 1.5)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [img(m.$1, w: 18, h: 18), const SizedBox(width: 3), Text(m.$2, style: baloo(12, color: kCream))]),
        ),
      ])),
      Positioned(left: 14, right: 14, top: 458, child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kRoseMid, kRose]),
            borderRadius: BorderRadius.circular(12), border: Border.all(color: kGold, width: 2)),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          for (final st in stats) Row(children: [img(st.$1, w: 18, h: 18), const SizedBox(width: 3), Text(st.$2, style: baloo(13, color: kCream))]),
        ]),
      )),
      // bag
      Positioned(left: 14, right: 14, top: 510, bottom: 14, child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kRoseMid, kRose]),
            borderRadius: BorderRadius.circular(16), border: Border.all(color: kRose, width: 2.5), boxShadow: const [BoxShadow(color: kGoldDeep, spreadRadius: 2)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            St('Bag ${sim.bagUsed}/${sim.bagCapacity}', size: 15, color: kGoldLight),
            const Spacer(),
            img('cur_stone', w: 18, h: 18), const SizedBox(width: 3), St(fmt(s.stones), size: 13),
          ]),
          const SizedBox(height: 8),
          Expanded(child: SingleChildScrollView(child: Wrap(spacing: 9, runSpacing: 9, children: [
            for (final it in [...gear, ...other])
              itemSlot(it, size: 56, equipped: s.equipped.values.contains(it.uid), onTap: () => showItem(context, g, it)),
            if (s.bag.isEmpty) Padding(padding: const EdgeInsets.all(8), child: Text('Empty. Gear and materials drop in Battle.', style: nunito(13, color: kMuted))),
          ]))),
        ]),
      )),
    ]);
  }
}
