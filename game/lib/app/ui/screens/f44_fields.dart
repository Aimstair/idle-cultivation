// F44 Spirit Fields: a port of design/screens/F44_Fields.dc.html (390 x 844). The Bamboo Grove
// Hermitage, dimmed green; header chips (Pill Residue, seeds); Farming level and XP; three terraced
// shelves with stone walls and a water channel; the nine plots (ready: glow, sparkles, "Harvest!";
// growing: growth ring, tended / fertilized marks, timer; empty: Plant; locked: Farming level and
// stone price); the cross-pollination line; the Store row ("crops never wither"); the seed pouch (tap
// a seed, then a plot); Plant all · Tend all · the big round Harvest (badge = ready plots) · Fertilize.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart';
import 'life_common.dart';
import 'pets_common.dart';
import 'play_common.dart';

const _cols = [20.0, 143.0, 266.0], _rows = [118.0, 262.0, 406.0];

/// "1h 12m", "18m", "40s" (the plot timers).
String plotTime(L10n t, double s) {
  final v = s.ceil();
  if (v >= 3600) return t.tuHM('${v ~/ 3600}', ((v % 3600) ~/ 60).toString().padLeft(2, '0'));
  if (v >= 60) return t.tuM('${(v / 60).ceil()}');
  return t.tuS('${math.max(0, v)}');
}

/// The Pill Residue mark (header chip, Fertilize): a bowl of residue with two pill beads.
Widget residueIcon(double size) => SizedBox(width: size, height: size, child: Stack(children: [
      Glyph(const GlyphDef(fills: ['M5 10h14l-2 10H7z']), size: size, color: const Color(0xFFC9954C)),
      Glyph(const GlyphDef(strokes: ['M5 10h14l-2 10H7z'], width: 1.8), size: size, color: K.rose),
      Glyph(GlyphDef(fills: [circlePath(9, 8, 2.2)]), size: size, color: K.vio2),
      Glyph(GlyphDef(fills: [circlePath(14, 6, 2.2)]), size: size, color: const Color(0xFFE0533D)),
      Glyph(GlyphDef(strokes: [circlePath(9, 8, 2.2), circlePath(14, 6, 2.2)], width: 1.2), size: size, color: K.rose),
    ]));

class F44Fields extends StatefulWidget {
  final GameController g;
  const F44Fields(this.g, {super.key});
  @override
  State<F44Fields> createState() => _F44State();
}

class _F44State extends State<F44Fields> {
  GameController get g => widget.g;
  Sim get sim => g.sim;
  String? _seed;

  /// The pouch: owned seeds in herb order, then the next herb your level can't plant yet.
  List<HerbDef> _pouch() {
    final out = [for (final h in herbs) if (sim.count(h.seed) > 0) h];
    final next = herbs.where((h) => h.level > sim.farmingLevel && !out.contains(h)).firstOrNull;
    if (next != null) out.add(next);
    return out.take(4).toList();
  }

  int get _seedCount => herbs.fold(0, (a, h) => a + sim.count(h.seed));

  @override
  void initState() {
    super.initState();
    if (g.ready && sim.fieldsUnlocked) sim.ensureFields();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          if (sim.fieldsUnlocked && !sim.fields.started) sim.ensureFields();
          final pouch = _pouch();
          final sel = _seed != null && sim.count('seed_$_seed') > 0 ? _seed! : pouch.where((h) => sim.count(h.seed) > 0).firstOrNull?.id;
          final lvl = sim.farmingLevel;
          final into = sim.skillXpInto('farming'), next = sim.skillXpToNext('farming');
          final ready = sim.fieldsReadyCount;
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            ...lifeBackdrop('grounds/ground01_bamboo_grove_hermitage', dim: const Color(0x85101C16)),
            ...lifeHeader(context, g, seal: '灵田', title: t.fdTitle, backLabel: t.lfBackWorkers, toWorkers: true),
            Positioned(right: 14, top: 14, child: pill([residueIcon(18), pillText(t.fdResidue), pillText('${sim.count('pill_residue')}', color: K.goldEdge)],
                height: 22, gap: 4)),
            Positioned(right: 14, top: 40, child: pill([Transform.translate(offset: const Offset(0, -4),
                child: KitImage(Art.ui('items/materials/seed_pouch'), width: 20, height: 20)),
              Text.rich(TextSpan(children: [
                TextSpan(text: '$_seedCount', style: const TextStyle(color: K.goldEdge)),
                TextSpan(text: ' ${t.fdSeeds}'),
              ]), style: baloo(12, color: K.cream, height: 1.2))], height: 22)),
            Positioned(left: 14, width: 240, top: 68, child: Row(children: [
              St(t.fdFarming('$lvl'), size: 13, color: K.goldEdge),
              const SizedBox(width: 8),
              Expanded(child: thinBar(next <= 0 ? 1 : into / next, height: 10, fill: const [K.jadeBar1, K.jadeBar2, K.jade3])),
              const SizedBox(width: 8),
              St.thin(t.lfXpOf(fmtCount(into), fmtCount(next)), size: 10, color: K.muted),
            ])),
            // terraces, then the plots
            const Positioned(left: 0, top: 88, child: IgnorePointer(child: CustomPaint(size: Size(390, 470), painter: _TerracePainter()))),
            const Positioned.fill(child: MoteLayer([
              Mote(60, 330, 0, core: Color(0xFFFFF6C8), glow: Color(0xE6C8FFB4)),
              Mote(300, 420, 2, core: Color(0xFFFFF6C8), glow: Color(0xE6C8FFB4)),
              Mote(180, 500, 4, core: Color(0xFFFFF6C8), glow: Color(0xE6C8FFB4)),
            ], period: 6)),
            for (var i = 0; i < 9; i++)
              Positioned(left: _cols[i % 3], top: _rows[i ~/ 3], width: 104, height: 112, child: _plot(context, t, i, sel)),
            Positioned(left: 14, right: 14, top: 560, child: _crossLine(t)),
            Positioned(left: 14, right: 14, top: 600, height: 30, child: _store(t)),
            Positioned(left: 14, top: 642, child: St.thin(t.fdPouch.toUpperCase(), size: 9.5, color: K.muted, spacing: 1)),
            Positioned(left: 14, top: 660, child: Row(children: [
              for (final (i, h) in pouch.indexed) ...[if (i > 0) const SizedBox(width: 16), _seedTile(t, h, h.id == sel)],
            ])),
            Positioned(left: 276, top: 664, width: 100, child: Text(t.fdSeedReturn, style: nunito(9.5, color: K.tanDim2, height: 1.25))),
            // actions
            Positioned(left: 26, top: 742, child: ActButton(
              label: t.fdPlantAll,
              semantics: t.fdPlantAllLabel,
              onTap: () => _plantAll(t, sel),
              child: const Glyph(GlyphDef(strokes: ['M16 28V14M16 16c-6 0-9-4-9-9 6 0 9 4 9 9zM16 14c0-5 3-9 9-9 0 5-3 9-9 9z'], width: 2.6),
                  size: 19.5, color: K.jadeBar1),
            )),
            Positioned(left: 96, top: 742, child: ActButton(
              label: t.fdTendAll,
              semantics: t.fdTendAllLabel,
              onTap: () {
                final n = sim.tendAll();
                if (n == 0) return lifeToast(g, t.fdNothingToTend);
                g.act((_) {}, sfx: 'ui_confirm');
              },
              child: Stack(children: const [
                Glyph(GlyphDef(fills: ['M12 2c4 5 7 9 7 13a7 7 0 0 1-14 0c0-4 3-8 7-13z']), size: 24, color: K.qiText),
                Glyph(GlyphDef(strokes: ['M12 2c4 5 7 9 7 13a7 7 0 0 1-14 0c0-4 3-8 7-13z'], width: 1), size: 24, color: K.rose),
              ]),
            )),
            Positioned(left: 160, top: 712, child: ActButton(
              tone: ActTone.gold,
              ready: ready > 0,
              label: t.fdHarvest,
              labelSize: 16,
              semantics: t.fdHarvestLabel('$ready'),
              badge: ready > 0 ? KitBadge('$ready') : null,
              badgeAt: const Offset(-2, -2),
              onTap: () => _harvestAll(t),
              child: Stack(children: const [
                Glyph(GlyphDef(fills: ['M6 10c6-6 14-6 20 0']), size: 42, color: K.gold1),
                Glyph(GlyphDef(strokes: ['M6 10c6-6 14-6 20 0', 'M26 10 12 26', 'M8 26l4-4'], width: 2.6), size: 42, color: Color(0xFF4A2A08)),
                Glyph(GlyphDef(strokes: ['M19 8c-2 2-2 6 0 8'], width: 2.6), size: 42, color: K.gold3),
              ]),
            )),
            Positioned(left: 296, top: 742, child: ActButton(
              label: t.fdFertilize,
              semantics: t.fdFertilizeLabel,
              onTap: () {
                if (sim.count('pill_residue') <= 0) return lifeToast(g, t.fdNoResidue);
                final n = sim.fertilizeAll();
                if (n == 0) return lifeToast(g, t.fdNothingToFertilize);
                g.act((_) {}, sfx: 'ui_confirm');
              },
              child: residueIcon(24),
            )),
            toastLane(g, top: 120),
          ]));
        },
      );

  void _plantAll(L10n t, String? sel) {
    if (sel == null) return lifeToast(g, t.fdNoSeeds);
    final n = sim.plantAll(sel);
    if (n == 0) return lifeToast(g, t.fdNoEmpty);
    g.act((_) {}, sfx: 'ui_confirm');
  }

  void _harvestAll(L10n t) {
    if (sim.fieldsReadyCount == 0) return lifeToast(g, t.fdNothingRipe);
    final got = sim.harvestAll();
    _toastHarvest(t, got);
  }

  void _toastHarvest(L10n t, Map<String, int> got) {
    final parts = [for (final e in got.entries) '+${e.value} ${petMaterialName(e.key)}'];
    g.act((sm) => sm.notice('harvest', '', {'gains': got, 'detail': parts.join(' · ')}), sfx: 'ui_claim'); // icons fly (F71A)
  }

  // ------------------------------------------------------------------ plots
  Widget _plot(BuildContext context, L10n t, int i, String? sel) {
    final st = sim.plotState(i);
    final p = sim.fields.plots[i];
    final h = p.herb == null ? null : herbDef(p.herb!);
    final children = <Widget>[];
    final locked = st == 'locked';
    if (st == 'ready') {
      children.add(Positioned(left: 8, top: -6, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 1.8),
          child: const RadialGlow(width: 88, height: 88, colors: [Color(0xBFFFE7A0), Color(0x00FFE7A0)]))))));
    }
    children.add(Positioned(left: 0, top: 20, child: CustomPaint(size: const Size(104, 70), painter: _SoilPainter(empty: st == 'empty', locked: locked))));
    children.add(Positioned(left: 4, top: 22, child: _plotNo(i + 1, locked)));
    switch (st) {
      case 'ready':
        children.add(Positioned(left: 26, top: 8, child: Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm, 1.6)),
            child: KitImage(Art.ui(items[h!.id]!.icon), width: 52, height: 52, dropShadow: const Offset(0, 3), dropColor: K.shadow)))));
        for (final (x, y, s, d) in const [(18.0, 12.0, 14.0, 0.0), (76.0, 28.0, 11.0, .5), (64.0, 4.0, 9.0, 1.0)]) {
          children.add(Positioned(left: x, top: y, child: IgnorePointer(child: Looping(builder: (c, tm) {
            final k = Kf.twinkle(tm, 1.5, d);
            return Opacity(opacity: k.opacity, child: Transform.scale(scale: k.scale, child: KitImage(Art.ui('kit/vfx/fx_spark'), width: s, height: s)));
          }))));
        }
        children.add(_timerChip(t.fdHarvestTag, gold: true));
      case 'growing':
        final prog = p.total <= 0 ? 1.0 : clamp01(1 - p.left / p.total);
        children.add(Positioned(left: 22, top: 8, child: CustomPaint(size: const Size(60, 60), painter: _GrowRing(prog))));
        final sz = h!.id == 'fire_lotus' ? 34.0 : 40.0;
        children.add(Positioned(left: (104 - sz) / 2, top: 8 + (60 - sz) / 2 - 2,
            child: KitImage(Art.ui(items[h.id]!.icon), width: sz, height: sz, dropShadow: const Offset(0, 3), dropColor: K.shadow)));
        var mx = 6.0;
        if (p.tended) {
          children.add(Positioned(right: mx, top: 22, child: _mark(K.qi1, K.qi2, const Color(0xFF1A8E98),
              const GlyphDef(fills: ['M12 2c4 5 7 9 7 13a7 7 0 0 1-14 0c0-4 3-8 7-13z']))));
          mx += 22;
        }
        if (p.residue || p.core) {
          children.add(Positioned(right: mx, top: 22, child: _mark(K.vio1, K.vio2, K.vio3, const GlyphDef(fills: ['M5 10h14l-2 10H7z']))));
        }
        children.add(_timerChip(plotTime(t, p.left)));
      case 'empty':
        children.add(Positioned(left: 32, top: 16, child: SizedBox(width: 40, height: 40, child: Stack(children: [
          Container(decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x801A0804))),
          const DashedCircle(size: 40, width: 2.5, color: K.goldEdge),
          const Center(child: Glyph(CraftGlyphs.plus, size: 20, color: K.goldEdge)),
        ]))));
        children.add(_timerChip(t.fdPlant, plant: true));
      default:
        final d = fieldPlots[i];
        children.add(Positioned(left: 0, top: 26, width: 104, child: Column(children: [
          KitImage(Art.ui('kit/map/lock_badge'), width: 30, height: 30, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
          const SizedBox(height: 3),
          mini(t.fdFarming('${d.level}'), color: K.goldEdge),
        ])));
        children.add(_timerChip(fmtNum(d.price).replaceAll(RegExp(r'\.0+(?=[KMB])'), ''), stone: true));
    }
    final name = switch (st) {
      'empty' => t.fdEmpty,
      'locked' => i < 6 ? t.fdLocked : null,
      _ => items[h!.id]!.name,
    };
    if (name != null) {
      children.add(Positioned(left: -6, right: -6, top: 0, child: St.thin(name, size: 10, align: TextAlign.center,
          color: st == 'empty' ? K.muted : locked ? K.tanDim2 : K.white)));
    }
    return Pressable(
      sink: 2,
      onTap: () => _tapPlot(context, t, i, sel),
      semantics: _plotLabel(t, i, st, h),
      child: Stack(clipBehavior: Clip.none, children: children),
    );
  }

  String _plotLabel(L10n t, int i, String st, HerbDef? h) => switch (st) {
        'ready' => t.fdPlotReadyLabel('${i + 1}', items[h!.id]!.name),
        'growing' => t.fdPlotGrowingLabel('${i + 1}', items[h!.id]!.name, plotTime(t, sim.fields.plots[i].left)),
        'empty' => t.fdPlotEmptyLabel('${i + 1}'),
        _ => t.fdPlotLockedLabel('${i + 1}', '${fieldPlots[i].level}', fmtNum(fieldPlots[i].price)),
      };

  Widget _plotNo(int n, bool locked) => Container(
        width: 18,
        height: 18,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.rose, width: 1.5),
            gradient: RadialGradient(center: const Alignment(-.3, -.4), radius: .9, stops: const [0, .6, 1],
                colors: locked ? const [K.tanDim2, Color(0xFF8A6A50), Color(0xFF4A2A16)] : const [K.gold1, K.goldRim, K.roseRim])),
        child: Text('$n', style: baloo(10, color: locked ? K.cream : K.rose, height: 1)),
      );

  Widget _mark(Color a, Color b, Color c, GlyphDef glyph) => Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.rose, width: 1.5),
            gradient: RadialGradient(center: const Alignment(-.24, -.44), radius: .95, colors: [a, b, c], stops: const [0, .55, 1])),
        child: Glyph(glyph, size: 11, color: K.white),
      );

  Widget _timerChip(String text, {bool gold = false, bool plant = false, bool stone = false}) => Positioned(left: 0, right: 0, top: 88,
      child: Center(child: Container(
        height: 20,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          gradient: gold
              ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.gold1, K.gold2, K.gold3], stops: [0, .55, 1])
              : KGrad.roseV,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: gold ? K.gold1 : plant ? K.jade2 : K.goldRim, width: 1.5),
          boxShadow: [const BoxShadow(color: K.rose, spreadRadius: 1), if (gold) const BoxShadow(color: Color(0xE6FFD45A), blurRadius: 12)],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (stone) ...[KitImage(Art.ui('hub/cur_stone'), width: 14, height: 14), const SizedBox(width: 3)],
          Text(text, style: baloo(11, color: gold ? K.rose : plant ? K.jade1 : K.cream, height: 1.2)),
        ]),
      )));

  void _tapPlot(BuildContext context, L10n t, int i, String? sel) {
    final st = sim.plotState(i);
    final p = sim.fields.plots[i];
    switch (st) {
      case 'ready':
        final got = sim.harvest(i);
        if (got != null) _toastHarvest(t, got);
      case 'empty':
        if (sel == null) return lifeToast(g, t.fdNoSeeds);
        final why = sim.plantBlock(i, sel);
        if (why != null) return lifeToast(g, why);
        g.act((sm) => sm.plant(i, sel), sfx: 'ui_confirm');
      case 'locked':
        final d = fieldPlots[i];
        final why = sim.buyPlotBlock(i);
        actionSheet(context, title: t.fdPlotN('${i + 1}'), body: t.fdPlotBuyBody('${d.level}', fmtInt(d.price)), actions: [
          SheetAction(t.fdBuyPlot(fmtNum(d.price)), why == null ? () => g.act((sm) => sm.buyPlot(i), sfx: 'ui_claim') : null, note: why, gold: true),
        ]);
      default:
        final h = herbDef(p.herb!)!;
        final core = sim.fertCoreFor(h.tier);
        final soil = sim.nextSoil(i);
        final soilWhy = sim.soilBlock(i);
        final adLeft = sim.adLeftToday('speedup');
        actionSheet(context, title: '${t.fdPlotN('${i + 1}')} · ${items[h.id]!.name}',
            body: t.fdPlotBody(plotTime(t, p.left), soils[p.soil].name), actions: [
          if (!p.tended) SheetAction(t.fdTend, () => g.act((sm) => sm.tend(i), sfx: 'ui_confirm'), note: t.fdTendNote),
          if (!p.core) SheetAction(t.fdBuryCore, core == null ? null : () => g.act((sm) => sm.fertilizeCore(i), sfx: 'ui_confirm'),
              note: core == null ? t.fdCoreNeed('${h.tier}') : t.fdCoreNote(petMaterialName(core))),
          if (!p.residue) SheetAction(t.fdBuryResidue, sim.count('pill_residue') <= 0 ? null : () => g.act((sm) => sm.fertilizeResidue(i), sfx: 'ui_confirm'),
              note: t.fdResidueNote),
          SheetAction(t.fdSpeedAd, adLeft != null && adLeft <= 0 ? null : () => g.act((sm) => sm.speedUpPlot(i, ad: true), sfx: 'ui_claim'),
              note: adLeft == null ? null : t.ptAdsLeft('$adLeft')),
          SheetAction(t.ptSpeedJade('$speedupJade'), sim.s.jade < speedupJade ? null : () => g.act((sm) => sm.speedUpPlot(i), sfx: 'ui_claim')),
          if (soil != null)
            SheetAction(t.fdSoilUp(soil.name), soilWhy == null ? () => g.act((sm) => sm.upgradeSoil(i), sfx: 'ui_claim') : null,
                note: soilWhy ?? t.fdSoilCost(fmtNum(soil.stones)), gold: true),
        ]);
    }
  }

  // ------------------------------------------------------------------ under the grid
  Widget _crossLine(L10n t) {
    final c = sim.crossHint;
    final text = c == null
        ? t.fdCrossIdle
        : t.fdCross('${c.plot + 1}', items[c.beside]!.name, petPct(c.chance), items[c.target]!.name, c.soil.name) +
            (c.nextSoil == null ? '' : t.fdCrossNext(c.nextSoil!.name, '${c.nextSoil!.level}', petPct(c.nextSoil!.cross)));
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      decoration: BoxDecoration(color: const Color(0xB81A0804), borderRadius: BorderRadius.circular(9), border: Border.all(color: K.vio2, width: 1.5)),
      child: Row(children: [
        const Glyph(GlyphDef(fills: ['M12 0 L15.2 8.8 L24 12 L15.2 15.2 L12 24 L8.8 15.2 L0 12 L8.8 8.8Z']), size: 14, color: Color(0xFFC9A7FF)),
        const SizedBox(width: 6),
        Expanded(child: RichLineLite(text, strong: K.vioText, maxLines: 2, style: nunito(10, color: K.muted, height: 1.2).copyWith(letterSpacing: -.2))),
      ]),
    );
  }

  Widget _store(L10n t) {
    final owned = [for (final h in herbs) if (sim.count(h.id) > 0) h].take(4);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: const Color(0xB81A0804), borderRadius: BorderRadius.circular(10), border: Border.all(color: K.roseRim, width: 1.5)),
      child: Row(children: [
        St.thin(t.fdStore.toUpperCase(), size: 9, color: K.muted, spacing: 1),
        for (final h in owned) ...[
          const SizedBox(width: 10),
          mini(fmtCount(sim.count(h.id).toDouble()), kind: MiniKind.gold, height: 20, icon: KitImage(Art.ui(items[h.id]!.icon), width: 16, height: 16)),
        ],
        const SizedBox(width: 8),
        // all the room left (a Spacer beside it halved that and shrank the note to 5 px); wraps to 2 lines
        Expanded(child: Text(t.fdNeverWither, textAlign: TextAlign.right, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: nunito(9, color: K.dim, height: 1.1))),
      ]),
    );
  }

  Widget _seedTile(L10n t, HerbDef h, bool sel) {
    final lock = sim.farmingLevel < h.level;
    final n = sim.count(h.seed);
    return Pressable(
      sink: 2,
      onTap: () {
        if (lock) return lifeToast(g, t.fdSeedLocked('${h.level}'));
        g.audio.sfx('ui_tap');
        setState(() => _seed = h.id);
      },
      semantics: lock ? t.fdSeedLockedLabel(items[h.id]!.name, '${h.level}') : t.fdSeedLabel(items[h.id]!.name, '$n'),
      child: SizedBox(width: 48, height: 48, child: Stack(clipBehavior: Clip.none, children: [
        if (sel) Positioned(left: -3, top: -3, right: -3, bottom: -3, child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(11),
            border: Border.all(color: K.jadeBar1, width: 2), boxShadow: const [BoxShadow(color: Color(0x993FC79A), blurRadius: 8)]))),
        Positioned.fill(child: KitImage(rarityFrame(h.tier >= 2 && !lock ? SlotRarity.spirit : SlotRarity.mortal))),
        Positioned(left: 8, top: h.id == 'fire_lotus' ? 6 : 8, child: KitImage(Art.ui(items[h.id]!.icon), width: 32, height: 32,
            filter: lock ? grayBright(1, .45) : null)),
        if (lock)
          Positioned(left: 8, top: 8, child: KitImage(Art.ui('kit/map/lock_badge'), width: 18, height: 18, filter: grayBright(1, .45)))
        else
          Positioned(left: -5, top: -5, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: K.rose, width: 1.5),
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.parch2, Color(0xFFC09A58)])),
            child: Text(t.fdSeedTag, style: baloo(8.5, color: K.rose, height: 12 / 8.5)),
          )),
        Positioned(right: -4, bottom: -4, child: countChip(lock ? t.ptLv('${h.level}') : '$n', size: 10, color: lock ? K.goldEdge : K.cream)),
      ])),
    );
  }
}

// ------------------------------------------------------------------ painters

class _SoilPainter extends CustomPainter {
  final bool empty, locked;
  const _SoilPainter({this.empty = false, this.locked = false});
  @override
  void paint(Canvas c, Size s) {
    c.drawOval(Rect.fromCenter(center: const Offset(52, 40), width: 96, height: 44), Paint()..color = const Color(0xFF2E1A0C));
    final top = Rect.fromCenter(center: const Offset(52, 36), width: 92, height: 40);
    final fill = locked ? const Color(0xFF3F3328) : empty ? const Color(0xFF6A4626) : const Color(0xFF5A3A1E);
    c.drawOval(top, Paint()..color = fill);
    c.drawOval(top, Paint()
      ..color = K.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    if (locked) {
      line.color = const Color(0x8C2E4A30);
      c.drawPath(svgPath('M30 34q3-9 6 0M48 30q3-9 6 0M66 36q3-9 6 0M40 46q3-9 6 0M58 46q3-9 6 0'), line);
    } else {
      line.color = const Color(0xFF3A2410);
      c.drawPath(svgPath('M16 30q36-8 72 0M14 40q38-8 76 0M20 50q32-8 64 0'), line);
    }
  }

  @override
  bool shouldRepaint(_SoilPainter o) => o.empty != empty || o.locked != locked;
}

class _GrowRing extends CustomPainter {
  final double v;
  const _GrowRing(this.v);
  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    c.drawCircle(o, 26, Paint()
      ..color = const Color(0x8C2A1008)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5);
    if (v > 0.001) {
      c.drawArc(Rect.fromCircle(center: o, radius: 26), -math.pi / 2, 2 * math.pi * v, false, Paint()
        ..color = v >= .5 ? K.jadeBar1 : K.gold2
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_GrowRing o) => o.v != v;
}

/// The three terraced shelves, their stone walls, the water channel and grass tufts (F44 inline SVG).
class _TerracePainter extends CustomPainter {
  const _TerracePainter();
  @override
  void paint(Canvas c, Size s) {
    Paint grad(List<Color> cs, double y0, double y1) => Paint()
      ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: cs)
          .createShader(Rect.fromLTRB(0, y0, 390, y1));
    final rim = Paint()
      ..color = K.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const wall = [Color(0xFFA69EB8), Color(0xFF5E5674)];
    void shelf(String top, String w, List<Color> g, double y0, double y1, double w0, double w1) {
      c.drawPath(svgPath(top), grad(g, y0, y1));
      final wp = svgPath(w);
      c.drawPath(wp, grad(wall, w0, w1));
      c.drawPath(wp, rim);
    }

    shelf('M0 330 Q195 304 390 330 V430 Q195 452 0 430Z', 'M0 430 Q195 452 390 430 V452 Q195 474 0 452Z',
        const [Color(0xFF7EBD72), Color(0xFF427A42)], 304, 452, 430, 474);
    shelf('M0 184 Q195 160 390 184 V296 Q195 318 0 296Z', 'M0 296 Q195 318 390 296 V330 Q195 352 0 330Z',
        const [Color(0xFF8CCB7C), Color(0xFF4E8A4C)], 160, 318, 296, 352);
    shelf('M0 40 Q195 18 390 40 V150 Q195 172 0 150Z', 'M0 150 Q195 172 390 150 V184 Q195 206 0 184Z',
        const [Color(0xFF9FD98A), Color(0xFF5E9E58)], 18, 172, 150, 206);
    final courses = Paint()
      ..color = const Color(0x8CE4DEEC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    c.drawPath(svgPath('M20 164h22M60 168h30M110 170h18M150 172h34M210 172h26M260 170h30M310 166h24M350 162h22'), courses);
    c.drawPath(svgPath('M20 310h22M64 314h30M118 316h18M160 318h34M220 318h26M270 316h30M320 312h24M356 308h18'), courses);
    c.drawPath(svgPath('M20 444h22M64 448h30M118 450h18M160 452h34M220 452h26M270 450h30M320 446h24'), courses);
    const water = 'M372 30 Q376 90 368 150 Q362 170 376 184 Q380 240 370 296 Q364 316 378 330 Q382 380 374 430';
    c.drawPath(svgPath(water), Paint()
      ..color = const Color(0x991A3A6E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round);
    c.drawPath(svgPath(water), Paint()
      ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE6C8FBFF), Color(0xE63B7FE0)])
          .createShader(const Rect.fromLTRB(360, 30, 384, 430))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round);
    c.drawPath(svgPath('M371 60 q3 20 0 40 M374 220 q3 20 0 40'), Paint()
      ..color = const Color(0xB3FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round);
    c.drawPath(svgPath('M14 58q3-8 6 0M22 56q3-8 6 0M340 48q3-8 6 0M20 200q3-8 6 0M344 196q3-8 6 0M16 346q3-8 6 0M342 342q3-8 6 0'), Paint()
      ..color = const Color(0x992E6A3A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_TerracePainter o) => false;
}
