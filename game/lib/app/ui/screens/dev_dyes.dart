// Dev check sheet for the robe dyes (not a board; dev builds only, route /dev/dyes outside the phone
// frame): every realm robe that has art for one pose, in all 8 dyes of 05-Monetization, recoloured in
// code exactly as the game draws them (kit/hero_image.dart), at about their in-game size.
// `?demo=cosm:DYES&sx=m|f&pose=stand|meditate|battle|train|portrait`.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../kit/kit.dart';
import '../vm/hero_look.dart';

class DevDyes extends StatelessWidget {
  const DevDyes({super.key});

  static const _heights = {'stand': 250.0, 'meditate': 290.0, 'battle': 170.0, 'train': 250.0, 'portrait': 225.0};

  @override
  Widget build(BuildContext context) {
    final q = Uri.base.queryParameters;
    final female = q['sx'] == 'f';
    final pose = q['pose'] ?? 'stand';
    final h = _heights[pose] ?? 250;
    final dyes = cosmeticsOf(CosmeticType.dye);
    HeroArt.ensureLoaded();
    final robes = [
      for (final r in Robe.values)
        if (HeroArt.available.contains(robeSprite(female, r, pose))) r,
    ];
    final tileW = pose == 'portrait' ? 150.0 : h * .78;
    return DefaultTextStyle(style: const TextStyle(decoration: TextDecoration.none), child: ColoredBox(
      color: const Color(0xFF1E1A2A),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Robe dyes · ${female ? 'female' : 'male'} · $pose', style: baloo(18, color: const Color(0xFFFFE7A0))),
          const SizedBox(height: 8),
          Row(children: [
            const SizedBox(width: 90),
            for (final d in dyes)
              SizedBox(width: tileW + 8, child: Text(d.name, textAlign: TextAlign.center, style: nunito(12, color: const Color(0xFFEDE6F7)))),
          ]),
          for (final r in robes)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(children: [
                SizedBox(width: 90, child: Text(r.name.toUpperCase(), style: baloo(14, color: const Color(0xFFA79CC4)))),
                for (final d in dyes)
                  Container(
                    width: tileW,
                    height: h + 8,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [Color(0xFF4A5470), Color(0xFF2A2340)]),
                    ),
                    child: KitImage(dyedPath(Art.char(robeSprite(female, r, pose)), d.id), width: tileW, height: h + 8,
                        fit: BoxFit.contain, alignment: Alignment.bottomCenter),
                  ),
              ]),
            ),
        ]),
      ),
    ));
  }
}
