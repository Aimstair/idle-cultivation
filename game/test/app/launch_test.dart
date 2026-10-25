// F00 Launch (ui/screens/f00_launch.dart, services/boot.dart): who sees the "Tap to enter" frame, where
// the launch leads, and the gate itself (splash -> loading -> ready or straight into the game).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idle_cultivation/app/controller.dart';
import 'package:idle_cultivation/app/services/boot.dart';
import 'package:idle_cultivation/app/services/prefs.dart';
import 'package:idle_cultivation/app/ui/screens/f00_launch.dart';
import 'package:idle_cultivation/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loads nothing: the save "loads" and every step completes at once.
class _InstantBoot extends Boot {
  _InstantBoot(super.g);
  @override
  Future<void> run(BuildContext context) async {
    progress = 1;
    sceneReady = true;
    done = true;
    step = BootStep.done;
    notifyListeners();
  }
}

Future<GoRouter> _pumpLaunch(WidgetTester tester, GameController g, {bool still = false}) async {
  final router = GoRouter(initialLocation: Boot.route, routes: [
    GoRoute(path: Boot.route, builder: (c, s) => Center(child: SizedBox(width: 390, height: 844, child: F00Launch(g, boot: _InstantBoot(g))))),
    GoRoute(path: '/', builder: (c, s) => const Text('HUB')),
    GoRoute(path: '/intro', builder: (c, s) => const Text('INTRO')),
  ]);
  g.router = router;
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await tester.pumpWidget(MaterialApp.router(
    routerConfig: router,
    localizationsDelegates: L10n.localizationsDelegates,
    supportedLocales: L10n.supportedLocales,
    builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: still), child: child!),
  ));
  return router;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppPrefs.i.launchedBefore = false;
  });

  test('the ready frame: always on the web, else only on the first launch after install', () {
    expect(Boot.wantsReady(web: true, launchedBefore: true), isTrue);
    expect(Boot.wantsReady(web: true, launchedBefore: false), isTrue);
    expect(Boot.wantsReady(web: false, launchedBefore: false), isTrue);
    expect(Boot.wantsReady(web: false, launchedBefore: true), isFalse);
  });

  test('the launch leads to the Hub, or the opening cutscene on a fresh install', () {
    final g = GameController();
    expect(Boot.destination(g), '/');
    g.initialRoute = '/intro';
    expect(Boot.destination(g), '/intro');
  });

  testWidgets('a returning phone player fades straight into the Hub', (tester) async {
    AppPrefs.i.launchedBefore = true;
    final g = GameController()..audio.muted = true;
    final router = await _pumpLaunch(tester, g);
    expect(find.text('Idle Cultivation'), findsWidgets); // the splash wordmark
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('HUB'), findsNothing); // the splash shows ~0.9 s, the loading frame at least 0.8 s
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Tap to enter'), findsNothing);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(find.text('HUB'), findsOneWidget);
  });

  testWidgets('the first launch after install waits on Tap to enter, then opens the cutscene', (tester) async {
    final g = GameController()
      ..audio.muted = true
      ..initialRoute = '/intro'; // no save yet
    final router = await _pumpLaunch(tester, g);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Tap to enter'), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, Boot.route);
    await tester.tap(find.text('Tap to enter'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(router.routerDelegate.currentConfiguration.uri.path, '/intro');
    expect(AppPrefs.i.launchedBefore, isTrue);
  });

  testWidgets('Reduce Motion: the frames cut at once and still lead into the Hub', (tester) async {
    AppPrefs.i.launchedBefore = true;
    final g = GameController()..audio.muted = true;
    final router = await _pumpLaunch(tester, g, still: true);
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
  });
}
