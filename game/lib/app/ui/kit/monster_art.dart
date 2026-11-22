// Monster sprites with a stand-in while an M2 image is not delivered (content/monsters_m2.dart).
//
// A monster always names its final manifest row (`MonsterDef.sprite`). When the user drops that image
// (tools/inbox.py, approve) and `py tool/build_assets.py` writes assets/m1/chars/<sprite>.webp, the asset
// bundle lists it and the game draws it. Until then the stand-in of `m2SpriteStandIn` is drawn (its own
// stand-in when that one is missing too), washed with the monster's element colour so a stand-in never
// reads as the creature it borrows.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import 'art.dart';

abstract final class MonsterArt {
  static Set<String>? _chars; // sprite ids in assets/m1/chars/ (null until the asset manifest is read)

  /// Reads the asset manifest once (boot and the battle view call it; both are fine to race).
  static Future<void> load() async {
    if (_chars != null) return;
    try {
      final m = await AssetManifest.loadFromAssetBundle(rootBundle);
      setAssets(m.listAssets());
    } catch (_) {
      // no manifest (some tests): keep drawing the final sprites
    }
  }

  /// The bundle's asset paths (boot already holds them).
  static void setAssets(Iterable<String> paths) {
    const dir = '${Art.root}/chars/';
    _chars = {
      for (final p in paths)
        if (p.startsWith(dir) && p.endsWith('.webp')) p.substring(dir.length, p.length - 5),
    };
  }

  static bool has(String sprite) => _chars == null || _chars!.contains(sprite);

  /// The sprite id to draw for [m]: its own, or the first delivered stand-in.
  static String sprite(MonsterDef m) {
    var id = m.sprite;
    for (var i = 0; i < 4 && !has(id); i++) {
      final next = m2SpriteStandIn[id];
      if (next == null) break;
      id = next;
    }
    return id;
  }

  /// True while [m] is drawn with a stand-in.
  static bool standIn(MonsterDef m) => sprite(m) != m.sprite;

  /// The Art.char path for [m].
  static String path(MonsterDef m) => Art.char(sprite(m));

  /// The element wash of a stand-in (null for a monster's own image).
  static ColorFilter? tint(MonsterDef m) => standIn(m) ? ColorFilter.mode(washOf(m.element), BlendMode.srcATop) : null;

  static Color washOf(Elem e) => switch (e) {
        Elem.fire => const Color(0x52FF5A28),
        Elem.water => const Color(0x524A9CFF),
        Elem.wood => const Color(0x4A56D25A),
        Elem.metal => const Color(0x4AE8E4D8),
        Elem.earth => const Color(0x52C08A3E),
        _ => const Color(0x40B0A0C8),
      };
}
