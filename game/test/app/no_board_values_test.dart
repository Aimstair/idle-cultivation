// Board values must not reach real play. The `?board=` fixtures (ui/vm/*_fixture.dart, board_fixture.dart,
// modal_fixtures.dart) hold the canvas sample save (Lin Yue, 7F3K-92QA, "Core Disciple", "Peak Z2", the
// Starter offer's "Worth $9.99 −90%" ...) for board_layout_test.dart and demo mode only. This pumps the
// real screens on a state built without any fixture (a new cultivator, then a mid-game one) and checks
// that none of those board-only literals is drawn, and that the shown version is pubspec's.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/controller.dart';
import 'package:idle_cultivation/app/router/routes.dart';
import 'package:idle_cultivation/app/ui/modals/f52_starter_offer.dart';
import 'package:idle_cultivation/app/ui/modals/f66_menu.dart';
import 'package:idle_cultivation/app/ui/modals/modal_queue.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Literals that exist only on the boards (and in their fixtures).
const _boardOnly = [
  'Lin Yue', '林月', '7F3K-92QA', 'Core Disciple', 'Peak Z2', '1d 13h', r'Worth $', '−90%', 'Season 3', '12d 4h',
  '#1,284', '12.4K', 'Ghost-Light Sword', 'Manual Fragment 5–10',
];

const _routes = [
  '/', '/gear', '/character/overview', '/character/techniques', '/character/bag', '/map', '/dungeons', '/life/workers',
  '/quests', '/achievements', '/ranks', '/mail', '/routine', '/shop/featured', '/shop/jade', '/shop/jadeshop', '/settings',
  '/cosmetics', '/event', '/rebirth', // (F65 Memory starts the audio fades on open: its timer outlives the test)
];

GameController _controller({required bool midGame}) {
  final g = GameController()..audio.muted = true;
  final s = g.state
    ..name = 'Yun Xue'
    ..playerId = 'AB12-CD34'
    ..tutorialSkipped = true;
  if (midGame) {
    s
      ..realm = 4
      ..level = 4
      ..bodyStage = 1
      ..bodyLayer = 6
      ..stones = 48200
      ..jade = 320
      ..playSeconds = 3 * 3600;
    s.qiMax = qiCap(4, 4);
    s.qi = s.qiMax * .5;
  }
  g.ready = true;
  return g;
}

String _shown(WidgetTester tester) => [
      for (final r in tester.widgetList<RichText>(find.byType(RichText))) r.text.toPlainText(),
      for (final e in tester.widgetList<EditableText>(find.byType(EditableText))) e.controller.text,
    ].join('\n');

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

void main() {
  setUpAll(_loadFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a new cultivator has no name until creation, and the shown version is pubspec\'s', () {
    expect(GameState().name, isEmpty); // F63 offers a random brush name; the boards' Lin Yue is fixture-only
    final m = RegExp(r'^version:\s*([\d.]+)\+(\d+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())!;
    expect('$appVersion+$appBuild', '${m.group(1)}+${m.group(2)}', reason: 'run py tool/gen_version.py');
  });

  for (final midGame in [false, true]) {
    testWidgets('real screens show no board-only value (${midGame ? 'mid-game' : 'new'} save)', (tester) async {
      final found = <String>[];
      void check(WidgetTester tester, String where) {
        final text = _shown(tester);
        for (final lit in _boardOnly) {
          if (text.contains(lit)) found.add('$where shows the board value "$lit"');
        }
      }

      var menuText = '';
      // only what is drawn counts here (layout is board_layout_test.dart's job; the test binding has no audio
      // session, as there): framework errors are ignored while the screens run
      final onError = FlutterError.onError;
      FlutterError.onError = (_) {};
      try {
        final g = _controller(midGame: midGame);
        expect(g.demoMode, isFalse);
        final router = buildRouter(g);
        g.router = router;
        await tester.binding.setSurfaceSize(const Size(390, 844));
        await tester.pumpWidget(MediaQuery(
          data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            routerConfig: router,
          ),
        ));
        for (final route in _routes) {
          router.go(route);
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          check(tester, route);
        }
        // the Menu (F66) and the Starter offer (F52), pumped on their own
        for (final modal in ['F66', 'F52']) {
          final e = ModalEntry(modal, const {}, 0, 0);
          await tester.pumpWidget(MediaQuery(
            data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              localizationsDelegates: L10n.localizationsDelegates,
              supportedLocales: L10n.supportedLocales,
              home: Material(child: modal == 'F66' ? F66Menu(g, e) : F52StarterOffer(g, e)),
            ),
          ));
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          check(tester, modal);
          if (modal == 'F66') menuText = _shown(tester);
        }
        await tester.pumpWidget(const SizedBox());
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(seconds: 1));
        }
      } finally {
        FlutterError.onError = onError;
      }
      expect(found, isEmpty, reason: found.join('\n'));
      expect(menuText, contains('$appVersion ($appBuild)'), reason: 'the Menu shows pubspec\'s version');
    });
  }
}
