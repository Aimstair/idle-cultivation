// F35 Cosmetics: a port of design/screens/F35_Cosmetics.dc.html (route /cosmetics, from the Character
// sub-nav, the Menu and the Shop's Cosmetics tab). Tabs Robes · Auras · Pet skins (locked until Pets,
// NS 1). Robes: "Your look" window (hero, Male / Female, what is worn), the 8 robe dyes, the aura row;
// scrolling on, the robe sets, sword trails and frames (no board: drawn with the same cards). Auras:
// every aura. Cosmetic only (sim/cosmetics.dart): nothing here changes a stat.
//
// Art: the hero wears the realm robe of the current realm (vm/hero_look.dart); a dye recolours that robe
// in code (kit/hero_image.dart), on the "Your look" hero and on each dye card (the hero's chest in that
// dye, where the board tints a robe icon). Robe sets, Starfall, Lotus Bloom and Thunder Crown have no
// art yet (the cards use the board's colours).

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/cosmetics_vm.dart';
import '../vm/gear_vm.dart';
import '../vm/hero_look.dart';
import 'character_common.dart';
import 'cosm_common.dart';

class F35Cosmetics extends StatefulWidget {
  final GameController g;
  final int tab;
  const F35Cosmetics(this.g, {super.key, this.tab = 0});
  @override
  State<F35Cosmetics> createState() => _F35CosmeticsState();
}

class _F35CosmeticsState extends State<F35Cosmetics> {
  late int _tab = widget.tab; // 0 Robes, 1 Auras, 2 Pet skins (locked)
  GameController get g => widget.g;
  Sim get sim => g.sim;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return CharacterPage(g: g, tab: CharTab.cosmetics, title: t.cosTitle, seal: '衣冠', body: (c, vm) => _body(c, vm, t));
  }

  bool get _petsOpen => ladderPos(g.state.realm, g.state.level) >= ladderPos(unlockById('pets').realm, unlockById('pets').level);

  List<Widget> _body(BuildContext context, GearVm vm, L10n t) {
    final s = g.state;
    return [
      Positioned(left: 240, top: 8, child: CurrencyBar(coin: Art.ui('hub/cur_stone'), amount: s.stones)),
      Positioned(left: 240, top: 40, child: CurrencyBar(coin: Art.ui('hub/cur_jade'), amount: s.jade.toDouble(), whole: true,
          onPlus: () => g.router?.push('/shop/jade'), plusLabel: t.buyJade)),
      // tabs (text only, 118 wide, gap 3)
      Positioned(left: 14, top: 72, child: Row(children: [
        for (final (i, l) in [t.cosTabRobes, t.cosTabAuras, t.cosTabPets].indexed) ...[
          if (i > 0) const SizedBox(width: 3),
          Pressable(
            sink: 0,
            semantics: i == 2 && !_petsOpen ? t.lockedUntil(t.cosTabPets, '${realms[unlockById('pets').realm].name} 1') : l,
            onTap: () {
              if (i == 2) {
                g.audio.sfx('ui_error');
                toast(g, t.cosPetsLocked);
                return;
              }
              g.audio.sfx('ui_tap');
              setState(() => _tab = i);
            },
            child: FrameBox(i == _tab ? Frame.tabOn : Frame.tab, width: 118, height: 40, padding: const EdgeInsets.only(bottom: 9),
                child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: St.thin(l, size: 13, color: i == 2 ? K.dim : K.white)))),
          ),
        ],
      ])),
      if (_tab == 0) ..._robes(t) else ..._aurasTab(t),
    ];
  }

  // ================================================================ Robes tab
  List<Widget> _robes(L10n t) {
    final dyes = cosmeticsOf(CosmeticType.dye);
    return [
      Positioned(left: 10, top: 108, child: _lookWindow(t)),
      // the list scrolls under the window down to the sub-nav
      Positioned(left: 0, top: 372, width: 390, height: 372, child: ClipRect(child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: SizedBox(width: 390, height: 372 + 520, child: Stack(clipBehavior: Clip.none, children: [
          _head(8, t.cosDyes, t.cosDyesOwned(sim.ownedCount(CosmeticType.dye), dyes.length), chip: true),
          Positioned(left: 12, right: 12, top: 30, child: Wrap(spacing: (366 - 4 * 84) / 3, runSpacing: 8, children: [
            for (final d in dyes) _dyeCard(t, d),
          ])),
          _head(250, t.cosAuras, t.cosAurasNote, seeAll: () => setState(() => _tab = 1)),
          Positioned(left: 12, right: 12, top: 272, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (final id in ['realm', 'awakened', 'lantern_glow', 'starfall']) _auraItem(t, cosmeticById(id)!),
          ])),
          _head(380, t.cosSets, t.cosSetsNote),
          Positioned(left: 12, right: 12, top: 402, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (final d in cosmeticsOf(CosmeticType.robeSet)) _card(t, d, _setIcon(d), name: _shortSet(d)),
          ])),
          _head(520, t.cosTrails, t.cosTrailsNote),
          Positioned(left: 12, right: 12, top: 542, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (final d in cosmeticsOf(CosmeticType.trail)) _card(t, d, _trailIcon(d)),
          ])),
          _head(660, t.cosFrames, t.cosFramesNote),
          Positioned(left: 12, right: 12, top: 682, child: Wrap(spacing: (366 - 4 * 84) / 3, runSpacing: 8, children: [
            for (final d in cosmeticsOf(CosmeticType.frame)) _card(t, d, frameArt(g, d.id, 44)),
          ])),
        ])),
      ))),
    ];
  }

  Widget _head(double top, String title, String note, {bool chip = false, VoidCallback? seeAll}) => Positioned(
      left: 14, right: 14, top: top, child: Row(children: [
        // the title keeps its own width (up to 150, then shrinks); as a flex-3 child it held 3/4 of the row
        // even when short, and the note beside it was cut to "Your realm a..."
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 150), child: FittedBox(fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft, child: St(title, size: 14, color: K.goldEdge))),
        const SizedBox(width: 8),
        if (chip)
          Shrink(Container(padding: const EdgeInsets.fromLTRB(8, 2, 8, 2), decoration: BoxDecoration(color: const Color(0xBF1A0804), borderRadius: BorderRadius.circular(8)),
              child: Text(note, maxLines: 1, style: nunito(10.5, color: K.muted))), flex: 4)
        else
          Expanded(child: Text(note, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(10.5, color: K.tanDim2))),
        if (seeAll != null) Pressable(onTap: () {
          g.audio.sfx('ui_tap');
          seeAll();
        }, semantics: L10n.of(context).cosSeeAll, child: KitMini(L10n.of(context).cosSeeAll, tone: MiniTone.gold)),
      ]));

  /// "Your look": the hero on the backdrop's halo, the body preset, what is worn.
  Widget _lookWindow(L10n t) {
    final hero = heroLook(sim, 'portrait').path; // realm robe + worn dye (vm/hero_look.dart)
    final aura = cosmeticById(sim.wornAura)!;
    final set = sim.wornRobeSet;
    final dye = cosmeticById(sim.wornDye)!;
    final glow = heroAuraColor(sim) ?? const Color(0x80FFECBE);
    return FrameBox(Frame.win, width: 370, height: 262, child: Stack(clipBehavior: Clip.none, children: [
      // aura, halos, ground shadow, motes
      Positioned.fill(child: IgnorePointer(child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Stack(clipBehavior: Clip.hardEdge, children: [
        Positioned(left: 43, top: 0, child: Looping(builder: (c, tm) {
          final k = Kf.breathe(tm);
          return Opacity(opacity: k.opacity, child: Transform.scale(scale: k.scale, child: RadialGlow(width: 240, height: 240,
              colors: [_aColor(aura, .5), _aColor(aura, 0)])));
        })),
        Positioned(left: 81, top: 26, child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 18),
            child: const DashedCircle(size: 164, width: 2, color: Color(0xBFFFE7A0))))),
        Positioned(left: 97, top: 42, child: Looping(builder: (c, tm) => Transform.rotate(angle: -Kf.spin(tm, 26),
            child: const DashedCircle(size: 132, width: 1.5, color: Color(0xCCFFF6D6), dotted: true)))),
        const Positioned(left: 78, top: 202, child: RadialGlow(width: 170, height: 22, colors: [Color(0x9914081E), Color(0x0014081E)])),
        const Positioned.fill(child: MoteLayer([Mote(128, 200, 0), Mote.cyan(204, 206, 1.2), Mote(164, 192, 2.4)])),
      ])))),
      // the hero (the stand, untrimmed 150 x 225 as on the board)
      Positioned(left: 88, top: -6, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm, 4)),
          child: _glowHero(hero, glow))))),
      // body preset
      Positioned(left: -6, top: 4, child: Column(children: [
        _bodyBtn(t, false),
        const SizedBox(height: 12),
        _bodyBtn(t, true),
      ])),
      // what is worn
      Positioned(right: 6, top: 8, width: 90, child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Container(height: 22, padding: const EdgeInsets.fromLTRB(6, 0.5, 6, 0.5), alignment: Alignment.center,
            decoration: BoxDecoration(color: const Color(0xBF1A0804), borderRadius: BorderRadius.circular(7), border: Border.all(color: K.goldEdge, width: 1.5)),
            child: Text(t.cosWearing.toUpperCase(), style: lbl(color: K.goldEdge).copyWith(fontSize: 9))),
        const SizedBox(height: 6),
        Row(mainAxisSize: MainAxisSize.min, children: [
          set == null ? swatchDot(dye.colors, ring: true) : const SizedBox(width: 16, height: 16, child: Center(child: SizedBox())),
          const SizedBox(width: 5),
          Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
              child: St.thin(set == null ? dye.name : _shortSet(cosmeticById(set)!), size: 11))),
        ]),
        const SizedBox(height: 6),
        Row(mainAxisSize: MainAxisSize.min, children: [
          swatchDot(aura.colors),
          const SizedBox(width: 5),
          Shrink(St.thin(_auraShort(t, aura), size: 11), alignment: Alignment.centerRight),
        ]),
        const SizedBox(height: 6),
        Text(t.cosRealmNote, textAlign: TextAlign.right, style: nunito(9.5, color: K.tanDim2, height: 1.2)),
      ])),
      Positioned(left: 0, right: 0, bottom: -8 - 22 + 22, child: Center(child: Text(t.cosPlace,
          style: brush(12, color: K.goldEdge).copyWith(letterSpacing: 2, shadows: const [Shadow(offset: Offset(0, 1.5), color: K.rose)])))),
    ]));
  }

  Widget _glowHero(String path, Color glow) => Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6, tileMode: TileMode.decal), child: Image.asset(plainPath(path), width: 150, height: 225, fit: BoxFit.fill,
            color: glow, colorBlendMode: BlendMode.srcIn, errorBuilder: (c, e, s) => const SizedBox()))),
        KitImage(path, width: 150, height: 225, semanticLabel: L10n.of(context).cosHeroLabel(g.state.name, cosmeticById(sim.wornDye)!.name)),
      ]);

  Color _aColor(CosmeticDef a, double alpha) {
    final c = a.id == defaultAura ? 0xFFFFE7A0 : a.colors[1];
    return Color(c).withValues(alpha: alpha);
  }

  String _auraShort(L10n t, CosmeticDef a) => a.id == defaultAura ? t.cosAuraOf(realmShort(g.state.realm)) : a.name;

  Widget _bodyBtn(L10n t, bool female) {
    final on = g.state.female == female;
    return Pressable(
      onTap: () {
        g.act((s) => s.s.female = female, sfx: 'ui_tap');
        g.save();
      },
      semantics: on ? t.cosBodySelected(female ? t.cosFemale : t.cosMale) : (female ? t.cosFemale : t.cosMale),
      child: SizedBox(width: 60, child: Column(children: [
        Medallion(size: 52, tone: on ? MedTone.jade : MedTone.dark, child: ClipOval(child: Container(
          width: 42, height: 42,
          decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.4), colors: [Color(0xFF4E6AC0), Color(0xFF1A2450)])),
          child: OverflowBox(maxWidth: 200, maxHeight: 200, alignment: Alignment.topLeft, child: Transform.translate(offset: const Offset(-37, -8),
              child: KitImage(heroLook(sim, 'portrait', female: female).path, width: 120, height: 180))),
        ))),
        const SizedBox(height: 3),
        St.thin(female ? t.cosFemale : t.cosMale, size: 10.5, color: on ? K.jade1 : K.white),
      ])),
    );
  }

  // ---------------------------------------------------------------- cards
  /// A dye card shows the hero's own realm robe in that dye (kit/hero_image.dart): the portrait's chest.
  Widget _dyeCard(L10n t, CosmeticDef d) {
    final robe = HeroArt.sprite(g.state.female, g.state.realm, 'portrait');
    Widget img = ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 46, height: 46, child: OverflowBox(
        maxWidth: 200, maxHeight: 200, alignment: Alignment.topLeft, child: Transform.translate(offset: const Offset(-24, -40),
            child: KitImage(dyedPath(Art.char(robe), d.id), width: 94, height: 141)))));
    // the dye's swatch in the corner, so the colour reads at a glance even where the robe shows little of it
    img = Stack(clipBehavior: Clip.none, children: [img, Positioned(right: -3, bottom: -3, child: swatchDot(d.colors, size: 14))]);
    if (!sim.owns(d.id) && d.source != CosmeticSource.jade) img = ColorFiltered(colorFilter: cssFilter([cssGray(.7), cssBright(.6)]), child: img);
    return _card(t, d, img);
  }

  /// `.dye.card`: 84 x 104, the icon, the name, and one pill (Equipped / Equip / price / how).
  Widget _card(L10n t, CosmeticDef d, Widget icon, {String? name}) {
    final owned = sim.owns(d.id);
    final worn = sim.isWorn(d.id);
    final price = sim.cosmeticPrice(d.id);
    final locked = !owned && price == null;
    Widget pill;
    VoidCallback? tap;
    if (worn) {
      pill = Opacity(opacity: .85, child: _pb(t.cosEquipped, dark: true));
      tap = d.type == CosmeticType.robeSet ? () {
        g.act((s) => s.wearRealmRobe(), sfx: 'ui_tap');
        g.save();
      } : null;
    } else if (owned) {
      pill = _pb(t.cosEquip, jade: true);
      tap = () => CosmActions.equip(g, d.id);
    } else if (price != null) {
      pill = _pb('$price', icon: jadeIcon(16));
      tap = () => CosmActions.buy(g, t, d.id);
    } else {
      pill = _pb(d.how, dark: true, small: true);
    }
    final nm = name ?? d.name;
    return Pressable(
      onTap: tap,
      semantics: worn ? t.cosSemWorn(nm) : owned ? t.cosSemOwned(nm) : price != null ? t.cosSemPrice(nm, price) : '$nm; ${d.how}',
      child: SizedBox(width: 84, height: 104, child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: FrameBox(worn ? Frame.cardSel : Frame.card)),
        // padding-top 4, the icon's margin-top -6
        Positioned(left: 12, right: 12, top: 10, child: Column(children: [
          SizedBox(width: 46, height: 46, child: Center(child: icon)),
          const SizedBox(height: 3),
          SizedBox(width: 72, height: 11, child: OverflowBox(maxWidth: 90, maxHeight: 14, child: St.thin(nm, size: 9, align: TextAlign.center, spacing: -.2))),
          const SizedBox(height: 3),
          SizedBox(width: 60, height: 20, child: OverflowBox(minWidth: 0, maxWidth: 100, maxHeight: 20, child: pill)),
        ])),
        if (worn) Positioned(left: 0, right: 0, top: -2, child: Center(child: Transform.rotate(angle: -8 * math.pi / 180,
            child: Container(
              padding: const EdgeInsets.fromLTRB(6, 0.5, 6, 0.5),
              decoration: BoxDecoration(gradient: KGrad.seal, borderRadius: BorderRadius.circular(7), border: Border.all(color: K.goldEdge, width: 1.5),
                  boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
              child: Text(t.cosWearing, style: baloo(9.5, color: K.goldEdge, height: 14 / 9.5)),
            )))),
        if (d.neverReturns && !owned) Positioned(left: -4, top: -6, child: Transform.rotate(angle: -4 * math.pi / 180,
            child: RibbonTag(t.cosNeverReturns, colors: const [K.lac1, K.lac2], size: 7.5, padding: const EdgeInsets.fromLTRB(4, 1, 4, 1), radius: 7))),
        if (locked) Positioned(right: -4, top: -4, child: KitImage(Art.ui('kit/map/lock_badge'), width: 20, height: 20)),
      ])),
    );
  }

  /// `.pb`: the 20 px pill under a card (gold price, jade Equip, dark Equipped / how).
  Widget _pb(String text, {Widget? icon, bool jade = false, bool dark = false, bool small = false}) {
    final grad = dark
        ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose])
        : jade
            ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jade1, K.jade2, K.jade3], stops: [0, .55, 1])
            : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.gold1, K.gold2, K.gold3], stops: [0, .55, 1]);
    return Container(
      height: 20,
      padding: EdgeInsets.symmetric(horizontal: small ? 4 : 7),
      decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(10), border: Border.all(color: dark ? K.roseRim : K.rose, width: 1.5),
          boxShadow: const [BoxShadow(color: K.shadow, offset: Offset(0, 2))]),
      child: FitRow(children: [
        if (icon != null) ...[icon, const SizedBox(width: 3)],
        Text(text, maxLines: 1, style: baloo(small ? 8.5 : 10.5, color: dark ? K.muted : jade ? K.white : K.rose, height: 1)
            .copyWith(letterSpacing: small ? -.1 : 0)),
      ]),
    );
  }

  /// One aura of the row: the disc, its name and a chip.
  Widget _auraItem(L10n t, CosmeticDef d) {
    final owned = sim.owns(d.id);
    final worn = sim.isWorn(d.id);
    final price = sim.cosmeticPrice(d.id);
    final name = d.id == defaultAura
        ? realms[g.state.realm].name
        : d.id == 'awakened'
            ? t.cosAwakened(elemNames[sim.methodDef.element == Elem.none ? Elem.metal : sim.methodDef.element]!)
            : d.name;
    Widget chip;
    VoidCallback? tap;
    if (worn) {
      chip = KitMini(t.cosWearing, tone: MiniTone.jade);
    } else if (owned) {
      chip = KitMini(t.cosEquip, tone: MiniTone.jade);
      tap = () => CosmActions.equip(g, d.id);
    } else if (price != null) {
      chip = KitMini('$price', tone: MiniTone.gold, icon: jadeIcon(14));
      tap = () => CosmActions.buy(g, t, d.id);
    } else {
      chip = Container(
        height: 18, padding: const EdgeInsets.fromLTRB(6, 0.5, 6, 0.5),
        decoration: BoxDecoration(color: const Color(0xBF1A0804), borderRadius: BorderRadius.circular(7), border: Border.all(color: K.roseRim, width: 1.5)),
        child: Text(d.how, maxLines: 1, softWrap: false, style: baloo(9, color: K.dim, height: 1.6)),
      );
    }
    final lockedLook = !owned && price == null;
    return Pressable(
      onTap: tap,
      semantics: worn ? t.cosSemWorn(name) : price != null ? t.cosSemPrice(name, price) : '$name; ${d.how}',
      child: SizedBox(width: 84, child: Column(children: [
        d.id == 'dawn_sect'
            ? SizedBox(width: 60, height: 60, child: KitImage(Art.ui('screens/aura_dawn'), width: 60, height: 60))
            : auraDisc(d.colors, glow: worn, locked: lockedLook,
                badge: lockedLook ? KitImage(Art.ui('kit/map/lock_badge'), width: 22, height: 22) : null),
        const SizedBox(height: 3),
        // up to 110 px, then it shrinks (long Spanish / Indonesian names ran into the neighbouring card)
        SizedBox(width: 94, height: 12, child: OverflowBox(maxWidth: 110, maxHeight: 16, child: FittedBox(fit: BoxFit.scaleDown,
            child: St.thin(name, size: 10.5, align: TextAlign.center)))),
        const SizedBox(height: 3),
        SizedBox(width: 84, height: 18, child: OverflowBox(minWidth: 0, maxWidth: 110, maxHeight: 18, child: chip)),
      ])),
    );
  }

  // ================================================================ Auras tab (no board)
  List<Widget> _aurasTab(L10n t) {
    final all = cosmeticsOf(CosmeticType.aura);
    return [
      Positioned(left: 0, top: 112, width: 390, height: 632, child: SingleChildScrollView(child: SizedBox(width: 390, height: 40 + ((all.length + 3) ~/ 4) * 116,
          child: Stack(clipBehavior: Clip.none, children: [
            _head(4, t.cosAuras, t.cosAurasNote),
            Positioned(left: 12, right: 12, top: 34, child: Wrap(spacing: (366 - 4 * 84) / 3, runSpacing: 20, children: [
              for (final d in all) _auraItem(t, d),
            ])),
          ])))),
    ];
  }

  // ---------------------------------------------------------------- icons without art
  /// The board's short English labels; other languages show the set's own (translated) name.
  String _shortSet(CosmeticDef d) => ContentText.lang != 'en'
      ? d.name
      : switch (d.id) {
          'scholar_azure' => 'Azure Scholar',
          'crimson_phoenix' => 'Crimson Phoenix',
          _ => d.name,
        };

  Widget _setIcon(CosmeticDef d) => switch (d.id) {
        'opening_ceremony' => KitImage(Art.ui('items/armor/robe_t5'), width: 46, height: 46),
        'scholar_azure' => ColorFiltered(colorFilter: cssFilter([cssHue(-20)]), child: KitImage(Art.ui('items/armor/robe_t3'), width: 46, height: 46)),
        'crimson_phoenix' => ColorFiltered(colorFilter: cssFilter([cssHue(150), cssSat(1.2)]), child: KitImage(Art.ui('items/armor/robe_t3'), width: 46, height: 46)),
        _ => ColorFiltered(colorFilter: cssFilter([cssSat(0), cssBright(.8)]), child: KitImage(Art.ui('items/armor/robe_t3'), width: 46, height: 46)),
      };

  Widget _trailIcon(CosmeticDef d) => d.id == 'firework'
      ? KitImage(Art.ui('screens/trail_firework'), width: 46, height: 46)
      : CustomPaint(size: const Size(46, 46), painter: _TrailPainter([for (final c in d.colors) Color(c)]));
}

/// A sword-trail swatch: a sweeping arc in the trail's colours.
class _TrailPainter extends CustomPainter {
  final List<Color> colors;
  _TrailPainter(this.colors);
  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromLTWH(4, 6, s.width - 8, s.height * 1.4);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7
      ..shader = LinearGradient(colors: [colors.first.withAlpha(0), ...colors]).createShader(r);
    c.drawArc(r, math.pi * 1.1, math.pi * .8, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = K.rose);
    c.drawArc(r, math.pi * 1.1, math.pi * .8, false, p);
  }

  @override
  bool shouldRepaint(_TrailPainter o) => false;
}

/// A portrait frame (frame_portrait) tinted per frame cosmetic, around the hero's face.
Widget frameArt(GameController g, String id, double size) {
  final f = frameFilter(id); // cosm_common.dart, shared with the Hub plate and the Character overview
  final inner = size * .86, off = (size - inner) / 2;
  return SizedBox(width: size, height: size, child: Stack(clipBehavior: Clip.none, children: [
    Positioned(left: off, top: off, child: ClipRRect(borderRadius: BorderRadius.circular(size * .16), child: Container(width: inner, height: inner,
        decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.4), colors: [Color(0xFFC04A2A), Color(0xFF4A1008)])),
        child: OverflowBox(maxWidth: 400, maxHeight: 400, alignment: Alignment.topLeft, child: Transform.translate(offset: Offset(-inner, -inner * .4),
            child: KitImage(heroLook(g.sim, 'portrait').path, width: inner * 3, height: inner * 4.5)))))),
    Positioned.fill(child: f == null ? KitImage(Art.ui('hub/frame_portrait')) : ColorFiltered(colorFilter: f, child: KitImage(Art.ui('hub/frame_portrait')))),
  ]));
}
