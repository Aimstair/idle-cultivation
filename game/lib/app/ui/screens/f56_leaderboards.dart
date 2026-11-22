// F56 Ranks: a port of design/screens/F56_Leaderboards.dc.html (390 x 844). The Starlight Observatory
// dimmed with twinkling stars; the 天榜 header with the scope chip; tabs Realm · Power · Trial Tower;
// the season strip with its rewards; the top-3 podium (portraits in silver / gold / bronze rings, the
// crown); rows #4-8 (rank, portrait, name, title, realm chip, score); your row pinned at the bottom with
// today's change; the footer note.
// Local only in this build (13-Sect-Events: ranks need cloud-validated saves): your own score among an
// offline sample. The scope chip says "Local", the strip "Offline sample", and every sample row carries
// SAMPLE in its title line, so no sample cultivator passes for a real player. Rules: core sim/ranks.dart.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart' show RichLine;
import '../vm/modal_vm.dart' show fmtInt, realmAt;
import 'f54_quests.dart';
import 'play_common.dart';

/// ▲ (the fonts have no glyph for it).
const _gUp = GlyphDef(fills: ['M12 4l9 16H3z'], width: 0);
const _gGlobe = GlyphDef(strokes: ['M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18z', 'M3 12h18M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18'], width: 2.4);

/// Alpha boxes of the hero masters (the M1 sprites are trimmed to alpha; the board crops the untrimmed cutout).
const _trim = <String, Rect>{
  'hero_m_battle': Rect.fromLTRB(0, .0241, 1, .9896),
  'hero_f_golden_core': Rect.fromLTRB(0, .0072, .9961, .9948),
  'hero_f_stand': Rect.fromLTRB(.0068, .0124, .9473, .9935),
  'hero_m_golden_core': Rect.fromLTRB(.0244, .002, .9795, .9967),
  'hero_f_battle': Rect.fromLTRB(.0068, .0365, 1, .9993),
  'hero_m_stand': Rect.fromLTRB(.1152, .0085, .8252, .9961),
};

/// `.pf` round portrait: the hero art cropped to the face (board crops, scaled to [size]).
Widget rankPortrait(String sprite, double size, {Color border = K.goldRim, double borderW = 0}) {
  final big = size >= 50;
  final w = size * (big ? 2.6 : 2.75), h = w * 1.5;
  final l = size * (big ? -.79 : -.87), tp = size * (big ? -.225 : -.27);
  final f = _trim[sprite] ?? const Rect.fromLTRB(0, 0, 1, 1);
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const RadialGradient(center: Alignment(0, -.4), radius: .8, colors: [Color(0xFF4E6AC0), Color(0xFF1A2450)]),
      border: borderW > 0 ? Border.all(color: border, width: borderW) : null,
      boxShadow: borderW > 0 ? const [BoxShadow(color: K.rose, spreadRadius: 1.5)] : null,
    ),
    child: ClipOval(child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: l + f.left * w - borderW, top: tp + f.top * h - borderW, width: (f.right - f.left) * w, height: (f.bottom - f.top) * h,
          child: KitImage(Art.char(sprite), fit: BoxFit.fill)),
    ])),
  );
}

class F56Leaderboards extends StatefulWidget {
  final GameController g;
  /// The tab to open on: 'realm', 'power' (default) or 'tower' (the Trial Tower's leaderboard card).
  final String? tab;
  const F56Leaderboards(this.g, {super.key, this.tab});
  @override
  State<F56Leaderboards> createState() => _F56State();
}

class _F56State extends State<F56Leaderboards> {
  late String board = const ['realm', 'power', 'tower'].contains(widget.tab) ? widget.tab! : 'power';
  GameController get g => widget.g;
  Sim get sim => g.sim;

  String _score(L10n t, RankRow r) => switch (board) {
        'realm' => '${realmAt(r.realm).id} ${r.level}',
        'power' => fmtNum(r.score),
        _ => t.rkFloor('${r.score.round()}'),
      };

  String _realmChip(RankRow r) => '${realmAt(r.realm).id} ${r.level}';

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return ListenableBuilder(listenable: g, builder: (context, _) {
      final rows = sim.ranks(board);
      final me = rows.firstWhere((r) => r.you);
      final gain = sim.rankGainToday(board);
      final towerEmpty = board == 'tower';
      final top3 = rows.take(3).toList();
      final rest = rows.skip(3).take(5).toList();
      return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
        ...questBackdrop(bg: 'grounds/ground16_starlight_observatory', dim: .55, bottom: 140, bottomAlpha: .88, petals: false),
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => Stack(children: [
              for (final (x, y, d) in const [(40.0, 150.0, 0.0), (120.0, 135.0, .6), (300.0, 150.0, 1.1), (350.0, 170.0, .3), (200.0, 142.0, 1.5)])
                Builder(builder: (_) {
                  final k = Kf.twinkle(tm, 1.9, d);
                  return Positioned(left: x, top: y, child: Opacity(opacity: k.opacity, child: Transform.scale(scale: k.scale,
                      child: Container(width: 3, height: 3, decoration: const BoxDecoration(shape: BoxShape.circle, color: K.white,
                          boxShadow: [BoxShadow(color: Color(0xCCFFFFFF), blurRadius: 4, spreadRadius: 1)])))));
                }),
            ])))),
        // header
        Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => questBack(context, g), semantics: t.lfBack)),
        const Positioned(left: 60, top: 11, child: Seal('天榜', size: 42, fontSize: 16.5)),
        Positioned(left: 112, top: 22, child: St(t.rkTitle, size: 21)),
        Positioned(right: 12, top: 20, child: headerChip(const Glyph(_gGlobe, size: 13, color: K.goldEdge), t.rkLocal)),
        // tabs
        Positioned(left: 8, top: 78, width: 374, child: Row(children: [
          for (final (i, (k, label)) in [('realm', t.rkTabRealm), ('power', t.rkTabPower), ('tower', t.rkTabTower)].indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(child: Pressable(sink: 0, semantics: label, onTap: () {
              g.audio.sfx('ui_tap');
              setState(() => board = k);
            }, child: Opacity(opacity: k == board ? 1 : .8, child: FrameBox(k == board ? Frame.tabOn : Frame.tab, height: 40,
                padding: const EdgeInsets.only(bottom: 9), child: Center(child: St(label, size: 13)))))),
          ],
        ])),
        // season strip: the offline sample and the season rewards
        Positioned(left: 12, top: 126, width: 366, height: 54, child: FrameBox(Frame.card, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, top: 0, child: Row(children: [
            St(t.rkSampleLine, size: 13),
            const SizedBox(width: 4),
            St(t.rkSampleWhen, size: 13, color: K.goldEdge),
          ])),
          Positioned(left: 0, top: 19, width: 300, child: RichLine(t.rkRewards('$rankTop100Jade', '$rankTop1000Jade'), maxLines: 1,
              colors: const {'j': K.jade1}, style: nunito(10.5, color: K.muted, height: 1.2))),
          Positioned(right: -4, top: -9, child: KitImage(Art.ui('kit/rewards/chest_gold'), width: 44, height: 44, dropShadow: const Offset(0, 2),
              dropColor: K.shadow50)),
        ]))),
        if (towerEmpty)
          Positioned(left: 12, top: 196, width: 366, child: lockedCard(t.rkTowerEmpty, t.rkTowerEmptySub))
        else ...[
          // podium
          Positioned(left: 0, top: 188, width: 390, height: 232, child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 125, top: -10, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 3),
                child: const RadialGlow(width: 140, height: 140, colors: [Color(0xB3FFE08A), Color(0x00FFE08A)]))))),
            _block(58, 186, 44, 's', '2'),
            _block(147, 170, 60, 'g', '1'),
            _block(236, 196, 34, 'b', '3'),
            if (top3.length > 1) _pod(t, top3[1], 60, 52, 92, 58, 'ach_silver', 96, -2, -19),
            if (top3.isNotEmpty) _pod(t, top3[0], 147, 18, 96, 70, 'ach_gold', 116, -10, -23, first: true),
            if (top3.length > 2) _pod(t, top3[2], 238, 66, 92, 58, 'ach_bronze', 96, -2, -19),
          ])),
          // ranks 4-8
          for (final (i, r) in rest.indexed) Positioned(left: 12, top: 428 + 60.0 * i, width: 366, height: 56, child: _row(t, r)),
        ],
        // you, pinned
        Positioned(left: 12, top: 730, width: 366, height: 62, child: FrameBox(Frame.cardSel, child: Row(children: [
          SizedBox(width: 48, child: FittedBox(fit: BoxFit.scaleDown, child: St(towerEmpty && me.score <= 0 ? '—' : '#${fmtInt(me.rank.toDouble())}',
              size: 13, color: K.jade1, align: TextAlign.center))),
          const SizedBox(width: 6),
          rankPortrait(g.state.female ? 'hero_f_stand' : 'hero_m_stand', 38, border: K.jadeBar1, borderW: 2),
          const SizedBox(width: 8),
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (_hanzi.isNotEmpty) ...[BrushText(_hanzi, size: 14, shadows: const [Shadow(offset: Offset(0, 2), color: K.rose)]), const SizedBox(width: 5)],
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(g.state.name, size: 12.5))),
              const SizedBox(width: 5),
              St.thin(t.rkYou, size: 10, color: K.jade1),
            ]),
            const SizedBox(height: 2),
            Row(children: [
              Flexible(child: Text(me.title.isEmpty ? t.rkNoTitle : me.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: nunito(10, color: K.muted, height: 1.2))),
              if (gain > 0) ...[
                Text(' · ', style: nunito(10, color: K.muted, height: 1.2)),
                const Glyph(_gUp, size: 8, color: K.muted),
                Text(t.rkToday('$gain').replaceFirst('▲', ''), style: nunito(10, color: K.muted, height: 1.2)),
              ],
            ]),
          ])),
          KitChip(_realmChip(me), size: 10.5, color: K.hpText, thin: true),
          const SizedBox(width: 8),
          SizedBox(width: 60, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
              child: St(_score(t, me), size: 14, color: K.jade1, align: TextAlign.right))),
        ]))),
        // footer
        Positioned(left: 18, top: 802, width: 354, child: Row(children: [
          KitImage(Art.ui('kit/controls/btn_info'), width: 24, height: 24),
          const SizedBox(width: 8),
          Expanded(child: Text(t.rkFooter, style: nunito(10.5, color: K.muted, height: 1.25))),
        ])),
        toastLane(g, top: 150),
      ]));
    });
  }

  String get _hanzi => g.state.nameHanzi.isNotEmpty ? g.state.nameHanzi : (g.state.name == 'Lin Yue' ? '林月' : '');

  Widget _block(double left, double top, double h, String kind, String n) {
    final colors = switch (kind) {
      'g' => const [K.gold2, Color(0xFFB8812A), K.rose1],
      's' => const [Color(0xFFE4DEEC), Color(0xFF8E8AA6), K.rose2],
      _ => const [Color(0xFFE8A060), Color(0xFFA0582A), K.rose2],
    };
    return Positioned(left: left, top: top, width: 96, height: h, child: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors, stops: const [0, .4, 1]),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(3)),
        border: Border.all(color: K.rose, width: 2.5),
        boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 4))],
      ),
      child: Stack(children: [
        Positioned.fill(child: Container(decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(1)),
            border: Border.all(color: const Color(0x8CFFE7A0), width: 2)))),
        Positioned(left: 0, right: 0, top: 6, child: St(n, size: 21, align: TextAlign.center)),
      ]),
    ));
  }

  Widget _pod(L10n t, RankRow r, double left, double top, double w, double pf, String ring, double ringSize, double rl, double rt,
      {bool first = false}) {
    final sub = '${r.sample ? t.rkSample : r.title.toUpperCase()} · ${_realmChip(r)}';
    return Positioned(left: left, top: top, width: w, child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
      Column(mainAxisSize: MainAxisSize.min, children: [
        rankPortrait(r.sprite, pf),
        SizedBox(height: first ? 26 : 22),
        SizedBox(width: w + 20, child: FittedBox(fit: BoxFit.scaleDown, child: St(r.you ? g.state.name : r.name, size: first ? 14 : 12.5,
            color: r.you ? K.jade1 : K.white))),
        const SizedBox(height: 2),
        SizedBox(width: w + 10, child: FittedBox(fit: BoxFit.scaleDown, child: St.thin(sub, size: 9.5, color: K.muted, spacing: .6))),
        const SizedBox(height: 2),
        St(_score(t, r), size: first ? 16 : 14, color: K.goldEdge),
      ]),
      Positioned(left: rl, top: rt, child: IgnorePointer(child: KitImage(Art.ui('kit/rewards/$ring'),
          width: ringSize, height: ringSize))),
      if (first)
        Positioned(top: -34, child: CustomPaint(size: const Size(34, 26), painter: _Crown())),
    ]));
  }

  Widget _row(L10n t, RankRow r) => Semantics(
        label: t.rkRowLabel('${r.rank}', r.name, _score(t, r)),
        child: FrameBox(r.you ? Frame.cardSel : Frame.card, child: Row(children: [
          SizedBox(width: 32, child: St('${r.rank}', size: 15, color: K.goldEdge, align: TextAlign.center)),
          const SizedBox(width: 8),
          rankPortrait(r.sprite, 32, borderW: 2),
          const SizedBox(width: 8),
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: St(r.you ? g.state.name : r.name, size: 12.5, color: r.you ? K.jade1 : K.white)),
            const SizedBox(height: 1),
            Text(r.sample ? '${r.title} · ${t.rkSample}' : (r.title.isEmpty ? t.rkNoTitle : r.title), maxLines: 1,
                style: nunito(10, color: K.dim, height: 1.2)),
          ])),
          KitChip(_realmChip(r), size: 10.5, color: K.hpText, thin: true),
          const SizedBox(width: 8),
          SizedBox(width: 60, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
              child: St(_score(t, r), size: 14, align: TextAlign.right))),
        ])),
      );
}

/// The winner's crown (board SVG 34 x 26).
class _Crown extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final body = Path()
      ..moveTo(3, 22)
      ..lineTo(1, 6)
      ..lineTo(10, 13)
      ..lineTo(17, 2)
      ..lineTo(24, 13)
      ..lineTo(33, 6)
      ..lineTo(31, 22)
      ..close();
    c.drawPath(body.shift(const Offset(0, 2)), Paint()..color = K.shadow50);
    c.drawPath(body, Paint()..color = K.gold2);
    c.drawPath(body, Paint()
      ..color = K.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round);
    c.drawLine(const Offset(3, 22), const Offset(31, 22), Paint()
      ..color = const Color(0xFF9A5E14)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round);
    c.drawCircle(const Offset(17, 15), 2.6, Paint()..color = const Color(0xFFE0533D));
    c.drawCircle(const Offset(17, 15), 2.6, Paint()
      ..color = K.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(_Crown o) => false;
}
