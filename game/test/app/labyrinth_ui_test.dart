// D5 Void Labyrinth in the UI (content/04-Dungeons D5): the "Labyrinth paths" row of F11 Combat settings
// (shown once D5 is open) lays out in every language and switches the setting. The fork panel itself is
// the F10D5 board fixture (board_layout_test.dart).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/controller.dart';
import 'package:idle_cultivation/app/ui/modals/f11_combat_settings.dart';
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

void _useContent(String lang) {
  final f = File('assets/l10n/content_$lang.json');
  ContentText.use(lang, lang == 'en' || !f.existsSync() ? const {} : Map<String, String>.from(jsonDecode(f.readAsStringSync()) as Map));
}

void main() {
  setUpAll(_loadFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDownAll(() => _useContent('en'));

  for (final locale in L10n.supportedLocales) {
    testWidgets('F11 Labyrinth paths row fits and toggles [${locale.languageCode}]', (tester) async {
      _useContent(locale.languageCode);
      final errors = <String>[];
      final onError = FlutterError.onError;
      FlutterError.onError = (d) {
        final s = d.toString();
        if (s.contains('overflowed')) errors.add(s.split('\n').firstWhere((l) => l.contains('overflowed')));
      };
      final g = GameController()..audio.muted = true;
      g.debugBoard('F10D5'); // Void Breaking with the Garden's Tier II cleared: the Labyrinth is open
      g.state.labyrinthManual = false;
      try {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        await tester.pumpWidget(MediaQuery(
          data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: locale,
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            home: ListenableBuilder(listenable: g, builder: (_, _) => SizedBox(width: 390, height: 844, child: F11CombatSettings(g, onClose: () {}))),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 300));
        final t = await L10n.delegate.load(locale);
        expect(find.text(t.bvLabyrinthPaths), findsOneWidget);
        expect(find.text(t.bvPathsAuto), findsOneWidget);
        await tester.tap(find.text(t.bvLabyrinthPaths));
        await tester.pump(const Duration(milliseconds: 300));
        expect(g.state.labyrinthManual, true);
        expect(find.text(t.bvPathsChoose), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      } finally {
        FlutterError.onError = onError;
      }
      expect(errors, isEmpty);
    });
  }
}
