// The Hub and Train centre the cultivator by its body axis (kit/hero_image.dart heroAxis, written by
// tool/hero_axis.py). This checks the table against the sprites in assets/m1/chars (skipped for a
// sprite that is not built yet) and the centring maths.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/ui/kit/hero_image.dart';

/// The centre of the opaque base (bottom 20 % of the rows, alpha > 128) as a fraction of the width.
Future<(int, int, double)> _measure(File f) async {
  final codec = await ui.instantiateImageCodec(f.readAsBytesSync());
  final img = (await codec.getNextFrame()).image;
  final w = img.width, h = img.height;
  final px = (await img.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!.buffer.asUint8List();
  var lo = w, hi = -1;
  for (var y = (h * .8).toInt(); y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (px[(y * w + x) * 4 + 3] > 128) {
        if (x < lo) lo = x;
        if (x > hi) hi = x;
      }
    }
  }
  return (w, h, (lo + hi + 1) / 2 / w);
}

void main() {
  testWidgets('heroAxis matches the sprites (re-run tool/hero_axis.py after new hero art)', (tester) async {
    var checked = 0;
    await tester.runAsync(() async {
      for (final e in heroAxis.entries) {
        final f = File('assets/m1/chars/${e.key}.webp');
        if (!f.existsSync()) continue;
        checked++;
        final (w, h, axis) = await _measure(f);
        final (tw, th, ta) = e.value;
        expect((w, h), (tw, th), reason: '${e.key} size');
        expect(axis, closeTo(ta, .002), reason: '${e.key} axis');
      }
    });
    if (Directory('assets/m1/chars').existsSync()) expect(checked, heroAxis.length);
  });

  test('centreHeroOnAxis puts the body axis on the centre line', () {
    // the Qi Condensation lotus sits 6.7 % right of its box's centre: the box moves left
    const box = Rect.fromLTWH(-20, 208, 430, 344);
    final r = centreHeroOnAxis('hero_m_qc_meditate', box, 195);
    final drawn = 344 * 445 / 640;
    final axisX = r.center.dx - drawn / 2 + .567 * drawn;
    expect(axisX, closeTo(195, .01));
    expect(r.top, box.top);
    expect(r.size, box.size);
    // an unknown sprite is centred by its box
    expect(centreHeroOnAxis('hero_m_set_x_meditate', const Rect.fromLTWH(0, 0, 100, 100), 195).center.dx, 195);
  });
}
