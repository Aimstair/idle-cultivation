// The pill replacements (kit/shapes.dart): tablets (buttons) and plaques (info/chips/tags/rewards)
// lay out inside their own box, never overflow, and render every tone. Set SHAPES_PNG=<path> to also
// write a preview image of the gallery.

import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/ui/kit/kit.dart';

Future<void> _fonts() async {
  final loader = FontLoader('Baloo2')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Baloo2-Bold.ttf').readAsBytesSync())));
  await loader.load();
}

void main() {
  testWidgets('tablets and plaques render every tone inside their box', (tester) async {
    await _fonts();
    final key = GlobalKey();
    Widget gap() => const SizedBox(width: 10, height: 10);
    await tester.binding.setSurfaceSize(const Size(520, 300));
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        key: key,
        child: Container(
          color: const Color(0xFF1E1A2A),
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              for (final t in ShapeTone.values) ...[TabletBox(tone: t, height: 44, child: St(t.name, size: 17)), gap()],
            ]),
            gap(),
            Row(children: [
              TabletBox(tone: ShapeTone.red, height: 30, padding: const EdgeInsets.symmetric(horizontal: 10), child: const St('Go!', size: 14)), gap(),
              TabletBox(tone: ShapeTone.jade, height: 30, padding: const EdgeInsets.symmetric(horizontal: 10), child: const St('Gear', size: 14)), gap(),
              const TabletBox(tone: ShapeTone.gold, height: 44, pressed: true, child: St(r'$4.99', size: 17)),
            ]),
            gap(),
            Row(children: [
              for (final t in [ShapeTone.rose, ShapeTone.well, ShapeTone.gold, ShapeTone.jade, ShapeTone.red]) ...[
                PlaqueBox(tone: t, height: 26, child: St(t.name, size: 13)), gap()],
            ]),
            gap(),
            const Row(children: [
              PlaqueBox(height: 20, child: St('MO 5', size: 11.5)), SizedBox(width: 10),
              PlaqueBox(height: 20, child: St('Grove Z3', size: 11.5)), SizedBox(width: 10),
              PlaqueBox(tone: ShapeTone.well, height: 22, child: PlaqueRow(children: [St('◆', size: 11, color: K.jade2), St('×500', size: 12)])),
              SizedBox(width: 10),
              PlaqueBox(height: 36, child: St('Misty Bamboo Grove', size: 15)),
            ]),
          ]),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    final out = Platform.environment['SHAPES_PNG'];
    if (out != null) {
      await tester.runAsync(() async {
        final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 2);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File(out).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  });
}
