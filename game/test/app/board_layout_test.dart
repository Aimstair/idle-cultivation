// Layout sweep: every `?board=` fixture (GameController.boardDemos) pumped in the real router on the
// 390 x 844 stage with the real fonts; fails on any RenderFlex / overflow error ("text must fit with spare
// room", M1-BUILD.md). Overlaps and tight padding still need a look at the web captures.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/controller.dart';
import 'package:idle_cultivation/app/router/routes.dart';
import 'package:idle_cultivation/app/ui/vm/onboarding.dart';
import 'package:idle_cultivation/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  const families = {
    'Baloo2': ['Baloo2-Bold.ttf', 'Baloo2-ExtraBold.ttf'],
    'Nunito': ['Nunito-Bold.ttf', 'Nunito-ExtraBold.ttf'],
    'MaShanZheng': ['MaShanZheng-M1.ttf'],
  };
  for (final e in families.entries) {
    final loader = FontLoader(e.key);
    for (final f in e.value) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f').readAsBytesSync())));
    }
    await loader.load();
  }
}

// the launch frames and the opening cutscene hold timed sequences of their own (launch_test.dart)
const _skip = {'F00', 'F00A', 'F00B', 'F00C', 'F62', 'F62A', 'F62B', 'F62C', 'F62D'};

void main() {
  setUpAll(_loadFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // each board as its fixture sets it, then stressed: the longest hero name (16, F63) and huge purses
  for (final stress in [false, true]) {
    for (final board in GameController.boardDemos.keys.where((b) => !_skip.contains(b))) {
      testWidgets('$board lays out without overflow${stress ? ' (long name, big numbers)' : ''}', (tester) async {
        final errors = <String>[];
        final onError = FlutterError.onError;
        FlutterError.onError = (d) {
          final s = d.toString();
          if (!s.contains('overflowed')) return;
          final lines = s.split('\n');
          final at = lines.where((l) => l.contains('lib/app/')).map((l) => l.trim().replaceAll(RegExp(r'^.*lib/app/'), 'lib/app/'));
          errors.add('${lines.firstWhere((l) => l.contains('overflowed')).trim()}  at ${at.take(2).join(' < ')}');
        };
        try {
          final g = GameController()..audio.muted = true;
          g.debugBoard(board);
          if (!ShellDirector.fixtureTutorial) g.state.tutorialSkipped = true;
          if (stress) {
            g.state
              ..name = 'Wangwuwenwanwuwe'
              ..stones = 999.9e12
              ..jade = 99999999;
          }
          g.ready = true;
          final router = buildRouter(g);
          g.router = router;
          await tester.binding.setSurfaceSize(const Size(390, 844));
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
              child: MaterialApp.router(
                debugShowCheckedModeBanner: false,
                localizationsDelegates: L10n.localizationsDelegates,
                supportedLocales: L10n.supportedLocales,
                routerConfig: router,
              ),
            ),
          );
          router.go(g.initialRoute ?? '/'); // the router opens on the launch (F00) outside a `?board=` page
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          await tester.pumpWidget(const SizedBox());
          for (var i = 0; i < 10; i++) {
            await tester.pump(const Duration(seconds: 1));
          }
        } finally {
          FlutterError.onError = onError;
        }
        expect(errors, isEmpty, reason: '$board: ${errors.join('\n$board: ')}');
      });
    }
  }
}
