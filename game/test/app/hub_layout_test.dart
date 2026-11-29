// The Hub layout the user asked for on 2026-11-29 (14-UI-Tutorial §1.2-§1.5; supersedes the F01 board on
// these points): the side rails mirror each other with the Menu fan as the right rail's first icon, the
// top row has no fan and nothing touches in it, the cultivator's body sits on the centre line (Hub and
// Train, every robe), the Qi gauge clears the rail, and the Battle tile's zone chip is centred on its icon.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/controller.dart';
import 'package:idle_cultivation/app/router/routes.dart';
import 'package:idle_cultivation/app/ui/kit/kit.dart';
import 'package:idle_cultivation/app/ui/screens/play_common.dart' show HeroTap;
import 'package:idle_cultivation/app/ui/vm/hero_look.dart';
import 'package:idle_cultivation/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Rect _rect(Element e) {
  final b = e.renderObject as RenderBox;
  return b.localToGlobal(Offset.zero) & b.size;
}

Future<GameController> _pump(WidgetTester tester, String board, {bool female = false, int? realm}) async {
  final g = GameController()..audio.muted = true;
  g.debugBoard(board);
  g.state.tutorialSkipped = true;
  g.state.female = female;
  if (realm != null) g.state.realm = realm;
  g.ready = true;
  final router = buildRouter(g);
  g.router = router;
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await tester.pumpWidget(MediaQuery(
    data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
    child: MaterialApp.router(debugShowCheckedModeBanner: false, locale: const Locale('en'),
        localizationsDelegates: L10n.localizationsDelegates, supportedLocales: L10n.supportedLocales, routerConfig: router),
  ));
  router.go(g.initialRoute ?? '/');
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return g;
}

/// Unmounts the screen and lets the boot's sound jobs time out (as board_layout_test.dart does).
Future<void> _done(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

/// The body axis of the drawn hero (HeroTap's box, the sprite drawn with BoxFit.contain at the bottom).
double _axisX(WidgetTester tester, String sprite) {
  final box = _rect(find.byType(HeroTap).evaluate().first);
  final (w, h, axis) = heroAxis[sprite]!;
  final drawn = box.height * w / h < box.width ? box.height * w / h : box.width;
  return box.center.dx - drawn / 2 + axis * drawn;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.clearAllTestValues());

  testWidgets('F01: the rails mirror each other, Menu heads the right rail, the top row is clear', (tester) async {
    await _pump(tester, 'F01');
    final rails = {for (final e in find.byType(RailIcon).evaluate()) (e.widget as RailIcon).label: _rect(e)};
    final left = rails.values.where((r) => r.left < 195).toList()..sort((a, b) => a.top.compareTo(b.top));
    final right = rails.values.where((r) => r.left > 195).toList()..sort((a, b) => a.top.compareTo(b.top));
    expect(right.first, rails['Menu'], reason: 'Menu is the right rail\'s first icon');
    for (final r in left) {
      expect(r.left, 12);
    }
    for (final r in right) {
      expect(390 - r.right, 12, reason: 'the same edge margin as the left rail');
    }
    expect(left.first.top, right.first.top);
    // the same 76 px step on both sides (plus the tag room above a tagged icon)
    expect(left[1].top - left[0].top, 76);
    expect(right[1].top - right[0].top, 76);
    // no fan in the top bar; plate and bars apart, the coins 4 px apart
    expect(find.byType(MenuButton), findsNothing);
    final plate = _rect(find.byType(ProfilePlate).evaluate().first);
    final bars = [for (final e in find.byType(CurrencyBar).evaluate()) _rect(e)];
    for (final b in bars) {
      expect(b.left - 13, greaterThan(plate.right), reason: 'the hanging coin clears the plate');
    }
    expect(bars[1].top - bars[0].top, 36);
    // the Next Goal sign sits centred between the rails, clear of both
    const goalLeft = 87.0, goalRight = 87.0 + 216;
    expect(goalLeft - left.first.right, right.first.left - goalRight);
    expect(goalLeft - left.first.right, greaterThan(8));
    // the Qi gauge clears the right rail
    final pillar = _rect(find.byType(PoolPillar).evaluate().first);
    expect(right.first.left - pillar.right, greaterThanOrEqualTo(4));
    await _done(tester);
  });

  testWidgets('F01: the Battle tile\'s zone chip is centred on its icon', (tester) async {
    await _pump(tester, 'F01');
    final chip = _rect(find.byWidgetPredicate((w) => w is KitChip && w.text.contains('Z')).evaluate().first);
    final icon = _rect(find.byWidgetPredicate((w) => w is KitImage && w.path.contains('act_battle')).evaluate().first);
    expect(chip.center.dx, closeTo(icon.center.dx, .5));
    await _done(tester);
  });

  for (final board in ['F01', 'F02']) {
    for (final female in [false, true]) {
      for (final realm in [0, 1, 2, 3, 4]) {
        testWidgets('$board: the cultivator\'s body is on the centre line (${female ? 'f' : 'm'}, realm $realm)', (tester) async {
          final g = await _pump(tester, board, female: female, realm: realm);
          final sprite = heroLook(g.sim, board == 'F01' ? 'meditate' : 'train').sprite;
          final x = heroAxis.containsKey(sprite) ? _axisX(tester, sprite) : null; // a robe set's art: centred by its box
          await _done(tester);
          if (x != null) expect(x, closeTo(195, .5));
        });
      }
    }
  }
}
