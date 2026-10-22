// F22 Tribulation · the fight: a 1:1 port of design/screens/F22_TribulationFight.dc.html. A short
// auto-sim (Sim.trib): the strike rail, the bolt landing on the hero with the damage and its resist
// sources, the hero HUD (HP with the last strike's ghost and the Healing Pill line, Qi), the survival
// panel (strikes to come, where HP ends), and the Healing Pill. Widget animation (M1-PLAN §2.8 allows
// it), driven by the sim's strike timer so a paused sim freezes the frame.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../vm/modal_vm.dart';
import 'f21_tribulation.dart';
import 'modal_common.dart';
import 'modal_queue.dart';

class F22TribulationFight extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F22TribulationFight(this.g, this.e, {super.key});

  static const _cycle = 1.6; // the board's strike animation (s)

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sim = g.sim, s = g.state;
    final f = sim.trib;
    final result = e.d['result'] as String?;
    final def = f?.def ?? tribulations[e.d['id'] ?? s.tribPending ?? 'trib1']!;
    final n = def.strikes;
    // strikes landed and seconds since the last one
    final landed = f?.strike ?? (result == 'won' ? n : (e.d['strike'] as int? ?? 0));
    double since;
    if (f != null) {
      since = landed == 0 ? -1 : tribStrikeSeconds - f.timer;
    } else {
      since = (DateTime.now().millisecondsSinceEpoch - ((e.d['resultAt'] as int?) ?? 0)) / 1000;
    }
    final landing = landed > 0 && since >= 0 && since < _cycle;
    final k = landing ? since / _cycle : 0.0;
    final shown = landing ? landed : math.min(n, landed + 1); // the strike in the title
    final lastDmg = f != null && f.damage.isNotEmpty ? f.damage.last : (e.d['lastDamage'] as num?)?.toDouble() ?? 0;
    final ward = f?.ward ?? false;
    final resist = tribResistParts(t, sim, ward);
    final hpMax = sim.hpMaxEff;
    final hp = math.max(0.0, s.hp);
    final ghost = landing ? math.min(hpMax, hp + lastDmg) : hp;
    final thr = sim.healPillThreshold;
    final healN = sim.count(healingPill);
    final heal = healingPillRestore * hpMax;
    // expected path of the strikes to come (heals included)
    final rest = <double>[];
    var end = hp, pills = healN;
    var falls = false;
    for (var i = landed; i < n; i++) {
      end -= sim.tribStrikeDamage(def, i, ward: ward);
      if (end <= 0) {
        falls = true;
        end = 0;
        rest.add(0);
        break;
      }
      rest.add(end);
      if (i < n - 1 && pills > 0 && end < thr * hpMax) {
        end = math.min(hpMax, end + heal);
        pills--;
      }
    }
    final restDmg = [for (var i = landed; i < n; i++) sim.tribStrikeDamage(def, i, ward: ward)].fold(0.0, (a, b) => a + b);
    final into = realmAt(def.intoRealm), from = realmAt(def.intoRealm - 1);
    final (look: hero, box: heroBox) = modalHero(sim, 'battle', const Rect.fromLTWH(118, 380, 154, 231)); // realm robe + dye
    final shake = landing && k < .5 ? _shake(k / .5) : Offset.zero;

    if (result == 'won' && since > 2.6) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (g.modals.entries.contains(e)) {
          g.modals.closeBoards({'F21', 'F22'});
          g.act((_) {});
        }
      });
    }

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {},
            child: KitImage(Art.bg('grounds/ground06_thunderstruck_summit'), fit: BoxFit.cover, alignment: Alignment.topCenter))),
        const Positioned.fill(child: IgnorePointer(child: ColoredBox(color: Color(0x80100820)))),
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => Stack(children: [
              ...rainStreaks(tm, const [(24, 60, 0), (70, 30, .3), (330, 50, .15), (360, 90, .6), (40, 300, .45), (350, 330, .8)], .9, 360, 30),
            ])))),

        // the strike
        if (landing) ...[
          Positioned(left: 150, top: 30, width: 120, height: 300, child: IgnorePointer(child: Opacity(opacity: .55 * _strikeOp(((since - .2) / _cycle) % 1),
              child: Transform.rotate(angle: 18 * math.pi / 180, child: Transform.flip(flipX: true,
                  child: KitImage(Art.ui('kit/vfx/fx_lightning'), width: 120, height: 300)))))),
          Positioned(left: 98, top: -30, width: 196, height: 490, child: IgnorePointer(child: Opacity(opacity: _strikeOp(k), child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: ImageFilteredGlow(path: Art.ui('kit/vfx/fx_lightning'), color: const Color(0xF2C8B4FF), sigma: 9, width: 196, height: 490)),
            KitImage(Art.ui('kit/vfx/fx_lightning'), width: 196, height: 490),
          ])))),
          Positioned(left: 115, top: 316, child: IgnorePointer(child: Builder(builder: (_) {
            final b = Kf.breathe(since, _cycle);
            return Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale, child: KitImage(Art.ui('kit/vfx/fx_glow'), width: 160, height: 160)));
          }))),
          Positioned(left: 95, top: 300, child: IgnorePointer(child: Opacity(opacity: (1 - k).clamp(0.0, 1.0),
              child: Transform.scale(scale: .3 + 1.3 * Kf.easeOut(k), child: KitImage(Art.ui('kit/vfx/fx_ring'), width: 200, height: 200))))),
          for (final sp in const [(92.0, 356.0, 28.0, .1), (268.0, 338.0, 22.0, .4), (240.0, 420.0, 18.0, .7), (120.0, 440.0, 20.0, .25)])
            Positioned(left: sp.$1, top: sp.$2, child: IgnorePointer(child: Builder(builder: (_) {
              final tw = Kf.twinkle(since, _cycle, sp.$4);
              return Opacity(opacity: tw.opacity, child: Transform.scale(scale: tw.scale, child: KitImage(Art.ui('kit/vfx/fx_spark'), width: sp.$3, height: sp.$3)));
            }))),
        ],
        Positioned(left: 70, top: 548, child: IgnorePointer(child: KitImage(Art.ui('kit/vfx/fx_smoke'), width: 90, height: 90, opacity: .55))),
        Positioned(left: 236, top: 560, child: IgnorePointer(child: Transform.flip(flipX: true,
            child: KitImage(Art.ui('kit/vfx/fx_smoke'), width: 70, height: 70, opacity: .45)))),
        // whiteout + vignette
        Positioned.fill(child: IgnorePointer(child: Opacity(opacity: landing ? _whiteOp(k) : .18, child: const DecoratedBox(decoration: BoxDecoration(
            gradient: RadialGradient(center: Alignment(0, -.2), radius: .9, colors: [Color(0xF2ECE4FF), Color(0x40ECE4FF), Color(0x00ECE4FF)], stops: [0, .4, .7])))))),
        const Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
            gradient: RadialGradient(center: Alignment(0, -.1), radius: .95, colors: [Color(0x00000000), Color(0x00000000), Color(0xBF0A0414)], stops: [0, .4, 1]))))),

        // the cultivator braces
        const Positioned(left: 118, top: 596, child: IgnorePointer(child: RadialGlow(width: 154, height: 18, colors: [Color(0xBF0A0414), Color(0x000A0414)]))),
        Positioned.fromRect(rect: heroBox.shift(shake), child: IgnorePointer(child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: ImageFilteredGlow(path: hero.path, color: const Color(0xCCECE4FF), sigma: 8, width: heroBox.width, height: heroBox.height,
              fit: BoxFit.contain, alignment: Alignment.bottomCenter)),
          KitImage(hero.path, width: heroBox.width, height: heroBox.height, filter: _brightness(1.15), fit: BoxFit.contain, alignment: Alignment.bottomCenter, semanticLabel: t.f22HeroLabel(s.name, '$shown')),
        ]))),
        if (landing && lastDmg > 0)
          Positioned(left: 0, right: 0, top: 296 + _dmgDy(k), child: IgnorePointer(child: Opacity(opacity: _dmgOp(k), child: Transform.scale(scale: _dmgScale(k),
              child: St('−${fmtInt(lastDmg)}', size: 36, color: K.karma1, align: TextAlign.center))))),
        if (resist.isNotEmpty)
          for (final (i, r) in resist.entries.toList().reversed.indexed)
            Positioned(left: i == 0 && ward ? 258 : 40, top: i == 0 && ward ? 470 : 500, child: _resistChip('${r.key} −${pct(r.value)}', i == 0 && ward)),

        // strike rail
        Positioned(left: 14, right: 14, top: 14, height: 56, child: Semantics(label: t.f22StrikeOf('$shown', '$n'), child: Row(
          mainAxisAlignment: n > 1 ? MainAxisAlignment.spaceBetween : MainAxisAlignment.center,
          children: [
            for (var i = 0; i < n; i++)
              _medal(i < landed - (landing ? 1 : 0) ? 0 : i == shown - 1 ? 1 : 2, since, last: i == n - 1 && def.lastStrikeMult > 1, mult: def.lastStrikeMult),
          ],
        ))),
        Positioned(left: 14, right: 14, top: 72, child: Row(children: [
          Text.rich(TextSpan(style: baloo(15, color: K.karma1).copyWith(shadows: KOutline.st), children: [
            TextSpan(text: t.f22Strike),
            TextSpan(text: ' $shown ', style: const TextStyle(color: K.gold1, fontSize: 20)),
            TextSpan(text: t.f22Of('$n')),
          ])),
          const Spacer(),
          St.thin('${def.name} · ${def.numeral}', size: 11, color: const Color(0xFFC9B8FF)),
        ])),

        // hero HUD
        Positioned(left: 14, top: 614, child: Semantics(label: t.f22HudLabel(s.name, fmtNum(hp), fmtNum(hpMax), pct(s.qiMax <= 0 ? 0 : s.qi / s.qiMax)), child: RimPanel(
          width: 362,
          height: 92,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xF03A190C), Color(0xF01A0804)]),
          rim: K.roseRim,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.rose, width: 1.5),
                    gradient: const RadialGradient(center: Alignment(-.3, -.4), radius: .8, colors: [K.goldEdge, K.gold3, K.roseRim], stops: [0, .6, 1])),
                child: Text(realmAt(s.realm).hanzi.characters.first, style: brush(13, color: K.rose)),
              ),
              const SizedBox(width: 6),
              St(s.name, size: 13),
              const SizedBox(width: 6),
              St.thin('${realmShortLevel(from.index, 9)} → ${into.id}', size: 10.5, color: K.goldEdge),
              const Spacer(),
              St(fmtNum(hp), size: 14, color: K.hp1),
              const SizedBox(width: 4),
              St.thin('/ ${fmtNum(hpMax)}', size: 11, color: K.muted),
            ]),
            SizedBox(height: 20, child: _hpBar(hp / hpMax, ghost / hpMax, thr)),
            Row(children: [
              Expanded(child: KitBar(s.qiMax <= 0 ? 0 : s.qi / s.qiMax, tone: BarTone.qi, height: 7)),
              const SizedBox(width: 6),
              St.thin(t.f22Qi(pct(s.qiMax <= 0 ? 0 : s.qi / s.qiMax)), size: 10, color: K.qiText),
              const SizedBox(width: 12),
              St.thin(t.f22HealAuto(pct(thr)), size: 10, color: K.muted),
            ]),
          ]),
        ))),

        // survival meter (or the result)
        Positioned(left: 14, top: 716, child: RimPanel(
          width: 362,
          height: 74,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xF01A1028), Color(0xF010081C)]),
          rim: K.vio2,
          child: result == 'lost'
              ? _lost(t, def)
              : result == 'won'
                  ? Center(child: St(t.f22Won(into.name), size: 18, color: K.jadeBar1, align: TextAlign.center))
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Row(children: [
                        St.thin(t.f22Survival, size: 12, color: K.karma1),
                        const SizedBox(width: 6),
                        KitMini(falls ? t.f22AtRisk : t.f22OnTrack, tone: falls ? MiniTone.red : MiniTone.jade),
                        const Spacer(),
                        if (landed < n)
                          RichLine(t.f22Rest(landed + 1 == n ? '$n' : '${landed + 1}–$n', '−${restDmg >= 1e4 ? fmtNum(restDmg) : fmtInt(restDmg)}',
                              def.lastStrikeMult > 1 ? t.f22LastX('×${def.lastStrikeMult.toStringAsFixed(0)}') : ''),
                              style: nunito(10, color: K.muted, height: 1.2)),
                      ]),
                      _survBar(hp / hpMax, end / hpMax, [for (final r in rest) r / hpMax]),
                      Row(children: [
                        Text(falls ? t.f22Falls : t.f22Ends(fmtNum(end)), style: nunito(10, color: falls ? K.hp1 : K.jadeBar1, height: 1.2)),
                        const Spacer(),
                        if (healN > 0) Text(t.f22HealFires(pct(thr), fmtNum(heal)), style: nunito(10, color: K.tanDim2, height: 1.2)),
                      ]),
                    ]),
        )),

        // the healing pill
        Positioned(left: 316, top: 540, child: Pressable(
          onTap: f != null && healN > 0 && hp < hpMax ? () => g.act((sm) => sm.tribHeal(), sfx: 'ui_tap') : null,
          semantics: t.f22HealLabel('$healN', pct(thr)),
          child: SizedBox(width: 58, height: 62, child: Stack(clipBehavior: Clip.none, children: [
            TopCountSlot(frame: Art.ui('kit/rarity/rarity_spirit'), icon: itemIcon(healingPill), size: 58, count: '$healN', countBottom: true, dim: healN == 0),
            Positioned(left: 0, right: 0, bottom: -6, child: St.thin('+${fmtNum(heal)}', size: 9.5, color: K.jade1, align: TextAlign.center)),
          ])),
        )),
        Positioned(left: 14, width: 362, top: 804, child: Text(t.f22Footer(_ordinal(t, n), into.name), textAlign: TextAlign.center,
            style: nunito(10, color: K.tanDim2, height: 1.25))),
      ]),
    );
  }

  String _ordinal(L10n t, int n) => t.mOrdinal('$n');

  Widget _lost(L10n t, TribulationDef def) => Row(children: [
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          St(t.f22Lost, size: 15, color: K.hp1),
          const SizedBox(height: 4),
          Text(t.f22LostSub(fmtClock(g.state.tribCooldown)), style: nunito(10.5, color: K.muted, height: 1.2)),
        ])),
        KitButton(label: t.mBack, tone: BtnTone.dark, width: 92, height: 44, fontSize: 14, onTap: () => closeModal(g, e)),
      ]);

  Widget _medal(int state, double since, {bool last = false, double mult = 1}) {
    // 0 done (violet, tick), 1 now (gold, breathing), 2 waiting (dark violet)
    final grad = switch (state) {
      0 => const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [K.karma1, K.karma2, K.karma3], stops: [0, .55, 1]),
      1 => const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [K.white, K.goldEdge, K.goldDeep], stops: [0, .45, 1]),
      _ => const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [Color(0xFF6A5A90), Color(0xFF3A2A5A), Color(0xFF1A1030)], stops: [0, .6, 1]),
    };
    Widget m = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: grad, border: Border.all(color: K.rose, width: 2.5), boxShadow: [
        const BoxShadow(color: K.shadow, offset: Offset(0, 3)),
        if (state == 1) const BoxShadow(color: Color(0xFFFFECA0), blurRadius: 18),
      ]),
      child: Stack(alignment: Alignment.center, children: [
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(
            color: state == 2 ? const Color(0x8CC9B8FF) : state == 1 ? const Color(0xF2FFF6D6) : const Color(0xD9FFF6D6), width: 2)))),
        if (state == 0)
          CustomPaint(size: const Size.square(16), painter: MGlyphPainter(MGlyph.tick, stroke: 4))
        else
          KitImage(Art.ui('kit/vfx/fx_lightning'), width: 14, height: 34, opacity: state == 2 ? .6 : 1),
      ]),
    );
    if (state == 1) {
      final still = m;
      m = Looping(builder: (c, tm) {
        final b = Kf.breathe(tm, _cycle);
        return Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale, child: still));
      });
    }
    return SizedBox(width: 40, height: 40, child: Stack(clipBehavior: Clip.none, children: [
      m,
      if (last) Positioned(right: -3, top: -9, child: KitMini('×${mult.toStringAsFixed(0)}', tone: MiniTone.gold)),
    ]));
  }

  Widget _resistChip(String text, bool violet) => Container(
        padding: const EdgeInsets.fromLTRB(7, 3, 7, 3),
        decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8),
            border: Border.all(color: violet ? K.vio2 : K.goldRim, width: 1.5), boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
        child: St.thin(text, size: 10, color: violet ? K.vioText : K.hpText),
      );

  Widget _hpBar(double now, double ghost, double tick) => LayoutBuilder(builder: (c, box) {
        final w = box.maxWidth;
        return Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Container(
            decoration: BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(7), border: Border.all(color: K.goldRim, width: 2),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
            child: ClipRRect(borderRadius: BorderRadius.circular(5), child: LayoutBuilder(builder: (c, b) => Stack(children: [
                  Positioned(left: 0, top: 0, bottom: 0, width: b.maxWidth * ghost.clamp(0.0, 1.0),
                      child: DecoratedBox(decoration: BoxDecoration(color: const Color(0x59F0786E), borderRadius: BorderRadius.circular(5)))),
                  Positioned(left: 0, top: 0, bottom: 0, width: b.maxWidth * now.clamp(0.0, 1.0),
                      child: DecoratedBox(decoration: BoxDecoration(gradient: KGrad.hpBar, borderRadius: BorderRadius.circular(5)))),
                ]))),
          )),
          Positioned(left: 2 + (w - 4) * tick - 1, top: 0, bottom: 0, width: 2,
              child: const DecoratedBox(decoration: BoxDecoration(color: K.cream, boxShadow: [BoxShadow(color: K.rose, spreadRadius: 1)]))),
        ]);
      });

  Widget _survBar(double now, double end, List<double> after) => SizedBox(height: 18, child: LayoutBuilder(builder: (c, box) {
        final w = box.maxWidth - 4;
        final lo = math.min(end, now).clamp(0.0, 1.0), hi = now.clamp(0.0, 1.0);
        return Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, right: 0, top: 2, height: 14, child: Container(
            decoration: BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(7), border: Border.all(color: K.goldRim, width: 2),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
            child: ClipRRect(borderRadius: BorderRadius.circular(5), child: Stack(children: [
              Positioned(left: 0, top: 0, bottom: 0, width: w * hi,
                  child: DecoratedBox(decoration: BoxDecoration(gradient: KGrad.hpBar, borderRadius: BorderRadius.circular(5)))),
              Positioned(left: w * lo, top: 0, bottom: 0, width: w * (hi - lo), child: CustomPaint(painter: _ProjStripes())),
            ])),
          )),
          for (final (i, a) in after.indexed)
            Positioned(left: 2 + w * a.clamp(0.0, 1.0) - (i == after.length - 1 ? 7 : 5), top: i == after.length - 1 ? -6 : -4,
                width: i == after.length - 1 ? 14 : 10, height: i == after.length - 1 ? 30 : 26,
                child: KitImage(Art.ui('kit/vfx/fx_lightning'), fit: BoxFit.contain)),
          Positioned(left: 2 + w * end.clamp(0.0, 1.0) - 1.5, top: -3, bottom: -3, width: 3, child: const DecoratedBox(decoration: BoxDecoration(
              color: K.jadeBar1, boxShadow: [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: Color(0xE69AFFD8), blurRadius: 8)]))),
        ]);
      }));

  // ---- keyframes of the board (1.6 s cycle)
  /// @keyframes strike: 0 1, 6% .35, 12% 1, 18% .6, 24% 1.
  static double _strikeOp(double k) {
    final p = k * 100;
    double lerp(double a, double b, double x) => a + (b - a) * x;
    if (p < 6) return lerp(1, .35, p / 6);
    if (p < 12) return lerp(.35, 1, (p - 6) / 6);
    if (p < 18) return lerp(1, .6, (p - 12) / 6);
    if (p < 24) return lerp(.6, 1, (p - 18) / 6);
    return 1;
  }

  /// @keyframes whiteout: .18, 8% .6, 14% .1, 20% .4, 30% .18.
  static double _whiteOp(double k) {
    final p = k * 100;
    double lerp(double a, double b, double x) => a + (b - a) * x;
    if (p < 8) return lerp(.18, .6, p / 8);
    if (p < 14) return lerp(.6, .1, (p - 8) / 6);
    if (p < 20) return lerp(.1, .4, (p - 14) / 6);
    if (p < 30) return lerp(.4, .18, (p - 20) / 10);
    return .18;
  }

  /// @keyframes dmg: 0 (y 10, .7, 0), 15% (0, 1.15, 1), 30% (-4, 1), 100% (-54, 1, 0).
  static double _dmgDy(double k) => k < .15 ? 10 * (1 - k / .15) : k < .3 ? -4 * (k - .15) / .15 : -4 - 50 * (k - .3) / .7;
  static double _dmgScale(double k) => k < .15 ? .7 + .45 * k / .15 : k < .3 ? 1.15 - .15 * (k - .15) / .15 : 1;
  static double _dmgOp(double k) => k < .15 ? k / .15 : 1 - (k - .3).clamp(0, .7) / .7;

  /// @keyframes shake over the first half of the cycle.
  static Offset _shake(double k) {
    const pts = [Offset.zero, Offset(-5, 2), Offset(4, -3), Offset(-3, 1), Offset(2, -1), Offset.zero];
    final x = (k * 5).clamp(0.0, 4.999);
    final i = x.floor();
    return Offset.lerp(pts[i], pts[i + 1], x - i)!;
  }

  static ColorFilter _brightness(double b) => ColorFilter.matrix(<double>[b, 0, 0, 0, 0, 0, b, 0, 0, 0, 0, 0, b, 0, 0, 0, 0, 0, 1, 0]);
}

class _ProjStripes extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    // repeating-linear-gradient(135deg, rgba(201,184,255,.55) 0 4px, rgba(201,184,255,.15) 4px 8px)
    c.clipRect(Offset.zero & s);
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0x26C9B8FF));
    final p = Paint()..color = const Color(0x8CC9B8FF);
    const step = 8 * 1.4142, w = 4 * 1.4142;
    for (double x = -s.height; x < s.width + s.height; x += step) {
      c.drawPath(Path()..moveTo(x, 0)..lineTo(x + w, 0)..lineTo(x + w + s.height, s.height)..lineTo(x + s.height, s.height)..close(), p);
    }
  }

  @override
  bool shouldRepaint(_ProjStripes o) => false;
}
