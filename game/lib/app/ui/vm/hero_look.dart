// The hero's look: which sprite (realm robe x pose) and which robe dye, everywhere the hero is drawn
// (Hub, Train, Battle, Gear, realm-up, tribulation, Trial Tower, Rebirth, portraits, F35, F63).
//
// One robe per realm (user, 2026-10-22): Meridian Opening = the Mortal clothes, Qi Condensation and
// Qi Sea = their own robes, Foundation Establishment = the blue-white fur robe (the official set),
// Golden Core = the Golden Core robe; Nascent Soul, Soul Formation and Void Breaking = their own robes
// (`hero_<m|f>_<ns|sf|vb>_<pose>`, v1.0), which fall back to the Golden Core robe until they are drawn.
// When a robe has no art for a pose yet, the nearest lower robe that has it is drawn, else the nearest
// higher one (so the Qi Condensation hero meditates in Mortal clothes until the QC robe is made).
// The sprites that exist come from the asset manifest (tool/build_assets.py ships a hero sprite only
// once its manifest row is approved), so new robe art appears without a code change.
//
// A worn robe set (F35) overrides the realm robe when its art exists (`hero_<m|f>_set_<id>_<pose>`);
// dyes don't apply while a set is worn (05-Monetization). Royal Blue is the painted robe; the other
// dyes recolour it in code (kit/hero_image.dart).

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../kit/kit.dart';

enum Robe { mortal, qc, qs, fe, gc, ns, sf, vb }

/// The realm robe of a major realm index (Balance.realmNames: 0 MO ... 7 VB; later realms keep VB's).
Robe robeOfRealm(int realm) => switch (realm) {
      <= 0 => Robe.mortal,
      1 => Robe.qc,
      2 => Robe.qs,
      3 => Robe.fe,
      4 => Robe.gc,
      5 => Robe.ns,
      6 => Robe.sf,
      _ => Robe.vb,
    };

/// The sprite id of [robe] in [pose] ('stand', 'meditate', 'battle', 'train', 'portrait').
String robeSprite(bool female, Robe robe, String pose) {
  final x = female ? 'f' : 'm';
  if (pose == 'portrait') {
    return switch (robe) {
      Robe.fe => 'hero_${x}_portrait',
      Robe.gc => 'hero_${x}_gc_portrait',
      _ => 'hero_${x}_${robe.name}_portrait',
    };
  }
  return switch (robe) {
    Robe.fe => 'hero_${x}_$pose',
    Robe.gc => pose == 'stand' ? 'hero_${x}_golden_core' : 'hero_${x}_gc_$pose',
    _ => 'hero_${x}_${robe.name}_$pose',
  };
}

/// Which hero sprites the build ships (refreshed from the asset manifest once; the defaults are the
/// approved set of 2026-10-22, so the first frame is already right).
abstract final class HeroArt {
  static final Set<String> available = {
    for (final x in const ['m', 'f']) ...[
      for (final p in const ['stand', 'meditate', 'battle', 'battle_empty', 'train', 'portrait']) 'hero_${x}_$p',
      for (final p in const ['stand', 'meditate', 'train', 'portrait']) 'hero_${x}_mortal_$p',
      'hero_${x}_golden_core', 'hero_${x}_gc_portrait',
    ],
  };
  static Future<void>? _loading;

  static void ensureLoaded() {
    _loading ??= () async {
      try {
        final m = await AssetManifest.loadFromAssetBundle(rootBundle);
        final found = <String>{};
        for (final a in m.listAssets()) {
          final hit = RegExp(r'^assets/m1/chars/(hero_[a-z0-9_]+)\.webp$').firstMatch(a);
          if (hit != null && !hit[1]!.endsWith('_dye')) found.add(hit[1]!);
        }
        if (found.isNotEmpty) {
          available
            ..clear()
            ..addAll(found);
        }
      } catch (_) {
        // tests / no manifest: keep the defaults
      }
    }();
  }

  /// The sprite for [realm]'s robe in [pose], falling back down the robe ladder, then up.
  static String sprite(bool female, int realm, String pose) {
    ensureLoaded();
    final want = robeOfRealm(realm).index;
    final order = [for (var i = want; i >= 0; i--) i, for (var i = want + 1; i < Robe.values.length; i++) i];
    for (final i in order) {
      final id = robeSprite(female, Robe.values[i], pose);
      if (available.contains(id)) return id;
    }
    return robeSprite(female, Robe.fe, pose);
  }
}

/// A hero sprite and its robe dye (null = the painted Royal Blue).
class HeroLook {
  final String sprite;
  final String? dye;
  const HeroLook(this.sprite, [this.dye]);

  /// The KitImage path (dyed sprites carry `#dye=...`).
  String get path => dyedPath(Art.char(sprite), dye);

  /// The plain asset (silhouettes, glows).
  String get plain => Art.char(sprite);

  @override
  bool operator ==(Object other) => other is HeroLook && other.sprite == sprite && other.dye == dye;

  @override
  int get hashCode => Object.hash(sprite, dye);
}

/// The dye drawn on the robe: none for Royal Blue (the art). A worn robe set keeps its own colours: until
/// the set has art (heroLook), its colours recolour the realm robe (kit/hero_image.dart dyeTones).
String? heroDye(Sim sim) {
  final set = sim.wornRobeSet;
  if (set != null) return dyeTones.containsKey(set) ? set : null;
  final d = sim.wornDye;
  return d == defaultDye ? null : d;
}

/// The hero as the player looks now: the current realm's robe (or the worn robe set's art) in [pose],
/// in the worn dye.
HeroLook heroLook(Sim sim, String pose, {int? realm, bool? female}) {
  final s = sim.s;
  final fem = female ?? s.female;
  final set = sim.wornRobeSet;
  if (set != null) {
    final id = 'hero_${fem ? 'f' : 'm'}_set_${set}_$pose';
    HeroArt.ensureLoaded();
    if (HeroArt.available.contains(id)) return HeroLook(id);
  }
  return HeroLook(HeroArt.sprite(fem, realm ?? s.realm, pose), heroDye(sim));
}

/// The official (Foundation Establishment) sprite the boards were drawn with for [pose].
String boardSprite(bool female, String pose) => robeSprite(female, Robe.fe, pose);

/// The height of [sprite] next to the board's [ref] sprite (the same character scale): the Mortal
/// meditation has no lotus cushion, the training horse stance is lower than a stand.
double _heightScale(String sprite, String ref) {
  var k = 1.0;
  if (sprite.contains('_mortal_meditate') && !ref.contains('_mortal_')) k *= .74;
  if (sprite.endsWith('_train') && ref.endsWith('_stand')) k *= .92;
  return k;
}

/// Where [sprite] goes on a board that drew [ref] at [refRect] (the rect of the trimmed sprite): the
/// same feet line and centre, wide enough for any pose. Draw it with BoxFit.contain at the bottom centre.
Rect heroFit(String sprite, String ref, Rect refRect) {
  if (sprite == ref) return refRect;
  final h = refRect.height * _heightScale(sprite, ref);
  final w = math.max(refRect.width, h * 1.25);
  return Rect.fromLTWH(refRect.center.dx - w / 2, refRect.bottom - h, w, h);
}

/// The official battle sprites hold a painted jian; every other robe's battle pose is drawn from the
/// empty-grip base (`battle_empty`, 09-Master-Sheets Sheet A+), and the stage puts the equipped sword's
/// own item art in the hand ([swordGrip]).
bool holdsCodeSword(String sprite) => sprite.contains('_battle') && sprite != 'hero_m_battle' && sprite != 'hero_f_battle';

/// The empty fist of the battle_empty pose as fractions of the trimmed sprite (measured on
/// `art/masters/hero_official/<m|f>_battle_empty_cutout.png`), and the blade's angle in degrees (clockwise
/// from pointing right; the official battle art holds its jian about 12 degrees below level).
({double x, double y, double angle}) swordGrip(bool female) =>
    female ? (x: .262, y: .410, angle: 12.0) : (x: .223, y: .402, angle: 12.0);
