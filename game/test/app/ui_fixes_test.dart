// Regressions of the release-build UI fixes (2026-11-29):
//  - tutorial steps (F64) and tips wait while the breakthrough run (F09) is on screen, then show in order
//    on the screen the player returns to; pushed routes count as off the activity screens;
//  - the Hub profile plate keeps every realm name of every language inside its parchment (x 77-184);
//  - the F71A lane draws one strip at a time: a tip waits behind a seal strip instead of stacking under it.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/controller.dart';
import 'package:idle_cultivation/app/router/overlay_host.dart';
import 'package:idle_cultivation/app/router/routes.dart';
import 'package:idle_cultivation/app/ui/kit/hub_bar.dart';
import 'package:idle_cultivation/app/ui/modals/f64_tutorial.dart';
import 'package:idle_cultivation/app/ui/modals/f71_toasts.dart';
import 'package:idle_cultivation/app/ui/modals/modal_queue.dart';
import 'package:idle_cultivation/app/ui/modals/toast_center.dart';
import 'package:idle_cultivation/app/ui/vm/onboarding.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  const families = {
    'Baloo2': ['Baloo2-Bold.ttf', 'Baloo2-ExtraBold.ttf'],
    'Nunito': ['Nunito-Bold.ttf', 'Nunito-ExtraBold.ttf'],
    'MaShanZheng': ['MaShanZheng-M1.ttf'],
    'ZcoolKuaiLe': ['ZCOOLKuaiLe-M1.ttf'],
    'NotoSansSC': ['NotoSansSC-Bold-M1.ttf'],
  };
  for (final e in families.entries) {
    final loader = FontLoader(e.key);
    for (final f in e.value) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f').readAsBytesSync())));
    }
    await loader.load();
  }
}

void _useContent(String lang) {
  final f = File('assets/l10n/content_$lang.json');
  ContentText.use(lang, lang == 'en' || !f.existsSync() ? const {} : Map<String, String>.from(jsonDecode(f.readAsStringSync()) as Map));
}

Widget _app(GameController g, {Locale locale = const Locale('en')}) => MediaQuery(
      data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        routerConfig: g.router!,
      ),
    );

Future<void> _settle(WidgetTester tester, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    _drain(tester);
  }
}

/// The mixer's iOS audio context asserts under the test binding (no platform players): not these tests'
/// concern, so that one exception is taken; any other is rethrown.
void _drain(WidgetTester tester) {
  final e = tester.takeException();
  if (e != null && !'$e'.contains('mixWithOthers')) throw e;
}

void main() {
  setUpAll(_loadFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => ShellDirector.fixtureTutorial = false);
  tearDownAll(() => _useContent('en'));

  testWidgets('tutorial steps wait while the breakthrough run (F09) is open, then show on the Hub', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final g = GameController()..audio.muted = true;
    g.debugBoard('F64D'); // tutorial step 6 "Train is open" (QC 1, on the Hub)
    g.ready = true;
    g.router = buildRouter(g);
    await tester.pumpWidget(_app(g));
    g.router!.go('/');
    await _settle(tester);
    final d = ShellDirector.current!;
    expect(d.step?.index, 5);
    expect(find.byType(F64Tutorial), findsOneWidget);
    final stepBefore = g.state.tutorialStep;

    // a breakthrough run opens F09 (a pushed route: go_router's currentConfiguration.uri still reads '/')
    g.state.qi = g.state.qiMax;
    expect(g.sim.startBreakthrough(), isNull);
    g.router!.push('/breakthrough');
    await _settle(tester);
    expect(g.routePath, '/breakthrough');
    expect(g.btScreen, isTrue);
    expect(d.step, isNull);
    expect(find.byType(F64Tutorial), findsNothing);
    // even with the route reading '/', the open run screen holds the director
    expect(g.modals.tip, isNull);

    // back on the Hub: the step shows again and the counter has not moved
    g.sim.cancelBreakthrough();
    g.router!.pop();
    await _settle(tester, 12);
    // the game's ticker rebuilds the overlay every frame in the app; here (no ticker, and no g.act: it would
    // start the audio engine the test host can't run) the overlay is rebuilt by hand
    tester.element(find.byType(OverlayHost)).markNeedsBuild();
    await _settle(tester, 1);
    expect(g.routePath, '/');
    expect(g.btScreen, isFalse);
    expect(g.state.tutorialStep, stepBefore);
    expect(d.step?.index, 5);
    expect(find.byType(F64Tutorial), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Hub plate keeps every realm name of every language inside its parchment', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    for (final locale in L10n.supportedLocales) {
      _useContent(locale.languageCode);
      for (var i = 0; i < realms.length; i++) {
        for (final name in ['Lin Yue', 'Wangwuwenwanwuwe']) {
          final realm = '${realms[i].name} 9';
          await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: Align(alignment: Alignment.topLeft,
              child: ProfilePlate(portrait: 'x', nameHanzi: '白岚', name: name, realm: realm, realmSeal: realms[i].hanzi))));
          final plate = tester.getRect(find.byType(ProfilePlate));
          final lines = ProfilePlate.realmFitOf(realm).lines;
          for (final l in [...lines, name]) {
            final r = tester.getRect(find.text(l));
            final tag = '${locale.languageCode} "$realm" / $name: "$l" at $r';
            expect(r.right - plate.left, lessThanOrEqualTo(186), reason: '$tag runs under the right roller');
            expect(r.left - plate.left, greaterThanOrEqualTo(75), reason: tag);
            expect(r.top - plate.top, greaterThanOrEqualTo(12), reason: tag);
            expect(r.bottom - plate.top, lessThanOrEqualTo(60), reason: tag);
          }
          // readable: never below 9 px
          expect(ProfilePlate.realmFitOf(realm).size, greaterThanOrEqualTo(9), reason: '${locale.languageCode} $realm');
        }
      }
    }
    _useContent('en');
  });

  testWidgets('one strip at a time: a tip waits behind a seal strip instead of stacking under it', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final g = GameController()..audio.muted = true;
    final c = g.modals.toasts;
    c.push(SealToast(ToastTier.progress, '三', 'Zone cleared'));
    g.modals.open('tip', d: {'kind': 'note', 'text': 'Check your new accessory', 'icon': 'hub/gear', 'action': 'Gear', 'onTap': () {}}, pri: ModalPri.tip);
    Widget lane() => MaterialApp(
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: Center(child: SizedBox(width: 390, height: 844, child: Stack(children: [F71ToastLane(g)]))));
    await tester.pumpWidget(lane());
    expect(find.text('Zone cleared'), findsOneWidget);
    expect(find.text('Check your new accessory'), findsNothing);
    // its on-screen time does not run while it waits
    expect(g.modals.tip!.d['seenMs'], isNull);

    c.dismiss(c.current!);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(lane());
    expect(find.text('Zone cleared'), findsNothing);
    expect(find.text('Check your new accessory'), findsOneWidget);
    expect(g.modals.tip!.d['showFrom'], isA<DateTime>());
    // the strip sits in the lane's band, 20 px in from the stage sides at most
    final r = tester.getRect(find.text('Check your new accessory'));
    expect(r.left, greaterThanOrEqualTo(20));
    expect(r.right, lessThanOrEqualTo(370));
    await tester.pumpWidget(const SizedBox());
  });

  test('a tip leaves after tipSeconds on screen, not after tipSeconds queued', () {
    final q = ModalQueue();
    final tip = q.open('tip', d: {'kind': 'note', 'text': 'x', 'action': 'y'}, pri: ModalPri.tip);
    tip.d['seenMs'] = ModalQueue.tipSeconds * 1000 - 1;
    expect(q.tip, tip);
    tip.d['seenMs'] = ModalQueue.tipSeconds * 1000;
    expect(q.tip, isNull);
  });
}
