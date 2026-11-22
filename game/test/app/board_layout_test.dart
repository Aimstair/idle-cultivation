// Layout sweep: every `?board=` fixture (GameController.boardDemos) pumped in the real router on the
// 390 x 844 stage with the real fonts, in every language the app ships (L10n.supportedLocales, with that
// language's content strings, assets/l10n/content_<lang>.json); fails on any RenderFlex / overflow error
// ("text must fit with spare room", M1-BUILD.md). This is the translators' safety net (game/L10N.md).
// Overlaps and tight padding still need a look at the web captures.
// `--dart-define=L10N_LOCALES=zh,vi` limits the languages (default: all).

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/controller.dart';
import 'package:idle_cultivation/app/router/routes.dart';
import 'package:idle_cultivation/app/ui/vm/onboarding.dart';
import 'package:idle_cultivation/core/data.dart' show ContentText;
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

// the launch frames and the opening cutscene hold timed sequences of their own (launch_test.dart)
const _skip = {'F00', 'F00A', 'F00B', 'F00C', 'F62', 'F62A', 'F62B', 'F62C', 'F62D'};

/// The content strings of [lang] (English: none), as the app loads them (services/locale.dart).
void _useContent(String lang) {
  final f = File('assets/l10n/content_$lang.json');
  ContentText.use(lang, lang == 'en' || !f.existsSync() ? const {} : Map<String, String>.from(jsonDecode(f.readAsStringSync()) as Map));
}

const _only = String.fromEnvironment('L10N_LOCALES');

void main() {
  setUpAll(_loadFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDownAll(() => _useContent('en'));

  final locales = [for (final l in L10n.supportedLocales) if (_only.isEmpty || _only.split(',').contains(l.languageCode)) l];
  // each board as its fixture sets it, then stressed: the longest hero name (16, F63) and huge purses
  for (final (locale, stress) in [for (final l in locales) for (final s in [false, true]) (l, s)]) {
    for (final board in GameController.boardDemos.keys.where((b) => !_skip.contains(b))) {
      final tag = locale.languageCode == 'en' ? '' : ' [${locale.toLanguageTag()}]';
      testWidgets('$board lays out without overflow${stress ? ' (long name, big numbers)' : ''}$tag', (tester) async {
        _useContent(locale.languageCode);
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
                locale: locale,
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
