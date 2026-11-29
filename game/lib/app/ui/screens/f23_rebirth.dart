// F23 Rebirth: a 1:1 port of design/screens/F23_Rebirth.dc.html (390 x 844). The Starlight
// Observatory under a violet tint; header with the life chip; the wheel of samsara (three rings
// turning at their own speeds, the cultivator meditating at the hub, souls rising); the advice tag;
// "You will gain" (Qi rate ×, Body ×, Karma); This life / Next life bars and the projection line;
// Your soul keeps / Left behind; Hold to Reincarnate (hold 2 s, the violet fill and the ring show the
// progress); Not yet and the warning chip; the footer. After the hold: the ~6 s reincarnation
// (12-Rebirth "Animation beats": the aura flares, the body dissolves into motes, a soul orb crosses
// the starry river while the multiplier counts up, a newborn glow, "Life 4 begins"), skippable after
// the first rebirth, then the Hub with a toast of the new multipliers.

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/life_fixture.dart';
import '../vm/hero_look.dart';
import 'life_common.dart';
import 'play_common.dart';

class F23Rebirth extends StatefulWidget {
  final GameController g;
  const F23Rebirth(this.g, {super.key});
  @override
  State<F23Rebirth> createState() => _F23RebirthState();
}

/// What the reincarnation shows (captured before the reset).
class _Jackpot {
  final double qiFrom, qiTo, bodyFrom, bodyTo;
  final int life;
  final bool skippable;
  const _Jackpot(this.qiFrom, this.qiTo, this.bodyFrom, this.bodyTo, this.life, this.skippable);
}

class _F23RebirthState extends State<F23Rebirth> with TickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(vsync: this, duration: const Duration(seconds: 2))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _reincarnate();
    });
  late final AnimationController _jp = AnimationController(vsync: this, duration: const Duration(milliseconds: 6200))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _finish();
    });
  _Jackpot? _jack;
  bool _seeded = false;

  GameController get g => widget.g;
  Sim get sim => g.sim;

  @override
  void initState() {
    super.initState();
    sim.questMark('viewRebirth'); // Path chapter 3: "View the Rebirth screen" (sim/quests.dart)
  }

  @override
  void dispose() {
    _hold.dispose();
    _jp.dispose();
    super.dispose();
  }

  void _reincarnate() {
    final pv = sim.rebirthPreview;
    if (!pv.available) {
      _hold.value = 0;
      return;
    }
    final jack = _Jackpot(pv.qiNow, pv.qiNew, pv.bodyNow, pv.bodyNew, pv.life + 1, g.state.rebirths >= 1);
    var ok = false;
    g.act((sm) => ok = sm.rebirth());
    if (!ok) {
      _hold.value = 0;
      return;
    }
    g.audio.stinger('stg_realm');
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _jack = jack;
      _finish();
      return;
    }
    setState(() => _jack = jack);
    _jp.forward(from: 0);
  }

  void _finish() {
    final j = _jack;
    if (j == null || !mounted) return;
    final t = L10n.of(context);
    g.act((sm) => sm.notice('levelUp', t.lfLifeBeginsToast('${j.life}'), {'detail': t.lfLifeBeginsDetail(fmtMult(j.qiTo), fmtMult(j.bodyTo))}));
    GoRouter.of(context).go('/');
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final fx = LifeFixture.of(g);
          if (!_seeded) {
            _seeded = true;
            if (fx?.holdAt != null) _hold.value = fx!.holdAt! / 2;
          }
          if (_jack != null) return _JackpotView(jp: _jp, j: _jack!, onSkip: _jack!.skippable ? () => _jp.value = 1 : null, t: t, female: g.state.female, hero: heroLook(g.sim, 'meditate'));
          final pv = sim.rebirthPreview;
          final s = g.state;
          final body = sim.bodyUnlocked ? '${bodyStages[s.bodyStage.clamp(0, bodyStages.length - 1)].name} ${s.bodyLayer}' : t.lfMortalBody;
          final kept = fx?.keptShare ?? pv.keptShare;
          // rewards still to claim (quests, Path, achievements: sim/quests.dart) warn before rebirth (14-UI-Tutorial F23)
          final unclaimed = sim.unclaimedRewards;
          final questWarn = fx?.warning ?? (unclaimed > 0 ? t.qsRebirthUnclaimed(unclaimed) : null);
          final warnings = [...pv.warnings, ?questWarn];
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            // full bleed (kit/bleed.dart)
            const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
            Positioned.fill(child: Bleed(child: KitImage(Art.bg('grounds/ground16_starlight_observatory'), fit: BoxFit.cover, alignment: Alignment.topCenter))),
            const Positioned.fill(child: Bleed(child: ColoredBox(color: Color(0x80140A22)))),
            const Positioned.fill(child: IgnorePointer(child: BleedGradient(RadialGradient(
                center: Alignment(0, -.56), radius: .9, colors: [Color(0x599A6AE8), Color(0x263A1E7A), Color(0x00140A22)], stops: [0, .45, .7])))),
            const Positioned(left: 0, right: 0, top: 0, height: 96, child: IgnorePointer(child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE6100608), Color(0x00100608)])))))),
            // header
            ...lifeHeader(context, g, seal: '轮回', title: t.lfRebirthTitle, backLabel: t.lfBack),
            Positioned(left: 113, top: 45, child: St.thin(t.lfReincarnateQ(pv.backTo, body), size: 10.5, color: K.karma1)),
            Positioned(right: 14, top: 20, child: Semantics(label: t.lfLifeLabel('${pv.life}', '${pv.lifeDays.round()}'), child: pill([
              KitImage(Art.ui('hub/rebirth'), width: 20, height: 20),
              Text.rich(TextSpan(children: [
                TextSpan(text: t.lfLifeN('${pv.life}'), style: const TextStyle(color: K.goldEdge)),
                TextSpan(text: ' · ${t.lfDaysShort('${pv.lifeDays.round()}')}'),
              ]), style: baloo(12, color: K.cream, height: 1.2)),
            ]))),
            // the wheel
            Positioned(left: 85, top: 64, width: 220, height: 220, child: IgnorePointer(child: _Wheel(female: s.female, hero: heroLook(g.sim, 'meditate')))),
            Positioned(left: 0, right: 0, top: 290, child: Center(child: _advice(t, pv))),
            // you will gain
            Positioned(left: 14, top: 318, width: 362, height: 112, child: Semantics(label: t.lfYouWillGain, child: KitWindow(child: Stack(
                clipBehavior: Clip.none, children: [
              Positioned(left: 0, top: -6, child: St(t.lfYouWillGain, size: 13, color: K.goldEdge)),
              Positioned(left: -6, right: -6, top: 16, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _gain(t.lfQiRateX, K.qiText, fmtMult(pv.qiNew), fmtMult(pv.qiNow), '+${pv.qiGain.toStringAsFixed(2)}', pv.qiFrom),
                _gain(t.lfBodyX, K.vioText, fmtMult(pv.bodyNew), fmtMult(pv.bodyNow), '+${pv.bodyGain.toStringAsFixed(2)}', pv.bodyFrom),
                // Karma (M2, sim/karma.dart): Qi Karma + Body Karma of this life; tap -> the Past-Life Perks (F24)
                Pressable(sink: 0, semantics: t.kmTitle, onTap: () => lifeOpen(context, g, '/karma'), child: _karma(t, sim.rebirthKarma.qi,
                    sim.rebirthKarma.body, g.state.km.karma)),
              ])),
            ])))),
            // projection
            Positioned(left: 14, top: 438, width: 362, height: 70, child: Semantics(
              label: t.lfProjectionLabel(pv.backTo, _days(t, pv.nextLifeDays), _days(t, pv.lifeDays)),
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xF02C1A4A), Color(0xF0180C2C)]),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: K.karma2, width: 1.5),
                  boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1),
                    BoxShadow(color: Color(0x599A6AE8), blurRadius: 16)],
                ),
                child: ShrinkBox(alignment: Alignment.center, child: Column(mainAxisSize: MainAxisSize.min, children: [
                  _projRow(t.lfThisLife, K.muted, 1, const [Color(0xFFB8B4C0), Color(0xFF6A6A72)], _days(t, pv.lifeDays), K.dim),
                  const SizedBox(height: 5),
                  _projRow(t.lfNextLife, K.jadeBar1, pv.lifeDays <= 0 ? 0 : (pv.nextLifeDays / pv.lifeDays).clamp(0.0, 1.0),
                      const [K.jadeBar1, K.jadeBar2, K.jade3], '~${_days(t, pv.nextLifeDays)}', K.jadeBar1),
                  const SizedBox(height: 5),
                  FittedBox(fit: BoxFit.scaleDown, child: RichLineLite(pv.teaseRealm == null ? t.lfBackIn(pv.backTo, _days(t, pv.nextLifeDays))
                      : t.lfBackInTease(pv.backTo, _days(t, pv.nextLifeDays), pv.teaseRealm!, pv.teaseGain.toStringAsFixed(2)),
                      align: TextAlign.center, maxLines: 1, style: nunito(10, color: K.muted, height: 1.2))),
                ])),
              ),
            )),
            // keep / lose
            Positioned(left: 14, top: 516, width: 362, height: 168, child: Row(children: [
              Expanded(child: _list(t.lfSoulKeeps, K.jadeBar1, [
                (true, t.lfKeep1), (true, t.lfKeep2), (true, t.lfKeep3), (true, t.lfKeep4), (true, t.lfKeep5),
                (true, t.lfKeepStones('${(kept * 100).round()}')),
              ])),
              const SizedBox(width: 8),
              Expanded(child: _list(t.lfLeftBehind, K.hp1, [
                (false, t.lfLose1), (false, t.lfLose2), (false, t.lfLoseStones('${((1 - kept) * 100).round()}')), (false, t.lfLose4),
                (false, t.lfLose5), (true, '<j>${t.lfInjuriesCleared}</j>'),
              ])),
            ])),
            // hold to reincarnate
            Positioned(left: 14, top: 694, width: 362, height: 66, child: _holdButton(t, pv)),
            Positioned(left: 14, width: 362, top: 770, child: Row(children: [
              Pressable(
                sink: 4,
                semantics: t.lfNotYet,
                onTap: () => lifeBack(context, g),
                child: FrameBox(Frame.btnDark, width: 110, height: 44, child: Center(child: St(t.lfNotYet, size: 14, color: K.goldEdge))),
              ),
              const SizedBox(width: 8),
              if (warnings.isNotEmpty) ...[
                Shrink(mini(warnings.first, kind: MiniKind.red, height: 24, size: 10.5, gap: 5, padding: const EdgeInsets.symmetric(horizontal: 9),
                    icon: const Glyph(CraftGlyphs.warn, size: 11, color: K.hpText))),
                const SizedBox(width: 8),
                if (questWarn != null && warnings.first == questWarn)
                  Pressable(sink: 0, semantics: t.lfClaim, onTap: () {
                    g.audio.sfx('ui_tap');
                    g.router?.push(sim.questClaimableCount > 0 || !sim.achievementsUnlocked ? '/quests' : '/achievements');
                  },
                      child: mini(t.lfClaim, kind: MiniKind.gold, height: 24, size: 10.5, padding: const EdgeInsets.symmetric(horizontal: 9))),
              ],
            ])),
            Positioned(left: 14, width: 362, top: 822, child: FittedBox(fit: BoxFit.scaleDown, child: Text(t.lfHoldFooter, maxLines: 1,
                style: nunito(9.5, color: K.tanDim2, height: 1.2)))),
            toastLane(g, top: 120),
          ]));
        },
      );

  String _days(L10n t, double d) => t.lfDays(d >= 2 ? '${d.round()}' : d.toStringAsFixed(1));

  Widget _advice(L10n t, RebirthPreview pv) {
    final next = fmtHoursShort(t, pv.nextLevelSeconds.isFinite ? pv.nextLevelSeconds : 0);
    if (!pv.nextLevelSeconds.isFinite && pv.advice != 'tooEarly') {
      return mini(t.lfAdviceCeiling, kind: MiniKind.jade, height: 22, size: 11, padding: const EdgeInsets.symmetric(horizontal: 10),
          icon: const Glyph(CraftGlyphs.tickWide, size: 11, color: K.tileCultivateChip));
    }
    return switch (pv.advice) {
      'great' => mini(t.lfAdviceGreat(next), kind: MiniKind.jade, height: 22, size: 11, padding: const EdgeInsets.symmetric(horizontal: 10),
          icon: const Glyph(CraftGlyphs.tickWide, size: 11, color: K.tileCultivateChip)),
      'tooEarly' => mini(t.lfAdviceEarly('${(pv.qiNow <= 0 ? 0 : pv.qiGain / pv.qiNow * 100).round()}'), kind: MiniKind.red, height: 22, size: 11,
          padding: const EdgeInsets.symmetric(horizontal: 10), icon: const Glyph(CraftGlyphs.warn, size: 11, color: K.hpText)),
      _ => mini(t.lfAdviceGood(next), kind: MiniKind.gold, height: 22, size: 11, padding: const EdgeInsets.symmetric(horizontal: 10)),
    };
  }

  Widget _gain(String k, Color c, String v, String from, String plus, String src) => SizedBox(width: 106, child: Column(children: [
        St.thin(k.toUpperCase(), size: 9.5, color: c, spacing: 1),
        const SizedBox(height: 2),
        St(v, size: 21, color: c),
        const SizedBox(height: 2),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          St.thin(from, size: 11, color: K.tanDim2),
          const SizedBox(width: 4),
          const Glyph(CraftGlyphs.arrow, size: 12, color: K.jadeBar1),
          const SizedBox(width: 4),
          St.thin(plus, size: 11, color: K.jadeBar1),
        ]),
        const SizedBox(height: 2),
        FittedBox(fit: BoxFit.scaleDown, child: Text(src, maxLines: 1, style: nunito(10, color: K.muted, height: 1.1))),
      ]));

  Widget _karma(L10n t, int qi, int body, int balance) => SizedBox(width: 106, child: Column(children: [
        St.thin(t.lfKarma.toUpperCase(), size: 9.5, color: const Color(0xFFC9B8FF), spacing: 1),
        const SizedBox(height: 2),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          KitImage(Art.ui('items/techniques/res_karma'), width: 22, height: 22),
          const SizedBox(width: 4),
          St('+${qi + body}', size: 21, color: K.karma1),
        ]),
        const SizedBox(height: 2),
        FittedBox(fit: BoxFit.scaleDown, child: St.thin(t.lfKarmaSplit('$qi', '$body'), size: 11, color: const Color(0xFFC9B8FF))),
        const SizedBox(height: 2),
        Text(t.lfKarmaBalance('${balance + qi + body}'), maxLines: 1, style: nunito(10, color: K.muted, height: 1.1)),
      ]));

  Widget _projRow(String label, Color lc, double v, List<Color> fill, String d, Color dc) => Row(children: [
        SizedBox(width: 64, child: Text(label, style: nunito(10.5, color: lc, weight: FontWeight.w800, height: 1.2))),
        const SizedBox(width: 8),
        Expanded(child: thinBar(v, height: 9, fill: fill)),
        const SizedBox(width: 8),
        SizedBox(width: 52, child: St.thin(d, size: 10.5, color: dc, align: TextAlign.right)),
      ]);

  Widget _list(String title, Color c, List<(bool, String)> rows) => KitCard(padding: const EdgeInsets.symmetric(horizontal: 2), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        Transform.translate(offset: const Offset(0, -2), child: St.thin(title, size: 12, color: c)),
        const SizedBox(height: 3),
        for (final (i, r) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: 6),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 1), child: Container(width: 14, height: 14, decoration: BoxDecoration(shape: BoxShape.circle,
                border: Border.all(color: K.rose, width: 1.5),
                gradient: RadialGradient(center: const Alignment(-.3, -.4), radius: .9, stops: const [0, .6, 1],
                    colors: r.$1 ? const [K.jade1, K.jadeBar2, K.jade3] : const [Color(0xFFFF9A7A), Color(0xFFE01C0C), Color(0xFF8E0A04)])))),
            const SizedBox(width: 5),
            Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: RichLineLite(r.$2, maxLines: 1, style: nunito(10.5, color: K.cream, height: 1.15)))),
          ]),
        ],
      ]));

  Widget _holdButton(L10n t, RebirthPreview pv) {
    final on = pv.available;
    return Semantics(
      button: true,
      label: on ? t.lfHoldLabel : pv.blocked ?? '',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: on ? (_) {
          g.audio.sfx('prg_bt_charge', minGapMs: 400); // qi gathers while the hold fills
          _hold.forward();
        } : null,
        onTapUp: on ? (_) => _release() : null,
        onTapCancel: on ? _release : null,
        onTap: on ? null : () => lifeToast(g, pv.blocked ?? ''),
        child: AnimatedBuilder(animation: _hold, builder: (c, _) {
          final p = _hold.value;
          return Stack(clipBehavior: Clip.none, children: [
            if (on)
              Positioned(left: 20, right: 20, top: 12, bottom: 12, child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
                  child: ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16, tileMode: TileMode.decal),
                      child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xCC9A6AE8), borderRadius: BorderRadius.circular(30))))))),
            Positioned.fill(child: FrameBox(on ? Frame.btnGold : Frame.btnOff)),
            if (p > 0)
              Positioned(left: 14, top: 12, bottom: 12, width: (362 - 28) * p, child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [K.karma3, Color(0xFF7A4ED0), K.karma2], stops: [0, .7, 1]),
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
                  border: const Border(right: BorderSide(color: K.karma1, width: 3)),
                  boxShadow: const [BoxShadow(color: Color(0xE6EAD8FF), blurRadius: 12)],
                ),
              )),
            Positioned(left: 16, top: 10, child: CustomPaint(size: const Size(46, 46), painter: _HoldRing(p),
                child: SizedBox(width: 46, height: 46, child: Center(child: StInk((p * 2).toStringAsFixed(1), size: 12, thin: true))))),
            Positioned.fill(child: Padding(padding: const EdgeInsets.only(left: 30), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              StInk(on ? t.lfHoldToReincarnate : (pv.blocked ?? ''), size: 20, color: on ? K.white : K.muted),
              const SizedBox(height: 2),
              StInk(t.lfBeginNextLife('${pv.life + 1}'), size: 11, color: K.cream, thin: true),
            ]))),
          ]);
        }),
      ),
    );
  }

  void _release() {
    if (_hold.isCompleted) return;
    _hold.reverse();
  }
}

class _HoldRing extends CustomPainter {
  final double p;
  _HoldRing(this.p);
  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    c.drawCircle(o, 18, Paint()..color = const Color(0x594A2A08)..style = PaintingStyle.stroke..strokeWidth = 5);
    if (p > 0) {
      c.drawArc(Rect.fromCircle(center: o, radius: 18), -math.pi / 2, 2 * math.pi * p, false,
          Paint()..color = K.white..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_HoldRing o) => o.p != p;
}

// ------------------------------------------------------------------ the wheel of samsara (viewBox 240, drawn at 220)
const _hub = RadG([(0, Color(0xE6FFF6C8)), (.45, Color(0x73C9B8FF)), (1, Color(0x003A1E7A))]);
const _gold = LinG([(0, K.gold1), (.5, K.gold2), (1, K.gold3)]);
const _pur = LinG([(0, K.karma1), (.5, K.karma2), (1, K.karma3)], x2: 1, y2: 1);

class _Wheel extends StatelessWidget {
  final bool female;
  final HeroLook hero; // the realm robe in the worn dye (vm/hero_look.dart)
  const _Wheel({required this.female, required this.hero});
  static final _knobs = [(120.0, 24.0), (120.0, 216.0), (37.0, 72.0), (203.0, 72.0), (37.0, 168.0), (203.0, 168.0)];
  @override
  Widget build(BuildContext context) => Looping(builder: (c, tm) {
        Widget layer(List<Shape> sh, double angle) => Positioned.fill(child: Transform.rotate(angle: angle,
            child: ShapeArt(sh, viewBox: const Size(240, 240), width: 220, height: 220)));
        final ref = boardSprite(female, 'meditate');
        final hb = heroFit(hero.sprite, ref, const Rect.fromLTWH(0, 0, 96, 132));
        return Stack(clipBehavior: Clip.none, children: [
          ShapeArt([Shape(circlePath(120, 120, 112), fill: _hub)], viewBox: const Size(240, 240), width: 220, height: 220),
          layer([Shape(circlePath(120, 120, 108), stroke: _pur, width: 10, opacity: .9)], Kf.spin(tm, 60)),
          Positioned.fill(child: Transform.rotate(angle: Kf.spin(tm, 60), child: CustomPaint(painter: _DashRing(108 * 220 / 240, 2 * 220 / 240,
              const [2, 10], K.rose.withValues(alpha: .9), 220 / 240)))),
          layer([
            Shape(circlePath(120, 120, 96), stroke: _gold, width: 7),
            Shape(circlePath(120, 120, 96), stroke: K.rose, width: 1.5),
            const Shape('M120 24V216', stroke: _gold, width: 7, round: true),
            const Shape('M37 72L203 168', stroke: _gold, width: 7, round: true),
            const Shape('M37 168L203 72', stroke: _gold, width: 7, round: true),
            for (final (x, y) in _knobs) Shape(circlePath(x, y, 9), fill: _gold, stroke: K.rose, width: 2),
          ], Kf.spin(tm, 40)),
          Positioned.fill(child: Transform.rotate(angle: -Kf.spin(tm, 26), child: CustomPaint(painter: _DashRing(70 * 220 / 240, 2.5 * 220 / 240,
              const [6, 12, 22, 12], K.karma1.withValues(alpha: .9), 220 / 240)))),
          ShapeArt([Shape(circlePath(120, 120, 50), fill: const Color(0xFF1A1030), stroke: K.rose, width: 2, opacity: .55)],
              viewBox: const Size(240, 240), width: 220, height: 220),
          Positioned(left: 62 + hb.left, top: 52 + hb.top + Kf.bob(tm, 4), child: Opacity(opacity: .95,
              child: heroGlow(hero, hb, const Color(0xBFEAD8FF), 14))),
          Positioned(left: 0, right: 0, top: 0, child: Text('轮回', textAlign: TextAlign.center,
              style: brush(17, color: K.goldEdge).copyWith(letterSpacing: 6, shadows: KOutline.glyph))),
          const MoteLayer([Mote.violet(90, 140, 0), Mote(120, 136, 1.1), Mote.violet(138, 150, 2.2), Mote(76, 158, 3.3), Mote.violet(106, 164, 4.1)],
              period: 5, size: 6),
        ]);
      });
}

/// A dashed circle (`stroke-dasharray`) of radius [r] (px), centred in the box.
class _DashRing extends CustomPainter {
  final double r, w, k;
  final List<double> dash;
  final Color color;
  _DashRing(this.r, this.w, this.dash, this.color, this.k);
  @override
  void paint(Canvas c, Size s) {
    final path = Path()..addOval(Rect.fromCircle(center: s.center(Offset.zero), radius: r));
    final p = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = w..strokeCap = StrokeCap.round;
    for (final m in path.computeMetrics()) {
      var d = 0.0, i = 0;
      while (d < m.length) {
        final len = dash[i % dash.length] * k;
        if (i.isEven) c.drawPath(m.extractPath(d, math.min(m.length, d + len)), p);
        d += len;
        i++;
      }
    }
  }

  @override
  bool shouldRepaint(_DashRing o) => false;
}

// ------------------------------------------------------------------ the reincarnation (~6 s)
class _JackpotView extends StatelessWidget {
  final AnimationController jp;
  final _Jackpot j;
  final VoidCallback? onSkip;
  final L10n t;
  final bool female;
  final HeroLook hero;
  const _JackpotView({required this.jp, required this.j, required this.onSkip, required this.t, required this.female, required this.hero});

  static double _seg(double v, double a, double b) => ((v - a) / (b - a)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onSkip == null ? null : () => KitSound.tap(onSkip!, 'ui_page'),
        child: AnimatedBuilder(animation: jp, builder: (c, _) {
          final s = jp.value * 6.2; // seconds
          final flare = _seg(s, 0, .6) * (1 - _seg(s, .8, 1.4));
          final dissolve = _seg(s, 1.0, 2.2);
          final orbY = 420 - 300 * Curves.easeOut.transform(_seg(s, 1.6, 2.6));
          final river = _seg(s, 2.4, 2.9) * (1 - _seg(s, 4.4, 4.9));
          final cross = _seg(s, 2.6, 4.4);
          final count = Curves.easeOut.transform(_seg(s, 2.8, 4.2));
          final newborn = _seg(s, 4.4, 5.0);
          final words = _seg(s, 4.8, 5.3) * (1 - _seg(s, 5.9, 6.2));
          final hb = heroFit(hero.sprite, boardSprite(female, 'meditate'), const Rect.fromLTWH(120, 316, 150, 206));
          const orbX = 195.0;
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            // full bleed (kit/bleed.dart)
            const Positioned.fill(child: Bleed(child: ColoredBox(color: Color(0xFF0C0618)))),
            Positioned.fill(child: Bleed(child: Opacity(opacity: .55, child: KitImage(Art.bg('grounds/ground16_starlight_observatory'), fit: BoxFit.cover)))),
            // 1 · aura flare around the meditating body
            Positioned(left: 45, top: 270, child: Opacity(opacity: (.4 + .6 * flare) * (1 - dissolve),
                child: Transform.scale(scale: 1 + .5 * flare, child: const RadialGlow(width: 300, height: 300,
                    colors: [Color(0xE6FFE7A0), Color(0x59C9B8FF), Color(0x00C9B8FF)], stops: [0, .5, 1])))),
            Positioned.fromRect(rect: hb, child: Opacity(opacity: 1 - dissolve,
                child: KitImage(hero.path, width: hb.width, height: hb.height, fit: BoxFit.contain, alignment: Alignment.bottomCenter))),
            // 2 · motes rising from the dissolving body
            if (dissolve > 0 && s < 3.4)
              for (var i = 0; i < 14; i++)
                Builder(builder: (_) {
                  final k = _seg(s, 1.0 + i * .06, 2.6 + i * .05);
                  return Positioned(left: 140 + (i * 37 % 110).toDouble(), top: 470 - 260 * k - (i * 13 % 60),
                      child: Opacity(opacity: (k < .1 ? k * 10 : 1 - k).clamp(0.0, 1.0), child: Container(width: 6, height: 6,
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: K.karma1,
                              boxShadow: [BoxShadow(color: Color(0xF2C9B8FF), blurRadius: 8, spreadRadius: 2)]))));
                }),
            // 3 · the starry river and the soul orb crossing it
            Positioned(left: 0, right: 0, top: 150, height: 90, child: Opacity(opacity: river, child: const Bleed.horizontal(child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Color(0x003A1E7A), Color(0xB39A6AE8), Color(0xE6EAD8FF), Color(0xB39A6AE8), Color(0x003A1E7A)],
                    stops: [0, .3, .5, .7, 1])))))),
            if (river > 0)
              for (var i = 0; i < 18; i++)
                Positioned(left: ((i * 53 + s * 60) % 420) - 15, top: 160 + (i * 29 % 70).toDouble(), child: Opacity(opacity: river * (.4 + .6 * ((i % 3) / 2)),
                    child: Container(width: 3, height: 3, decoration: const BoxDecoration(shape: BoxShape.circle, color: K.white)))),
            if (s > 1.6 && s < 4.6)
              Positioned(left: (s < 2.6 ? orbX : 30 + 330 * cross) - 22, top: (s < 2.6 ? orbY : 195 - 40 * math.sin(cross * math.pi)) - 22,
                  child: const RadialGlow(width: 44, height: 44, colors: [Color(0xFFFFFFFF), Color(0xCCEAD8FF), Color(0x009A6AE8)], stops: [0, .4, 1])),
            // the multiplier counting up
            if (s > 2.6)
              Positioned(left: 0, right: 0, top: 290, child: Opacity(opacity: (1 - _seg(s, 5.4, 6.0)).clamp(0.0, 1.0), child: Column(children: [
                St.thin(t.lfQiRateX.toUpperCase(), size: 12, color: K.qiText, spacing: 1),
                const SizedBox(height: 4),
                St(fmtMult(j.qiFrom + (j.qiTo - j.qiFrom) * count), size: 52, color: K.qi1),
                const SizedBox(height: 8),
                St.thin(t.lfBodyX.toUpperCase(), size: 11, color: K.vioText, spacing: 1),
                const SizedBox(height: 3),
                St(fmtMult(j.bodyFrom + (j.bodyTo - j.bodyFrom) * count), size: 30, color: K.vio1),
              ]))),
            // 4 · the newborn glow and the line
            Positioned(left: 70, top: 460, child: Opacity(opacity: newborn * (1 - _seg(s, 5.6, 6.2) * .5), child: Transform.scale(scale: .4 + .8 * newborn,
                child: const RadialGlow(width: 250, height: 250, colors: [Color(0xFFFFF6DD), Color(0x99FFE7A0), Color(0x00FFE7A0)], stops: [0, .4, 1])))),
            Positioned(left: 0, right: 0, top: 590, child: Opacity(opacity: words, child: St(t.lfLifeBegins('${j.life}'), size: 26, color: K.goldEdge,
                align: TextAlign.center))),
            if (onSkip != null)
              Positioned(right: 16, top: 18, child: Opacity(opacity: .8, child: St.thin(t.lfSkip, size: 12, color: K.muted))),
          ]));
        }),
      );
}
