// Portrait crops of the monster sprites for the small round windows of F10-F15 (boss discs, the boss
// mini on the island preview, the lair medallion, the zone card's monster rows). The boards crop each
// sprite by hand; tall sprites show the head at the top-left, wide ones (monsters face left) the
// front. Aspect ratios are those of assets/m1/chars/*.webp (trimmed to alpha by build_assets.py).

import 'dart:ui';

const spriteAspect = <String, double>{
  'B1': 0.953, 'B2': 1.384, 'B3': 1.532, 'B4': 0.968, 'd1_crystalbat': 1.532, 'd1_minerghost': 0.675, 'd1_oresprites': 1.344,
  'd1_overseer': 1.34, 'd1_veingolem': 1.345, 'd1_wyrm': 1.487, 'm01_boar': 1.462, 'm01_mistfox': 1.484, 'm01_rats': 1.583,
  'm01_tortoise': 1.473, 'm01_venomviper': 0.965, 'm02_archer': 1.311, 'm02_guard': 1.332, 'm02_hedge': 0.895, 'm02_rabble': 1.317,
  'm02_swordsman': 1.3, 'm02_thug': 1.325, 'm02_zhao': 1.1, 'm03_drowned': 0.635, 'm03_eel': 1.405, 'm03_frogs': 1.722,
  'm03_heron': 1.458, 'm03_serpent': 0.921, 'm03_wraith': 0.67, 'm04_charcoal': 1.341, 'm04_flameape': 0.95, 'm04_imps': 1.506,
  'm04_magmatoad': 1.532, 'm04_redape': 1.413, 'm04_shaman': 0.945, 'm05_crow': 1.495, 'm05_elder': 0.671, 'm05_grave': 0.65,
  'm05_guardian': 1.473, 'm05_ink': 1.41, 'm05_puppet': 1.614, 'm05_skeletons': 1.683, 'm06_bronze': 1.068, 'm06_fledglings': 1.05,
  'm06_goat': 1.462, 'm06_hawk': 0.658, 'm06_mantis': 1.489, 'm06_thunderbird': 1.389, 'm06_wisp': 1.105, 'm07_leeches': 1.4,
  'm07_lizard': 1.495, 'm07_mud': 1.341, 'm07_spore': 0.955, 'm07_toad': 1.442, 'm07_troll': 1.567, 'm07_venomfrog': 1.185,
  'm08_bats': 1.561, 'm08_bear': 0.758, 'm08_frostwolf': 1.5, 'm08_icegolem': 1.345, 'm08_qilin': 0.658, 'm08_snowwraith': 0.665,
  'm08_witch': 0.66,
};

/// The sprite's rect inside a round window of [size] (boards: hawk 90 x 137 at -7, -41 in a 32 px disc;
/// mantis 120 x 81 at -19, -12 and fledglings 110 x 105 at -53, -6 in a 30 px row icon).
Rect portraitCrop(String sprite, double size) {
  if (sprite == 'm06_fledglings') return Rect.fromLTWH(-53 / 30 * size, -6 / 30 * size, 110 / 30 * size, 105 / 30 * size);
  final ar = spriteAspect[sprite] ?? 1;
  if (ar < 1) {
    final h = 4.3 * size;
    return Rect.fromLTWH(-.22 * size, -.3 * h, h * ar, h);
  }
  final w = 4 * size;
  final h = w / ar;
  return Rect.fromLTWH(-.16 * w, -.15 * h, w, h);
}
