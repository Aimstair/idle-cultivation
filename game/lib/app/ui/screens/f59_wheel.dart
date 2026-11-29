// F59 Fortune Wheel (events only): a port of design/screens/F59_FortuneWheel.dc.html (route /wheel, from
// the F58 plaque and Shop → Events). Odds first: every segment shows its chance, the full table sits on
// the screen and the Odds sheet repeats it before any spin. The milestone track (10 · 25 · 50 chase item
// of your choice · 100 the other one) and the Jade top-up line (20 a spin, 30 a day; hidden in Belgium
// and the Netherlands, where only free tokens spin). Rules: sim/cosmetics.dart.

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/cosmetics_vm.dart';
import 'character_common.dart' show leaveScreen;
import 'cosm_common.dart';
import 'play_common.dart';

class F59Wheel extends StatefulWidget {
  final GameController g;
  final bool odds;
  const F59Wheel(this.g, {super.key, this.odds = false});
  @override
  State<F59Wheel> createState() => _F59WheelState();
}

class _F59WheelState extends State<F59Wheel> with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  double _from = 0, _to = 0;
  late bool _odds = widget.odds;
  GameController get g => widget.g;

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  void _doSpin(L10n t, int n) {
    if (_spin.isAnimating) return;
    final r = CosmActions.spin(g, t, n);
    if (r == null) return;
    final seg = r.prizes.last.segment;
    // land the last prize under the pointer after at least four full turns
    const turn = 2 * math.pi;
    final base = _to;
    final want = ((-seg * math.pi / 4) % turn + turn) % turn;
    var next = base - (base % turn) + want;
    while (next < base + 4 * turn) {
      next += turn;
    }
    _from = base;
    _to = next;
    if (reduceMotion(context)) {
      _from = _to;
      setState(() {});
      return;
    }
    _spin.forward(from: 0);
  }

  double get _angle => _from + (_to - _from) * Curves.easeOutCubic.transform(_spin.value);

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: g, builder: (context, _) {
        if (!g.ready) return const ColoredBox(color: K.rose3);
        final t = L10n.of(context);
        final sim = g.sim;
        final ev = g.state.ev;
        final region = CosmActions.region;
        final paid = paidSpinsAllowed(region);
        final plan1 = sim.spinPlan(1, region: region), plan10 = sim.spinPlan(10, region: region);
        return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: eventBackdrop(dim: const Color(0xB3280810), band: 150, foot: 420, footStop: .4, footColor: const Color(0xE61A0804))),
          // rays
          Positioned(left: -45, top: 14, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 60),
              child: const Opacity(opacity: .5, child: CustomPaint(size: Size(480, 480), painter: _RaysPainter())))))),
          const Positioned(left: 0, top: 0, width: 390, height: 150, child: IgnorePointer(child: EdgeBand.top(outer: Color(0xEB180406), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xEB180406), Color(0x80180406), Color(0x00180406)], stops: [0, .55, 1])))))),

          // header
          Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => leaveScreen(context, g), semantics: t.mBack)),
          const Positioned(left: 60, top: 11, child: Seal('福轮', size: 42, fontSize: 16.5)),
          // up to the tokens pill (x 264) less 8 px, shrinking past it
          Positioned(left: 110, top: 14, width: 146, height: 22, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: St(t.whTitle, size: 19))),
          Positioned(left: 110, top: 38, child: Text('转运轮', style: brush(15).copyWith(shadows: const [Shadow(offset: Offset(0, 2), color: K.rose)]))),
          // stops 6 px short of the Jade bar coin (x 251) instead of running under it
          Positioned(left: 162, top: 43, width: 83, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: St.thin(t.whEventLine, size: 10.5, color: K.hpText))),
          Positioned(left: 264, top: 12, child: SizedBox(width: 108, height: 26, child: Stack(clipBehavior: Clip.none, children: [
            CurrencyBar(coin: Art.ui('screens/token_wheel'), value: '${ev.tokens}'),
            Positioned(right: 52, top: 9, child: St.thin(t.whTokens, size: 9, color: K.goldEdge)),
          ]))),
          Positioned(left: 264, top: 44, child: CurrencyBar(coin: Art.ui('hub/cur_jade'), value: '${g.state.jade}',
              onPlus: () => g.router?.push('/shop/jade'), plusLabel: t.buyJade)),

          // lanterns flanking the wheel
          const Positioned(left: 0, top: 92, child: IgnorePointer(child: CustomPaint(size: Size(390, 30), painter: _CordsPainter()))),
          const Positioned(left: 8, top: 114, child: SwayLantern(30)),
          const Positioned(left: 352, top: 114, child: SwayLantern(30, delay: 1.4)),

          // the wheel (turning as one piece about its centre, 195 x 254)
          Positioned(left: 0, top: 0, width: 390, height: 420, child: Semantics(
            label: t.whWheelLabel(openingWheel.map((w) => '${_prizeLabel(t, sim, w, long: true)} ${_pct(w.pct)}').join(', ')),
            child: AnimatedBuilder(animation: _spin, builder: (c, _) => Transform.rotate(angle: _angle, origin: const Offset(0, 254 - 210),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 37, top: 96, child: Looping(builder: (c, tm) => CustomPaint(size: const Size(316, 316), painter: _WheelPainter(tm)))),
                  for (var i = 0; i < 8; i++) ..._prize(t, sim, i),
                ]))),
          )),
          // hub + pointer stay put
          Positioned(left: 161, top: 220, child: _hub()),
          Positioned(left: 173, top: 86, child: Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm, 1.8)),
              child: const CustomPaint(size: Size(44, 36), painter: _PointerPainter())))),

          // spin buttons
          Positioned(left: 12, top: 422, child: _spinBtn(BtnTone.red, t.whSpin1, Row(mainAxisSize: MainAxisSize.min, children: [
            tokenIcon(13), const SizedBox(width: 3),
            St.thin(plan1.tokens > 0 ? t.whNTokens(1) : plan1.jadeSpins > 0 ? t.whJadeCost(wheelJadePerSpin) : t.whNoTokens, size: 10.5, color: K.goldEdge),
          ]), plan1.spins > 0 ? () => _doSpin(t, 1) : null, t.whSpin1)),
          Positioned(left: 208, top: 422, child: _spinBtn(BtnTone.gold, t.whSpin10, Row(mainAxisSize: MainAxisSize.min, children: [
            if (plan10.tokens > 0) St.thin(t.whNTokens(plan10.tokens), size: 10.5, color: K.goldEdge),
            if (plan10.tokens > 0 && plan10.jadeSpins > 0) St.thin(' + ', size: 10.5, color: K.goldEdge),
            if (plan10.jadeSpins > 0) ...[jadeIcon(13), const SizedBox(width: 3), St.thin(t.whJadeCost(plan10.jade), size: 10.5, color: K.goldEdge)],
            if (plan10.spins == 0) St.thin(paid ? t.whJadeCost(sim.spinJadeNeeded(10)) : t.whNoTokens, size: 10.5, color: K.goldEdge),
          ]), plan10.spins > 0 ? () => _doSpin(t, 10) : null, t.whSpin10)),
          Positioned(left: 0, right: 0, top: 485, child: St.thin(paid
              ? t.whJadeLine(wheelJadePerSpin, sim.wheelJadeSpinsToday, wheelJadeSpinsPerDay)
              : t.whRegionLine, size: 10.5, color: K.hpText, align: TextAlign.center)),

          // milestones
          Positioned(left: 12, top: 503, child: _milestones(t, sim)),

          // odds + guarantee
          Positioned(left: 12, top: 611, child: BtnBox(tone: BtnTone.dark, width: 118, height: 48, semantics: t.whOdds,
              onTap: () {
                g.audio.sfx('ui_tap');
                setState(() => _odds = true);
              },
              child: Row(mainAxisSize: MainAxisSize.min, children: [const Glyph(_listGlyph, size: 16, color: K.goldEdge), const SizedBox(width: 6), St(t.whOdds, size: 15)]))),
          Positioned(left: 136, top: 611, child: FrameBox(Frame.card, width: 242, height: 48, child: Row(children: [
            const Seal('保证', size: 24, fontSize: 8.5, angle: -8),
            const SizedBox(width: 6),
            Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              St.thin(t.whGuarantee('${wheelMilestones[2]}'), size: 12),
              const SizedBox(height: 1),
              Text(t.whGuaranteeLine(fmtInt2(wheelMilestones[2] * wheelJadePerSpin)), maxLines: 1, style: nunito(9.5, color: K.tanDim2, height: 1.1)),
            ])),
          ]))),

          // every prize, every chance
          Positioned(left: 12, top: 667, child: FrameBox(Frame.card, width: 366, height: 122, child: _oddsTable(t, sim))),

          // footer
          Positioned(left: 24, top: 799, width: 342, child: Row(children: [
            KitImage(Art.ui('kit/controls/btn_info'), width: 26, height: 26),
            const SizedBox(width: 8),
            Expanded(child: Text(t.whFooter(fmtInt2(duplicateChaseLanterns)), style: nunito(10.5, color: K.muted, height: 1.25))),
          ])),
          if (_odds) Positioned.fill(child: _oddsSheet(t, sim)),
          toastLane(g, top: 140),
        ]));
      });

  String _pct(double p) => p == p.roundToDouble() ? '${p.round()}%' : '$p%';

  String _prizeLabel(L10n t, Sim sim, WheelSegment w, {bool long = false}) => switch (w.kind) {
        'chase' => long ? cosmeticName(t, w.cosmetic!) : (w.cosmetic == 'dawn_sect' ? t.whAura : t.whTrail),
        'lanterns' => long ? t.whLanternsX(w.amount) : '×${w.amount}',
        'stones' => long ? t.whStonesX(fmtK(stoneUnitS(g.state.realm) * w.amount)) : '×${fmtK(stoneUnitS(g.state.realm) * w.amount)}',
        'materials' => long ? t.whMaterialsX(w.amount) : '×${w.amount}',
        _ => long ? t.whJadeX(w.amount) : '×${w.amount}',
      };

  Widget _prizeIcon(Sim sim, WheelSegment w, double size) => switch (w.kind) {
        'chase' => KitImage(Art.ui(w.cosmetic == 'dawn_sect' ? 'screens/aura_dawn' : 'screens/trail_firework'), width: size, height: size),
        'lanterns' => lanternIcon(size),
        'stones' => KitImage(Art.ui('hub/cur_stone'), width: size, height: size),
        'materials' => KitImage(Art.ui(items[sim.eventMaterial]!.icon), width: size, height: size),
        _ => jadeIcon(size),
      };

  /// Icon (r 87), amount (r 55) and odds pill (r 120) on the segment's bisector; lower-half pills flip.
  List<Widget> _prize(L10n t, Sim sim, int i) {
    final w = openingWheel[i];
    final a = i * math.pi / 4;
    Offset at(double r) => Offset(195 + r * math.sin(a), 254 - r * math.cos(a));
    final deg = i * 45.0;
    final rot = deg <= 90 ? deg : deg < 270 ? deg - 180 : deg - 360;
    final ic = at(87), am = at(55), od = at(120);
    final chase = w.kind == 'chase';
    return [
      Positioned(left: ic.dx - 17, top: ic.dy - 17, child: Container(decoration: const BoxDecoration(boxShadow: []), child: Stack(clipBehavior: Clip.none, children: [
        Transform.translate(offset: const Offset(0, 2), child: ColorFiltered(colorFilter: const ColorFilter.mode(Color(0x8C140804), BlendMode.srcIn),
            child: _prizeIcon(sim, w, 34))),
        _prizeIcon(sim, w, 34),
      ]))),
      Positioned(left: am.dx - 32, top: am.dy - 5, width: 64, height: 10, child: OverflowBox(maxHeight: 20,
          child: St.thin(_prizeLabel(t, sim, w), size: 10.5, align: TextAlign.center, color: chase ? K.gold1 : K.white))),
      Positioned(left: od.dx - 23, top: od.dy - 8.5, child: Transform.rotate(angle: rot * math.pi / 180, child: Container(
        width: 46, height: 17, alignment: Alignment.center,
        decoration: BoxDecoration(
          color: chase ? null : const Color(0xD11A0804),
          gradient: chase ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.lac1, K.lac2, Color(0xFF8A0E06)], stops: [0, .6, 1]) : null,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: chase ? K.gold1 : K.goldRim, width: 1.5),
        ),
        child: Text(_pct(w.pct), style: baloo(10, color: chase ? K.white : K.cream, height: 1)),
      ))),
    ];
  }

  Widget _hub() => Container(
        width: 68, height: 68, alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle,
            gradient: const RadialGradient(center: Alignment(-.3, -.44), colors: [K.gold1, K.gold2, K.gold3, K.gold4], stops: [0, .4, .75, 1]),
            border: Border.all(color: K.rose, width: 2.5),
            boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 3)), BoxShadow(color: Color(0x80FFD45A), blurRadius: 14)]),
        child: Container(
          width: 50, height: 50, alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: const RadialGradient(center: Alignment(-.3, -.4), colors: [K.lac1, K.lac2, K.lac3], stops: [0, .55, 1]),
              border: Border.all(color: K.rose, width: 2)),
          child: Stack(alignment: Alignment.center, children: [
            Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.goldEdge, width: 1.5)))),
            Text('福', style: brush(26, color: K.goldEdge, height: 1).copyWith(shadows: const [Shadow(offset: Offset(0, 2), color: K.rose)])),
          ]),
        ),
      );

  Widget _spinBtn(BtnTone tone, String a, Widget b, VoidCallback? onTap, String sem) => BtnBox(tone: tone, width: 170, height: 56, onTap: onTap, semantics: sem,
      child: Column(mainAxisSize: MainAxisSize.min, children: [St(a, size: 18), const SizedBox(height: 1), b]));

  Widget _milestones(L10n t, Sim sim) {
    final ev = sim.ev;
    final target = ev.spins < 50 ? 50 : 100;
    // node centres on the 322 px track: 10 -> 39, 25 -> 116, 50 -> 206, 100 -> 296
    const xs = [0.0, 39.0, 116.0, 206.0, 296.0], ms = [0, 10, 25, 50, 100];
    var fill = 322.0;
    for (var k = 1; k < ms.length; k++) {
      if (ev.spins <= ms[k]) {
        fill = xs[k - 1] + (xs[k] - xs[k - 1]) * (ev.spins - ms[k - 1]) / (ms[k] - ms[k - 1]);
        break;
      }
    }
    bool done(int m) => ev.claimed.contains(m);
    Widget node(int m, double left, {bool big = false}) {
      final size = big || m == 100 ? 34.0 : 30.0;
      final isDone = done(m);
      final grad = isDone
          ? const RadialGradient(center: Alignment(-.24, -.44), colors: [K.jade1, K.jade2, K.jade3], stops: [0, .55, 1])
          : big
              ? const RadialGradient(center: Alignment(-.24, -.44), colors: [K.gold1, K.gold2, K.gold3], stops: [0, .5, 1])
              : const RadialGradient(center: Alignment(-.24, -.44), colors: [Color(0xFF6A3A1E), K.rose2, K.rose3], stops: [0, .6, 1]);
      return Positioned(left: left, top: size == 34 ? -11 : -9, child: Pressable(
        onTap: m == 50 && !done(50) ? () {
          final next = ev.chase == 'dawn_sect' ? 'firework' : 'dawn_sect';
          g.act((s) => s.setWheelChase(next), sfx: 'ui_tap');
          CosmActions.row(g, t.whChoiceSet('${wheelMilestones[2]}', cosmeticName(t, next)));
          g.save();
        } : null,
        semantics: m == 50 ? t.whChoiceLabel('${wheelMilestones[2]}', cosmeticName(t, ev.chase)) : '$m',
        child: Container(width: size, height: size, alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: grad, border: Border.all(color: K.rose, width: 2),
                boxShadow: [const BoxShadow(color: K.shadow, offset: Offset(0, 2)), if (big && !isDone) const BoxShadow(color: Color(0x99FFD45A), blurRadius: 10)]),
            child: isDone
                ? const Glyph(CraftGlyphs.tick, size: 14, color: K.white)
                : Text('$m', style: baloo(m == 100 ? 10 : 10.5, color: big ? goldInk : K.cream, height: 1).copyWith(letterSpacing: m == 100 ? -.4 : 0))),
      ));
    }

    Widget label(double left, String b, String sub, {double w = 82}) => Positioned(left: left, top: 25, width: w, child: Column(children: [
          Text(b, maxLines: 1, textAlign: TextAlign.center, style: baloo(9.5, color: K.cream, height: 1.15)),
          Text(sub, maxLines: 1, textAlign: TextAlign.center, style: nunito(9, color: K.muted, height: 1.15)),
        ]));
    return FrameBox(Frame.card, width: 366, height: 100, child: Stack(clipBehavior: Clip.none, children: [
      // title, note and chip share the row: the note follows the title and ends 6 px before the chip
      Positioned(left: 2, right: 0, top: 0, child: Row(children: [
        St(t.whMilestones, size: 14),
        const SizedBox(width: 8),
        Expanded(child: Text(t.whMilestonesNote, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(9.5, color: K.tanDim2))),
        const SizedBox(width: 6),
        KitChip(t.whSpinOf(math.min(ev.spins, target), target), size: 10.5),
      ])),
      Positioned(left: 10, right: 10, top: 33, height: 12, child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: KitBar(fill / 322, height: 8)),
        node(10, 24),
        node(25, 101),
        node(50, 189, big: !done(50)),
        node(100, 279),
        label(-2, t.whM10(fmtInt2(milestone10Lanterns)), done(10) ? t.whClaimed : t.whAtSpin(10)),
        label(75, t.whM25(milestone25Jade), done(25) ? t.whClaimed : t.whM25b(fmtK(stoneUnitS(g.state.realm) * milestone25S))),
        label(165, t.whM50, done(50) ? t.whClaimed : t.whM50b),
        label(260, t.whM100, done(100) ? t.whClaimed : t.whM100b(fmtInt2(100 * wheelJadePerSpin)), w: 72),
      ])),
    ]));
  }

  Widget _oddsTable(L10n t, Sim sim) {
    // the board's order: chase items first, then by column
    const order = [0, 4, 1, 6, 2, 5, 3, 7];
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 2, top: 1, child: St(t.whEveryPrize, size: 13)),
      Positioned(right: 0, top: 4, child: Text(t.whSum(_pct(sim.wheelOddsTotal)), style: nunito(9.5, color: K.tanDim2))),
      for (final (k, i) in order.indexed)
        Positioned(left: k.isEven ? 2 : 180, top: 22.0 + 18 * (k ~/ 2), width: 162, height: 17, child: Row(children: [
          _prizeIcon(sim, openingWheel[i], 16),
          const SizedBox(width: 5),
          Expanded(child: Text(_prizeLabel(t, sim, openingWheel[i], long: true), maxLines: 1, overflow: TextOverflow.ellipsis,
              style: nunito(10.5, color: K.muted, weight: FontWeight.w700))),
          St.thin(_pct(openingWheel[i].pct), size: 11, color: openingWheel[i].kind == 'chase' ? K.goldEdge : K.white),
        ])),
    ]);
  }

  /// The Odds sheet (reachable before any spin): every prize and its exact chance, the milestones, the
  /// duplicate rule and the paid-spin terms.
  Widget _oddsSheet(L10n t, Sim sim) => Pressable(
        sink: 0,
        onTap: () => setState(() => _odds = false),
        semantics: t.mClose,
        child: Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: [const Bleed(child: ColoredBox(color: K.modalDim)), Center(child: Pressable(sink: 0, onTap: () {}, child: FrameBox(Frame.win, width: 350, height: 470,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, right: 0, top: 2, child: St(t.whOddsTitle, size: 18, align: TextAlign.center)),
              Positioned(right: -14, top: -14, child: RoundButton(RoundKind.close, onTap: () => setState(() => _odds = false), semantics: t.mClose)),
              for (final (k, w) in openingWheel.indexed)
                Positioned(left: 4, right: 4, top: 36.0 + 26 * k, height: 22, child: Row(children: [
                  _prizeIcon(sim, w, 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_prizeLabel(t, sim, w, long: true), style: nunito(12, color: K.cream, weight: FontWeight.w800))),
                  St.thin(_pct(w.pct), size: 13, color: w.kind == 'chase' ? K.goldEdge : K.white),
                ])),
              Positioned(left: 4, right: 4, top: 36.0 + 26 * 8 + 6, child: Text(t.whOddsRules(
                  fmtInt2(milestone10Lanterns), milestone25Jade, fmtInt2(duplicateChaseLanterns), wheelJadePerSpin, wheelJadeSpinsPerDay),
                  style: nunito(10.5, color: K.muted, height: 1.3).copyWith(fontFamilyFallback: const [KFont.baloo, ...KFont.bodyFallback]))),
            ]))))]),
      );
}

String fmtInt2(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

const _listGlyph = GlyphDef(strokes: ['M8 6h12M8 12h12M8 18h12', 'M4 6h.01M4 12h.01M4 18h.01'], width: 2.4);

/// The wheel face (316 x 316, viewBox -2 -2 316 316, centre 156,156, r 146): 8 segments (gold for the
/// chase items, red, wood), the chase shimmer, dividers, sheen, the gold rim and the blinking studs.
class _WheelPainter extends CustomPainter {
  final double tm;
  _WheelPainter(this.tm);

  @override
  void paint(Canvas c, Size s) {
    c.translate(2, 2);
    const o = Offset(156, 156);
    const r = 146.0;
    final rect = Rect.fromCircle(center: o, radius: r);
    // drop shadow
    c.drawCircle(o.translate(0, 6), r + 8, Paint()..color = K.shadow50);
    RadialGradient rg(List<Color> cs, List<double> st) => RadialGradient(colors: cs, stops: st);
    final red = Paint()..shader = rg(const [K.lac1, K.lac2, Color(0xFF6A0C06)], const [0, .55, 1]).createShader(Rect.fromCircle(center: o, radius: 150));
    final wood = Paint()..shader = rg(const [Color(0xFF6A3A1E), K.rose2, K.rose3], const [0, .6, 1]).createShader(Rect.fromCircle(center: o, radius: 150));
    final gold = Paint()..shader = rg(const [K.gold1, K.gold2, Color(0xFFC98A1E)], const [0, .55, 1]).createShader(Rect.fromCircle(center: o, radius: 150));
    for (var i = 0; i < 8; i++) {
      final start = -math.pi / 2 - math.pi / 8 + i * math.pi / 4;
      final p = Path()
        ..moveTo(o.dx, o.dy)
        ..arcTo(rect, start, math.pi / 4, false)
        ..close();
      c.drawPath(p, i == 0 || i == 4 ? gold : i == 2 || i == 6 ? wood : red);
      if (i == 0 || i == 4) {
        // the board's `.pulse` animation replaces the shimmer's .18 opacity with .45 -> 1
        c.drawPath(p, Paint()..color = K.white.withValues(alpha: Kf.pulse(tm, 2.6, i == 4 ? 1.3 : 0)));
      }
    }
    for (var i = 0; i < 8; i++) {
      final a = -math.pi / 2 - math.pi / 8 + i * math.pi / 4;
      final e = o + Offset(math.cos(a), math.sin(a)) * r;
      c.drawLine(o, e, Paint()
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..color = K.rose);
      c.drawLine(o, e, Paint()
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..color = K.goldEdge.withValues(alpha: .85));
    }
    c.drawCircle(o, r, Paint()..shader = const RadialGradient(center: Alignment(-.38, -.45), radius: 1.16, colors: [Color(0x38FFFFFF), Color(0x00FFFFFF)])
        .createShader(rect));
    c.drawCircle(o, r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..color = K.rose);
    c.drawCircle(o, r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.gold1, K.gold2, K.gold4], stops: [0, .45, 1])
          .createShader(rect.inflate(8)));
    c.drawCircle(o, 141, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = K.gold1.withValues(alpha: .6));
    for (var k = 0; k < 16; k++) {
      final a = -math.pi / 2 + k * math.pi / 8;
      final big = k.isEven;
      final p = o + Offset(math.cos(a), math.sin(a)) * (big ? 146 : 146 * 1.0);
      final pos = big ? p : o + Offset(math.cos(a), math.sin(a)) * 146;
      final fill = Paint()..color = big ? K.gold1.withValues(alpha: .5 + .5 * Kf.wave(tm, 1.6, k * .2)) : K.lac2;
      c.drawCircle(pos, big ? 3.4 : 2.6, fill);
      c.drawCircle(pos, big ? 3.4 : 2.6, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = K.rose);
    }
  }

  @override
  bool shouldRepaint(_WheelPainter o) => o.tm != tm;
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter();
  @override
  void paint(Canvas c, Size s) {
    final p = Path()
      ..moveTo(6, 6)
      ..lineTo(38, 6)
      ..lineTo(22, 34)
      ..close();
    c.drawPath(p.shift(const Offset(0, 3)), Paint()..color = K.shadow50);
    c.drawPath(p, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.gold1, K.gold2, K.gold3])
        .createShader(const Rect.fromLTWH(0, 6, 44, 28)));
    c.drawPath(p, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round
      ..color = K.rose);
    c.drawLine(const Offset(11, 9), const Offset(33, 9), Paint()
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = K.white.withValues(alpha: .8));
    c.drawCircle(const Offset(22, 9), 5.5, Paint()..color = K.jade2);
    c.drawCircle(const Offset(22, 9), 5.5, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = K.rose);
    c.drawCircle(const Offset(20.5, 7.5), 1.6, Paint()..color = K.jade1);
  }

  @override
  bool shouldRepaint(_PointerPainter o) => false;
}

class _CordsPainter extends CustomPainter {
  const _CordsPainter();
  @override
  void paint(Canvas c, Size s) {
    final p = Path()
      ..moveTo(0, 2)
      ..quadraticBezierTo(23, 12, 23, 26)
      ..moveTo(390, 2)
      ..quadraticBezierTo(367, 12, 367, 26);
    c.drawPath(p, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = K.rose);
    c.drawPath(p, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = K.gold3);
  }

  @override
  bool shouldRepaint(_CordsPainter o) => false;
}

/// `.rays`: 12 soft gold rays (a conic gradient every 30°) fading out from the centre.
class _RaysPainter extends CustomPainter {
  const _RaysPainter();
  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    final r = s.width / 2;
    c.saveLayer(Offset.zero & s, Paint());
    for (var k = 0; k < 12; k++) {
      final a0 = -math.pi / 2 + k * math.pi / 6;
      final p = Path()
        ..moveTo(o.dx, o.dy)
        ..arcTo(Rect.fromCircle(center: o, radius: r), a0, 15 * math.pi / 180, false)
        ..close();
      c.drawPath(p, Paint()
        ..shader = ui.Gradient.sweep(o, const [Color(0x00FFE08A), Color(0x8CFFE08A), Color(0x00FFE08A)], const [0, .5, 1], TileMode.clamp,
            a0, a0 + 15 * math.pi / 180));
    }
    c.drawCircle(o, r, Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = ui.Gradient.radial(o, r, const [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)], const [0, .3, .7]));
    c.restore();
  }

  @override
  bool shouldRepaint(_RaysPainter o) => false;
}
