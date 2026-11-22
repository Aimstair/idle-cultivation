// F65 Memory Fragments, the Past Life journal, following design/screens/F65_Memory.dc.html
// (390 x 844): the Starlight Observatory dimmed to a night of memory, twinkling stars and rising
// shards; header (前世 seal, the "n / 9" chip), the Remembered bar and "Next: reach <realm>"; the
// remembered fragments as cards (realm seal, number and realm, the line); the open one on parchment
// (title, vignette, full text, where it was remembered, Replay memory, the Path chapter it starts);
// the locked ones greyed with a padlock ("Reach <realm> to remember"); "The last memory waits beyond
// Ascension". The list scrolls when more than four are remembered. Route /memory (?f=N opens N), from
// the Menu's Journal and the Realm reached screen's fragment line. Data: content/memories.dart.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import 'life_common.dart';

class F65Memory extends StatefulWidget {
  final GameController g;
  final int? open;
  const F65Memory(this.g, {super.key, this.open});
  @override
  State<F65Memory> createState() => _F65MemoryState();
}

const _cn = ['', '一', '二', '三', '四', '五', '六', '七', '八', '九'];

String realmName(int n) => Balance.realmNames[n.clamp(0, Balance.realmNames.length - 1)];
String _seal(int n) => 'kit/status/seal_${(n + 1).toString().padLeft(2, '0')}_${Balance.realmIds[n].toLowerCase()}';

class _F65MemoryState extends State<F65Memory> {
  GameController get g => widget.g;
  Sim get sim => g.sim;
  int? _open;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || g.demoMode) return;
      g.act((sm) => sm.markMemoriesSeen()); // clears the Menu's Journal badge
      g.saveSoon();
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const Bleed(child: ColoredBox(color: K.page));
          final t = L10n.of(context);
          final have = sim.memoriesRemembered, newest = sim.newestMemory;
          final open = _open ?? (widget.open != null && sim.memoryUnlocked(widget.open!) ? widget.open! : newest);
          final nextLocked = memories.where((m) => !sim.memoryUnlocked(m.n)).firstOrNull;
          // the column: remembered rows (62 apart), the open card (236 + 12), locked rows (54 apart)
          final kids = <Widget>[];
          for (final m in memories) {
            if (!sim.memoryUnlocked(m.n)) {
              kids.add(Padding(padding: const EdgeInsets.only(bottom: 6), child: _locked(t, m)));
            } else if (m.n == open) {
              kids.add(Padding(padding: const EdgeInsets.only(top: 2, bottom: 12), child: _card(context, t, m, m.n == newest)));
            } else {
              kids.add(Padding(padding: const EdgeInsets.only(bottom: 6), child: _row(t, m)));
            }
          }
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            // full bleed (kit/bleed.dart)
            const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
            Positioned.fill(child: Bleed(child: KitImage(Art.bg('grounds/ground16_starlight_observatory'), fit: BoxFit.cover))),
            const Positioned.fill(child: IgnorePointer(child: Bleed(child: ColoredBox(color: Color(0xA81A0E22))))),
            const Positioned(left: 0, right: 0, top: 0, height: 150, child: IgnorePointer(child: EdgeBand.top(outer: Color(0xEB100614), child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Color(0xEB100614), Color(0x8C100614), Color(0x00100614)], stops: [0, .55, 1])))))),
            const Positioned(left: 0, right: 0, bottom: 0, height: 120, child: IgnorePointer(child: EdgeBand.bottom(outer: Color(0xE6100614), child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00100614), Color(0xE6100614)])))))),
            Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => Stack(children: [
              for (final (x, y, d) in const [(40.0, 120.0, 0.0), (330.0, 96.0, .7), (300.0, 200.0, 1.3), (70.0, 300.0, .4)])
                Positioned(left: x, top: y, child: Builder(builder: (_) {
                  final tw = Kf.twinkle(tm, 1.9, d);
                  return Opacity(opacity: tw.opacity, child: Transform.scale(scale: tw.scale, child: Container(width: 4, height: 4,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFF6E0),
                          boxShadow: [BoxShadow(color: Color(0xE6FFF6E0), blurRadius: 6, spreadRadius: 1)]))));
                })),
              if (!reduceMotion(c))
                for (final (x, y, d) in const [(356.0, 700.0, 0.0), (22.0, 640.0, 2.4), (340.0, 420.0, 4.1)])
                  Builder(builder: (_) {
                    final r = Kf.rise(tm, 6, d);
                    return Positioned(left: x, top: y + r.dy, child: Opacity(opacity: (r.opacity * .9).clamp(0.0, 1.0),
                        child: Transform.scale(scale: r.scale, child: CustomPaint(size: const Size(7, 11), painter: _Shard()))));
                  }),
            ])))),
            // the scrolling journal under the header
            Positioned(left: 0, right: 0, top: 92, bottom: 0, child: ClipRect(child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                ...kids,
                Padding(padding: const EdgeInsets.only(top: 2, bottom: 16), child: Text(t.mfLast, textAlign: TextAlign.center,
                    style: nunito(10.5, color: K.dim, height: 1.3))),
              ]),
            ))),
            // header
            ...lifeHeader(context, g, seal: '前世', title: '', backLabel: t.lfBack, sealSize: 42, sealFont: 16.5),
            Positioned(left: 112, top: 14, child: St(t.mfTitle, size: 21)),
            Positioned(left: 113, top: 40, width: 196, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: Text(t.mfSub, maxLines: 1, style: nunito(11, color: K.muted, height: 1)))),
            Positioned(right: 12, top: 20, child: Container(
              padding: const EdgeInsets.fromLTRB(9, 4, 9, 4),
              decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5),
                  boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                KitImage(Art.ui('kit/rewards/quest_story'), width: 16, height: 16),
                const SizedBox(width: 5),
                St.thin(t.mfCount('$have', '${memories.length}'), size: 11.5, color: K.karma1),
              ]),
            )),
            // story progress
            Positioned(left: 14, top: 70, width: 362, child: Row(children: [
              Text(t.mfRemembered.toUpperCase(), style: lbl(color: K.karma1)),
              const SizedBox(width: 8),
              Expanded(child: KitBar(have / memories.length, tone: BarTone.violet)),
              const SizedBox(width: 8),
              RichLineLite(nextLocked == null ? t.mfAll : t.mfNext(realmName(nextLocked.n)), style: nunito(10.5, color: K.dim, height: 1.2)),
            ])),
          ]));
        },
      );

  Widget _sealArt(int n, {double size = 36, double font = 11.5, bool locked = false}) => SizedBox(width: size, height: size, child: Stack(children: [
        Positioned.fill(child: KitImage(Art.ui(_seal(n)), dropShadow: const Offset(0, 2), dropColor: K.shadow,
            filter: locked ? grayBright(1, .6) : null)),
        Positioned.fill(child: Padding(padding: EdgeInsets.only(top: size > 40 ? 3 : 2), child: Center(child: Text(stack2(memories[n - 1].hanzi),
            textAlign: TextAlign.center,
            style: brush(font, color: locked ? const Color(0xFFD8D8E0) : const Color(0xFFFFF0B0), height: .92).copyWith(shadows: locked
                ? const [Shadow(offset: Offset(0, 1), color: Color(0xFF2A2A30))]
                : const [Shadow(offset: Offset(0, 1), color: Color(0xFF7A1008)), Shadow(blurRadius: 2, color: Color(0xFF7A1008))]))))),
      ]));

  Widget _row(L10n t, MemoryDef m) => Pressable(
        sink: 2,
        semantics: '${t.mfFragment(memoryNumerals[m.n])} · ${realmName(m.n)}',
        onTap: () {
          g.audio.sfx('ui_tap');
          setState(() => _open = m.n);
        },
        child: KitCard(height: 56, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: -1, top: -1.5, child: _sealArt(m.n)),
          Positioned(left: 48, top: -1, right: 14, child: Text.rich(TextSpan(children: [
            TextSpan(text: t.mfFragment(memoryNumerals[m.n])),
            TextSpan(text: ' · ${realmName(m.n)}', style: const TextStyle(fontSize: 11, color: K.karma1)),
          ]), maxLines: 1, style: baloo(12.5).copyWith(shadows: KOutline.st))),
          Positioned(left: 48, right: 14, top: 15, child: Text('"${m.line ?? t.mfUnwritten}"', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: nunito(10, color: K.muted, height: 1.2).copyWith(fontStyle: FontStyle.italic))),
          const Positioned(right: -4, top: 6, child: Glyph(GlyphDef(strokes: ['M8 4l8 8-8 8'], width: 4), size: 14, color: K.goldEdge)),
        ])),
      );

  Widget _locked(L10n t, MemoryDef m) => Semantics(
        label: t.mfLockedLabel(memoryNumerals[m.n], realmName(m.n)),
        child: Opacity(opacity: .72, child: KitCard(height: 48, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: -1, top: -1.5, child: _sealArt(m.n, locked: true)),
          Positioned(left: 21, top: 9, child: KitImage(Art.ui('kit/map/lock_badge'), width: 18, height: 18)),
          Positioned(left: 48, top: -1, right: 0, child: Text.rich(TextSpan(children: [
            TextSpan(text: t.mfFragment(memoryNumerals[m.n])),
            TextSpan(text: ' · ${realmName(m.n)}', style: const TextStyle(fontSize: 11)),
          ]), maxLines: 1, style: baloo(12.5, color: const Color(0xFFC9B8A4)).copyWith(shadows: KOutline.thin))),
          Positioned(left: 48, right: 0, top: 15, child: Text(t.mfLocked(realmName(m.n)), maxLines: 1, overflow: TextOverflow.ellipsis,
              style: nunito(10, color: K.dim, height: 1.2))),
        ]))),
      );

  Widget _card(BuildContext context, L10n t, MemoryDef m, bool newest) {
    final label = newest ? t.mfNewest(memoryNumerals[m.n], realmName(m.n)) : t.mfOpenLabel(memoryNumerals[m.n], realmName(m.n));
    return KitParchment(height: 236, child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: -14, top: -18, child: _sealArt(m.n, size: 54, font: 17)),
      Positioned(left: 44, top: -10, child: Text(label.toUpperCase(), style: lbl(color: K.ink2, size: 9.5))),
      Positioned(left: 44, top: 4, right: 36, child: Text(m.title ?? realmName(m.n), maxLines: 1, overflow: TextOverflow.ellipsis,
          style: baloo(17, color: K.ink))),
      Positioned(right: -4, top: -5, child: PaperSeal('忆${_cn[m.n]}', size: 34)),
      const Positioned(left: -6, top: 28, child: _Vignette()),
      Positioned(left: 112, right: -2, top: 30, child: Text('"${m.line ?? t.mfUnwritten}"', maxLines: 5, overflow: TextOverflow.ellipsis,
          style: nunito(12, color: K.ink, height: 1.35).copyWith(fontStyle: FontStyle.italic))),
      // stops 8 px inside the parchment's right rim (a long realm name ran onto it)
      Positioned(left: 112, right: 8, top: 132, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
          child: Text(t.mfRememberedAt(realmName(m.n)), maxLines: 1, style: nunito(10, color: K.ink2, height: 1.2)))),
      Positioned(left: -2, right: -2, top: 156, child: Row(children: [
        BtnBox(tone: BtnTone.dark, width: 150, height: 40, semantics: t.mfReplay, onTap: () {
          g.audio.sfx('ui_tap');
          GoRouter.of(context).push('/intro?replay=1');
        }, child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Glyph(GlyphDef(fills: ['M7 5l12 7-12 7z']), size: 14, color: K.cream),
          const SizedBox(width: 5),
          St.thin(t.mfReplay, size: 12),
        ])),
        const SizedBox(width: 8),
        if (m.chapter != null)
          Expanded(child: RichLineLite(t.mfPath('${m.chapter}'), strong: K.ink, style: nunito(10.5, color: K.ink2, height: 1.2))),
      ])),
    ]));
  }
}

class _Shard extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawPath(Path()
      ..moveTo(s.width * .5, 0)
      ..lineTo(s.width, s.height * .4)
      ..lineTo(s.width * .7, s.height)
      ..lineTo(0, s.height * .7)
      ..close(), Paint()..color = K.white);
  }

  @override
  bool shouldRepaint(_Shard o) => false;
}

/// The ink-wash vignette of the open fragment (the board's 112 px SVG): a golden figure on a peak,
/// a red-eyed shadow behind, white shards.
class _Vignette extends StatelessWidget {
  const _Vignette();
  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size(112, 112), painter: _VignettePainter());
}

class _VignettePainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final frame = RRect.fromRectAndRadius(const Rect.fromLTWH(2, 2, 108, 108), const Radius.circular(10));
    c.save();
    c.clipRRect(frame);
    c.drawRRect(frame, Paint()..shader = const RadialGradient(center: Alignment(0, -.2), radius: .6 * 1.41,
        colors: [Color(0xFF6A4AC0), Color(0xFF1E1030)]).createShader(frame.outerRect));
    c.drawCircle(const Offset(56, 52), 34, Paint()..shader = const RadialGradient(colors: [Color(0xE6FFE7A0), Color(0x00FFE7A0)])
        .createShader(Rect.fromCircle(center: const Offset(56, 52), radius: 34)));
    c.drawPath(svgPath('M8 104 L30 70 L46 84 L62 60 L80 82 L104 68 L104 104Z'), Paint()..color = const Color(0xFF2A1A3A));
    c.drawPath(svgPath('M2 104 L22 90 L40 98 L60 86 L78 96 L110 84 L110 110 L2 110Z'), Paint()..color = const Color(0xFF160C22));
    c.drawPath(svgPath('M72 44 c-6 10 -4 22 2 32 l8 -4 c-4 -10 -2 -20 4 -28z'), Paint()..color = const Color(0xE60C0612));
    c.drawCircle(const Offset(78, 48), 1.6, Paint()..color = const Color(0xFFFF3A2A));
    c.drawCircle(const Offset(82, 47), 1.6, Paint()..color = const Color(0xFFFF3A2A));
    final fig = svgPath('M50 42 c0 -6 12 -6 12 0 v4 c6 2 8 8 8 14 l-2 22 h-24 l-2 -22 c0 -6 2 -12 8 -14z');
    c.drawPath(fig, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [K.gold1, Color(0xFFD69A2A)]).createShader(const Rect.fromLTWH(46, 36, 24, 46)));
    c.drawPath(fig, Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 1.6);
    c.drawPath(svgPath('M44 56 l-10 10 M68 56 l12 -6'), Paint()..color = K.gold1..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round);
    final w = Paint()..color = const Color(0xE6FFFFFF);
    for (final d in ['M20 24 l3 -6 l3 6 l-3 4z', 'M92 20 l3 -5 l2 6 l-3 3z', 'M30 44 l2 -4 l2 4 l-2 3z']) {
      c.drawPath(svgPath(d), w);
    }
    c.restore();
    c.drawRRect(frame, Paint()..color = K.roseRim..style = PaintingStyle.stroke..strokeWidth = 2.5);
  }

  @override
  bool shouldRepaint(_VignettePainter o) => false;
}
