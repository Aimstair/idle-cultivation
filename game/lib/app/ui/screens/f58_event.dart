// F58 Event · Opening of the Mountain Gate (开山大典): a port of design/screens/F58_Event.dc.html
// (route /event, the Hub's Event rail, Menu → Events, Shop → Events). The four "Never returns"
// exclusives, how to earn Lanterns today, the event shop (paid in Lanterns), the Fortune Wheel plaque
// (→ /wheel), the end-of-event rules and the Lantern top-up of the last 3 days (sim/cosmetics.dart).

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../vm/cosmetics_vm.dart';
import 'character_common.dart' show leaveScreen;
import 'cosm_common.dart';
import 'f35_cosmetics.dart' show frameArt;
import 'f50_shop.dart' show Shine, fmtInt, pulseGlow, sparks;
import 'play_common.dart';

class F58Event extends StatelessWidget {
  final GameController g;
  const F58Event(this.g, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: g, builder: (context, _) {
        if (!g.ready) return const ColoredBox(color: K.rose3);
        final t = L10n.of(context);
        final sim = g.sim;
        final ev = g.state.ev;
        final active = sim.eventActive;
        final left = fmtLeft(t, sim.eventMsLeft, pad: true);
        return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: eventBackdrop(dim: const Color(0x9E340A0E))),

          // header
          Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => leaveScreen(context, g), semantics: t.mBack)),
          const Positioned(left: 60, top: 11, child: Seal('开山', size: 42, fontSize: 16.5)),
          Positioned(left: 110, top: 14, child: St(t.evShort, size: 19)),
          Positioned(left: 110, top: 38, child: Text(eventHanzi, style: brush(15).copyWith(shadows: const [Shadow(offset: Offset(0, 2), color: K.rose)]))),
          Positioned(left: 180, top: 43, child: St.thin(active ? t.evDayOf(sim.eventDay, sim.eventDays) : t.evEndedShort, size: 10.5, color: K.hpText)),
          Positioned(left: 264, top: 12, child: CurrencyBar(coin: Art.ui('screens/cur_lantern'), value: fmtInt(ev.lanterns))),
          Positioned(left: 264, top: 44, child: Container(
            width: 108, height: 26,
            decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(13), border: Border.all(color: K.goldRim, width: 1.5),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const PictIcon(Pict.clock, size: 14, color: K.goldEdge),
              const SizedBox(width: 5),
              St.thin(active ? t.evEnds(left) : t.evEndedShort, size: 11.5),
            ]),
          )),

          // lantern string
          Positioned(left: 0, top: 58, width: 390, height: 44, child: Stack(clipBehavior: Clip.none, children: [
            const Positioned.fill(child: CustomPaint(painter: _StringPainter())),
            for (final (x, y, sz, d) in const [(29.0, 13.0, 22.0, 0.0), (95.0, 19.0, 26.0, .6), (166.0, 26.0, 20.0, 1.2), (235.0, 21.0, 26.0, 1.8),
              (305.0, 19.0, 22.0, 2.4), (356.0, 13.0, 20.0, 3.0)])
              Positioned(left: x, top: y, child: SwayLantern(sz, delay: d)),
          ])),

          // title ribbon
          Positioned(left: 24, top: 100, child: FrameBox(Frame.ribbon, width: 342, height: 50,
              child: Center(child: St(currentEvent.name, size: 15)))),

          // the four exclusives
          _ex(context, t, 12, 154, 'opening_ceremony', t.evExSetName, t.evExSetDesc,
              KitImage(Art.ui('items/armor/robe_t5'), width: 50, height: 50, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
              evPill(t.evShopCost(fmtInt(eventShopItem('opening_ceremony').lanterns)), icon: lanternIcon(13)), glow: 0, spark: true),
          _ex(context, t, 201, 154, 'founder', t.evExFrameName, t.evExFrameDesc, frameArt(g, 'founder', 50),
              evPill(t.evShopCost(fmtInt(eventShopItem('founder').lanterns)), icon: lanternIcon(13))),
          _ex(context, t, 12, 282, 'dawn_sect', t.evExAuraName, t.evExAuraDesc,
              KitImage(Art.ui('screens/aura_dawn'), width: 52, height: 52, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
              evPill(t.evWheelSure('${wheelMilestones[2]}'), icon: tokenIcon(13), tone: PillTone.jade), glow: 1),
          _ex(context, t, 201, 282, 'firework', t.evExTrailName, t.evExTrailDesc,
              KitImage(Art.ui('screens/trail_firework'), width: 54, height: 54, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
              evPill(t.evWheelSure2('${wheelMilestones[2]}', '${wheelMilestones[3]}'), icon: tokenIcon(13), tone: PillTone.jade), spark2: true),

          // earn Lanterns today
          Positioned(left: 12, top: 414, child: _earn(t, sim, ev)),

          // event shop
          // the note follows the (translated) title 8 px after it instead of a fixed x 104
          Positioned(left: 14, right: 14, top: 520, child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            St(t.evShopTitle, size: 14),
            const SizedBox(width: 8),
            Expanded(child: Text(t.evShopNote, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(10, color: K.tanDim2).copyWith(fontFamilyFallback: const [KFont.baloo, ...KFont.bodyFallback]))),
          ])),
          Positioned(left: 12, top: 540, width: 366, height: 110, child: Stack(clipBehavior: Clip.none, children: [
            for (final (i, id) in const ['opening_ceremony', 'founder', 'token', 'materials', 'stones'].indexed)
              Positioned(left: 74.0 * i, top: 0, child: _tile(t, sim, id)),
          ])),

          // Fortune Wheel plaque
          Positioned(left: 12, top: 658, child: _wheelPlaque(context, t, sim)),

          // end of the event
          Positioned(left: 12, top: 726, child: FrameBox(Frame.card, width: 366, height: 76, child: Stack(clipBehavior: Clip.none, children: [
            const Positioned(left: 2, top: 4, child: PictIcon(Pict.clock, size: 18, color: K.goldEdge)),
            Positioned(left: 26, top: 2, width: 310, child: RichLine(t.evEndRules(left), style: nunito(10.5, color: K.muted, height: 1.25),
                colors: const {'g': K.goldEdge})),
            Positioned(left: 3, top: 33, child: KitImage(Art.ui('kit/map/lock_badge'), width: 16, height: 16)),
            Positioned(left: 26, top: 35, width: sim.topUpOpen ? 230 : 310, child: Text(t.evTopUpRule('$topUpLastDays', '$topUpJade', '$topUpLanterns', '$topUpPerDay'),
                style: nunito(10, color: K.tanDim2, height: 1.25).copyWith(fontFamilyFallback: const [KFont.baloo, ...KFont.bodyFallback]))),
            if (sim.topUpOpen && paidSpinsAllowed(CosmActions.region))
              Positioned(right: -2, top: 30, child: BtnBox(tone: BtnTone.gold, width: 92, height: 30, side: 12,
                  onTap: sim.topUpBlock(region: CosmActions.region) == null ? () => CosmActions.topUp(g, t) : null,
                  semantics: t.evTopUpLabel(topUpJade, topUpLanterns),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [jadeIcon(14), const SizedBox(width: 2), St('$topUpJade', size: 12),
                    St.thin(' → ${sim.topUpsToday}/$topUpPerDay', size: 9, color: K.gold1)]))),
          ]))),

          // footer
          Positioned(left: 24, top: 808, width: 342, child: Row(children: [
            KitImage(Art.ui('kit/controls/btn_info'), width: 26, height: 26),
            const SizedBox(width: 8),
            Expanded(child: Text(t.evFooter, style: nunito(10.5, color: K.muted, height: 1.25))),
          ])),
          toastLane(g, top: 140),
        ]));
      });

  static String get eventHanzi => currentEvent.hanzi; // the running event's seal (content/cosmetics.dart)

  /// `.ex`: a 177 x 124 exclusive card, art on top, name, line, how.
  Widget _ex(BuildContext context, L10n t, double left, double top, String id, String name, String desc, Widget art, Widget how,
          {int glow = -1, bool spark = false, bool spark2 = false}) =>
      Positioned(left: left, top: top, child: Pressable(
        onTap: () => _openFor(context, id),
        semantics: t.evExLabel(name, desc),
        child: SizedBox(width: 177, height: 124, child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: FrameBox(g.sim.owns(id) ? Frame.cardSel : Frame.card)),
          Positioned(left: 12, top: 12, right: 12, bottom: 12, child: Stack(clipBehavior: Clip.none, children: [
            if (glow >= 0) Positioned(left: 62 - 6, top: -4, child: pulseGlow(56, 56, const Color(0xB3FFC478), period: 3)),
            Positioned(left: 0, right: 0, top: 0, height: 50, child: Center(child: art)),
            if (spark) Positioned.fill(child: sparks(const [(60, 8, 0), (112, 30, .8)])),
            if (spark2) Positioned.fill(child: sparks(const [(118, 10, .4), (62, 40, 1.1)])),
            // shrinks to the card's inner width ("Khung Nguyên Lão Khai Sơn" ran past the frame)
            Positioned(left: 0, right: 0, top: 54, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
                child: St(name, size: 12.5, align: TextAlign.center)))),
            Positioned(left: 4, right: 4, top: 68, child: Text(desc, maxLines: 1, textAlign: TextAlign.center, style: nunito(10, color: K.muted, height: 1.2))),
            Positioned(left: 0, right: 0, top: 82, child: Center(child: g.sim.owns(id) ? evPill(t.evOwned, tone: PillTone.jade) : how)),
          ])),
          Positioned(left: 8, top: 4, child: Transform.rotate(angle: -4 * math.pi / 180, child: _neverTag(t))),
        ])),
      ));

  void _openFor(BuildContext context, String id) {
    if (id == 'dawn_sect' || id == 'firework') {
      g.audio.sfx('ui_tap');
      g.router?.push('/wheel');
    }
  }

  Widget _neverTag(L10n t) => Container(
        padding: const EdgeInsets.fromLTRB(7, 2.5, 7, 2.5),
        decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [K.lac1, K.lac2, Color(0xFF8A0E06)], stops: [0, .6, 1]), borderRadius: BorderRadius.circular(9), border: Border.all(color: K.rose, width: 2)),
        child: St(t.cosNeverReturns, size: 9.5, spacing: .5),
      );

  Widget _earn(L10n t, Sim sim, EventState ev) {
    final setCost = eventShopItem('opening_ceremony').lanterns;
    final toSet = math.max(0, setCost - ev.lanterns);
    final perDay = math.max(1, sim.lanternsTodayTotal == 0 ? 300 : sim.lanternsTodayTotal);
    final days = (toSet / perDay).ceil();
    Widget col(Widget icon, String a, String b) => Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 32, height: 32, alignment: Alignment.center,
              decoration: BoxDecoration(gradient: KGrad.medDark, borderRadius: BorderRadius.circular(10), border: Border.all(color: K.rose, width: 2)),
              child: Stack(alignment: Alignment.center, children: [
                Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xB3E8B657), width: 1.5)))),
                icon,
              ])),
          const SizedBox(width: 6),
          Shrink(Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            St(a, size: 11.5),
            const SizedBox(height: 1),
            Text(b, maxLines: 1, style: nunito(9.5, color: K.tanDim2, height: 1.1)),
          ])),
        ]));
    return FrameBox(Frame.card, width: 366, height: 100, child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 2, top: 2, child: St(t.evEarnTitle, size: 14)),
      Positioned(left: 112, top: 5, child: Text(t.evEarnNote, style: nunito(9.5, color: K.tanDim2))),
      Positioned(right: 0, top: 0, child: evPill(t.evToday(sim.lanternsTodayTotal), icon: lanternIcon(13))),
      Positioned(left: 0, right: 0, top: 21, height: 34, child: Row(children: [
        col(const Glyph(_battleGlyph, size: 21, color: K.goldEdge), t.evBattle, t.evBattleLine(sim.lanternsToday('battle'), sim.lanternWinsToday)),
        col(KitImage(Art.ui('kit/rewards/quest_daily'), width: 25, height: 25), t.evDailies, t.evDailiesLine(sim.lanternsToday('daily'), math.min(5, sim.dailiesDoneToday))),
        col(const Glyph(_moonGlyph, size: 21, color: K.goldEdge), t.evOffline, t.evOfflineLine(sim.lanternsToday('offline'), sim.offlineHoursToday.floor())),
      ])),
      Positioned(left: 2, right: 2, top: 60, height: 14, child: Stack(children: [
        Positioned.fill(child: _redBar(ev.lanterns / setCost)),
        Positioned.fill(child: Center(child: St.thin(toSet == 0 ? t.evSetReady(fmtInt(ev.lanterns), fmtInt(setCost))
            : t.evSetIn(fmtInt(ev.lanterns), fmtInt(setCost), days), size: 9.5))),
      ])),
    ]));
  }

  Widget _redBar(double v) => Container(
        decoration: BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(7), border: Border.all(color: K.goldRim, width: 2),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
        child: ClipRRect(borderRadius: BorderRadius.circular(5), child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(
            widthFactor: v.clamp(0.0, 1.0), heightFactor: 1,
            child: const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0xFFFFB08A), Color(0xFFE0301A), Color(0xFF8A0E06)], stops: [0, .55, 1])))))),
      );

  /// One event-shop tile (70 x 110): icon, name, limit, price pill (dark when it can't be bought).
  Widget _tile(L10n t, Sim sim, String id) {
    final it = eventShopItem(id);
    final why = sim.eventShopBlock(id);
    final left = sim.eventShopLeft(id);
    final (icon, name) = switch (id) {
      'opening_ceremony' => (KitImage(Art.ui('items/armor/robe_t5'), width: 38, height: 38) as Widget, t.evTileSet),
      'founder' => (frameArt(g, 'founder', 38), t.evTileFrame),
      'token' => (tokenIcon(38), t.evTileToken),
      'materials' => (KitImage(Art.ui(items[sim.eventMaterial]!.icon), width: 38, height: 38), t.evTileMats),
      _ => (KitImage(Art.ui('hub/cur_stone'), width: 38, height: 38), t.evTileStones),
    };
    final lim = switch (why) {
      'sold' when !it.perDay => t.evOwned,
      'short' when !it.perDay => t.evMore(fmtInt(it.lanterns - sim.ev.lanterns)),
      _ => it.perDay ? t.evPerDay(it.limit - left, it.limit) : t.evOnce,
    };
    final off = why != null;
    return Pressable(
      onTap: () => CosmActions.shopBuy(g, t, id),
      semantics: t.evTileLabel(name.replaceAll('\n', ' '), fmtInt(it.lanterns), lim),
      child: SizedBox(width: 70, height: 110, child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: FrameBox(Frame.card)),
        Positioned(left: 12, top: 12, right: 12, bottom: 12, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, right: 0, top: 0, child: Center(child: SizedBox(width: 38, height: 38, child: icon))),
          Positioned(left: -4, right: -4, top: 40, child: Column(children: [
            for (final l in name.split('\n')) SizedBox(height: 10, child: OverflowBox(maxHeight: 14, child: St.thin(l, size: 9.5, align: TextAlign.center))),
          ])),
          Positioned(left: -4, right: -4, top: 61, child: Text(lim, maxLines: 1, textAlign: TextAlign.center, style: nunito(8.5, color: K.dim, height: 1))),
          Positioned(left: -1, right: -1, top: 70, height: 16, child: Container(
            decoration: BoxDecoration(
              gradient: off
                  ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF5A4A3A), Color(0xFF2A1A10)])
                  : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.gold1, K.gold2, K.gold3], stops: [0, .55, 1]),
              borderRadius: BorderRadius.circular(9), border: Border.all(color: K.rose, width: 1.5),
              boxShadow: off ? null : const [BoxShadow(color: K.shadow, offset: Offset(0, 1.5))]),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              lanternIcon(11), const SizedBox(width: 1),
              St.thin(fmtInt(it.lanterns), size: 10, color: off ? K.tanDim2 : K.white, spacing: -.2),
            ]),
          )),
        ])),
      ])),
    );
  }

  Widget _wheelPlaque(BuildContext context, L10n t, Sim sim) {
    final ev = sim.ev;
    final next = wheelMilestones.firstWhere((m) => ev.spins < m, orElse: () => 100);
    final target = next <= 50 ? 50 : 100;
    return Pressable(
      onTap: () {
        g.audio.sfx('ui_tap');
        g.router?.push('/wheel');
      },
      semantics: t.evWheelLabel(ev.tokens, ev.spins, target),
      child: Container(
        width: 366, height: 60,
        decoration: BoxDecoration(
          gradient: const RadialGradient(center: Alignment(-.4, -1), radius: 1.6, colors: [K.lac1, K.lac2, Color(0xFF6A0C06)], stops: [0, .45, 1]),
          borderRadius: BorderRadius.circular(16), border: Border.all(color: K.rose, width: 2.5),
          boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 4))],
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(13), child: Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(13), border: Border.all(color: K.goldRim, width: 3)))),
          Positioned(left: 1.5, top: 1.5, right: 1.5, bottom: 1.5, child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),
              border: Border.all(color: K.rose, width: 1.5)))),
          const Positioned(left: 0, top: 0, child: Shine(width: 366, height: 60)),
          Positioned(left: 6 - 2.5, top: -6 - 2.5, child: Opacity(opacity: .6, child: RadialGlow(width: 72, height: 72, colors: const [Color(0xB3FFC478), Color(0x00FFC478)]))),
          Positioned(left: 18 - 2.5, top: 6 - 2.5, child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 12),
              child: KitImage(Art.ui('screens/token_wheel'), width: 48, height: 48, dropShadow: const Offset(0, 3), dropColor: K.shadow50)))),
          // ends 8 px before the token pill (right 59.5, about 50 wide), shrinking past that
          Positioned(left: 84 - 2.5, top: 10 - 2.5, width: 366 - 81.5 - 59.5 - 58, height: 22, child: FittedBox(fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft, child: St(t.whTitle, size: 19))),
          Positioned(left: 84 - 2.5, top: 34 - 2.5, child: St.thin(t.evWheelLine(ev.tokens, math.min(ev.spins, target), target,
              target == 50 ? t.evToTheAura : t.evToTheOther), size: 11, color: K.hpText)),
          Positioned(right: 62 - 2.5, top: 11 - 2.5, child: evPill('×${ev.tokens}', icon: tokenIcon(13), height: 18, fill: const Color(0x991A0804))),
          Positioned(right: 11 - 2.5, top: 11 - 2.5, child: Medallion(size: 38, child: const Glyph(CraftGlyphs.chevron, size: 16, color: K.goldEdge))),
        ])),
      ),
    );
  }
}

const _battleGlyph = GlyphDef(strokes: ['M4 20l9-9M13 11l6-8-1 7-5 2M4 20l-1-3M4 20l3 1'], width: 2.2);
const _moonGlyph = GlyphDef(strokes: ['M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5Z'], width: 2.2);

/// The festive string: a sagging rosewood cord with a gold core and the lantern hooks.
class _StringPainter extends CustomPainter {
  const _StringPainter();
  @override
  void paint(Canvas c, Size s) {
    final p = Path()
      ..moveTo(0, 2)
      ..quadraticBezierTo(195, 30, 390, 2);
    c.drawPath(p, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = K.rose);
    c.drawPath(p, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = K.gold3);
    const hooks = [(40.0, 6.0, 14.0), (108.0, 11.0, 20.0), (176.0, 15.0, 27.0), (248.0, 14.0, 22.0), (316.0, 10.0, 20.0), (366.0, 5.0, 14.0)];
    for (final (x, a, b) in hooks) {
      c.drawLine(Offset(x, a), Offset(x, b), Paint()
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = K.rose);
      c.drawLine(Offset(x, a), Offset(x, b), Paint()
        ..strokeWidth = .9
        ..strokeCap = StrokeCap.round
        ..color = K.gold3);
    }
  }

  @override
  bool shouldRepaint(_StringPainter o) => false;
}
