// F24 Past-Life Perks, following design/screens/F24_Karma.dc.html (390 x 844): the Yin Spirit Altar
// under a violet tint; header (因果 seal, "Karma · earned · spent · Life", the Karma pill); the three
// branch tabs with their rank chips; the branch window with the perk medallions and their connectors
// (owned = violet, available = rosewood, locked = grey with a padlock, the selected one ringed in
// gold); the selected-perk card (effect, prerequisite, what it opens, Learn · cost); Respec and the
// next rebirth's Karma; the footer with the owned perks. Rules in content/12-Rebirth; the core is
// sim/karma.dart. Route /karma (?branch=dao|body|fortune&sel=<perk id>), opened from F23 Rebirth.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import 'life_common.dart';
import 'play_common.dart';

class F24Karma extends StatefulWidget {
  final GameController g;
  final PerkBranch? branch;
  final String? select;
  const F24Karma(this.g, {super.key, this.branch, this.select});
  @override
  State<F24Karma> createState() => _F24KarmaState();
}

/// The tree's grid (the board's node `left` / `top` inside the window) and the connector space
/// (the board's `svg.lines`: 8 px up-left of the window's content box).
const _colX = [32.0, 95.0, 159.0, 223.0, 286.0];
const _rowY = [14.0, 124.0, 234.0];

String branchName(L10n t, PerkBranch b) => switch (b) { PerkBranch.dao => t.kmDao, PerkBranch.body => t.kmBody, PerkBranch.fortune => t.kmFortune };

class _F24KarmaState extends State<F24Karma> {
  late PerkBranch branch = widget.branch ?? (widget.select != null ? perkById(widget.select!).branch : PerkBranch.fortune);
  late String sel = widget.select ?? perks.firstWhere((p) => p.branch == branch).id;
  bool _respecArmed = false;

  GameController get g => widget.g;
  Sim get sim => g.sim;

  void _pickBranch(PerkBranch b) {
    g.audio.sfx('ui_tap');
    setState(() {
      branch = b;
      sel = perks.firstWhere((p) => p.branch == b).id;
      _respecArmed = false;
    });
  }

  void _learn(L10n t, PerkDef p) {
    final why = sim.perkBlock(p.id);
    switch (why) {
      case PerkBlock.maxed:
        return;
      case PerkBlock.locked:
        lifeToast(g, _need(t, p));
      case PerkBlock.karma:
        lifeToast(g, t.kmNotEnough('${p.cost}'));
      case null:
        g.act((sm) => sm.learnPerk(p.id), sfx: 'ui_claim');
        g.saveSoon();
        lifeToast(g, t.kmLearnedToast(p.name, '${sim.perkRank(p.id)}'), sfx: 'ui_tap');
    }
  }

  void _respec(L10n t) {
    if (!_respecArmed) {
      g.audio.sfx('ui_tap');
      setState(() => _respecArmed = true);
      return;
    }
    setState(() => _respecArmed = false);
    if (g.state.km.perks.isEmpty) return lifeToast(g, t.kmRespecNone);
    int? n;
    g.act((sm) => n = sm.respecPerks());
    if (n == null) return lifeToast(g, t.kmRespecShort);
    g.saveSoon();
    lifeToast(g, t.kmRespecDone('$n'), sfx: 'ui_claim');
  }

  String _need(L10n t, PerkDef p) {
    if (p.needs == null) return '';
    final q = perkById(p.needs!);
    return q.maxRank == 1 ? t.kmNeedsOne(q.name) : t.kmNeeds(q.name, '${p.needsRank}');
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const Bleed(child: ColoredBox(color: K.page));
          final t = L10n.of(context);
          final km = g.state.km;
          final p = perkById(sel);
          final rk = sim.rebirthKarma;
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            // full bleed (kit/bleed.dart)
            const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
            Positioned.fill(child: Bleed(child: KitImage(Art.bg('grounds/ground10_yin_spirit_altar'), fit: BoxFit.cover, alignment: Alignment.topCenter))),
            const Positioned.fill(child: IgnorePointer(child: Bleed(child: ColoredBox(color: Color(0x8F140A22))))),
            const Positioned.fill(child: IgnorePointer(child: BleedGradient(RadialGradient(
                center: Alignment(0, -.4), radius: .95, colors: [Color(0x479A6AE8), Color(0x1F3A1E7A), Color(0x00140A22)], stops: [0, .45, .7])))),
            const Positioned(left: 0, right: 0, top: 0, height: 96, child: IgnorePointer(child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE6100608), Color(0x00100608)])))))),
            const Positioned.fill(child: MoteLayer([Mote.violet(40, 760, 0), Mote.violet(340, 740, 1.8), Mote.violet(200, 800, 3.4)], period: 5)),
            // header
            ...lifeHeader(context, g, seal: '因果', title: t.kmTitle, backLabel: t.lfBack, titleSize: 20),
            Positioned(left: 113, top: 45, child: St.thin(t.kmSub('${km.earned}', '${km.spent}', '${g.state.rebirths + 1}'), size: 10.5, color: K.karma1)),
            Positioned(right: 14, top: 20, child: Semantics(label: t.kmKarmaLabel('${km.karma}'), child: pill([
              KitImage(Art.ui('items/techniques/res_karma'), width: 24, height: 24),
              Text.rich(TextSpan(children: [
                TextSpan(text: '${km.karma}', style: const TextStyle(color: K.karma1)),
                TextSpan(text: ' ${t.kmKarma}'),
              ]), style: baloo(14, color: K.cream, height: 1.2)),
            ], height: 28))),
            // branch tabs
            Positioned(left: 14, top: 72, width: 362, child: Semantics(label: t.kmBranches, child: Row(children: [
              for (final (i, b) in PerkBranch.values.indexed) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(child: _tab(t, b)),
              ],
            ]))),
            // the tree
            Positioned(left: 14, top: 112, width: 362, height: 364, child: Semantics(label: t.kmBranchLabel(branchName(t, branch)),
                child: KitWindow(child: _tree(t)))),
            // the selected perk
            Positioned(left: 14, top: 494, width: 362, height: 196, child: Semantics(label: t.kmSelected(p.name), child: KitCard(child: _card(t, p)))),
            // footer chips
            Positioned(left: 14, width: 362, top: 708, child: Row(children: [
              Shrink(Pressable(sink: 0, semantics: t.kmRespecConfirm, onTap: () => _respec(t), child: Container(
                  height: 26,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  decoration: BoxDecoration(color: const Color(0xBF1A0804), borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: _respecArmed ? K.goldEdge : K.roseRim, width: 1.5)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Glyph(GlyphDef(strokes: ['M4 12a8 8 0 1 0 2.3-5.7', 'M4 4v5h5']), size: 12, color: K.tan),
                    const SizedBox(width: 5),
                    RichLineLite(_respecArmed ? t.kmRespecConfirm : switch (sim.respecPrice) {
                      'free' => t.kmRespecFree('$respecJade'),
                      'token' => t.kmRespecToken,
                      _ => t.kmRespecJade('$respecJade'),
                    }, style: baloo(10.5, color: K.tan, height: 1.2)),
                  ]))), flex: 6),
              const Spacer(),
              Shrink(Pressable(sink: 0, semantics: t.kmNextRebirth('${rk.qi + rk.body}'), onTap: () => lifeOpen(context, g, LifeRoutes.rebirth),
                  child: mini(t.kmNextRebirth('${rk.qi + rk.body}'), kind: MiniKind.violet, height: 26, size: 10.5, gap: 5,
                      padding: const EdgeInsets.symmetric(horizontal: 9), icon: KitImage(Art.ui('hub/rebirth'), width: 16, height: 16))),
                  alignment: Alignment.centerRight, flex: 6),
            ])),
            Positioned(left: 14, width: 362, top: 752, child: Text(_footer(t), textAlign: TextAlign.center,
                style: nunito(10, color: K.tanDim2, height: 1.3))),
            toastLane(g, top: 120),
          ]));
        },
      );

  Widget _tab(L10n t, PerkBranch b) {
    final on = b == branch;
    final n = sim.branchRanks(b);
    final chip = n == 0 ? '0' : n == 1 ? t.kmRank1 : t.kmRanks('$n');
    return Pressable(
      sink: 0,
      semantics: branchName(t, b),
      onTap: on ? null : () => _pickBranch(b),
      child: FrameBox(on ? Frame.tabOn : Frame.tab, height: 42, padding: const EdgeInsets.only(bottom: 9), child: Center(child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            on ? St(branchName(t, b), size: 12.5, color: K.goldEdge) : St.thin(branchName(t, b), size: 13, color: K.muted),
            const SizedBox(width: 6),
            mini(chip, kind: on ? MiniKind.gold : n == 0 ? MiniKind.grey : MiniKind.violet, size: 9, height: 16),
          ])))),
    );
  }

  // ------------------------------------------------------------------ the tree
  Widget _tree(L10n t) {
    final list = perks.where((p) => p.branch == branch).toList();
    final total = sim.branchTotal(branch);
    // the corner note sits where the branch leaves room (F24: bottom right of Fortune)
    final noteTop = branch == PerkBranch.dao ? 174.0 : 284.0;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: -8, top: -8, width: 334, height: 372, child: IgnorePointer(child: CustomPaint(painter: _Lines([
        for (final p in list)
          if (p.lineParent != null) (perkById(p.lineParent!), p, sim.perkUnlocked(p)),
      ])))),
      for (final p in list) Positioned(left: _colX[p.col] - 36, top: _rowY[p.row] - 6, child: _node(t, p)),
      Positioned(left: 196, top: noteTop, width: 116, child: IgnorePointer(child: Text(
          t.kmBranchTotal(branchName(t, branch), '${list.length}', '$total'), textAlign: TextAlign.right,
          style: nunito(9.5, color: K.dim, height: 1.2)))),
    ]);
  }

  Widget _node(L10n t, PerkDef p) {
    final r = sim.perkRank(p.id);
    final own = r > 0;
    final locked = !sim.perkUnlocked(p);
    final selected = p.id == sel;
    final glyphColor = own ? K.white : locked ? const Color(0xFFC8C4D0) : K.goldEdge;
    final label = locked ? t.kmNodeLocked(p.name, _need(t, p), '${p.cost}') : t.kmNodeLabel(p.name, '$r', '${p.maxRank}', '${p.cost}');
    return Pressable(
      sink: 0,
      semantics: label,
      onTap: () {
        g.audio.sfx('ui_tap');
        setState(() {
          sel = p.id;
          _respecArmed = false;
        });
      },
      child: SizedBox(width: 72, height: 84, child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
        if (selected)
          Positioned(left: 6, top: -5, child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 10),
              child: const DashedCircle(size: 60, width: 2.5, color: Color(0xE6FFE7A0))))),
        Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(width: 50, height: 50, child: Stack(clipBehavior: Clip.none, children: [
            _medal(own: own, locked: locked, selected: selected, child: _PerkGlyph(p.id, color: glyphColor, own: own, size: 26)),
            if (!locked) Positioned(right: -4, bottom: -4, child: _rankChip('$r/${p.maxRank}', own)),
            Positioned(left: -4, bottom: -4, child: _costChip('${p.cost}', locked)),
            if (locked) Positioned(right: -6, top: -6, child: KitImage(Art.ui('kit/map/lock_badge'), width: 20, height: 20)),
          ])),
          const SizedBox(height: 3),
          SizedBox(width: 62, child: Text(p.name, textAlign: TextAlign.center, maxLines: 2,
              style: baloo(9.5, color: locked ? K.dim : K.white, height: 1.05).copyWith(shadows: KOutline.thin))),
        ]),
      ])),
    );
  }

  Widget _medal({required bool own, required bool locked, required bool selected, required Widget child, double size = 50}) {
    final grad = own
        ? const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [K.karma1, K.karma2, K.karma3], stops: [0, .55, 1])
        : locked
            ? const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [Color(0xFF5A5A62), Color(0xFF34343C), Color(0xFF18181E)], stops: [0, .6, 1])
            : KGrad.medDark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: grad, border: Border.all(color: K.rose, width: 2.5), boxShadow: [
        const BoxShadow(color: K.shadow, offset: Offset(0, 3)),
        if (selected) ...const [BoxShadow(color: K.goldEdge, spreadRadius: 3), BoxShadow(color: Color(0xFFFFD45A), blurRadius: 18)]
        else if (own) const BoxShadow(color: Color(0xE69A6AE8), blurRadius: 14),
      ]),
      child: Stack(fit: StackFit.expand, children: [
        DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(width: 2,
            color: own || selected ? const Color(0xE6FFF6D6) : locked ? const Color(0x4DC8C8D2) : const Color(0xCCFFE7A0)))),
        Center(child: child),
      ]),
    );
  }

  Widget _rankChip(String s, bool own) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: own ? null : K.rose,
          gradient: own ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.karma1, K.karma2]) : null,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: own ? K.rose : K.goldRim, width: 1.5),
        ),
        child: Text(s, maxLines: 1, style: baloo(9.5, color: own ? K.rose : K.cream, height: 14 / 9.5)),
      );

  Widget _costChip(String s, bool locked) => Container(
        padding: const EdgeInsets.fromLTRB(3, 0, 5, 0),
        decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8),
            border: Border.all(color: locked ? const Color(0xFF6A6A72) : K.karma2, width: 1.5)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          KitImage(Art.ui('items/techniques/res_karma'), width: 10, height: 10),
          const SizedBox(width: 2),
          Text(s, maxLines: 1, style: baloo(9.5, color: locked ? const Color(0xFFB8B4C0) : K.karma1, height: 14 / 9.5)),
        ]),
      );

  // ------------------------------------------------------------------ the selected perk
  Widget _card(L10n t, PerkDef p) {
    final r = sim.perkRank(p.id);
    final block = sim.perkBlock(p.id);
    final maxed = block == PerkBlock.maxed;
    final locked = block == PerkBlock.locked;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 0, right: 0, top: 0, child: Row(children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.medGold, border: Border.all(color: K.rose, width: 2.5),
              boxShadow: const [BoxShadow(color: K.shadow, offset: Offset(0, 3))]),
          child: Stack(fit: StackFit.expand, children: [
            const DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.fromBorderSide(BorderSide(color: Color(0xE6FFF6D6), width: 2)))),
            Center(child: _PerkGlyph(p.id, color: const Color(0xFF4A2A08), own: false, size: 32, onGold: true)),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(p.name, size: 16, color: K.goldEdge))),
            const SizedBox(width: 6),
            mini(branchName(t, p.branch), kind: MiniKind.gold),
          ]),
          const SizedBox(height: 3),
          Row(children: [
            RichLineLite(t.kmRankOf('$r', '${p.maxRank}'), style: baloo(11, color: K.muted, height: 1.2).copyWith(shadows: KOutline.thin)),
            if (p.needs != null) ...[
              const SizedBox(width: 6),
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: mini(_need(t, p),
                  kind: locked ? MiniKind.red : MiniKind.jade,
                  icon: Glyph(GlyphDef(strokes: [locked ? 'M6 6l12 12M18 6L6 18' : 'M4 12l5 5L20 7'], width: 4), size: 9,
                      color: locked ? K.hpText : K.tileCultivateChip)))),
            ],
          ]),
        ])),
      ])),
      Positioned(left: 0, right: 0, top: 69, child: RichLineLite(_desc(t, p.id), maxLines: 4,
          style: nunito(11.5, color: K.cream, height: 1.3))),
      Positioned(left: 0, right: 0, bottom: 0, child: Row(children: [
        Expanded(child: RichLineLite(_note(t, p), maxLines: 2, style: nunito(10, color: K.tanDim2, height: 1.2))),
        const SizedBox(width: 8),
        BtnBox(
          tone: maxed || locked ? BtnTone.off : BtnTone.gold,
          width: 150,
          height: 48,
          semantics: t.kmLearnLabel(p.name, '${p.cost}'),
          onTap: maxed ? null : () => _learn(t, p),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (!maxed && !locked) ...[KitImage(Art.ui('items/techniques/res_karma'), width: 22, height: 22), const SizedBox(width: 6)],
            maxed || locked
                ? St(maxed ? t.kmLearned : t.kmLocked, size: 15, color: K.muted)
                : StInk(t.kmLearn('${p.cost}'), size: 15),
          ]),
        ),
      ])),
    ]);
  }

  String _note(L10n t, PerkDef p) {
    final kids = perks.where((q) => q.needs == p.id).toList()..sort((a, b) => a.needsRank.compareTo(b.needsRank));
    if (kids.isEmpty) {
      return p.maxRank == 1 ? t.kmTotalNote1('${p.cost}') : t.kmTotalNote('${p.maxRank}', '${p.totalCost}');
    }
    final r = sim.perkRank(p.id);
    final k = kids.firstWhere((q) => q.needsRank > r, orElse: () => kids.first);
    return t.kmOpens('${k.needsRank}', k.name, _what(t, k.id));
  }

  String _footer(L10n t) {
    final owned = g.state.km.perks.entries.where((e) => e.value > 0).toList();
    if (owned.isEmpty) return t.kmFooterNone;
    String fmt(MapEntry<String, int> e) => perkById(e.key).maxRank == 1 ? perkById(e.key).name : '${perkById(e.key).name} ${e.value}';
    final parts = <String>[for (final e in owned) if (perkById(e.key).branch == branch) fmt(e)];
    for (final b in PerkBranch.values) {
      if (b == branch) continue;
      final xs = [for (final e in owned) if (perkById(e.key).branch == b) fmt(e)];
      if (xs.isEmpty) continue;
      // the last perk of each other branch carries the branch name ("Steady Palm 1, Lingering Qi 2 (Dao)")
      parts.addAll(xs.take(xs.length - 1));
      parts.add(t.kmOwnedGroup(xs.last, branchName(t, b)));
    }
    return t.kmFooter(parts.join(', '));
  }
}

/// Connectors: parent -> child, lit (violet) once the child is unlocked, else a grey dashed line; both
/// over a dark 7 px casing (the board's three `<g>` layers).
class _Lines extends CustomPainter {
  final List<(PerkDef, PerkDef, bool)> links;
  _Lines(this.links);

  static Offset _c(PerkDef p) => Offset(_colX[p.col] + 8, _rowY[p.row] + 36);

  Path _path(PerkDef a, PerkDef b) {
    final p0 = _c(a), p1 = _c(b);
    final path = Path()..moveTo(p0.dx, p0.dy);
    if (a.row == b.row) return path..lineTo(p1.dx, p1.dy);
    if (a.col == b.col) return path..lineTo(p1.dx, p1.dy);
    final mid = p0.dy + 60;
    return path
      ..quadraticBezierTo(p0.dx, mid, p1.dx, mid)
      ..lineTo(p1.dx, p1.dy);
  }

  @override
  void paint(Canvas c, Size s) {
    final casing = Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 7..strokeCap = StrokeCap.round;
    for (final (a, b, _) in links) {
      c.drawPath(_path(a, b), casing);
    }
    for (final (a, b, lit) in links) {
      final path = _path(a, b);
      if (lit) {
        final bounds = path.getBounds().inflate(2);
        c.drawPath(path, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.karma1, K.karma2]).createShader(bounds));
      } else {
        final p = Paint()..color = const Color(0xFF6A6A72)..style = PaintingStyle.stroke..strokeWidth = 3.5..strokeCap = StrokeCap.round;
        for (final m in path.computeMetrics()) {
          for (var d = 0.0; d < m.length; d += 12) {
            c.drawPath(m.extractPath(d, math.min(m.length, d + 6)), p);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Lines o) => true;
}

/// The perk glyphs (24-unit stroke icons; the Fortune ones are the board's own paths).
class _PerkGlyph extends StatelessWidget {
  final String id;
  final Color color;
  final bool own, onGold;
  final double size;
  const _PerkGlyph(this.id, {required this.color, required this.own, required this.size, this.onGold = false});

  static final Map<String, GlyphDef> _defs = {
    'merchants_memory': GlyphDef(strokes: [circlePath(9, 9, 5), circlePath(15, 15, 5), 'M15 13v4M13 15h4'], width: 2.2),
    'lucky_star': const GlyphDef(fills: ['M12 2l2.9 6.3 6.9.8-5.1 4.7 1.4 6.8L12 17.2 5.9 20.6l1.4-6.8L2.2 9.1l6.9-.8z']),
    'map_memory': const GlyphDef(strokes: ['M3 6l6-2 6 2 6-2v14l-6 2-6-2-6 2z', 'M9 4v14M15 6v14'], width: 2.2),
    'disciplined_routine': const GlyphDef(strokes: ['M20 12a8 8 0 1 1-3-6.2', 'M20 4v5h-5', 'M12 8v4l3 2'], width: 2.3),
    'bigger_queue': const GlyphDef(strokes: ['M4 6h16M4 11h16M4 16h10', 'M18 14v6M15 17h6'], width: 2.3),
    'long_meditation': const GlyphDef(strokes: ['M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5z'],
        fills: ['M17 3l.6 1.6L19 5l-1.4.6L17 7l-.6-1.4L15 5l1.4-.4z'], width: 2.3),
    'bonded_weapon': const GlyphDef(strokes: ['M14 3h7v7L8 23l-7-7z', 'M5 16l3 3'], width: 2.3),
    'dungeon_sweeper': const GlyphDef(strokes: ['M4 20l6-6M14 4l6 6-8 8-6-6z'], width: 2.3),
    'prepared_mind': const GlyphDef(strokes: ['M8 20v-3a6 6 0 1 1 8 0v3', 'M9 11h6M12 8v6'], width: 2.3),
    'extra_hands': const GlyphDef(strokes: [
      'M7 11V6a1.5 1.5 0 0 1 3 0v5M10 10V4.5a1.5 1.5 0 0 1 3 0V10M13 10V6a1.5 1.5 0 0 1 3 0v6',
      'M16 12l2-2a1.5 1.5 0 0 1 2 2l-4 6a5 5 0 0 1-9 0l-2-4a1.5 1.5 0 0 1 2.6-1.5L7 13',
    ], width: 2.3),
    // Dao and Body (kit-style stroke glyphs)
    'lingering_qi': Glyphs.loMeditate,
    'steady_palm': GlyphDef(strokes: [circlePath(12, 12, 3.5), 'M12 3v3M12 18v3M3 12h3M18 12h3M5.6 5.6l2 2M16.4 16.4l2 2M5.6 18.4l2-2M16.4 7.6l2-2'], width: 2.3),
    'still_waters': const GlyphDef(strokes: ['M3 9c3-3 6 3 9 0s6 3 9 0', 'M3 15c3-3 6 3 9 0s6 3 9 0'], width: 2.3),
    'dao_heart': const GlyphDef(strokes: ['M12 20s-7-4.5-7-10a4 4 0 0 1 7-2.5A4 4 0 0 1 19 10c0 5.5-7 10-7 10z'], width: 2.3),
    'reincarnated_prodigy': const GlyphDef(strokes: ['M12 21V11', 'M12 11c0-4 3-7 7-7 0 4-3 7-7 7z', 'M12 14c0-3-2-5-5-5 0 3 2 5 5 5z'], width: 2.3),
    'tribulation_scar': Glyphs.loTribulation,
    'born_at_foundation': const GlyphDef(strokes: ['M4 20h16', 'M6 20V10l6-5 6 5v10', 'M10 20v-5h4v5'], width: 2.3),
    'heavens_favor': GlyphDef(strokes: [circlePath(12, 12, 4), 'M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2'], width: 2.3),
    'muscle_memory': Glyphs.navTechniques,
    'iron_will': const GlyphDef(strokes: ['M12 3l7 3v5c0 5-3.5 8.5-7 10-3.5-1.5-7-5-7-10V6z'], width: 2.3),
    'battle_instinct': Glyphs.loBattle,
    'quick_recovery': const GlyphDef(strokes: ['M12 5v14M5 12h14'], width: 3),
    'bloodline_awakening': const GlyphDef(strokes: ['M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z'], width: 2.3),
    'second_training_slot': const GlyphDef(strokes: ['M6 8v8M18 8v8M3 10v4M21 10v4M6 12h12'], width: 2.6),
    'reborn_body': Glyphs.navOverview,
  };

  @override
  Widget build(BuildContext context) {
    final d = _defs[id]!;
    if (id == 'merchants_memory' && !onGold) {
      // the second coin is filled violet (the board's owned medallion)
      return SizedBox.square(dimension: size, child: Stack(children: [
        Glyph(GlyphDef(fills: [circlePath(15, 15, 5)]), size: size, color: K.karma2),
        Glyph(d, size: size, color: color),
      ]));
    }
    if (id == 'lucky_star') {
      return SizedBox.square(dimension: size, child: Stack(children: [
        Glyph(d, size: size, color: onGold ? color : color == K.white ? K.white : K.goldEdge),
        Glyph(const GlyphDef(strokes: ['M12 2l2.9 6.3 6.9.8-5.1 4.7 1.4 6.8L12 17.2 5.9 20.6l1.4-6.8L2.2 9.1l6.9-.8z'], width: 1.2), size: size,
            color: K.rose),
      ]));
    }
    return Glyph(d, size: size, color: color);
  }
}

/// The per-perk effect line (ARB kmD*).
String _desc(L10n t, String id) => switch (id) {
      'lingering_qi' => t.kmDLingeringQi,
      'steady_palm' => t.kmDSteadyPalm,
      'still_waters' => t.kmDStillWaters,
      'dao_heart' => t.kmDDaoHeart,
      'reincarnated_prodigy' => t.kmDReincarnatedProdigy,
      'tribulation_scar' => t.kmDTribulationScar,
      'born_at_foundation' => t.kmDBornAtFoundation,
      'heavens_favor' => t.kmDHeavensFavor,
      'muscle_memory' => t.kmDMuscleMemory,
      'iron_will' => t.kmDIronWill,
      'battle_instinct' => t.kmDBattleInstinct,
      'quick_recovery' => t.kmDQuickRecovery,
      'bloodline_awakening' => t.kmDBloodlineAwakening,
      'second_training_slot' => t.kmDSecondTrainingSlot,
      'reborn_body' => t.kmDRebornBody,
      'merchants_memory' => t.kmDMerchantsMemory,
      'disciplined_routine' => t.kmDDisciplinedRoutine,
      'lucky_star' => t.kmDLuckyStar,
      'map_memory' => t.kmDMapMemory,
      'long_meditation' => t.kmDLongMeditation,
      'dungeon_sweeper' => t.kmDDungeonSweeper,
      'bonded_weapon' => t.kmDBondedWeapon,
      'extra_hands' => t.kmDExtraHands,
      'bigger_queue' => t.kmDBiggerQueue,
      'prepared_mind' => t.kmDPreparedMind,
      _ => '',
    };

/// What a perk does in a few words (the "Rank N opens X: ..." line; ARB kmW*).
String _what(L10n t, String id) => switch (id) {
      'still_waters' => t.kmWStillWaters,
      'dao_heart' => t.kmWDaoHeart,
      'reincarnated_prodigy' => t.kmWReincarnatedProdigy,
      'tribulation_scar' => t.kmWTribulationScar,
      'born_at_foundation' => t.kmWBornAtFoundation,
      'heavens_favor' => t.kmWHeavensFavor,
      'quick_recovery' => t.kmWQuickRecovery,
      'bloodline_awakening' => t.kmWBloodlineAwakening,
      'second_training_slot' => t.kmWSecondTrainingSlot,
      'reborn_body' => t.kmWRebornBody,
      'disciplined_routine' => t.kmWDisciplinedRoutine,
      'bigger_queue' => t.kmWBiggerQueue,
      'long_meditation' => t.kmWLongMeditation,
      'bonded_weapon' => t.kmWBondedWeapon,
      'dungeon_sweeper' => t.kmWDungeonSweeper,
      'prepared_mind' => t.kmWPreparedMind,
      'extra_hands' => t.kmWExtraHands,
      _ => '',
    };
