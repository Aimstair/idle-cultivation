// Robe dyes as a colour shift in code (05-Monetization "Cosmetics": a dye is the colour of whatever
// robe the hero wears; decided 2026-10-22: no per-dye art).
//
// Every realm robe is painted with one dominant blue (the default dye, Royal Blue) and neutral trims.
// `py tool/build_assets.py` writes a grey mask beside each hero sprite (`<sprite>_dye.webp`, made by
// tool/dye_mask.py: the robe's blue, without the eyes, the blue-black hair and its sheen, gems or the
// painted jian blade). Here the masked pixels move to the dye's hue / saturation / value (HSV), blended
// by the mask, so skin, hair, white fur, gold and silver trims stay as painted. The work is done once
// per sprite and dye on the CPU (a few ms) and cached as a ui.Image.
//
// Paths: a dyed sprite is `Art.char(id)` + `#dye=<dye id>` (see dyedPath). KitImage and the battle
// stage resolve such a path through [DyedHeroImage]; a plain path is a plain asset.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A dye's look as a move in HSV from the robe's blue: [hue] (degrees) replaces the blue's hue, keeping
/// [keep] of the painted hue variation; saturation x [sat]; value x [val] + [lift].
class DyeTone {
  final double hue, keep, sat, val, lift;
  const DyeTone(this.hue, {this.keep = .5, this.sat = 1, this.val = 1, this.lift = 0});
}

/// The 8 dyes of 05-Monetization (cosmetic ids in core/content/cosmetics.dart). Royal Blue is the art.
const dyeTones = <String, DyeTone>{
  'vermilion': DyeTone(4, sat: 1, val: .92),
  'jade_green': DyeTone(160, sat: .85, val: .82),
  'plum_blossom': DyeTone(328, sat: .72, val: .92),
  'ink_black': DyeTone(235, keep: .3, sat: .18, val: .34, lift: .04),
  'sunset_gold': DyeTone(41, keep: .4, sat: .98, val: .52, lift: .45),
  'moon_white': DyeTone(220, keep: .3, sat: .10, val: .40, lift: .56),
  'thunder_violet': DyeTone(266, sat: .9, val: .95),
  // Robe sets have no art yet (art/character_manifest: hero_<m|f>_set_<id>_<pose>): until it lands, a
  // worn set shows as its colours on the realm robe (vm/hero_look.dart heroDye), so wearing one is visible.
  'scholar_azure': DyeTone(196, keep: .4, sat: .78, val: .96, lift: .06),
  'crimson_phoenix': DyeTone(350, sat: 1, val: .8),
  'ink_wash_hermit': DyeTone(215, keep: .2, sat: .08, val: .5, lift: .18),
  'opening_ceremony': DyeTone(22, keep: .4, sat: .95, val: .9, lift: .04),
};

/// The painted blue's hue (tool/dye_mask.py PROFILES): the Mortal clothes are a faded slate blue.
double _sourceHue(bool mortal) => mortal ? 224 : 228;

/// The Mortal cotton is faded (S ~.3): coloured dyes get a little more saturation so they read.
double _satBoost(bool mortal, DyeTone t) => mortal && t.sat > .5 ? 1.5 : 1;

const _dyeTag = '#dye=';

/// `assets/m1/chars/hero_m_stand.webp` + dye -> the path KitImage resolves through [DyedHeroImage].
/// Royal Blue (the painted robe), null and unknown dyes keep the plain path.
String dyedPath(String asset, String? dye) => dye == null || !dyeTones.containsKey(dye) ? asset : '$asset$_dyeTag$dye';

/// The plain asset of a (maybe dyed) path: silhouettes and glows only need the shape.
String plainPath(String path) {
  final i = path.indexOf(_dyeTag);
  return i < 0 ? path : path.substring(0, i);
}

String? dyeOfPath(String path) {
  final i = path.indexOf(_dyeTag);
  return i < 0 ? null : path.substring(i + _dyeTag.length);
}

/// The ImageProvider of a kit path (plain asset, or a dyed hero sprite).
ImageProvider kitProvider(String path) {
  final dye = dyeOfPath(path);
  return dye == null ? AssetImage(path) : DyedHeroImage(plainPath(path), dye);
}

/// `hero_m_stand.webp` -> `hero_m_stand_dye.webp`.
String dyeMaskPath(String asset) => asset.replaceFirst(RegExp(r'\.webp$'), '_dye.webp');

abstract final class HeroDye {
  static final _cache = <String, Future<ui.Image>>{};
  static AssetBundle bundle = rootBundle;

  /// The sprite [asset] in [dye] (a cached ui.Image). A missing mask or an unknown dye gives the plain
  /// sprite.
  static Future<ui.Image> image(String asset, String? dye) =>
      _cache.putIfAbsent('$asset|$dye', () => _make(asset, dye == null ? null : dyeTones[dye]));

  static Future<ui.Image> _decode(String asset) async {
    final data = await bundle.load(asset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    return (await codec.getNextFrame()).image;
  }

  static Future<ui.Image> _make(String asset, DyeTone? tone) async {
    final base = await _decode(asset);
    if (tone == null) return base;
    ui.Image mask;
    try {
      mask = await _decode(dyeMaskPath(asset));
    } catch (_) {
      return base; // no mask yet (run tool/build_assets.py): the painted robe
    }
    final px = (await base.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!.buffer.asUint8List();
    final mk = (await mask.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!.buffer.asUint8List();
    final out = premultiply(recolor(px, base.width, base.height, mk, mask.width, mask.height, tone, mortal: asset.contains('_mortal_')));
    final done = Completer<ui.Image>(); // decodeImageFromPixels takes premultiplied RGBA (CanvasKit and Skia)
    ui.decodeImageFromPixels(out, base.width, base.height, ui.PixelFormat.rgba8888, done.complete);
    return done.future;
  }

  /// Straight -> premultiplied alpha, in place.
  static Uint8List premultiply(Uint8List px) {
    for (var i = 0; i < px.length; i += 4) {
      final a = px[i + 3];
      if (a == 255) continue;
      px[i] = (px[i] * a + 127) ~/ 255;
      px[i + 1] = (px[i + 1] * a + 127) ~/ 255;
      px[i + 2] = (px[i + 2] * a + 127) ~/ 255;
    }
    return px;
  }

  /// Recolours the masked pixels of a straight-alpha RGBA buffer (a new buffer; pure, for tests).
  static Uint8List recolor(Uint8List px, int w, int h, Uint8List mask, int mw, int mh, DyeTone t, {bool mortal = false}) {
    final out = Uint8List.fromList(px);
    final hc = _sourceHue(mortal), boost = _satBoost(mortal, t);
    final sameSize = mw == w && mh == h;
    for (var y = 0; y < h; y++) {
      final my = sameSize ? y : (y * mh ~/ h).clamp(0, mh - 1);
      for (var x = 0; x < w; x++) {
        final i = (y * w + x) * 4;
        if (px[i + 3] == 0) continue;
        final mx = sameSize ? x : (x * mw ~/ w).clamp(0, mw - 1);
        final m = mask[(my * mw + mx) * 4] / 255;
        if (m < .004) continue;
        final r = px[i] / 255, g = px[i + 1] / 255, b = px[i + 2] / 255;
        // RGB -> HSV
        final mxc = r > g ? (r > b ? r : b) : (g > b ? g : b);
        final mnc = r < g ? (r < b ? r : b) : (g < b ? g : b);
        final d = mxc - mnc;
        double hue = 0;
        if (d > 1e-6) {
          if (mxc == r) {
            hue = 60 * (((g - b) / d) % 6);
          } else if (mxc == g) {
            hue = 60 * ((b - r) / d + 2);
          } else {
            hue = 60 * ((r - g) / d + 4);
          }
        }
        final s = mxc > 0 ? d / mxc : 0.0;
        final dh = (hue - hc + 540) % 360 - 180;
        final h2 = (t.hue + dh * t.keep) % 360;
        final s2 = (s * t.sat * boost).clamp(0.0, 1.0);
        final v2 = (mxc * t.val + t.lift).clamp(0.0, 1.0);
        // HSV -> RGB
        final hh = h2 / 60, k = hh.floor() % 6, f = hh - hh.floor();
        final p = v2 * (1 - s2), q = v2 * (1 - f * s2), tt = v2 * (1 - (1 - f) * s2);
        final (r2, g2, b2) = switch (k) {
          0 => (v2, tt, p),
          1 => (q, v2, p),
          2 => (p, v2, tt),
          3 => (p, q, v2),
          4 => (tt, p, v2),
          _ => (v2, p, q),
        };
        out[i] = (px[i] + (r2 * 255 - px[i]) * m).round().clamp(0, 255);
        out[i + 1] = (px[i + 1] + (g2 * 255 - px[i + 1]) * m).round().clamp(0, 255);
        out[i + 2] = (px[i + 2] + (b2 * 255 - px[i + 2]) * m).round().clamp(0, 255);
      }
    }
    return out;
  }
}

/// The body axis of the Hub and Train hero sprites: (width, height in px, axis as a fraction of the
/// width). The sprites are trimmed to their alpha box, but hair flowing to one side or an arm held out
/// widens that box unevenly (the Qi Condensation lotus sits 6.7 % right of its box's centre), so the
/// box's centre is not where the body sits. The axis is the centre of the opaque base: the lotus, the
/// crossed legs, the stance's feet. Written by `py tool/hero_axis.py`; test/app/hero_axis_test.dart
/// checks it against the assets.
const heroAxis = <String, (int, int, double)>{
  'hero_f_gc_meditate': (450, 640, 0.507),
  'hero_f_gc_train': (444, 640, 0.503),
  'hero_f_meditate': (451, 640, 0.506),
  'hero_f_mortal_meditate': (491, 640, 0.537),
  'hero_f_mortal_train': (471, 640, 0.506),
  'hero_f_ns_meditate': (455, 640, 0.522),
  'hero_f_ns_train': (463, 640, 0.497),
  'hero_f_qc_meditate': (452, 640, 0.532),
  'hero_f_qc_train': (465, 640, 0.509),
  'hero_f_qs_meditate': (440, 640, 0.506),
  'hero_f_qs_train': (472, 640, 0.500),
  'hero_f_sf_meditate': (438, 640, 0.501),
  'hero_f_sf_train': (446, 640, 0.510),
  'hero_f_train': (468, 640, 0.501),
  'hero_f_vb_meditate': (459, 640, 0.511),
  'hero_f_vb_train': (457, 640, 0.498),
  'hero_m_gc_meditate': (431, 640, 0.505),
  'hero_m_gc_train': (442, 640, 0.500),
  'hero_m_meditate': (466, 640, 0.500),
  'hero_m_mortal_meditate': (509, 640, 0.549),
  'hero_m_mortal_train': (455, 640, 0.500),
  'hero_m_ns_meditate': (467, 640, 0.509),
  'hero_m_ns_train': (448, 640, 0.501),
  'hero_m_qc_meditate': (445, 640, 0.567),
  'hero_m_qc_train': (448, 640, 0.508),
  'hero_m_qs_meditate': (454, 640, 0.510),
  'hero_m_qs_train': (453, 640, 0.500),
  'hero_m_sf_meditate': (450, 640, 0.500),
  'hero_m_sf_train': (459, 640, 0.500),
  'hero_m_train': (456, 640, 0.500),
  'hero_m_vb_meditate': (574, 640, 0.493),
  'hero_m_vb_train': (430, 640, 0.510),
};

/// [box] moved sideways so that [sprite], drawn in it with BoxFit.contain at the bottom centre, has its
/// body axis ([heroAxis]) on x = [centreX]. A sprite without an entry is centred by its box.
Rect centreHeroOnAxis(String sprite, Rect box, double centreX) {
  final a = heroAxis[sprite];
  if (a == null) return box.shift(Offset(centreX - box.center.dx, 0));
  final (w, h, axis) = a;
  final drawn = math.min(box.width, box.height * w / h); // contain: the drawn width
  final axisX = box.center.dx - drawn / 2 + axis * drawn;
  return box.shift(Offset(centreX - axisX, 0));
}

/// A hero sprite in a robe dye (see the file comment).
@immutable
class DyedHeroImage extends ImageProvider<DyedHeroImage> {
  final String asset, dye;
  const DyedHeroImage(this.asset, this.dye);

  @override
  Future<DyedHeroImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(DyedHeroImage key, ImageDecoderCallback decode) => OneFrameImageStreamCompleter(
      HeroDye.image(asset, dye).then((img) => ImageInfo(image: img.clone(), debugLabel: '$asset#$dye')));

  @override
  bool operator ==(Object other) => other is DyedHeroImage && other.asset == asset && other.dye == dye;

  @override
  int get hashCode => Object.hash(asset, dye);
}
