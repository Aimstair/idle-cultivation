// F50 Shop · Featured: a 1:1 port of design/screens/F50_Shop.dc.html, plus the shop shell every tab
// shares (the Cloud Sea Peak backdrop, the header with currencies, the sideways tab strip, the promise
// line, Restore Purchases and the billing line). Tabs: Featured (F50), Jade (F51,
// f51_jade_packs.dart), No Ads (no board: the Remove Ads offer and the ad rewards it speeds up), Jade
// Shop (F57, f57_jade_shop.dart). Cosmetics opens F35 (/cosmetics, where cosmetics are bought) and
// Events the running event with its event shop (F58, /event); no shop-tab boards exist for them.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../../services/store.dart';
import '../vm/shop_vm.dart';
import 'f51_jade_packs.dart';
import 'f57_jade_shop.dart';
import 'play_common.dart';

enum ShopTab { featured, jade, noAds, cosmetics, jadeShop, events }

class F50Shop extends StatefulWidget {
  final GameController g;
  final ShopTab tab;
  const F50Shop(this.g, {super.key, this.tab = ShopTab.featured});
  @override
  State<F50Shop> createState() => _F50ShopState();
}

class _F50ShopState extends State<F50Shop> {
  late ShopTab tab = widget.tab;

  GameController get g => widget.g;

  void _select(ShopTab t, L10n l) {
    if (t == ShopTab.cosmetics || t == ShopTab.events) {
      g.audio.sfx('ui_tap');
      g.router?.push(t == ShopTab.cosmetics ? '/cosmetics' : '/event');
      return;
    }
    g.audio.sfx('ui_tap');
    setState(() => tab = t);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return ListenableBuilder(
      listenable: g,
      builder: (context, _) {
        final chrome = ShopChrome(g, t, tab: tab, onTab: (x) => _select(x, t), onJade: () => _select(ShopTab.jade, t));
        final body = switch (tab) {
          ShopTab.jade => F51JadePacks(g, chrome),
          ShopTab.noAds => _NoAdsTab(g, chrome),
          ShopTab.jadeShop => F57JadeShop(g, chrome),
          _ => _FeaturedTab(g, chrome),
        };
        return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: chrome.backdrop()),
          Positioned.fill(child: body),
          toastLane(g, top: 140),
        ]));
      },
    );
  }
}

/// The parts every shop tab draws: backdrop, header, tab strip, the promise line and the footer.
class ShopChrome {
  final GameController g;
  final L10n t;
  final ShopTab tab;
  final ValueChanged<ShopTab> onTab;
  final VoidCallback onJade;
  const ShopChrome(this.g, this.t, {required this.tab, required this.onTab, required this.onJade});

  /// Cloud Sea Peak, dimmed .6, the header band and the dark foot.
  /// Full bleed past the stage on taller / wider phones (kit/bleed.dart).
  Widget backdrop() => Stack(clipBehavior: Clip.none, children: [
        const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
        Positioned.fill(child: Bleed(child: KitImage(Art.bg('grounds/ground12_cloud_sea_peak'), fit: BoxFit.cover, alignment: Alignment.topCenter))),
        const Positioned.fill(child: Bleed(child: ColoredBox(color: Color(0x991E1016)))),
        const Positioned(left: 0, top: 0, width: 390, height: 150, child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE6100608), Color(0x8C100608), Color(0x00100608)], stops: [0, .55, 1]))))),
        const Positioned(left: 0, right: 0, bottom: 0, height: 150, child: EdgeBand.bottom(outer: Color(0xD91A0804), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x001A0804), Color(0xD91A0804)]))))),
      ]);

  /// Back, the 宝阁 seal, "Shop 珍宝阁", Spirit Stones and Jade (+ opens the Jade tab).
  List<Widget> header(BuildContext context) => [
        Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => g.openOverlay(null), semantics: t.mBack)),
        const Positioned(left: 60, top: 11, child: Seal('宝阁', size: 42, fontSize: 16.5)),
        // the brush name follows the title 6 px after it (at a fixed x 170 it ran over "Cửa hàng"), and the
        // pair shrinks before it reaches the currency bars
        Positioned(left: 112, top: 20, width: 146, height: 30, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              St(t.shTitle, size: 21),
              const SizedBox(width: 6),
              Text('珍宝阁', style: brush(15).copyWith(shadows: const [Shadow(offset: Offset(0, 2), color: K.rose)])),
            ]))),
        Positioned(left: 264, top: 12, child: CurrencyBar(coin: Art.ui('hub/cur_stone'), amount: g.state.stones)),
        Positioned(left: 264, top: 44, child: CurrencyBar(coin: Art.ui('hub/cur_jade'), amount: g.state.jade.toDouble(), whole: true, onPlus: onJade, plusLabel: t.buyJade)),
      ];

  /// The tab strip (scrolls sideways; the Jade Shop board shows it scrolled 190 px).
  List<Widget> tabs() => [
        Positioned(left: 8, top: 78, width: 382, height: 42, child: _TabStrip(this)),
        if (tab == ShopTab.jadeShop)
          const Positioned(left: 0, top: 78, width: 30, height: 42, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xD91E1016), Color(0x001E1016)]))))),
        const Positioned(left: 356, top: 78, width: 34, height: 42, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Color(0x001E1016), Color(0xD91E1016)]))))),
      ];

  /// "Jade buys cosmetics and convenience only..." with the info medallion.
  Widget promise({double icon = 26, double size = 11}) => Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        KitImage(Art.ui('kit/controls/btn_info'), width: icon, height: icon),
        const SizedBox(width: 8),
        Expanded(child: Text(t.shPromise, style: nunito(size, color: K.muted, height: 1.25))),
      ]);

  Widget restore(BuildContext context, {double height = 48}) => BtnBox(
        tone: BtnTone.dark,
        width: 200,
        height: height,
        onTap: () => ShopActions.restore(g, t),
        semantics: t.shRestore,
        child: St(t.shRestore, size: 14, color: K.muted),
      );

  Widget footer(String text) => SizedBox(width: 390, child: Text(text, textAlign: TextAlign.center, style: nunito(10, color: K.dim, height: 1)));

  String get billed => t.shBilled(Store.current.currency, Store.current.billedThrough);
}

class _TabStrip extends StatefulWidget {
  final ShopChrome c;
  const _TabStrip(this.c);
  @override
  State<_TabStrip> createState() => _TabStripState();
}

class _TabStripState extends State<_TabStrip> {
  // the Jade Shop board shows the strip scrolled to just past the first two tabs (190 px with the board's
  // 84 px tabs; tabs grow with longer labels)
  late final _sc = ScrollController(initialScrollOffset: widget.c.tab == ShopTab.jadeShop ? _jadeShopOffset : 0);

  double get _jadeShopOffset {
    final t = widget.c.t;
    return KitTabs.grownWidth(t.shTabFeatured) + KitTabs.grownWidth(t.shTabJade) + 8 + 14;
  }
  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.c.t;
    final labels = [t.shTabFeatured, t.shTabJade, t.shTabNoAds, t.shTabCosmetics, t.shTabJadeShop, t.shTabEvents];
    return SingleChildScrollView(
      controller: _sc,
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.only(right: 48),
        child: KitTabs(
          tabs: [for (final l in labels) KitTab(l)],
          grow: true,
          selected: widget.c.tab.index,
          onSelect: (i) => widget.c.onTab(ShopTab.values[i]),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ small parts shared by the tabs

/// `.tag`: the corner flag on offer cards. [mirror] hangs it off the right edge (F51 best-value card).
class ShopTag extends StatelessWidget {
  final String text;
  final List<Color> colors;
  final Color textColor;
  final bool mirror;
  const ShopTag(this.text, {super.key, required this.colors, this.textColor = K.white, this.mirror = false});
  static const red = [K.lac1, K.lac2, Color(0xFF8A0E06)];
  static const jade = [K.jadeBar1, K.jadeBar2, K.jade3];
  static const gold = [K.gold1, K.gold2, K.gold3];
  @override
  Widget build(BuildContext context) => Container(
        padding: mirror ? const EdgeInsets.fromLTRB(8, 2.5, 10, 2.5) : const EdgeInsets.fromLTRB(10, 2.5, 8, 2.5),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors,
              stops: colors == gold ? const [0, .55, 1] : const [0, .6, 1]),
          borderRadius: mirror ? const BorderRadius.horizontal(left: Radius.circular(9)) : const BorderRadius.horizontal(right: Radius.circular(9)),
          border: mirror
              ? const Border(top: BorderSide(color: K.rose, width: 2), left: BorderSide(color: K.rose, width: 2), bottom: BorderSide(color: K.rose, width: 2))
              : const Border(top: BorderSide(color: K.rose, width: 2), right: BorderSide(color: K.rose, width: 2), bottom: BorderSide(color: K.rose, width: 2)),
        ),
        child: St(text, size: 10, spacing: .6, color: textColor),
      );
}

/// "Best Value!" (orange, tilted [deg]).
Widget bestValueTag(String text, double deg, {double size = 10.5}) => Transform.rotate(
    angle: deg * math.pi / 180,
    child: RibbonTag(text, colors: const [K.gold2, Color(0xFFF07A1A)], size: size, padding: EdgeInsets.fromLTRB(size > 10.5 ? 9 : 7, 3, size > 10.5 ? 9 : 7, 2)));

/// Gold price button ("$4.99").
Widget priceButton(String price, VoidCallback? onTap, {required double width, required double height, double size = 16, double side = 16,
        String? suffix, required String semantics}) =>
    BtnBox(
      tone: BtnTone.gold,
      width: width,
      height: height,
      side: side,
      onTap: onTap,
      semantics: semantics,
      child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        St(price, size: size),
        if (suffix != null) St(suffix, size: 10.5, color: K.gold1),
      ]),
    );

/// An owned / unavailable plaque in place of a price.
Widget offButton(String label, {required double width, required double height, double size = 13, double side = 16}) =>
    BtnBox(tone: BtnTone.off, width: width, height: height, side: side, child: St(label, size: size, color: K.muted));

/// A `.card` at a board position with a Stack of children in its padding box.
Widget shopCard(double left, double top, double w, double h, List<Widget> children, {bool sel = false}) => Positioned(
    left: left, top: top, child: FrameBox(sel ? Frame.cardSel : Frame.card, width: w, height: h,
        child: Stack(clipBehavior: Clip.none, children: children)));

/// Twinkling sparks (`.spark.tw`) at [pts] (x, y, delay).
Widget sparks(List<(double, double, double)> pts) => IgnorePointer(child: Looping(builder: (c, tm) => Stack(clipBehavior: Clip.none, children: [
      for (final (i, p) in pts.indexed)
        Positioned(key: ValueKey(i), left: p.$1, top: p.$2, child: Builder(builder: (_) {
          final k = Kf.twinkle(tm, 1.9, p.$3);
          return Opacity(opacity: k.opacity, child: Transform.scale(scale: k.scale, child: Container(width: 5, height: 5,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: K.gold1, boxShadow: [BoxShadow(color: Color(0xE6FFE08A), blurRadius: 6, spreadRadius: 2)]))));
        })),
    ])));

/// A pulsing radial glow (`.glowgold` / `.glowjade` with `.pulse`).
Widget pulseGlow(double w, double h, Color c, {double period = 2.2, bool pulse = true}) => IgnorePointer(child: Looping(builder: (ctx, tm) =>
    Opacity(opacity: pulse ? Kf.pulse(tm, period) : 1, child: RadialGlow(width: w, height: h, colors: [c, c.withAlpha(0)]))));

/// The `.shine` sweep (a skewed white band crossing every 4.2 s).
class Shine extends StatelessWidget {
  final double width, height, alpha;
  final BorderRadius radius;
  const Shine({super.key, required this.width, required this.height, this.alpha = .45, this.radius = BorderRadius.zero});
  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return const SizedBox();
    return IgnorePointer(child: ClipRRect(borderRadius: radius, child: SizedBox(width: width, height: height, child: Looping(builder: (c, tm) {
      final k = (tm % 4.2) / 4.2;
      final x = k < .55 ? -120 + 540 * (1 - math.cos(math.pi * k / .55)) / 2 : 420.0;
      return Stack(clipBehavior: Clip.hardEdge, children: [
        Positioned(left: x, top: 0, bottom: 0, width: 60, child: Transform(transform: Matrix4.skewX(-.314), child: DecoratedBox(decoration: BoxDecoration(
            gradient: LinearGradient(colors: [const Color(0x00FFFFFF), Color.fromRGBO(255, 255, 255, alpha), const Color(0x00FFFFFF)]))))),
      ]);
    }))));
  }
}

// ------------------------------------------------------------------ F50 Featured

class _FeaturedTab extends StatelessWidget {
  final GameController g;
  final ShopChrome c;
  const _FeaturedTab(this.g, this.c);

  @override
  Widget build(BuildContext context) {
    final t = c.t;
    final s = g.state;
    final sim = g.sim;
    final chestWhy = sim.adBlockReason('daily_chest');
    String p(String id) => ShopActions.price(id);
    void buy(String id) => ShopActions.buy(g, t, id);
    return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
      ...c.header(context),
      ...c.tabs(),
      Positioned(left: 12, top: 132, child: _MonthlyTicket(g, t)),

      // Starter Pack
      shopCard(12, 282, 177, 212, [
        Positioned(left: 42, top: 0, child: pulseGlow(94, 94, const Color(0xBFFFE08A), pulse: false)),
        Positioned(left: 42.5, top: 10, child: Looping(builder: (ctx, tm) => Transform.rotate(angle: Kf.wobble(tm), alignment: const Alignment(0, .8),
            child: KitImage(Art.ui('hub/starter'), width: 68, height: 68, dropShadow: const Offset(0, 3), dropColor: K.shadow50)))),
        Positioned(left: -4, top: 12, child: ShopTag(t.shOneTime, colors: ShopTag.red)),
        Positioned(right: -2, top: -10, child: bestValueTag(t.tagBestValue, 8)),
        ..._offerText(t.shStarterName, t.shStarterDesc('${starterPills.values.fold(0, (a, b) => a + b)}', '${products['starter_pack']!.jade}')),
        Positioned(left: 12, right: 12, bottom: 10, child: s.starterBought
            ? offButton(t.shOwnedBtn, width: 129, height: 44)
            : priceButton(p('starter_pack'), () => buy('starter_pack'), width: 129, height: 44, semantics: '${t.shStarterName} ${p('starter_pack')}')),
      ]),
      // Immortal Cave
      shopCard(201, 282, 177, 212, [
        Positioned(left: 42.5, top: 10, child: KitImage(Art.ui('screens/offer_immortal_cave'), width: 68, height: 68, dropShadow: const Offset(0, 3), dropColor: K.shadow50)),
        Positioned(left: -4, top: 12, child: ShopTag(t.shPermanent, colors: ShopTag.jade)),
        ..._offerText(t.shCaveName, t.shCaveDesc(t.shHours((offlineCapSeconds / 3600).round()), t.shHours((caveOfflineCapSeconds / 3600).round()))),
        Positioned(left: 12, right: 12, bottom: 10, child: s.immortalCave
            ? offButton(t.shOwnedBtn, width: 129, height: 44)
            : priceButton(p('immortal_cave'), () => buy('immortal_cave'), width: 129, height: 44, semantics: '${t.shCaveName} ${p('immortal_cave')}')),
      ]),
      // Remove Ads
      shopCard(12, 506, 177, 212, [
        Positioned(left: 42.5, top: 10, child: KitImage(Art.ui('screens/offer_remove_ads'), width: 68, height: 68, dropShadow: const Offset(0, 3), dropColor: K.shadow50)),
        ..._offerText(t.shNoAdsName, t.shNoAdsDesc),
        Positioned(left: 12, right: 12, bottom: 10, child: s.removeAds
            ? offButton(t.shOwnedBtn, width: 129, height: 44)
            : priceButton(p('remove_ads'), () => buy('remove_ads'), width: 129, height: 44, semantics: '${t.shNoAdsName} ${p('remove_ads')}')),
      ]),
      // Daily Chest (rewarded ad)
      shopCard(201, 506, 177, 212, [
        if (chestWhy == null) Positioned(left: 42, top: 0, child: pulseGlow(94, 94, const Color(0xBFFFE08A))),
        Positioned(left: 42.5, top: 10, child: Looping(builder: (ctx, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm)),
            child: KitImage(Art.ui('kit/rewards/chest_wood'), width: 68, height: 68, dropShadow: const Offset(0, 3), dropColor: K.shadow50)))),
        if (chestWhy == null) Positioned.fill(child: sparks(const [(52, 14, 0), (124, 30, .7), (112, 8, 1.3)])),
        if (chestWhy == null) Positioned(left: -4, top: 12, child: ShopTag(t.shFreeToday, colors: ShopTag.gold)),
        ..._offerText(t.shChestName, t.shChestDesc),
        Positioned(left: 12, right: 12, bottom: 10, child: chestWhy == null
            ? BtnBox(
                tone: BtnTone.primary,
                width: 129,
                height: 44,
                onTap: () => ShopActions.watchAd(g, t, 'daily_chest'),
                semantics: t.shChestLabel,
                child: Row(mainAxisSize: MainAxisSize.min, children: [const _AdIcon(), const SizedBox(width: 6), St(t.shFreeAd, size: 15)]),
              )
            : offButton(chestWhy == 'capped' ? t.shChestTomorrow : t.shChestSoon, width: 129, height: 44)),
      ]),

      Positioned(left: 24, top: 728, width: 342, child: c.promise()),
      Positioned(left: 95, top: 766, child: c.restore(context)),
      Positioned(left: 0, top: 820, child: c.footer(c.billed)),
    ]));
  }

  List<Widget> _offerText(String name, String desc) => [
        Positioned(left: 0, right: 0, top: 84, child: St(name, size: 14.5, align: TextAlign.center)),
        Positioned(left: 8, right: 8, top: 103, child: RichLine(desc, align: TextAlign.center, colors: const {'j': K.jade1},
            style: nunito(11, color: K.muted, height: 1.3))),
      ];
}

/// The board's ad glyph on the jade button: a white screen with a jade play mark.
class _AdIcon extends StatelessWidget {
  const _AdIcon();
  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size.square(16), painter: _AdIconPainter());
}

class _AdIconPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 24);
    final r = RRect.fromRectAndRadius(const Rect.fromLTWH(3, 5, 18, 13), const Radius.circular(2.5));
    c.drawRRect(r, Paint()..color = K.white);
    c.drawRRect(r, Paint()
      ..color = K.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8);
    c.drawPath(Path()
      ..moveTo(10, 9)
      ..lineTo(15, 11.5)
      ..lineTo(10, 14)
      ..close(), Paint()..color = K.jade3);
  }

  @override
  bool shouldRepaint(_AdIconPainter o) => false;
}

/// The Monthly Jade Card ticket (366 x 132): red stub, gold edge with the punched notch, rosewood body.
class _MonthlyTicket extends StatelessWidget {
  final GameController g;
  final L10n t;
  const _MonthlyTicket(this.g, this.t);
  @override
  Widget build(BuildContext context) {
    final sim = g.sim;
    final active = sim.monthlyActive;
    final price = ShopActions.price('monthly_card');
    final total = monthlyCardJade * 30;
    return SizedBox(width: 366, height: 132, child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: -30, top: -30, child: pulseGlow(170, 190, const Color(0xBFFFE08A), period: 3.2)),
      const Positioned.fill(child: CustomPaint(painter: _TicketPainter())),
      const Positioned(left: 108, top: 8, child: Shine(width: 252, height: 116, radius: BorderRadius.all(Radius.circular(9)))),
      // stub
      Positioned(left: 25, top: 14, child: Looping(builder: (ctx, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm)),
          child: KitImage(Art.ui('hub/cur_jade'), width: 54, height: 54, dropShadow: const Offset(0, 3), dropColor: K.shadow50)))),
      Positioned(left: 0, width: 104, top: 74, child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic, children: [St('$monthlyCardJade', size: 17, color: K.goldEdge), St(t.shPerDay, size: 11)])),
      Positioned(left: 0, width: 104, top: 98, child: St.thin(t.shForDays, size: 10.5, color: K.hpText, align: TextAlign.center)),
      const Positioned(left: -8, top: -10, child: Seal('月卡', size: 34, fontSize: 13.5, angle: -12)),
      // body
      Positioned(right: -4, top: -9, child: Transform.rotate(angle: 3 * math.pi / 180, child: Container(
        padding: const EdgeInsets.fromLTRB(9, 2.5, 9, 2.5),
        decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: ShopTag.red, stops: [0, .6, 1]), borderRadius: BorderRadius.circular(9), border: Border.all(color: K.rose, width: 2)),
        child: St(t.shMostPopular, size: 10, spacing: .6),
      ))),
      Positioned(left: 118, top: 16, child: St(t.shMonthlyTitle, size: 19)),
      // two lines as on the board, each shrunk to the 236 px column if needed: a wrapped third line ran under
      // the price button (left 232, top 76)
      Positioned(left: 118, top: 40, width: 236, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final line in t.shMonthlyDesc('$monthlyCardJade', fmtInt(total), '${(monthlyCardQi * 100).round()}').split('\n'))
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: RichLine(line, maxLines: 1, style: nunito(11.5, color: K.muted, height: 1.25))),
      ])),
      // B · plaque tag; the total shows the Jade icon + number (icons over words)
      Positioned(left: 118, top: 84, child: PlaqueBox(
        height: 20,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: active
            ? St(t.shDaysLeft(sim.monthlyDaysLeft), size: 10.5, color: K.jade1)
            : Semantics(label: t.shJadeTotal(fmtInt(total)), excludeSemantics: true, child: Row(mainAxisSize: MainAxisSize.min, children: [
                KitImage(Art.ui('hub/cur_jade'), width: 13, height: 13), const SizedBox(width: 3), St(fmtInt(total), size: 10.5, color: K.jade1)])),
      )),
      Positioned(left: 232, top: 76, child: active
          ? offButton(t.shActive, width: 122, height: 44)
          : priceButton(price, () => ShopActions.buy(g, t, 'monthly_card'), width: 122, height: 44, size: 15, suffix: t.shPerMonth,
              semantics: '${t.shMonthlyTitle} $price ${t.shPerMonth}')),
    ]));
  }
}

String fmtInt(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

class _TicketPainter extends CustomPainter {
  const _TicketPainter();
  static const _d = 'M14 2H95a9 9 0 0 0 18 0H352a12 12 0 0 1 12 12V118a12 12 0 0 1-12 12H113a9 9 0 0 0-18 0H14a12 12 0 0 1-12-12V14A12 12 0 0 1 14 2Z';
  static const _cloud = 'M3 15c0-4 4-5.5 6.5-3.5C10 8 14 8 14.5 11.5 17.5 9.5 22 11 22 15Z M20 7c0-3 3-4 5-2.5 .5-2.5 3.5-2.5 4 0 2-1.5 5-.5 5 2.5Z';

  LinearGradient _v(List<Color> c, List<double> s) => LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: c, stops: s);

  void _clouds(Canvas c, Rect r) {
    final cp = svgPath(_cloud);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x29FFE7A0);
    for (var y = 0.0; y < r.bottom; y += 22) {
      for (var x = 0.0; x < r.right; x += 34) {
        if (x + 34 < r.left || y + 22 < r.top) continue;
        c.drawPath(cp.shift(Offset(x, y)), p);
      }
    }
  }

  @override
  void paint(Canvas c, Size s) {
    final o = svgPath(_d);
    c.drawPath(o.shift(const Offset(0, 4)), Paint()..color = K.shadow50);
    const all = Rect.fromLTWH(0, 0, 366, 132);
    c.drawPath(o, Paint()..shader = _v(const [K.gold1, K.gold2, K.gold3], const [0, .45, 1]).createShader(all));
    c.save();
    c.clipPath(o);
    const stub = Rect.fromLTWH(0, 0, 104, 132);
    c.drawRect(stub, Paint()..shader = _v(const [K.lac1, K.lac2, Color(0xFF6A0C06)], const [0, .55, 1]).createShader(stub));
    c.save();
    c.clipRect(stub);
    _clouds(c, stub);
    c.restore();
    final body = RRect.fromRectAndRadius(const Rect.fromLTWH(104, 6, 258, 120), const Radius.circular(9));
    c.drawRRect(body, Paint()
      ..shader = _v(const [Color(0xFF6A3A1E), K.rose2, K.rose3], const [0, .5, 1]).createShader(body.outerRect)
      ..color = const Color(0xEB000000));
    c.save();
    c.clipRRect(body);
    _clouds(c, body.outerRect);
    c.restore();
    c.drawRect(const Rect.fromLTWH(2, 2, 364, 18), Paint()..color = const Color(0x1FFFFFFF));
    c.restore();
    final dash = Paint()
      ..color = const Color(0xCCFFE7A0)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var y = 12.0; y < 120; y += 8) {
      c.drawLine(Offset(104, y), Offset(104, (y + 3).clamp(0, 120)), dash);
    }
    c.drawPath(o, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = K.rose);
    final hl = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x8CFFF6C8);
    c.drawLine(const Offset(16, 5), const Offset(93, 5), hl);
    c.drawLine(const Offset(115, 5), const Offset(350, 5), hl);
  }

  @override
  bool shouldRepaint(_TicketPainter o) => false;
}

// ------------------------------------------------------------------ No Ads (no board)

/// The No Ads tab: the Remove Ads offer and what it speeds up (the six rewarded placements and their
/// daily caps, 05-Monetization). No board yet; drawn with the F51 card parts.
class _NoAdsTab extends StatelessWidget {
  final GameController g;
  final ShopChrome c;
  const _NoAdsTab(this.g, this.c);
  @override
  Widget build(BuildContext context) {
    final t = c.t;
    final owned = g.state.removeAds;
    final rows = adPlacements.values.toList();
    return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
      ...c.header(context),
      ...c.tabs(),
      shopCard(12, 130, 366, 76, removeAdsCard(g, t)),
      Positioned(left: 14, top: 222, width: 362, child: shopSection(t.shAdRewards, t.shAdRewardsHint)),
      shopCard(12, 244, 366, 54.0 + rows.length * 28, [
        for (final (i, p) in rows.indexed)
          Positioned(left: 4, right: 4, top: 4.0 + i * 28, height: 24, child: Row(children: [
            Expanded(child: Text(p.reward, maxLines: 1, style: nunito(12, color: K.cream, weight: FontWeight.w800))),
            St.thin(p.dailyCap == null ? t.shPerAttempt : t.shPerDay2(p.dailyCap!), size: 11, color: K.goldEdge),
          ])),
        Positioned(left: 4, right: 4, top: 8.0 + rows.length * 28, child: Text(owned ? t.shAdsOwnedNote : t.shAdsNote,
            style: nunito(10.5, color: K.tanDim2, height: 1.25))),
      ]),
      Positioned(left: 24, top: 728, width: 342, child: c.promise()),
      Positioned(left: 95, top: 766, child: c.restore(context)),
      Positioned(left: 0, top: 820, child: c.footer(c.billed)),
    ]));
  }
}

/// F51's Remove Ads strip (the content of a 366 x 76 card).
List<Widget> removeAdsCard(GameController g, L10n t) {
  final price = ShopActions.price('remove_ads');
  return [
    Positioned(left: 2, top: 0, child: KitImage(Art.ui('screens/offer_remove_ads'), width: 60, height: 60, dropShadow: const Offset(0, 3), dropColor: K.shadow50)),
    Positioned(left: 72, top: 6, child: St(t.shNoAdsName, size: 15)),
    Positioned(left: 72, top: 27, width: 170, child: Text(t.shNoAdsLine, style: nunito(11, color: K.muted, height: 1.25))),
    Positioned(right: 0, top: 8, child: g.state.removeAds
        ? offButton(t.shOwnedBtn, width: 104, height: 44)
        : priceButton(price, () => ShopActions.buy(g, t, 'remove_ads'), width: 104, height: 44, semantics: '${t.shNoAdsName} $price')),
  ];
}

/// `.sec` of F57: small caps label, a hint, then a gold line fading right.
Widget shopSection(String label, String hint) => SizedBox(height: 16, child: Row(children: [
      Text(label.toUpperCase(), maxLines: 1, style: lbl().copyWith(shadows: KOutline.drop15)),
      const SizedBox(width: 8),
      Expanded(child: LayoutBuilder(builder: (context, box) {
        final style = nunito(9.5, color: K.tanDim2, weight: FontWeight.w700, height: 1);
        final w = (TextPainter(text: TextSpan(text: hint, style: style), textDirection: TextDirection.ltr, maxLines: 1)..layout()).width;
        // a hint too long for one line takes two (and the gold line gives way) rather than shrink to 6 px (es)
        if (w > box.maxWidth - 24) {
          return FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: SizedBox(width: box.maxWidth, child: Text(hint, maxLines: 2, style: style.copyWith(height: 1.05))));
        }
        return Row(children: [
          Text(hint, maxLines: 1, style: style),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 2, decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [K.goldRim, Color(0x00E8B657)]), boxShadow: [BoxShadow(color: Color(0x992A1008), offset: Offset(0, 1))]))),
        ]);
      })),
    ]));
