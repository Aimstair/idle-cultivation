// F30 Loadouts in the real screen: a long-press on a stored set opens its sheet (rename / overwrite /
// wear) without switching. (Taps start the audio engine, which the test host can't run; the switch
// itself is covered in test/core/loadouts_test.dart.)
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/controller.dart';
import 'package:idle_cultivation/app/router/routes.dart';
import 'package:idle_cultivation/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _fonts() async {
  final loader = FontLoader('Baloo2')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Baloo2-Bold.ttf').readAsBytesSync())));
  await loader.load();
}

Future<GameController> _pump(WidgetTester tester) async {
  final g = GameController()..audio.muted = true;
  g.debugBoard('F30L');
  g.state.tutorialSkipped = true;
  g.ready = true;
  final router = buildRouter(g);
  g.router = router;
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await tester.pumpWidget(MediaQuery(
    data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
    child: MaterialApp.router(localizationsDelegates: L10n.localizationsDelegates, supportedLocales: L10n.supportedLocales, routerConfig: router),
  ));
  router.go(g.initialRoute!);
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return g;
}

void main() {
  setUpAll(_fonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a long-press opens the sheet and never switches', (tester) async {
    final g = await _pump(tester);
    expect(g.state.lo.active, 1);
    await tester.longPress(find.text('Heaven Thunder G'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(g.state.lo.active, 1, reason: 'a long-press never switches');
    expect(find.text('Save what I wear here'), findsOneWidget);
    expect(find.text('Wear this set'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
