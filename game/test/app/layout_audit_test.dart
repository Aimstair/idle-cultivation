// Layout audit (a tool, not part of the normal run): renders every `?board=` fixture like
// board_layout_test.dart and reports what the overflow sweep cannot see: text drawn past its own box
// (St / one-line text with `overflow: visible`), text cut by an ancestor clip, text scaled down too far,
// texts drawn over each other, and kit buttons that overlap or touch. With AUDIT_OUT it also writes a
// PNG of each board for a look by eye.
//   flutter test test/app/layout_audit_test.dart --dart-define=AUDIT=1 [--dart-define=AUDIT_OUT=<dir>]
//     [--dart-define=L10N_LOCALES=en,vi] [--dart-define=AUDIT_BOARDS=F01,F02]
// Findings go to <AUDIT_OUT or build>/layout_audit.txt.

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/controller.dart';
import 'package:idle_cultivation/app/router/routes.dart';
import 'package:idle_cultivation/app/ui/kit/buttons.dart' show Pressable;
import 'package:idle_cultivation/app/ui/vm/onboarding.dart';
import 'package:idle_cultivation/core/data.dart' show ContentText;
import 'package:idle_cultivation/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _on = String.fromEnvironment('AUDIT') != '';
const _out = String.fromEnvironment('AUDIT_OUT');
const _only = String.fromEnvironment('L10N_LOCALES');
const _boards = String.fromEnvironment('AUDIT_BOARDS');
const _skip = {'F00', 'F00A', 'F00B', 'F00C', 'F62', 'F62A', 'F62B', 'F62C', 'F62D'};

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

class _Txt {
  final RenderParagraph p;
  final String text;
  final Rect rect; // global rect of the glyph boxes
  final double scale;
  final double font;
  final Object? route;
  final int order;
  _Txt(this.p, this.text, this.rect, this.scale, this.font, this.route, this.order);
}

bool _hidden(RenderObject r) {
  for (RenderObject? a = r.parent; a != null; a = a.parent) {
    if (a is RenderOpacity && a.opacity < .05) return true;
    if (a is RenderAnimatedOpacity && a.opacity.value < .05) return true;
    if (a is RenderOffstage && a.offstage) return true;
    if (a is RenderSliverOpacity && a.opacity < .05) return true;
  }
  return false;
}

double _scaleOf(RenderBox b) {
  final m = b.getTransformTo(null);
  return math.sqrt(m.storage[0] * m.storage[0] + m.storage[1] * m.storage[1]);
}

Rect _global(RenderBox b, Rect local) {
  final m = b.getTransformTo(null);
  return MatrixUtils.transformRect(m, local);
}

/// The clip rects (global) of [r]'s ancestors that clip.
Rect? _clip(RenderObject r) {
  Rect? c;
  for (RenderObject? a = r.parent; a != null; a = a.parent) {
    if (a is RenderBox && (a is RenderClipRect || a is RenderClipRRect || a is RenderClipPath || a is RenderClipOval ||
        (a is RenderFlex && a.clipBehavior != Clip.none) || a is RenderViewport)) {
      final g = _global(a, Offset.zero & a.size);
      c = c == null ? g : c.intersect(g);
    }
  }
  return c;
}

void main() {
  if (!_on) {
    test('layout audit (run with --dart-define=AUDIT=1)', () {}, skip: 'tool');
    return;
  }
  final outDir = Directory(_out.isEmpty ? 'build/layout_audit' : _out)..createSync(recursive: true);
  final report = File('${outDir.path}/layout_audit.txt');
  final lines = <String>[];
  setUpAll(_loadFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDownAll(() {
    _useContent('en');
    report.writeAsStringSync(lines.join('\n'));
  });

  final locales = [for (final l in L10n.supportedLocales) if (_only.isEmpty || _only.split(',').contains(l.languageCode)) l];
  final boards = [
    for (final b in GameController.boardDemos.keys)
      if (!_skip.contains(b) && (_boards.isEmpty || _boards.split(',').contains(b))) b
  ];
  for (final locale in locales) {
    for (final board in boards) {
      final lang = locale.languageCode;
      testWidgets('audit $board [$lang]', (tester) async {
        _useContent(lang);
        final onError = FlutterError.onError;
        final errs = <String>[];
        FlutterError.onError = (d) {
          final s = d.toString();
          if (s.contains('overflowed')) errs.add(s.split('\n').firstWhere((l) => l.contains('overflowed')).trim());
        };
        final key = GlobalKey();
        try {
          final g = GameController()..audio.muted = true;
          g.debugBoard(board);
          if (!ShellDirector.fixtureTutorial) g.state.tutorialSkipped = true;
          g.state
            ..name = 'Wangwuwenwanwuwe'
            ..stones = 999.9e12
            ..jade = 99999999;
          g.ready = true;
          final router = buildRouter(g);
          g.router = router;
          await tester.binding.setSurfaceSize(const Size(390, 844));
          await tester.pumpWidget(RepaintBoundary(
            key: key,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
              child: MaterialApp.router(
                debugShowCheckedModeBanner: false,
                locale: locale,
                localizationsDelegates: L10n.localizationsDelegates,
                supportedLocales: L10n.supportedLocales,
                routerConfig: router,
              ),
            ),
          ));
          router.go(g.initialRoute ?? '/');
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          // let the images decode
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
          await tester.pump(const Duration(milliseconds: 100));

          final found = <String>[...errs.map((e) => 'FLUTTER $e')];
          // ---- texts
          final txts = <_Txt>[];
          var order = 0;
          void visit(Element e) {
            final r = e.renderObject;
            if (e.widget is RichText && r is RenderParagraph && r.hasSize && r.attached) {
              final text = r.text.toPlainText();
              if (text.trim().isNotEmpty && !_hidden(r)) {
                final boxes = r.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: text.length));
                if (boxes.isNotEmpty) {
                  var local = boxes.first.toRect();
                  for (final b in boxes.skip(1)) {
                    local = local.expandToInclude(b.toRect());
                  }
                  final s = _scaleOf(r);
                  final font = (r.text.style?.fontSize ?? 14) * s;
                  final route = ModalRoute.of(e);
                  final t = _Txt(r, text.replaceAll('\n', ' '), _global(r, local), s, font, route, order++);
                  txts.add(t);
                  final short = t.text.length > 40 ? '${t.text.substring(0, 40)}…' : t.text;
                  // drawn past its own box (one line, overflow visible)
                  final w = r.getMaxIntrinsicWidth(double.infinity);
                  if (r.maxLines == 1 || !r.softWrap) {
                    if (w > r.size.width + 1.5 && r.overflow == TextOverflow.visible) {
                      found.add('PAST-BOX "$short" text ${w.toStringAsFixed(1)} > box ${r.size.width.toStringAsFixed(1)} at ${t.rect.topLeft}');
                    }
                  }
                  if (r.didExceedMaxLines || (r.overflow == TextOverflow.ellipsis && w > r.size.width + .5 && r.maxLines == 1)) {
                    found.add('ELLIPSIS "$short" at ${t.rect.topLeft}');
                  }
                  if (s < .7 || font < 8) {
                    found.add('TINY "$short" scale ${s.toStringAsFixed(2)} font ${font.toStringAsFixed(1)}px at ${t.rect.topLeft}');
                  }
                  final c = _clip(r);
                  if (c != null) {
                    final vis = c.intersect(t.rect);
                    final cutW = t.rect.width - (vis.width < 0 ? 0 : vis.width), cutH = t.rect.height - (vis.height < 0 ? 0 : vis.height);
                    // partly cut (fully clipped = scrolled out, not a problem)
                    if (vis.width > 0 && vis.height > 0 && (cutW > 2 || cutH > t.rect.height * .25)) {
                      found.add('CLIPPED "$short" by ${cutW.toStringAsFixed(1)}x${cutH.toStringAsFixed(1)} at ${t.rect.topLeft}');
                    }
                  }
                  if (t.rect.right > 391 || t.rect.left < -1) {
                    found.add('OFF-STAGE "$short" ${t.rect}');
                  }
                }
              }
            }
            e.visitChildren(visit);
          }

          tester.binding.rootElement!.visitChildren(visit);
          // ---- texts over texts (same route; an outline copy of the same string is by design)
          for (var i = 0; i < txts.length; i++) {
            for (var j = i + 1; j < txts.length; j++) {
              final a = txts[i], b = txts[j];
              if (a.route != b.route) continue;
              // line boxes carry the font's ascent / descent: compare the glyph band only
              Rect band(_Txt t) => Rect.fromLTRB(t.rect.left + 1, t.rect.top + t.font * .22, t.rect.right - 1, t.rect.bottom - t.font * .22);
              final o = band(a).intersect(band(b));
              if (o.width <= 0 || o.height <= 0) continue;
              if (a.text == b.text && (a.rect.center - b.rect.center).distance < 4) continue;
              final small = math.min(a.rect.width * a.rect.height, b.rect.width * b.rect.height);
              if (o.width * o.height < small * .04 && o.height < 3) continue;
              found.add('TEXT-OVERLAP "${a.text.length > 30 ? a.text.substring(0, 30) : a.text}" x "${b.text.length > 30 ? b.text.substring(0, 30) : b.text}" '
                  '${o.width.toStringAsFixed(1)}x${o.height.toStringAsFixed(1)} at ${o.topLeft}');
            }
          }
          // ---- kit buttons that overlap or touch (not nested)
          final taps = <(RenderBox, Rect, Object?)>[];
          for (final e in find.byType(Pressable).evaluate()) {
            final r = e.renderObject;
            if (r is RenderBox && r.hasSize && !_hidden(r) && (e.widget as Pressable).onTap != null) {
              taps.add((r, _global(r, Offset.zero & r.size), ModalRoute.of(e)));
            }
          }
          for (var i = 0; i < taps.length; i++) {
            for (var j = i + 1; j < taps.length; j++) {
              final (ra, a, rta) = taps[i];
              final (rb, b, rtb) = taps[j];
              if (rta != rtb) continue;
              bool nested(RenderObject x, RenderObject y) {
                for (RenderObject? p = x.parent; p != null; p = p.parent) {
                  if (p == y) return true;
                }
                return false;
              }

              if (nested(ra, rb) || nested(rb, ra)) continue;
              if (a.width < 1 || b.width < 1) continue;
              final gapX = math.max(a.left, b.left) - math.min(a.right, b.right);
              final gapY = math.max(a.top, b.top) - math.min(a.bottom, b.bottom);
              final gap = math.max(gapX, gapY);
              // deep overlaps are stacked by design (a badge on an icon, a card in a card's hit box)
              if (gap < 2 && gap > -4) {
                found.add('TAP-${gap < 0 ? 'OVERLAP' : 'TOUCH'} gap ${gap.toStringAsFixed(1)} $a / $b');
              }
            }
          }
          for (final f in found) {
            lines.add('$board [$lang] $f');
          }
          if (_out.isNotEmpty) {
            final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            await tester.runAsync(() async {
              final img = await boundary.toImage(pixelRatio: 1.5);
              final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
              File('${outDir.path}/${board}_$lang.png').writeAsBytesSync(bytes!.buffer.asUint8List());
            });
          }
          await tester.pumpWidget(const SizedBox());
          for (var i = 0; i < 10; i++) {
            await tester.pump(const Duration(seconds: 1));
          }
        } finally {
          FlutterError.onError = onError;
        }
      });
    }
  }
}
