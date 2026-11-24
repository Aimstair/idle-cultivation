// F57 Shop · Jade Shop: a 1:1 port of design/screens/F57_JadeShop.dc.html (a 1144 px page that
// scrolls) inside the shop shell (f50_shop.dart). M1 sells what the core prices
// (`Sim.jadeShopPrice` / `jadeShopBuy`): Auto-Breakthrough, Bag +10 slots, extra dungeon entries, the
// Sword Pavilion refresh and the worker speed-up; M2 (sim/cosmetics.dart) makes Jade instead of an ad,
// the four timed boosts, Finish now and the injury cure live. Karma respec opens F24, where it is done.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../kit/svg_art.dart';
import '../vm/shop_vm.dart';
import 'f50_shop.dart';
import '../vm/cosmetics_vm.dart';
import 'cosm_sheets.dart';

class F57JadeShop extends StatelessWidget {
  final GameController g;
  final ShopChrome c;
  const F57JadeShop(this.g, this.c, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = c.t;
    final s = g.state;
    final sim = g.sim;
    final owned = s.autoBtOwned;
    // bag
    final bagPrice = sim.nextBagBuyPrice;
    final step = s.bagBuys;
    final rest = [for (var i = step + 1; i < bagBuyJade.length; i++) t.shThen('${bagBuyJade[i]}')];
    final bagLim = bagPrice == null
        ? t.shBagDone(bagBuyJade.length)
        : rest.isEmpty
            ? '${t.shBagStep(step + 1, bagBuyJade.length)} · ${t.shLastStep}'
            : '${t.shBagStep(step + 1, bagBuyJade.length)} · ${rest.join(', ')}';
    // dungeon entry: the newest unlocked dungeon (M1: D1, from FE 1)
    final dun = dungeons.lastWhere((d) => sim.dungeonUnlocked(d.id), orElse: () => dungeons.first);
    final dunOpen = sim.dungeonUnlocked(dun.id);
    final dunBought = sim.dungeonJadeEntriesToday(dun.id);
    final adLeft = dungeonAdEntriesPerDay - sim.dungeonAdEntriesToday;
    // pavilion
    final pavOpen = sim.pavilionRotatingUnlocked;
    final pavUsed = sim.pavilionRefreshesToday;
    // speed-up: the first worker with a job running
    var slot = -1;
    for (var i = 0; i < s.workers.length && i < sim.workerSlots; i++) {
      if (!s.workers[i].idle) {
        slot = i;
        break;
      }
    }
    final karmaOpen = sim.isUnlocked('rebirth');
    final reset = '${dailyResetHourUtc.toString().padLeft(2, '0')}:00 UTC';

    Widget jadeBtn(int price, VoidCallback? onTap, {double w = 88, double h = 40, double coin = 20, double size = 15, String? suffix, String? label}) =>
        BtnBox(tone: BtnTone.gold, width: w, height: h, side: 14, onTap: onTap, semantics: label ?? t.shJadePrice(price),
            child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
              KitImage(Art.ui('hub/cur_jade'), width: coin, height: coin, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
              const SizedBox(width: 4),
              St('$price', size: size),
              if (suffix != null) Padding(padding: const EdgeInsets.only(top: 3), child: St(suffix, size: 9, color: K.gold1)),
            ]));
    Widget locked(String at, {double w = 88, double h = 40}) => BtnBox(tone: BtnTone.off, width: w, height: h, side: 14,
        child: St(at, size: 12, color: K.muted));

    return SingleChildScrollView(
      child: SizedBox(width: 390, height: 1144, child: Stack(clipBehavior: Clip.none, children: [
        ...c.header(context),
        ...c.tabs(),

        // ===== hero card: Auto-Breakthrough (permanent)
        shopCard(12, 132, 366, 122, sel: true, [
          const Positioned(left: 0, top: 0, child: Shine(width: 342, height: 98, alpha: .35, radius: BorderRadius.all(Radius.circular(10)))),
          Positioned(left: 2, top: 4, width: 96, height: 92, child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 8, top: 2, child: pulseGlow(80, 80, const Color(0xB39AFFD8), period: 3)),
            Positioned(left: 0, top: -8, child: IgnorePointer(child: Looping(builder: (ctx, tm) => Transform.rotate(angle: Kf.spin(tm, 30),
                child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 96, height: 96, opacity: .75))))),
            Positioned(left: 24, top: 12, child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), boxShadow: const [BoxShadow(color: Color(0x99FF7850), blurRadius: 16)]),
              child: const Seal('突破', size: 48, fontSize: 18.5, angle: -8),
            )),
            Positioned(left: 28, top: 64, child: KitImage(Art.ui(owned && !s.autoBtOn ? 'kit/controls/toggle_off' : 'kit/controls/toggle_on'),
                width: 40, height: 20, dropShadow: const Offset(0, 2), dropColor: K.shadow50)),
            Positioned.fill(child: sparks(const [(12, 8, 0), (82, 24, .7), (70, 2, 1.3)])),
          ])),
          Positioned(left: -4, top: 6, child: ShopTag(t.shPermanent, colors: ShopTag.jade)),
          Positioned(left: 108, top: 6, child: St(t.shAutoBtTitle, size: 17)),
          // stops 10 px inside the card's right rim (240 wide ran into it); three lines above the Settings chip
          Positioned(left: 108, top: 28, width: 226, child: Text(t.shAutoBtDesc, maxLines: 3, overflow: TextOverflow.ellipsis,
              style: nunito(10, color: K.muted, height: 1.25).copyWith(letterSpacing: -.2))),
          Positioned(left: 108, top: 72, child: Pressable(
            onTap: () => g.router?.push('/settings'),
            semantics: t.shOnOffSettings,
            child: Container(
              padding: const EdgeInsets.fromLTRB(7, 2.5, 7, 2.5),
              decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5),
                  boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
              child: St(t.shOnOffSettings, size: 9.5, color: K.jade1),
            ),
          )),
          Positioned(left: 242, top: 58, child: owned
              ? BtnBox(tone: BtnTone.off, width: 104, height: 42, child: St(t.shOwnedBtn, size: 14, color: K.muted))
              : jadeBtn(autoBreakthroughJade, () => ShopActions.jadeBuy(g, t, 'auto_breakthrough'), w: 104, h: 42, coin: 22, size: 16,
                  label: t.shAutoBtLabel(autoBreakthroughJade))),
        ]),

        // ===== Permanent
        Positioned(left: 14, top: 260, width: 362, child: shopSection(t.shSecPermanent, t.shHintPermanent)),
        _item(278, const SvgArtIcon(_bagArt, size: 28), t.shBagTitle(bagPerBuy),
            RichLine(t.shBagDesc('${sim.bagCapacity}', '${sim.bagCapacity + bagPerBuy}'), maxLines: 1, colors: const {'j': K.jade1},
                style: nunito(10, color: K.muted, height: 1.15)),
            _Lim(bagLim),
            bagPrice == null ? locked(t.shMaxed) : jadeBtn(bagPrice, () => ShopActions.jadeBuy(g, t, 'bag_slots'))),
        // Karma respec lives on F24 (sim/karma.dart respecPerks: first free, then a Rebirth token or respecJade)
        _item(340, KitImage(Art.ui('hub/rebirth'), width: 34, height: 34, filter: karmaOpen ? null : grayBright(.6, .8)), t.shKarmaTitle,
            _ds(t.shKarmaDesc), _Lim(t.shKarmaLim('$respecJade'), jade: true),
            karmaOpen ? jadeBtn(respecJade, () => g.router?.push('/karma')) : locked(unlockById('rebirth').at)),

        // ===== Daily
        Positioned(left: 14, top: 404, width: 362, child: shopSection(t.shSecDaily, t.shHintDaily(reset))),
        _item(422, KitImage(Art.ui('kit/map/node_dungeon'), width: 34, height: 34), t.shEntryTitle, _ds(t.shEntryDesc),
            _Lim('${t.shToday(dunBought, dungeonJadeEntriesPerDay)} ', pips: (dunBought, dungeonJadeEntriesPerDay), after: ' · ${t.shByAd(adLeft)}'),
            !dunOpen
                ? locked(unlockById('dungeon_1').at)
                : jadeBtn(dungeonEntryJade, sim.canBuyEntry(dun.id) ? () => ShopActions.jadeBuy(g, t, 'dungeon_entry', dungeon: dun.id) : null)),
        _item(484, KitImage(Art.ui('items/swords/saber_t2_moonlit'), width: 34, height: 34), t.shPavTitle, _ds(t.shPavDesc),
            _Lim('${t.shToday(pavUsed, pavilionRefreshPerDay)} ', pips: (pavUsed, pavilionRefreshPerDay)),
            !pavOpen
                ? locked(unlockById('pavilion_rotating').at)
                : jadeBtn(pavilionRefreshJade, sim.canRefreshPavilion ? () => ShopActions.jadeBuy(g, t, 'pavilion_refresh') : null)),
        _item(546, const SvgArtIcon(_noAdArt, size: 28), t.shAdSkipTitle, _ds(t.shAdSkipDesc('$adSkipSpeedupJade')),
            _Lim(t.shSameCap), // each ad's own daily cap, shared with Jade (sim/cosmetics.dart grantAdWithJade)
            jadeBtn(adSkipJade, () => showAdSkip(context, g))),

        // ===== Boosts (M2)
        Positioned(left: 14, top: 610, width: 362, child: shopSection(t.shSecBoosts, t.shHintBoosts(t.shHours((boostSeconds / 3600).round()), t.shHours((boostMaxSeconds / 3600).round()), '$boostPerDay'))),
        _boost(12, 628, 'qi_surge', KitImage(Art.ui('hub/act_cultivate'), width: 24, height: 24), t.shQiSurge, t.shQiSurgeDesc, jadeBtn),
        _boost(201, 628, 'temper_surge', KitImage(Art.ui('hub/act_train'), width: 24, height: 24), t.shTemperSurge, t.shTemperSurgeDesc, jadeBtn),
        _boost(12, 720, 'fortune_charm', const SvgArtIcon(_charmArt, size: 24), t.shFortune, t.shFortuneDesc, jadeBtn),
        _boost(201, 720, 'artisan_focus', KitImage(Art.ui('screens/skill_forging'), width: 24, height: 24), t.shArtisan, t.shArtisanDesc, jadeBtn),

        // ===== Instant
        Positioned(left: 14, top: 814, width: 362, child: shopSection(t.shSecInstant, t.shHintInstant)),
        _inst(12, Glyph(_hourglass, size: 32, color: K.goldEdge), t.shSpeedTitle('${(speedupSeconds / 60).round()}'), t.shSpeedDesc,
            slot < 0 ? locked(t.shNoJob, w: 96, h: 36) : jadeBtn(speedupJade, () => ShopActions.jadeBuy(g, t, 'speedup', slot: slot), w: 96, h: 36, coin: 18, size: 14)),
        _inst(137, const SvgArtIcon(_stopwatchArt, size: 32), t.shFinishTitle, t.shFinishDesc('$finishNowJadePer30', '${(finishNowStepSeconds / 60).round()}'),
            slot < 0 ? locked(t.shNoJob, w: 96, h: 36) : jadeBtn(sim.finishNowCost(slot) ?? finishNowJadePer30,
                () => CosmActions.finishNow(g, t, slot), w: 96, h: 36, coin: 18, size: 14,
                suffix: (sim.finishNowCost(slot) ?? 0) <= finishNowJadePer30 ? t.shPer30m('${(finishNowStepSeconds / 60).round()}') : null)),
        _inst(262, KitImage(Art.ui('kit/status/st_injury'), width: 34, height: 34), t.shCureTitle, t.shCureDesc('${(injuryStackSeconds / 60).round()}'),
            jadeBtn(injuryCureJade, s.injuries.isEmpty ? null : () => CosmActions.cure(g, t), w: 96, h: 36, coin: 18, size: 14)),

        // ===== Other: the Name Talisman (one rename after the free first one; F56 name sheet, sim/naming.dart)
        Positioned(left: 14, top: 950, width: 362, child: shopSection(t.shSecOther, t.shHintOther)),
        _item(968, KitImage(Art.ui('screens/name_talisman'), width: 34, height: 34), t.nameTalisman, _ds(t.shNameDesc),
            _Lim(t.shNameLim('${s.nameTalismans}'), jade: s.nameTalismans > 0),
            jadeBtn(nameTalismanJade, () => ShopActions.jadeBuy(g, t, 'name_talisman'), label: t.rnBuyLabel('$nameTalismanJade'))),

        Positioned(left: 24, top: 1036, width: 342, child: c.promise()),
        Positioned(left: 95, top: 1072, child: c.restore(context)),
        Positioned(left: 0, top: 1128, child: c.footer(t.shJadeFooter)),
      ])),
    );
  }

  Widget _ds(String s) => Text(s, maxLines: 1, softWrap: false, style: nunito(10, color: K.muted, height: 1.15));

  /// `.card.item`: 366 x 56 row, icon well, name / line / limit chip, the price button.
  Widget _item(double top, Widget icon, String name, Widget ds, Widget lim, Widget btn) => shopCard(12, top, 366, 56, [
        Positioned(left: 2, right: 2, top: -4, bottom: -4, child: Row(children: [
          _Well(size: 40, radius: 11, child: icon),
          const SizedBox(width: 8),
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            St(name, size: 13),
            const SizedBox(height: 1),
            ds,
            lim,
          ])),
          const SizedBox(width: 8),
          btn,
        ])),
      ]);

  /// `.bst`: a 177 x 86 boost tile.
  /// `.bst`: a 177 x 86 boost tile; running = the selected frame and the jade "×2 · 42 m left" pill
  /// (05-Monetization: 30 Jade, 1 h, 3 a day shared with the ad, stacking to 6 h; sim/cosmetics.dart).
  Widget _boost(double left, double top, String id, Widget icon, String name, String desc,
      Widget Function(int price, VoidCallback? onTap, {double w, double h, double coin, double size, String? suffix, String? label}) btn) {
    final sim = g.sim;
    final leftS = sim.buffLeft(id);
    final on = leftS > 0;
    final used = sim.boostUsedToday(id);
    return shopCard(left, top, 177, 86, sel: on, [
      Positioned(left: 0, top: 0, child: _Well(size: 32, radius: 9, child: icon)),
      Positioned(left: 36, top: 1, child: St(name, size: 12)),
      if (on)
        Positioned(left: 36, top: 15, child: Container(
          height: 16,
          padding: const EdgeInsets.fromLTRB(5, 0, 7, 0),
          decoration: BoxDecoration(color: const Color(0x8C0E6A50), borderRadius: BorderRadius.circular(8), border: Border.all(color: K.jade2, width: 1.5)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 1.6), child: Container(width: 6, height: 6,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: K.jadeBar1, boxShadow: [BoxShadow(color: K.jadeBar1, blurRadius: 5)])))),
            const SizedBox(width: 4),
            Text(c.t.shBoostLive(desc, fmtLeft(c.t, leftS.round() * 1000)), maxLines: 1, style: baloo(9.5, color: K.jade1, height: 1)),
          ]),
        ))
      else
        Positioned(left: 36, top: 17, child: Text(desc, maxLines: 1, style: nunito(9.5, color: K.muted, height: 1.15))),
      Positioned(left: 0, top: 39, child: _Lim(c.t.shToday(used, boostPerDay), height: 15)),
      Positioned(right: -2, top: 30, child: btn(boostJade, sim.boostBlock(id) == 'capped' || sim.boostBlock(id) == 'full' ? null : () => CosmActions.boost(g, c.t, id),
          w: 66, h: 32, coin: 18, size: 14, label: '$name ${c.t.shJadePrice(boostJade)}')),
    ]);
  }

  /// `.inst`: a 116 x 110 instant tile.
  Widget _inst(double left, Widget icon, String name, String desc, Widget btn) => shopCard(left, 830, 116, 110, [
        Positioned(left: 30, top: -2, width: 32, height: 32, child: Center(child: icon)),
        Positioned(left: -6, right: -6, top: 30, child: St(name, size: 11.5, align: TextAlign.center)),
        Positioned(left: -8, right: -8, top: 45, child: Text(desc, maxLines: 1, textAlign: TextAlign.center, style: nunito(9, color: K.tanDim2, height: 1.15))),
        Positioned(left: -2, right: -2, bottom: -4, child: Center(child: btn)),
      ]);
}

/// `.ico`: the rosewood well behind a row's icon.
class _Well extends StatelessWidget {
  final double size, radius;
  final Widget child;
  const _Well({required this.size, required this.radius, required this.child});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: KGrad.medDark,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: K.rose, width: 2),
          boxShadow: const [BoxShadow(color: K.shadow, offset: Offset(0, 2))],
        ),
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius - 2),
              border: Border.all(color: const Color(0xB3E8B657), width: 1.5)))),
          child,
        ]),
      );
}

/// `.lim`: the limit chip ("0 / 2 today ○○ · +2 by ad").
class _Lim extends StatelessWidget {
  final String text;
  final bool jade;
  final (int, int)? pips;
  final String? after;
  final double height;
  const _Lim(this.text, {this.jade = false, this.pips, this.after, this.height = 14});
  @override
  Widget build(BuildContext context) {
    final color = jade ? const Color(0xFFB8FFE0) : K.tan;
    TextStyle st() => baloo(9, color: color, height: 1);
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: const Color(0xBF1A0804), borderRadius: BorderRadius.circular(8),
          border: Border.all(color: jade ? K.jade2 : K.roseRim, width: 1.5)),
      child: FitRow(children: [
        Text(text, maxLines: 1, style: st()),
        if (pips != null)
          for (var i = 0; i < pips!.$2; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: i < pips!.$1 ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.goldEdge, K.goldDeep]) : null,
                color: i < pips!.$1 ? null : K.rose3, border: Border.all(color: i < pips!.$1 ? K.gold1 : K.roseRim, width: 1.5))),
          ],
        if (after != null) Text(after!, maxLines: 1, style: st()),
      ]),
    );
  }
}

// ------------------------------------------------------------------ the board's inline icons

const _bagArt = SvgArt(viewBox: 24, [
  SvgEl('M8 8c-3 2-5 5-5 9a4 4 0 0 0 4 4h10a4 4 0 0 0 4-4c0-4-2-7-5-9', stroke: K.goldEdge, sw: 2.2),
  SvgEl('M8 8h8l-1-4H9z', stroke: K.goldEdge, sw: 2.2),
  SvgEl('M12 11v6M9 14h6', stroke: K.jadeBar1, sw: 2.2),
]);
const _hourglass = GlyphDef(strokes: ['M6 3h12M6 21h12', 'M7 3c0 5 5 6 5 9s-5 4-5 9M17 3c0 5-5 6-5 9s5 4 5 9'], fills: ['M9.5 19h5l-2.5-3z'], width: 2.2);

const _noAdArt = SvgArt(viewBox: 24, [
  SvgEl('M5 5h14a2.5 2.5 0 0 1 2.5 2.5v8a2.5 2.5 0 0 1-2.5 2.5H5a2.5 2.5 0 0 1-2.5-2.5v-8A2.5 2.5 0 0 1 5 5z', stroke: K.goldEdge, sw: 2),
  SvgEl('M10 9l5 2.5-5 2.5z', fill: K.goldEdge),
  SvgEl('M4 20L20 4', stroke: K.lac1, sw: 2.6),
]);

const _charmArt = SvgArt(viewBox: 24, [
  SvgEl('M12 2.5v4', stroke: K.lac2, sw: 2.2),
  SvgEl('M9.8 4a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0-4.4 0z', fill: K.lac1, stroke: K.rose, sw: 1),
  SvgEl('M4 14.5a8 8 0 1 0 16 0a8 8 0 1 0-16 0z', fill: K.gold2, stroke: K.rose, sw: 1.6),
  SvgEl('M6.4 14.5a5.6 5.6 0 1 0 11.2 0a5.6 5.6 0 1 0-11.2 0z', stroke: Color(0xFFC98A1E), sw: 1),
  SvgEl('M9.6 12.1h4.8v4.8h-4.8z', fill: K.rose2, stroke: K.rose, sw: .8),
]);

const _stopwatchArt = SvgArt(viewBox: 24, [
  SvgEl('M4 13a8 8 0 1 0 16 0a8 8 0 1 0-16 0z', stroke: K.goldEdge, sw: 2.2),
  SvgEl('M12 9v4l3 2M9 2h6M12 2v3', stroke: K.goldEdge, sw: 2.2),
  SvgEl('M19 4l2 2', stroke: K.jadeBar1, sw: 2.2),
]);
