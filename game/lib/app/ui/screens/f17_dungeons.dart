// F17 Dungeons (design/screens/F17_Dungeons.dc.html): 秘境 header with the region and Jade, the weekly
// modifier strip with the two daily extra-entry counters (ad 0/2, Jade "+1 entry 20 · 0/2"), one card
// per dungeon (art, realm chip, elements, boss and gimmick, loot at the selected tier, first-clear
// Jade, tier selector I-V with stars, entry pips, ad +1, Sweep, Enter), locked dungeons with their
// conditions, the pools panel (warning below 70%) and the reset footer.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/dungeon_vm.dart';
import '../vm/shop_vm.dart';
import 'play_common.dart';

class F17Dungeons extends StatefulWidget {
  final GameController g;
  /// The card to select first ('d1', 'd2'...: the region map's dungeon place, `/dungeons?sel=`).
  final String? select;
  const F17Dungeons(this.g, {super.key, this.select});
  @override
  State<F17Dungeons> createState() => _F17State();
}

class _F17State extends State<F17Dungeons> {
  GameController get g => widget.g;
  final Map<String, int> _tier = {};
  String? _sel;
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return ListenableBuilder(listenable: g, builder: (context, _) {
      final vm = DungeonVm(g, t);
      final cards = vm.cards;
      // the dungeon asked for (from the region map), else the newest open one (the board fixture: the Tomb)
      _sel ??= widget.select != null && cards.any((c) => c.id == widget.select) ? widget.select
          : vm.showM2 ? 'd2' : cards.lastWhere((c) => c.live, orElse: () => cards.first).id;
      final bg = dungeonById(_sel!).bg;
      // full cards for open dungeons and the first sealed one as a strip (later sealed ones stay hidden);
      // the board's D1 + D2 + Beast Valley strip fills the space exactly, a third open card scrolls
      final shown = <DungeonCardVm>[];
      for (final c in cards) {
        if (!c.locked || shown.every((x) => !x.locked)) shown.add(c);
      }
      return SizedBox(
        width: 390,
        height: 844,
        child: Stack(clipBehavior: Clip.none, children: [
            // full bleed (kit/bleed.dart)
            const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
            // the painted place behind the list (the selected dungeon), dimmed; 1176 x 844 centred on the
            // stage (cover: the same on the board, a little larger on a taller phone)
            for (final layer in ['far', 'mid', 'near'])
              Positioned.fill(child: Bleed(child: KitImage(Art.bg('battle/${bg}_$layer'), fit: BoxFit.cover))),
            const Positioned.fill(child: Bleed(child: ColoredBox(color: Color(0x801E1016)))),
            const Positioned.fill(child: _Motes()),
            const Positioned(left: 0, right: 0, top: 0, height: 96, child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE6100608), Color(0x00100608)]))))),
            // header
            Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => _back(context), semantics: t.dnBack)),
            const Positioned(left: 60, top: 11, child: Seal('秘境', size: 44, fontSize: 17)),
            Positioned(left: 112, top: 22, child: St(t.dnTitle, size: 21)),
            Positioned(left: 113, top: 46, child: St.thin(vm.regionLine, size: 10.5, color: K.muted)),
            Positioned(left: 264, top: 20, child: CurrencyBar(coin: Art.ui('hub/cur_jade'), amount: g.state.jade.toDouble(), whole: true, onPlus: () => openShop(g, 'jade'),
                plusLabel: t.buyJade)),
            // weekly modifier
            Positioned(left: 10, top: 67, width: 370, height: 52, child: _modifier(t, vm)),
            // cards
            Positioned(left: 0, top: 120, width: 390, height: 592, child: ClipRect(child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
              child: Column(children: [
                for (var i = 0; i < shown.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  SizedBox(width: 370, height: shown[i].locked ? 96 : 236,
                      child: shown[i].locked ? _locked(t, shown[i]) : _card(t, vm, shown[i])),
                ],
              ]),
            ))),
            // pools
            Positioned(left: 10, top: 716, width: 370, height: 62, child: _pools(t, vm)),
            Positioned(left: 0, right: 0, top: 786, child: Text(vm.resetLine, textAlign: TextAlign.center, style: nunito(10, color: K.dim, height: 1.2))),
          ]),
      );
    });
  }

  void _back(BuildContext context) {
    g.audio.sfx('ui_tap');
    context.canPop() ? context.pop() : context.go('/');
  }

  Widget _modifier(L10n t, DungeonVm vm) {
    final m = vm.mod;
    return Semantics(
      label: '${vm.modTitle}. ${m.effect}. ${m.bonus}',
      child: DarkBox(
        gradient: DarkBox.panel,
        shadow: DarkBox.panelShadow,
        radius: 11,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(children: [
          KitImage(Art.ui('kit/rarity/el_${m.id == 'surge' ? vm.surge.name : 'metal'}'), width: 26, height: 26),
          const SizedBox(width: 8),
          Expanded(child: ShrinkBox(alignment: Alignment.centerLeft, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              // the title gets most of the row and shrinks rather than running under "this week"
              Flexible(flex: 5, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                  child: St.thin(vm.modTitle, size: 12, color: K.goldEdge))),
              const SizedBox(width: 6),
              Flexible(flex: 2, child: Text(t.dnThisWeek, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(10, color: K.muted, height: 1))),
            ]),
            const SizedBox(height: 2),
            Text.rich(TextSpan(style: nunito(10.5, color: K.muted, height: 1.1), children: m.id == 'surge'
                ? [
                    TextSpan(text: '${t.dnSurgeMonsters(elemName(vm))} '),
                    TextSpan(text: t.dnPlusAtk('${((m.atk - 1) * 100).round()}'), style: const TextStyle(color: K.hp1, fontWeight: FontWeight.w800)),
                    const TextSpan(text: ' · '),
                    TextSpan(text: m.bonus, style: const TextStyle(color: K.jadeBar1, fontWeight: FontWeight.w800)),
                    TextSpan(text: ' ${t.dnSweepsToo}'),
                  ]
                : [TextSpan(text: '${m.effect} · '), TextSpan(text: m.bonus, style: const TextStyle(color: K.jadeBar1, fontWeight: FontWeight.w800))])),
          ]))),
          const SizedBox(width: 8),
          Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
            KitMini(vm.adsText, tone: MiniTone.gold, icon: const PictIcon(Pict.adOutline, size: 10, color: K.goldEdge)),
            const SizedBox(height: 2),
            Pressable(
              onTap: () => g.act((s) => s.buyDungeonEntry(_jadeFor(vm)), sfx: 'ui_tap'),
              semantics: vm.jadeText(_jadeFor(vm)),
              child: KitMini(vm.jadeText(_jadeFor(vm)), icon: KitImage(Art.ui('hub/cur_jade'), width: 12, height: 12)),
            ),
          ]),
        ]),
      ),
    );
  }

  String elemName(DungeonVm vm) => vm.modTitle.split(' · ').last;

  /// The dungeon the Jade +1 entry buys for: the selected one (the board fixture's Tomb is not live: D1).
  String _jadeFor(DungeonVm vm) => vm.showM2 && _sel == 'd2' ? 'd1' : _sel ?? 'd1';

  Widget _card(L10n t, DungeonVm vm, DungeonCardVm c) {
    if (c.locked) return _locked(t, c, tall: true);
    final sel = _sel == c.id;
    final tier = _tier[c.id] ?? vm.defaultTier(c);
    final loot = vm.loot(c, tier);
    final fc = vm.firstClear(c, tier);
    final entries = vm.entriesLeft(c.id);
    final selCleared = c.tiers[tier].state == TierState.done;
    final hiCleared = c.tiers.lastIndexWhere((x) => x.state == TierState.done);
    final sweepTier = selCleared ? tier : hiCleared;
    final open = c.tiers[tier].state != TierState.locked;
    // the M2 Tomb is drawn live on the board fixture; its buttons only explain that it opens later
    final looks = c.live || vm.showM2;
    void m2() => soon(context, g, c.name);
    return Pressable(
      onTap: () => setState(() => _sel = c.id),
      sink: 0,
      semantics: t.dnCardLabel(c.name, c.realmChip, '$entries', '${vm.entriesMax}'),
      child: KitCard(selected: sel, width: 370, height: 236, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 0, top: 0, child: _thumb(c.thumb, 84, 60)),
        Positioned(left: 94, top: 0, right: 0, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(c.name, size: 14)),
          const SizedBox(height: 3),
          Row(children: [
            KitMini(c.realmChip),
            const SizedBox(width: 4),
            for (final e in c.elems) ...[KitImage(e, width: 16, height: 16), const SizedBox(width: 4)],
            if (c.surge != null) ...[KitMini(c.surge!, tone: MiniTone.red, icon: const PictIcon(Pict.bolt, size: 9, color: K.hpText)), const SizedBox(width: 4)],
            Flexible(child: Text(c.bossLine, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(10, color: K.muted, height: 1.2))),
          ]),
          const SizedBox(height: 3),
          Text(c.desc, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(10, color: K.dim, height: 1.2)),
        ])),
        // loot at the selected tier
        Positioned(left: 0, right: 0, top: 70, height: 36, child: Semantics(label: t.dnLootAt(_romanOf(c, tier)), child: Row(children: [
          // wraps in its 34 px column and scales down when a translation needs more lines than the row holds
          SizedBox(width: 34, height: 36, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: SizedBox(width: 34,
              child: Text('${t.dnLoot}\n×${vm.lootMult(c, tier)}'.toUpperCase(),
                  style: baloo(9.5, color: K.muted, spacing: 1, height: 1.1).copyWith(shadows: KOutline.thin))))),
          const SizedBox(width: 6),
          for (final l in loot) ...[_lootSlot(l), const SizedBox(width: 6)],
          const Spacer(),
          if (fc != null)
            Container(
              padding: const EdgeInsets.fromLTRB(7, 3.5, 7, 3.5),
              decoration: BoxDecoration(color: const Color(0xBF1A0804), borderRadius: BorderRadius.circular(7), border: Border.all(color: K.goldEdge, width: 1.5)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  KitImage(Art.ui('hub/cur_jade'), width: 12, height: 12),
                  const SizedBox(width: 3),
                  Text(fc.$1, style: baloo(10, color: K.goldEdge, height: 1.2)),
                ]),
                Text(fc.$2, style: baloo(8.5, color: K.muted, height: 1.2)),
              ]),
            ),
        ]))),
        // tier selector
        Positioned(left: 0, right: 0, top: 112, child: Semantics(label: t.dnTierGroup, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (var i = 0; i < c.tiers.length; i++) _tierBtn(t, c, i, i == tier),
        ]))),
        // actions
        Positioned(left: 0, right: 0, top: 166, height: 44, child: Row(children: [
          Semantics(label: t.dnEntriesLeft('$entries', '${vm.entriesMax}'), child: Beads(entries.clamp(0, vm.entriesMax), total: vm.entriesMax, size: 14)),
          const SizedBox(width: 6),
          St.thin('$entries/${vm.entriesMax}', size: 11, color: K.goldEdge),
          const SizedBox(width: 8),
          _adButton(t, c),
          const Spacer(),
          if (selCleared)
            KitButton(
              tone: BtnTone.primary,
              width: 104,
              height: 44,
              onTap: !c.live ? (looks ? m2 : null) : entries > 0 ? () => _sweep(c.id, sweepTier) : null,
              semantics: t.dnSweepOnce(_romanOf(c, sweepTier)),
              // scales down rather than overflow when every tier is cleared ("Sweep ×1" on a 104 px button)
              child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
                const PictIcon(Pict.sweep, size: 16, color: K.white),
                const SizedBox(width: 6),
                St(t.dnSweep, size: 14),
                const SizedBox(width: 4),
                St.thin('×1', size: 10.5, color: K.jade1),
              ])),
            )
          else
            KitButton(
              tone: BtnTone.dark,
              width: 104, // as wide as the sweep-once button: "Sweep" with its icon needs it
              height: 44,
              onTap: !c.live ? (looks ? m2 : null) : hiCleared >= 0 && entries > 0 ? () => _sweep(c.id, hiCleared) : null,
              semantics: hiCleared >= 0 ? t.dnSweepHighest(_romanOf(c, hiCleared)) : t.dnSweep,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                PictIcon(Pict.sweep, size: 16, color: hiCleared >= 0 ? K.goldEdge : K.muted),
                const SizedBox(width: 6),
                St(t.dnSweep, size: 14, color: hiCleared >= 0 ? K.white : K.muted),
              ]),
            ),
          const SizedBox(width: 6),
          KitButton(
            tone: BtnTone.red,
            width: 112,
            height: 44,
            onTap: !c.live ? (looks && open ? m2 : null) : open && entries > 0 ? () => _enter(c.id, tier) : null,
            semantics: t.dnEnterTier(_romanOf(c, tier)),
            child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
              St(t.dnEnter, size: 15, color: looks && open ? K.white : K.muted),
              const SizedBox(width: 5),
              St.thin(t.dnTier(_romanOf(c, tier)), size: 10.5, color: K.hpText),
            ]),
          ),
        ])),
      ])),
    );
  }

  String _romanOf(DungeonCardVm c, int i) => i >= 0 && i < c.tiers.length ? c.tiers[i].roman : '';

  Widget _thumb(String img, double w, double h, {bool locked = false}) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(color: const Color(0xFF0E1626), borderRadius: BorderRadius.circular(10), border: Border.all(color: K.rose, width: 2),
            boxShadow: const [BoxShadow(color: K.shadow, offset: Offset(0, 2))]),
        foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5)),
        child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(left: -66, top: -56, width: 216, height: 155, child: KitImage(img, width: 216, height: 155,
              filter: locked ? grayBright(.8, .5) : const ColorFilter.matrix([1.15, 0, 0, 0, 0, 0, 1.15, 0, 0, 0, 0, 0, 1.15, 0, 0, 0, 0, 0, 1, 0]))),
        ])),
      );

  Widget _lootSlot(LootSlotVm l) => Semantics(label: l.title, child: SizedBox(width: 34, height: 34, child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: KitImage(l.frame)),
        Positioned(left: 34 * .17, top: 34 * .17, width: 34 * .66, height: 34 * .66, child: KitImage(l.icon)),
        Positioned(right: -5, bottom: -5, child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(color: K.rose, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5)),
          child: Text(l.count, style: baloo(9.5, color: K.cream, height: 13 / 9.5)),
        )),
      ])));

  Widget _tierBtn(L10n t, DungeonCardVm c, int i, bool on) {
    final tv = c.tiers[i];
    final locked = tv.state == TierState.locked;
    final done = tv.state == TierState.done;
    final grad = on
        ? const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [K.gold1, K.goldRim, Color(0xFF8A5E14)], stops: [0, .55, 1])
        : done
            ? KGrad.medJade
            : locked
                ? const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [Color(0xFF6A6A72), Color(0xFF3A3A42), Color(0xFF1A1A20)], stops: [0, .6, 1])
                : KGrad.medDark;
    final label = locked
        ? t.dnTierLocked(tv.roman, tv.req ?? '')
        : done
            ? (on ? t.dnTierSelectedDone(tv.roman, '${tv.stars}') : t.dnTierDone(tv.roman, '${tv.stars}'))
            : (on ? t.dnTierSelected(tv.roman, tv.rewardMult) : t.dnTierOpen(tv.roman));
    return Pressable(
      onTap: () {
        g.audio.sfx(locked ? 'ui_error' : 'ui_tap');
        if (!locked) setState(() => _tier[c.id] = i);
      },
      sink: 0,
      semantics: label,
      child: SizedBox(width: 60, height: 54, child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
        if (on)
          Positioned(left: 9, top: -4, child: Looping(builder: (cx, tm) => Transform.rotate(angle: Kf.spin(tm, 10),
              child: const DashedCircle(size: 42, width: 2, color: Color(0xE6FFE7A0))))),
        Column(children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: grad, border: Border.all(color: K.rose, width: 2), boxShadow: [
              const BoxShadow(color: K.shadow, offset: Offset(0, 2)),
              if (on) const BoxShadow(color: Color(0xF2FFD45A), blurRadius: 12),
            ]),
            foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(
                color: on ? const Color(0xE6FFF6D6) : locked ? const Color(0x59C8C8D2) : const Color(0xB3FFE7A0), width: 1.5)),
            child: St(tv.roman, size: 13, color: locked ? const Color(0xFFC8C4D0) : K.white),
          ),
          const SizedBox(height: 2),
          if (done)
            Row(mainAxisSize: MainAxisSize.min, children: [
              for (var s = 0; s < 3; s++) KitImage(Art.ui(s < tv.stars ? 'kit/map/star_full' : 'kit/map/star_empty'), width: 9, height: 9),
            ])
          else if (locked)
            Text(tv.req ?? '', style: nunito(9, color: const Color(0xFFB8B4C0), height: 1))
          else if (on)
            Text(tv.rewardMult, style: nunito(9, color: K.goldEdge, height: 1)),
        ]),
        if (locked) Positioned(right: 9, top: -5, child: KitImage(Art.ui('kit/map/lock_badge'), width: 18, height: 18)),
      ])),
    );
  }

  /// Watch an ad for +1 entry (2 a day across all dungeons); dimmed once today's ad entries are used.
  Widget _adButton(L10n t, DungeonCardVm c) {
    final can = g.sim.canAdEntry(c.id);
    return Opacity(opacity: can ? 1 : .45, child: Pressable(
        onTap: () => ShopActions.watchAd(g, t, 'dungeon_entry', dungeon: c.id),
        semantics: t.dnAdEntry,
        child: SizedBox(width: 44, height: 44, child: Stack(clipBehavior: Clip.none, children: [
          const Medallion(size: 44, child: PictIcon(Pict.ad, size: 22, color: K.goldEdge)),
          Positioned(right: -5, top: -5, child: Container(
            constraints: const BoxConstraints(minWidth: 20),
            height: 20,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(gradient: const RadialGradient(center: Alignment(-.3, -.44), radius: .9, colors: [Color(0xFFB8FFE0), K.jadeBar2, K.jade3], stops: [0, .55, 1]),
                borderRadius: BorderRadius.circular(10), border: Border.all(color: K.white, width: 2),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
            child: Text('+1', style: baloo(11, height: 16 / 11)),
          )),
        ])),
      ));
  }

  Widget _locked(L10n t, DungeonCardVm c, {bool tall = false}) => Semantics(
        label: t.dnLockedLabel(c.name, c.conditions.where((x) => !x.$1).map((x) => x.$2).join(', ')),
        child: ColorFiltered(colorFilter: saturate(.85), child: KitCard(width: 370, height: tall ? 236 : 96, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, top: 0, child: _thumb(c.thumb, 78, 56, locked: true)),
          Positioned(left: -10, top: -12, child: KitImage(Art.ui('kit/map/lock_badge'), width: 30, height: 30, dropShadow: const Offset(0, 2), dropColor: K.shadow50)),
          Positioned(left: 88, top: 0, right: c.lockedLoot != null ? 44 : 0, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(c.name, size: 14, color: const Color(0xFFD8D4DC))),
            const SizedBox(height: 3),
            Row(children: [
              KitMini(c.realmChip, tone: MiniTone.plain),
              const SizedBox(width: 4),
              for (final e in c.elems) ...[KitImage(e, width: 16, height: 16, opacity: .7), const SizedBox(width: 4)],
              Flexible(child: Text(c.bossLine, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(10, color: K.dim, height: 1.2))),
            ]),
            const SizedBox(height: 4),
            Wrap(spacing: 4, runSpacing: 3, children: [
              for (final (ok, text) in c.conditions)
                KitMini(text, tone: ok ? MiniTone.jade : MiniTone.red,
                    icon: PictIcon(ok ? Pict.checkSmall : Pict.lock, size: 9, color: ok ? const Color(0xFFB8FFE0) : K.hpText)),
            ]),
          ])),
          if (c.lockedLoot != null)
            Positioned(right: 0, top: 4, child: Column(children: [
              Opacity(opacity: .75, child: SizedBox(width: 34, height: 34, child: Stack(children: [
                Positioned.fill(child: KitImage(Art.ui('kit/rarity/rarity_earth'))),
                Positioned(left: 6, top: 6, width: 22, height: 22, child: KitImage(Art.ui(c.lockedIcon))),
              ]))),
              const SizedBox(height: 2),
              Text(c.lockedLoot!, style: nunito(9, color: K.dim, height: 1)),
            ])),
        ]))),
      );

  Widget _pools(L10n t, DungeonVm vm) {
    final kw = labelColumnWidth(context, [t.dnHp, t.dnQi]);
    Widget row(String k, Color kc, double v, double mx, BarTone tone, String warn) {
      final pct = mx <= 0 ? 0 : (v / mx * 100).round();
      final low = pct < 70;
      return Row(children: [
        SizedBox(width: kw, child: St.thin(k, size: 11, color: kc)),
        const SizedBox(width: 6),
        Expanded(child: KitBar(mx <= 0 ? 0 : v / mx, tone: tone, height: 6)),
        const SizedBox(width: 6),
        SizedBox(width: 88, child: St.thin('${fmtNum(v)} / ${fmtNum(mx)}', size: 11, align: TextAlign.right)),
        const SizedBox(width: 6),
        KitMini(low ? '$pct% · $warn' : '$pct%', tone: low ? MiniTone.red : MiniTone.jade),
      ]);
    }

    return Semantics(
      label: t.dnPoolsLabel,
      child: DarkBox(
        gradient: DarkBox.panel,
        shadow: DarkBox.panelShadow,
        radius: 11,
        padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          row(t.dnHp, K.hp1, vm.hp, vm.hpMax, BarTone.hp, t.dnTrainFirst),
          const SizedBox(height: 4),
          row(t.dnQi, K.qiText, vm.qi, vm.qiMax, BarTone.qi, t.dnMeditateFirst),
        ]),
      ),
    );
  }

  void _enter(String id, int tier) {
    g.act((s) => s.startDungeon(id, tier), sfx: 'ui_tap');
    if (g.sim.inDungeon) context.go('/');
  }

  void _sweep(String id, int tier) {
    final r = g.sim.sweepDungeon(id, tier: tier);
    g.act((s) {}, sfx: r == null ? 'ui_error' : 'ui_tap');
    if (r != null) context.push('/dungeons/clear');
  }
}

/// Blue motes rising from the floor (`.mote`, rise 5 s).
class _Motes extends StatelessWidget {
  const _Motes();
  @override
  Widget build(BuildContext context) => IgnorePointer(child: Looping(builder: (c, tm) => Stack(clipBehavior: Clip.none, children: [
        for (final (x, y, d) in const [(60.0, 700.0, 0.0), (330.0, 720.0, 1.6), (200.0, 760.0, 3.1)])
          Builder(builder: (_) {
            final r = Kf.rise(tm, 5, d);
            return Positioned(left: x, top: y + r.dy, child: Opacity(opacity: r.opacity.clamp(0.0, 1.0), child: Transform.scale(scale: r.scale,
                child: Container(width: 5, height: 5, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFB8E8FF),
                    boxShadow: [BoxShadow(color: Color(0xE66EB4FF), blurRadius: 8, spreadRadius: 2)])))));
          }),
      ])));
}
