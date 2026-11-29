// F18 Dungeon cleared (design/screens/F18_DungeonClear.dc.html): 通关 seal and run time, three stars
// over the opened jade chest (首通 seal on a first clear), the dungeon ribbon with tier, element and
// modifier, how the stars were earned (waves, under 90 s, over 50% HP), the loot window with the
// modifier applied, the 首通 first-clear card, your pools after the run, entries left, and Again /
// Sweep ×1 / Back to Dungeons.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart' show dungeonWaves;
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/dungeon_vm.dart';
import 'play_common.dart';

class F18DungeonClear extends StatelessWidget {
  final GameController g;
  const F18DungeonClear(this.g, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return ListenableBuilder(listenable: g, builder: (context, _) {
      final r = ClearVm.of(g, t);
      if (r == null) return const SizedBox(width: 390, height: 844, child: Bleed(child: ColoredBox(color: K.page)));
      final live = r.dungeonId != null;
      final entriesLeft = live ? g.sim.dungeonEntriesLeft(r.dungeonId!) : 1;
      return SizedBox(
        width: 390,
        height: 844,
        child: Stack(clipBehavior: Clip.none, children: [
            // full bleed (kit/bleed.dart); the 1176 x 844 layers centred on the stage (cover)
            const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
            for (final layer in ['far', 'mid', 'near'])
              Positioned.fill(child: Bleed(child: KitImage(Art.bg('battle/${r.bg}_$layer'), fit: BoxFit.cover))),
            const Positioned.fill(child: Bleed(child: ColoredBox(color: Color(0x851E1016)))),
            const Positioned(left: 0, right: 0, top: 0, height: 96, child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE6100608), Color(0x00100608)]))))),
            // the treasure glow
            if (r.won) ...[
              Positioned(left: 35, top: 40, child: IgnorePointer(child: Looping(builder: (c, tm) {
                final b = Kf.breathe(tm);
                return Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale,
                    child: const RadialGlow(width: 320, height: 320, colors: [Color(0x8CFFE7A0), Color(0x2EFFD45A), Color(0x00FFD45A)], stops: [0, .55, 1])));
              }))),
              Positioned(left: 95, top: 118, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 24),
                  child: Opacity(opacity: .95, child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 200, height: 200)))))),
              const Positioned.fill(child: _Motes()),
            ],
            // header
            Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => _back(context), semantics: t.dnBackToDungeons)),
            Positioned(left: 60, top: 11, child: Seal(r.won ? '通关' : '秘境', size: 44, fontSize: 17)),
            Positioned(left: 112, top: 22, child: St(r.won ? t.dnCleared : t.dnRunEnded, size: 21)),
            Positioned(right: 14, top: 20, child: Semantics(label: t.dnRunTimeLabel(r.time), child: KitPill(children: [
              const PictIcon(Pict.stopwatch, size: 14, color: K.goldEdge),
              Text(r.time, style: baloo(12, color: K.goldEdge, height: 1.2)),
            ]))),
            // stars
            Positioned(left: 0, right: 0, top: 74, child: Semantics(label: t.dnStarsLabel('${r.stars}'), child: Looping(builder: (c, tm) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 3; i++)
                  Padding(
                    padding: EdgeInsets.only(left: i == 0 ? 0 : 2, bottom: i == 1 ? 0 : 6),
                    child: Transform.translate(offset: Offset(0, Kf.bob(tm - i * .3)),
                        child: KitImage(Art.ui(i < r.stars ? 'kit/map/star_full' : 'kit/map/star_empty'), width: i == 1 ? 56 : 44, height: i == 1 ? 56 : 44,
                            dropShadow: const Offset(0, 3), dropColor: K.shadow50)),
                  ),
              ],
            )))),
            // the chest
            Positioned(left: 120, top: 142, child: Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm, 3.2)),
                child: KitImage(Art.ui(r.won ? 'kit/rewards/chest_jade_open' : 'kit/rewards/chest_wood'), width: 150, height: 150,
                    dropShadow: const Offset(0, 6), dropColor: K.shadow)))),
            if (r.first) const Positioned(left: 250, top: 150, child: Seal('首通', size: 40, fontSize: 15, angle: 10)),
            // which dungeon
            Positioned(left: 30, width: 330, top: 292, child: KitRibbon(r.name, width: 330, fontSize: 14.5)),
            Positioned(left: 0, right: 0, top: 344, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              KitMini(t.dnTier(r.tier), tone: MiniTone.gold),
              const SizedBox(width: 6),
              for (final e in r.elems) ...[KitImage(e, width: 18, height: 18), const SizedBox(width: 6)],
              KitMini(r.mod, tone: MiniTone.red, icon: const PictIcon(Pict.bolt, size: 9, color: K.hpText)),
            ])),
            // how the stars were earned
            Positioned(left: 30, width: 330, top: 372, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _stat(r.waves > dungeonWaves ? t.dnWavesBoss('$dungeonWaves') : t.dnWavesOf('${r.waves}', '$dungeonWaves'), t.dnWaves, K.jadeBar1),
              _stat(r.time, t.dnUnder90, K.goldEdge),
              _stat(r.hp, t.dnOverHalf, K.hp1),
            ])),
            // loot
            Positioned(left: 14, top: 420, width: 362, height: 166, child: KitWindow(child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, top: -4, child: St(t.dnLoot, size: 13, color: K.goldEdge)),
              Positioned(right: 0, top: -2, child: Text(r.mod.split(' · ').last == r.mod ? '' : t.dnApplied(r.mod.split(' · ').last),
                  style: nunito(10, color: K.muted, height: 1.2))),
              Positioned(left: 10, right: 10, top: 36, child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final it in r.loot) _item(it),
              ])),
            ]))),
            // first clear
            if (r.first)
              Positioned(left: 14, top: 598, width: 362, height: 64, child: Semantics(label: t.dnFirstClearLabel(r.tier), child: DarkBox(
                gradient: DarkBox.panel,
                border: K.goldRim,
                radius: 11,
                shadow: const [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1),
                  BoxShadow(color: Color(0x59FFD45A), blurRadius: 16)],
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(children: [
                  const Seal('首通', size: 36, fontSize: 13),
                  const SizedBox(width: 10),
                  Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    St.thin(t.dnFirstClearTier(r.tier), size: 12, color: K.goldEdge),
                    const SizedBox(height: 3),
                    Text.rich(TextSpan(style: nunito(10.5, color: K.muted, height: 1.15), children: [
                      TextSpan(text: '${t.dnGuaranteedRare} '),
                      TextSpan(text: r.firstItem ?? '', style: const TextStyle(color: Color(0xFFB8FFE0), fontWeight: FontWeight.w800)),
                    ])),
                  ])),
                  const SizedBox(width: 10),
                  KitPill(height: 28, children: [KitImage(Art.ui('hub/cur_jade'), width: 22, height: 22), Text('+${r.jade}', style: baloo(14, color: K.goldEdge, height: 1.2))]),
                ]),
              ))),
            // pools after the run
            Positioned(left: 14, top: 672, width: 362, child: Semantics(label: t.dnPoolsAfter, child: Row(children: [
              St.thin(t.dnAfterRun, size: 10.5, color: K.muted),
              const SizedBox(width: 8),
              St.thin(t.dnHp, size: 10.5, color: K.hp1),
              const SizedBox(width: 8),
              Expanded(child: KitBar(r.hpShare, tone: BarTone.hp, height: 4)),
              const SizedBox(width: 8),
              St.thin('${(r.hpShare * 100).round()}%', size: 10.5),
              const SizedBox(width: 12),
              St.thin(t.dnQi, size: 10.5, color: K.qiText),
              const SizedBox(width: 8),
              Expanded(child: KitBar(r.qiShare, tone: BarTone.qi, height: 4)),
              const SizedBox(width: 8),
              St.thin('${(r.qiShare * 100).round()}%', size: 10.5),
            ]))),
            // entries
            Positioned(left: 14, top: 702, width: 362, child: Row(children: [
              Semantics(label: t.dnEntriesLeft('$entriesLeft', '3'), child: Beads(math.min(3, entriesLeft), size: 14)),
              const SizedBox(width: 8),
              St.thin(t.dnLeft(live ? '$entriesLeft/3' : r.entries), size: 11, color: K.goldEdge),
              const Spacer(),
              Text(t.dnSweepNote, style: nunito(10, color: K.dim, height: 1.2)),
            ])),
            // actions
            Positioned(left: 14, top: 726, width: 362, child: Row(children: [
              Expanded(child: KitButton(
                tone: BtnTone.red,
                height: 54,
                onTap: !live ? () => soon(context, g, r.name) : entriesLeft > 0 ? () => _again(context, r) : null,
                semantics: t.dnAgainLabel,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const PictIcon(Pict.retry, size: 18, color: K.white),
                  const SizedBox(width: 6),
                  St(t.dnAgain, size: 17),
                  const SizedBox(width: 5),
                  St.thin(t.dnOneEntry, size: 10.5, color: K.hpText),
                ]),
              )),
              const SizedBox(width: 10),
              Expanded(child: KitButton(
                tone: BtnTone.primary,
                height: 54,
                onTap: !live ? () => soon(context, g, r.name) : entriesLeft > 0 && r.stars > 0 ? () => _sweep(r) : null,
                semantics: t.dnSweepOnce(r.tier),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const PictIcon(Pict.sweep, size: 18, color: K.white, strokeWidth: 2.6),
                  const SizedBox(width: 6),
                  St(t.dnSweep, size: 17),
                  const SizedBox(width: 5),
                  St.thin('×1', size: 12, color: K.jade1),
                ]),
              )),
            ])),
            Positioned(left: 104, top: 790, width: 182, child: KitButton(
              tone: BtnTone.dark,
              height: 46,
              onTap: () => _back(context),
              semantics: t.dnBackToDungeons,
              child: St(t.dnBackToDungeons, size: 14, color: K.goldEdge),
            )),
          ]),
      );
    });
  }

  Widget _stat(String v, String k, Color c) => SizedBox(width: 100, child: Column(children: [
        FittedBox(fit: BoxFit.scaleDown, child: St(v, size: 17, color: c)), // "58% Khí huyết" is wider than the column
        const SizedBox(height: 2),
        Text(k.toUpperCase(), maxLines: 1, style: baloo(9.5, color: K.muted, spacing: 1, height: 1.1).copyWith(shadows: KOutline.thin)),
      ]));

  Widget _item(ClearItem it) {
    Widget slot = SizedBox(width: 60, height: 60, child: Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: KitImage(it.frame)),
      Positioned(left: 10.2, top: 10.2, width: 39.6, height: 39.6, child: KitImage(it.icon)),
      Positioned(right: -4, bottom: -4, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(color: K.rose, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5)),
        child: Text(it.count, style: baloo(11, color: K.cream, height: 16 / 11)),
      )),
    ]));
    if (it.isNew) {
      final s = slot;
      slot = Looping(builder: (c, tm) => DecoratedBox(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), boxShadow: [
              BoxShadow(color: const Color(0xB3FFE7A0).withValues(alpha: .45 + .55 * Kf.wave(tm, 2.2)), spreadRadius: 5),
              BoxShadow(color: const Color(0xF2FFD45A).withValues(alpha: .45 + .55 * Kf.wave(tm, 2.2)), blurRadius: 14, spreadRadius: 3),
            ]),
            child: s,
          ));
    }
    return SizedBox(width: 74, child: Column(children: [
      slot,
      const SizedBox(height: 5),
      Text(it.name, textAlign: TextAlign.center, maxLines: 2, style: nunito(9.5, color: K.cream, height: 1.1)),
    ]));
  }

  void _back(BuildContext context) {
    g.audio.sfx('ui_tap');
    context.canPop() ? context.pop() : context.go('/dungeons');
  }

  void _again(BuildContext context, ClearVm r) {
    g.act((s) => s.startDungeon(r.dungeonId!, r.tierIndex), sfx: 'ui_tap');
    if (g.sim.inDungeon) context.go('/');
  }

  void _sweep(ClearVm r) => g.act((s) => s.sweepDungeon(r.dungeonId!, tier: r.tierIndex), sfx: 'ui_tap');
}

class _Motes extends StatelessWidget {
  const _Motes();
  @override
  Widget build(BuildContext context) => IgnorePointer(child: Looping(builder: (c, tm) => Stack(clipBehavior: Clip.none, children: [
        for (final (x, y, d) in const [(120.0, 330.0, 0.0), (250.0, 340.0, 1.1), (190.0, 350.0, 2.2), (290.0, 320.0, 3.3), (90.0, 300.0, 4.0)])
          Builder(builder: (_) {
            final r = Kf.rise(tm, 4.5, d);
            return Positioned(left: x, top: y + r.dy, child: Opacity(opacity: r.opacity.clamp(0.0, 1.0), child: Transform.scale(scale: r.scale,
                child: Container(width: 5, height: 5, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFF0B8),
                    boxShadow: [BoxShadow(color: Color(0xE6FFE08A), blurRadius: 8, spreadRadius: 2)])))));
          }),
      ])));
}
