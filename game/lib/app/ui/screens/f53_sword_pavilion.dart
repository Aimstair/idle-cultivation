// F53 Sword Pavilion: a 1:1 port of design/screens/F53_SwordPavilion.dc.html (390 x 844). The
// Demon-Slaying Wall's armoury, dimmed; header with Spirit Stones and Jade; the equipped sword as the
// compare baseline; Always in stock (Mortal swords of your tier, Spirit Stones; tap the type chip to
// switch Jian / Saber / Greatsword); Rotating stock (from Qi Sea 1) with the turn timer and Refresh
// (20 Jade, 3 a day); each card with rarity, type, tier, Damage × and its delta, trait, affixes,
// Compare (F32 preview) and the price as the button (unaffordable cards say how far short and where
// to farm); and the info line.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../modals/f32_item_compare.dart';
import '../vm/gear_vm.dart';
import 'character_common.dart';
import 'play_common.dart';

class F53SwordPavilion extends StatefulWidget {
  final GameController g;
  const F53SwordPavilion(this.g, {super.key});
  @override
  State<F53SwordPavilion> createState() => _F53SwordPavilionState();
}

class _F53SwordPavilionState extends State<F53SwordPavilion> {
  String? _type; // always-in-stock type shown (null: the equipped sword's)
  int? _compare; // offer index in the F32 preview

  GameController get g => widget.g;
  Sim get sim => g.sim;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final vm = GearVm(g, t);
          final stock = sim.pavilionStock;
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            // full bleed (kit/bleed.dart)
            const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
            Positioned.fill(child: Bleed(child: KitImage(Art.bg('grounds/ground17_demon_slaying_wall'), fit: BoxFit.cover, alignment: Alignment.topCenter))),
            const Positioned.fill(child: Bleed(child: ColoredBox(color: Color(0x941E1016)))),
            const Positioned(left: 0, top: 0, width: 390, height: 150, child: IgnorePointer(child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Color(0xE6100608), Color(0x8C100608), Color(0x00100608)], stops: [0, .55, 1])))))),
            const Positioned(left: 0, right: 0, bottom: 0, height: 120, child: IgnorePointer(child: EdgeBand.bottom(outer: Color(0xD91A0804), child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x001A0804), Color(0xD91A0804)])))))),
            _lantern(21, 452, 2.6, 0),
            _lantern(366, 470, 3.1, .8),
            // header
            Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => leaveScreen(context, g), semantics: t.chBack)),
            const Positioned(left: 60, top: 11, child: Seal('剑阁', size: 42, fontSize: 16.5)),
            Positioned(left: 112, top: 22, child: St(t.chPavilionTitle, size: 19)),
            Positioned(left: 264, top: 12, child: CurrencyBar(coin: Art.ui('hub/cur_stone'), amount: g.state.stones)),
            Positioned(left: 264, top: 44, child: CurrencyBar(coin: Art.ui('hub/cur_jade'), amount: g.state.jade.toDouble(), whole: true,
                onPlus: () => openShop(g, 'jade'), plusLabel: t.buyJade)),
            if (!sim.pavilionUnlocked)
              Positioned(left: 30, right: 30, top: 300, child: bodyText(t.chPavilionLocked(unlockById('sword_pavilion').at), size: 13,
                  align: TextAlign.center, color: K.cream))
            else
              ..._stock(context, vm, t, stock),
            // info line
            Positioned(left: 18, top: 756, width: 354, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              KitImage(Art.ui('kit/controls/btn_info'), width: 26, height: 26),
              const SizedBox(width: 8),
              Expanded(child: bodyText(t.chPavilionInfo, size: 11, height: 1.3)),
            ])),
            if (_compare != null && _compare! < stock.length)
              Positioned.fill(child: ItemCompareCard(g: g, vm: vm, item: stock[_compare!].item, onClose: _closeCompare,
                  actions: _previewActions(t, stock[_compare!]))),
            toastLane(g, top: 120),
          ]));
        },
      );

  void _closeCompare() {
    g.audio.sfx('ui_close');
    setState(() => _compare = null);
  }

  Widget _lantern(double x, double y, double period, double delay) => Positioned(left: x, top: y, child: IgnorePointer(child: Looping(
      builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, period, delay), child: Container(width: 6, height: 6, decoration: const BoxDecoration(
          shape: BoxShape.circle, color: Color(0xFFFFD9A0), boxShadow: [BoxShadow(color: Color(0xB3FFAA50), blurRadius: 10, spreadRadius: 4)]))))));

  List<Widget> _stock(BuildContext context, GearVm vm, L10n t, List<PavilionOffer> stock) {
    final eq = sim.equippedItem(ItemKind.sword);
    final always = stock.where((o) => o.always).toList();
    final rotating = stock.where((o) => !o.always).toList();
    final type = _type ?? (eq != null && pavilionAlwaysTypes.contains(eq.def.swordType) ? eq.def.swordType! : pavilionAlwaysTypes.first);
    final ai = pavilionAlwaysTypes.indexOf(type).clamp(0, always.isEmpty ? 0 : always.length - 1);
    final left = pavilionRefreshPerDay - sim.pavilionRefreshesToday;
    final ms = sim.pavilionNextRefreshMs - sim.clock();
    final h = ms ~/ 3600000, m = (ms % 3600000) ~/ 60000;
    return [
      // the compare baseline
      Positioned(left: 12, top: 76, width: 366, height: 44, child: Row(children: [
        GearSlot(size: 40, rarity: eq == null ? SlotRarity.empty : GearVm.slotRarity(eq.rarity), icon: eq?.def.icon),
        const SizedBox(width: 8),
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          St(eq == null ? t.chNoSwordEquipped : t.chEquippedSword(eq.enh > 0 ? '${vm.name(eq)} +${eq.enh}' : vm.name(eq)), size: 12.5, color: K.goldEdge),
          const SizedBox(height: 2),
          bodyText(eq == null ? t.chPricesOnly : t.chBaselineLine(vm.rarityName(eq.rarity), fmtMult(vm.swordDmg(eq))), size: 11, maxLines: 1),
        ])),
      ])),
      Positioned(left: 14, top: 126, child: KitBanner(t.chAlwaysInStock, width: 362, fontSize: 14)),
      if (always.isNotEmpty) Positioned(left: 12, top: 168, width: 366, height: 80, child: _alwaysCard(context, vm, t, always[ai])),
      Positioned(left: 14, top: 258, child: KitBanner(t.chRotatingStock, width: 362, fontSize: 14)),
      if (!sim.pavilionRotatingUnlocked)
        Positioned(left: 30, right: 30, top: 330, child: bodyText(t.chRotatingLocked('${realms[pavilionRotatingRealm].name} 1'), size: 12.5,
            align: TextAlign.center, color: K.cream))
      else ...[
        Positioned(left: 12, top: 306, width: 366, height: 36, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Flexible(child: Container(
            height: 26,
            padding: const EdgeInsets.fromLTRB(8, 0, 10, 0),
            decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(13), border: Border.all(color: K.goldRim, width: 1.5),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Glyph(Glyphs.timer, size: 14),
              const SizedBox(width: 5),
              Shrink(Text.rich(TextSpan(children: [
                TextSpan(text: '${t.chNewStockIn} '),
                TextSpan(text: t.chHoursMinutes('$h', '$m'), style: const TextStyle(color: K.goldEdge)),
              ]), style: baloo(12).copyWith(shadows: KOutline.thin))),
            ]),
          )),
          const SizedBox(width: 8),
          BtnBox(
            tone: left > 0 ? BtnTone.gold : BtnTone.off,
            width: 184,
            height: 36,
            semantics: t.chRefreshLabel('$pavilionRefreshJade', '$left', '$pavilionRefreshPerDay'),
            onTap: () {
              if (left <= 0) {
                toast(g, t.chRefreshNoneLeft);
              } else if (g.state.jade < pavilionRefreshJade) {
                toast(g, t.chNeedJade('${pavilionRefreshJade - g.state.jade}'));
              } else {
                g.act((sm) => sm.refreshPavilion(), sfx: 'ui_jade');
              }
            },
            child: Transform.translate(offset: const Offset(-3, 0), child: gapRow([
              KitImage(Art.ui('hub/cur_jade'), width: 20, height: 20),
              St(t.chRefreshPrice('$pavilionRefreshJade'), size: 12.5, color: left > 0 ? K.white : K.muted),
              St.thin(t.chRefreshesLeft('$left', '$pavilionRefreshPerDay'), size: 9.5, color: K.gold1),
            ])),
          ),
        ])),
        for (var i = 0; i < rotating.length && i < 3; i++)
          Positioned(left: 12, top: 350 + 134.0 * i, width: 366, height: 124, child: _rotCard(context, vm, t, rotating[i])),
      ],
    ];
  }

  Widget _rarPill(GearVm vm, Rarity r) => Container(
        padding: const EdgeInsets.fromLTRB(7, 1.5, 7, 1.5),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: GearVm.rarityPill(r)),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: K.rose, width: 1.5),
        ),
        child: St.thin(vm.rarityName(r), size: 10.5),
      );

  Widget _typeChip(GearVm vm, Item it) => Container(
        padding: const EdgeInsets.fromLTRB(4, 1.5, 6, 1.5),
        decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Glyph(switch (it.def.swordType) { 'saber' => Glyphs.typeSaber, 'great' => Glyphs.typeGreat, _ => Glyphs.typeJian }, size: 12, color: K.cream),
          const SizedBox(width: 3),
          St.thin(vm.swordTypeName(it), size: 10.5, color: K.cream),
        ]),
      );

  Widget _meta(GearVm vm, L10n t, Item it, {VoidCallback? onType}) => Row(mainAxisSize: MainAxisSize.min, children: [
        _rarPill(vm, it.rarity),
        const SizedBox(width: 4),
        onType == null ? _typeChip(vm, it) : Pressable(onTap: onType, sink: 0, semantics: t.chSwitchSwordType, child: _typeChip(vm, it)),
        const SizedBox(width: 4),
        KitChip(t.chTierShort('${it.def.tier}'), size: 10.5, thin: true),
      ]);

  Widget _priceButton(L10n t, PavilionOffer o, {required double width, required double height, double side = 16}) {
    final ok = !o.sold && g.state.stones >= o.price;
    return BtnBox(
      tone: ok ? BtnTone.primary : BtnTone.off,
      width: width,
      height: height,
      side: side,
      semantics: o.sold ? t.chSoldOut : t.chBuyFor(fmtInt(o.price)),
      onTap: () => _buy(t, o),
      child: o.sold
          ? St(t.chSoldOut, size: 15, color: K.muted)
          : Transform.translate(offset: const Offset(-4, 0), child: gapRow([
              KitImage(Art.ui('hub/cur_stone'), width: 22, height: 22, opacity: ok ? 1 : .7),
              St(o.price >= 1e4 ? fmtNum(o.price) : fmtInt(o.price), size: 15, color: ok ? K.white : K.muted),
            ], gap: 6)),
    );
  }

  void _buy(L10n t, PavilionOffer o) {
    if (o.sold) return;
    if (g.state.stones < o.price) {
      toast(g, t.chStonesShort(fmtNum(sim.pavilionShort(o))));
      return;
    }
    if (sim.bagFull) {
      toast(g, t.chBagFullBuy);
      return;
    }
    String? name;
    g.act((sm) {
      if (sm.buyPavilion(o.index)) {
        name = sm.displayName(o.item);
        sm.notice('loot', t.chBoughtItem(name!));
      }
    }, sfx: 'ui_purchase');
  }

  Widget _alwaysCard(BuildContext context, GearVm vm, L10n t, PavilionOffer o) {
    final it = o.item;
    return KitCard(child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 0, top: -2, child: GearSlot(size: 58, rarity: GearVm.slotRarity(it.rarity), icon: it.def.icon)),
      Positioned(left: 68, top: 2, child: St(vm.name(it), size: 14)),
      Positioned(left: 68, top: 22, child: _meta(vm, t, it, onType: () {
        g.audio.sfx('ui_toggle');
        final cur = pavilionAlwaysTypes.indexOf(it.def.swordType ?? 'jian');
        setState(() => _type = pavilionAlwaysTypes[(cur + 1) % pavilionAlwaysTypes.length]);
      })),
      Positioned(left: 68, top: 42, child: St(t.chDamageMult(fmtMult(vm.swordDmg(it))), size: 13, color: K.hpText)),
      Positioned(right: 0, top: 6, child: _priceButton(t, o, width: 104, height: 44)),
    ]));
  }

  Widget _rotCard(BuildContext context, GearVm vm, L10n t, PavilionOffer o) {
    final it = o.item;
    final eq = sim.equippedItem(ItemKind.sword);
    final d = eq == null ? null : vm.swordDmg(it) - vm.swordDmg(eq);
    final short = sim.pavilionShort(o);
    final s = g.state;
    final mapName = maps[s.mapIdx.clamp(0, maps.length - 1)].name;
    final where = s.zone >= 3 ? t.bossChip(mapName) : t.zoneChip(mapName, '${s.zone + 1}');
    return KitCard(child: Stack(clipBehavior: Clip.none, children: [
      if (it.rarity.index >= Rarity.earth.index)
        const Positioned(left: -10, top: -8, child: IgnorePointer(child: RadialGlow(width: 84, height: 84, colors: [Color(0x8CFFE08A), Color(0x00FFE08A)]))),
      Positioned(left: 0, top: 2, child: GearSlot(size: 64, rarity: GearVm.slotRarity(it.rarity), icon: it.def.icon)),
      Positioned(left: 74, top: 4, child: St(vm.name(it), size: 14.5)),
      Positioned(left: 74, top: 24, child: _meta(vm, t, it)),
      Positioned(left: 74, top: 46, child: Row(children: [
        KitImage(Art.ui('kit/rarity/stat_atk'), width: 18, height: 18),
        const SizedBox(width: 5),
        St(t.chDamageMult(fmtMult(vm.swordDmg(it))), size: 15, color: K.hpText),
        if (d != null && d.abs() >= 0.005) ...[
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.fromLTRB(6, 0.5, 6, 0.5),
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: const [0, .6, 1],
                  colors: d > 0 ? const [K.jadeBar1, K.jadeBar2, K.jade3] : const [K.hp1, K.lac2, Color(0xFF6A0C06)]),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: K.rose, width: 1.5),
            ),
            child: St.thin('${d > 0 ? '+' : '−'}${d.abs().toStringAsFixed(2)}', size: 11),
          ),
        ],
      ])),
      Positioned(left: 74, top: 69, child: bodyText(t.chTraitLine(vm.swordTypeName(it), vm.swordTraitOf(it)), size: 11, color: K.tileCultivate, maxLines: 1)),
      if (short > 0 && !o.sold)
        Positioned(left: 74, top: 85, child: Pressable(
          sink: 0,
          semantics: t.chFarmAt(where),
          onTap: () {
            g.setActivity(Activity.battle);
            GoRouter.of(context).go('/');
          },
          child: bodyText(t.chShortLine(fmtNum(short), where), size: 11, color: K.hp1, maxLines: 1),
        ))
      else if (it.affixes.isNotEmpty)
        Positioned(left: 74, top: 85, child: bodyText(vm.affixLine(it), size: 11, maxLines: 1)),
      Positioned(right: 0, top: 0, child: BtnBox(tone: BtnTone.dark, width: 100, height: 40, side: 16,
          semantics: t.chCompareWith(vm.name(it)),
          onTap: () {
            g.audio.sfx('ui_open');
            setState(() => _compare = o.index);
          },
          child: St(t.chCompare, size: 12.5, color: K.muted))),
      Positioned(right: 0, top: 48, child: _priceButton(t, o, width: 100, height: 44)),
    ]));
  }

  Widget _previewActions(L10n t, PavilionOffer o) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(children: [
          Expanded(child: _priceButton(t, o, width: 300, height: 50)),
        ]),
      );
}
