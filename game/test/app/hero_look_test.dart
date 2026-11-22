// Realm robes and robe dyes (vm/hero_look.dart, kit/hero_image.dart): one robe per realm with the
// fallback down (then up) the robe ladder, dyed paths, and the recolour leaving unmasked pixels alone.

import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/ui/kit/hero_image.dart';
import 'package:idle_cultivation/app/ui/vm/hero_look.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

void main() {
  test('one robe per realm: MO mortal, QC, QS, FE fur, GC golden core, NS, SF, VB (later realms keep VB)', () {
    expect([for (var r = 0; r < 9; r++) robeOfRealm(r)],
        [Robe.mortal, Robe.qc, Robe.qs, Robe.fe, Robe.gc, Robe.ns, Robe.sf, Robe.vb, Robe.vb]);
    expect(robeSprite(false, Robe.ns, 'meditate'), 'hero_m_ns_meditate');
    // until the NS robe is drawn, the Golden Core robe stands in
    expect(HeroArt.sprite(false, 5, 'stand'), 'hero_m_golden_core');
    expect(robeSprite(false, Robe.gc, 'stand'), 'hero_m_golden_core');
    expect(robeSprite(true, Robe.gc, 'meditate'), 'hero_f_gc_meditate');
    expect(robeSprite(false, Robe.qc, 'portrait'), 'hero_m_qc_portrait');
    expect(robeSprite(false, Robe.fe, 'portrait'), 'hero_m_portrait');
  });

  test('a robe without art for a pose falls back to the nearest lower robe, then up', () {
    final keep = {...HeroArt.available};
    addTearDown(() => HeroArt.available
      ..clear()
      ..addAll(keep));
    HeroArt.available
      ..clear()
      ..addAll(['hero_m_mortal_meditate', 'hero_m_meditate', 'hero_m_battle', 'hero_m_golden_core', 'hero_m_stand', 'hero_m_qs_stand']);
    expect(HeroArt.sprite(false, 0, 'meditate'), 'hero_m_mortal_meditate');
    expect(HeroArt.sprite(false, 2, 'meditate'), 'hero_m_mortal_meditate'); // QS -> QC -> MO
    expect(HeroArt.sprite(false, 3, 'meditate'), 'hero_m_meditate');
    expect(HeroArt.sprite(false, 6, 'meditate'), 'hero_m_meditate'); // SF -> GC -> FE
    expect(HeroArt.sprite(false, 0, 'battle'), 'hero_m_battle'); // nothing lower: up the ladder
    expect(HeroArt.sprite(false, 1, 'stand'), 'hero_m_qs_stand'); // QC: no QC or Mortal stand, so up: QS
    expect(HeroArt.sprite(false, 2, 'stand'), 'hero_m_qs_stand');
    expect(HeroArt.sprite(false, 5, 'stand'), 'hero_m_golden_core');
  });

  test('the worn dye recolours the realm robe; a robe set or Royal Blue keeps the painted robe', () {
    final s = GameState()..realm = 3;
    final sim = Sim(s);
    expect(heroLook(sim, 'stand'), const HeroLook('hero_m_stand'));
    s.cosm.owned.add('vermilion');
    sim.equipCosmetic('vermilion');
    final look = heroLook(sim, 'stand');
    expect(look.dye, 'vermilion');
    expect(look.path, 'assets/m1/chars/hero_m_stand.webp#dye=vermilion');
    expect(plainPath(look.path), 'assets/m1/chars/hero_m_stand.webp');
    expect(dyeOfPath(look.path), 'vermilion');
    s.cosm.owned.add('scholar_azure');
    sim.equipCosmetic('scholar_azure');
    // dyes don't apply while a set is worn; a set without art yet shows its own colours on the realm robe
    expect(heroLook(sim, 'stand').dye, 'scholar_azure');
    expect(dyedPath('a.webp', defaultDye), 'a.webp');
    expect(dyeTones.keys.toSet(),
        {for (final c in cosmetics) if (c.type == CosmeticType.dye || c.type == CosmeticType.robeSet) c.id}.difference({defaultDye}));
  });

  test('recolour moves masked robe blue to the dye and leaves skin, hair and unmasked pixels', () {
    // pixel 0: robe blue (masked); 1: the same blue unmasked (an eye); 2: skin (unmasked); 3: transparent
    final px = Uint8List.fromList([40, 90, 220, 255, 40, 90, 220, 255, 250, 214, 190, 255, 40, 90, 220, 0]);
    final mask = Uint8List.fromList([255, 255, 255, 255, 0, 0, 0, 255, 0, 0, 0, 255, 255, 255, 255, 255]);
    final out = HeroDye.recolor(px, 4, 1, mask, 4, 1, dyeTones['vermilion']!);
    expect(out[0], greaterThan(150)); // red now
    expect(out[2], lessThan(80));
    expect(out.sublist(4, 12), px.sublist(4, 12)); // unmasked untouched
    expect(out.sublist(12), px.sublist(12)); // transparent untouched
    final pm = HeroDye.premultiply(Uint8List.fromList([200, 100, 50, 128]));
    expect(pm, [100, 50, 25, 128]);
  });

  test('only the official battle sprites carry a painted sword', () {
    expect(holdsCodeSword('hero_m_battle'), isFalse);
    expect(holdsCodeSword('hero_f_gc_battle'), isTrue);
    expect(holdsCodeSword('hero_m_qc_stand'), isFalse);
  });
}
