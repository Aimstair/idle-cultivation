// F21 Heavenly Tribulation (pre-fight): a 1:1 port of design/screens/F21_Tribulation.dc.html. The
// storm gathers over Thunderstruck Summit: the storm eye with the strike count, Heaven asks vs yours,
// the current pools (the fight uses them as they are), the survival estimate from current HP and at
// full HP, Face the Heavens, Postpone & refill (a one-tap Routine) and the Healing Pill.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/rewarded_ad.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../vm/modal_vm.dart';
import 'modal_common.dart';
import 'modal_queue.dart';

class F21Tribulation extends StatefulWidget {
  final GameController g;
  final ModalEntry e;
  const F21Tribulation(this.g, this.e, {super.key});
  @override
  State<F21Tribulation> createState() => _F21State();
}

class _F21State extends State<F21Tribulation> {
  GameController get g => widget.g;
  TribulationPreview? _p;
  String _key = '';

  /// The preview runs a small Monte Carlo: recompute only when its inputs move.
  TribulationPreview? get preview {
    final s = g.state, sim = g.sim;
    final k = '${s.tribPending}|${(s.hp / (50 * Balance.unit)).round()}|${sim.hpMaxEff.round()}|${sim.count(healingPill)}|${sim.count(lightningWardPill)}|${sim.def.round()}'
        '|${sim.count(heartDemonWardPill)}|${sim.atk.round()}|${(s.qi / math.max(1, s.qiMax) * 50).round()}';
    if (k != _key) {
      _key = k;
      _p = sim.tribulationPreview();
    }
    return _p;
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sim = g.sim, s = g.state;
    final p = preview;
    if (p == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => closeModal(g, widget.e));
      return const SizedBox();
    }
    final d = p.def;
    final into = realmAt(d.intoRealm), from = realmAt(d.intoRealm - 1);
    // the current realm robe and dye (vm/hero_look.dart) where the board stands the Golden Core robe
    final (look: hero, box: heroBox) = modalHero(sim, 'stand', const Rect.fromLTWH(140, 228, 110, 165), refPose: 'golden_core');
    final cool = p.cooldown > 0;
    final healN = p.healingPills;
    final first = !s.tribCleared.contains(d.id);
    final ok = [p.maxHp >= p.recHp, p.defense >= p.recDef, p.resist >= p.recResist - 1e-9];
    // body stages fold into one part once there are two or more (Tribulation III: four parts would not fit)
    final stageNames = {for (final b in bodyStages) b.name};
    final stageParts = p.resistParts.entries.where((r) => stageNames.contains(r.key)).toList();
    final resistLine = [
      if (stageParts.length >= 2) t.tribResistStages('${stageParts.length}', pct(stageParts.fold(0.0, (a, r) => a + r.value))),
      for (final r in p.resistParts.entries)
        if (stageParts.length < 2 || !stageNames.contains(r.key)) '${r.key} ${pct(r.value)}',
    ].join(' + ');
    final m = p.mirror; // Tribulation IV, the Heart Demon Trial

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        // full bleed (kit/bleed.dart)
        Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {},
            child: Bleed(child: KitImage(Art.bg('grounds/ground06_thunderstruck_summit'), fit: BoxFit.cover, alignment: Alignment.topCenter)))),
        const Positioned.fill(child: IgnorePointer(child: Bleed(child: ColoredBox(color: Color(0x61140A1E))))),
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) {
          // @keyframes flash (7 s): 90% .35, 94% .5
          final k = Kf.phase(tm, 7) * 100;
          final op = k < 88 ? 0.0 : k < 90 ? .35 * (k - 88) / 2 : k < 92 ? .35 * (92 - k) / 2 : k < 94 ? .5 * (k - 92) / 2 : k < 96 ? .5 * (96 - k) / 2 : 0.0;
          return Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Opacity(opacity: op, child: const Bleed(child: ColoredBox(color: Color(0xFFEDE6FF))))),
            ...rainStreaks(tm, const [(30, 80, 0), (90, 40, .4), (300, 60, .2), (350, 30, .7), (200, 20, .9), (250, 90, .55)], 1.1, 340, 26),
          ]);
        }))),
        const Positioned(left: 0, right: 0, top: 0, height: 110, child: IgnorePointer(child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE6100608), Color(0x00100608)])))))),

        // header
        backAt(() => closeModal(g, widget.e), t.mBack),
        Positioned(left: 60, top: 11, child: Seal(t.tribSeal, size: 44, fontSize: 17)),
        Positioned(left: 112, top: 22, child: St(t.tribTitle, size: 20)),
        Positioned(left: 113, right: 14, top: 45, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, // ends 14 px in (es ran off)
            child: St.thin(t.tribSub(d.numeral, d.name, realmShortLevel(from.index, 9), into.name), size: 10.5, color: K.karma1))),

        // the storm eye
        Positioned(left: 55, top: 60, child: Semantics(label: d.mirror ? t.tribDemonEyeLabel : t.tribStrikesLabel('${d.strikes}'),
            child: StormEye(strikes: d.strikes, lastMult: d.lastStrikeMult, label: d.mirror ? t.tribDemonEye : t.tribStrikes,
                glyph: d.mirror ? t.tribDemonGlyph : null))),

        // the cultivator waits on the summit
        Positioned(left: 120, top: 242, child: IgnorePointer(child: Looping(builder: (c, tm) {
          final b = Kf.breathe(tm);
          return Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale,
              child: const RadialGlow(width: 150, height: 150, colors: [Color(0x73FFE7A0), Color(0x00FFE7A0)])));
        }))),
        // the Heart Demon Trial: your own shadow waits beside you (the hero sprite, flipped, tinted)
        if (d.mirror)
          Positioned.fromRect(rect: heroBox.shift(const Offset(64, -6)), child: IgnorePointer(child: Opacity(opacity: .9, child: Transform.flip(flipX: true,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: ImageFilteredGlow(path: hero.path, color: const Color(0xCCC0306A), sigma: 7, width: heroBox.width, height: heroBox.height,
                    fit: BoxFit.contain, alignment: Alignment.bottomCenter)),
                KitImage(hero.path, width: heroBox.width, height: heroBox.height, fit: BoxFit.contain, alignment: Alignment.bottomCenter, filter: mirrorTint),
              ]))))),
        Positioned.fromRect(rect: heroBox, child: KitImage(hero.path, width: heroBox.width, height: heroBox.height, fit: BoxFit.contain, alignment: Alignment.bottomCenter,
            semanticLabel: t.tribHeroLabel(s.name))),
        const Positioned(left: 140, top: 384, child: IgnorePointer(child: RadialGlow(width: 110, height: 14, colors: [Color(0xB30A0414), Color(0x000A0414)]))),
        Positioned(left: 262, top: 292, child: _chip(t.tribRealmBody(realmShortLevel(s.realm, s.level), bodyLevel(t, s.bodyStage, s.bodyLayer)), K.goldEdge, K.goldRim,
            const EdgeInsets.fromLTRB(7, 3, 7, 3))),
        Positioned(left: 24, top: 322, child: _chip(t.tribPending, K.hpText, const Color(0xFFE0533D), const EdgeInsets.fromLTRB(7, 4, 7, 2))),
        // Tribulation III: Paralysis from the 4th strike on
        if (d.paralysisFrom > 0)
          Positioned(left: 14, top: 274, child: Semantics(label: t.tribParalysisLine('${d.paralysisFrom}–${d.strikes}', pct(1 - d.paralysisHeal)),
              child: _paralysisChip(t, d))),

        // Heaven asks
        const Positioned(left: 14, top: 384, child: KitWindow(width: 362, height: 152, child: SizedBox())),
        if (m != null)
          Positioned(left: 36, top: 406, width: 318, child: Semantics(label: t.tribDemonLabel, child: _demon(t, p, m)))
        else
        Positioned(left: 36, top: 406, width: 318, child: Semantics(label: t.tribAsksLabel, child: Column(children: [
          SizedBox(height: 16, child: Row(children: [
            Expanded(child: Text(t.tribAsks.toUpperCase(), style: lbl().copyWith(color: K.white, shadows: KOutline.thin))),
            SizedBox(width: 70, child: Text(t.tribNeeded.toUpperCase(), textAlign: TextAlign.right, style: lbl(color: K.tanDim2, size: 9.5))),
            SizedBox(width: 70, child: Text(t.tribYours.toUpperCase(), textAlign: TextAlign.right, style: lbl(color: K.tanDim2, size: 9.5))),
            const SizedBox(width: 24),
          ])),
          _askRow('kit/rarity/stat_hp', t.tribMaxHp, fmtNum(p.recHp), fmtNum(p.maxHp), ok[0]),
          _askRow('kit/rarity/stat_def', t.chStatDef, fmtNum(p.recDef), fmtNum(p.defense), ok[1]),
          _askRow('kit/status/st_shield', t.tribResist, pct(p.recResist), pct(p.resist), ok[2]),
          SizedBox(height: 17, child: Align(alignment: Alignment.centerLeft, child: Text(
              resistLine.isEmpty ? t.tribDamageOnly(fmtNum(p.totalDamage)) : t.tribResistLine(resistLine, fmtNum(p.totalDamage)),
              maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(9.5, color: K.tanDim2, weight: FontWeight.w800, height: 1)))),
        ]))),

        // current pools
        Positioned(left: 14, top: 544, child: Semantics(label: t.tribPoolsLabel, child: RimPanel(
          width: 362,
          height: 60,
          radius: 11,
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xEB3A190C), Color(0xEB1A0804)]),
          rim: K.roseRim,
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _poolRow(t.mHp, K.hp1, p.hp / math.max(1, p.maxHp), BarTone.hp, '${fmtNum(p.hp)} / ${fmtNum(p.maxHp)}',
                p.hpFull ? null : KitMini(t.tribNotFull, tone: MiniTone.red)),
            _poolRow(t.mQi, K.qiText, p.qi / math.max(1, p.qiMax), BarTone.qi, '${fmtNum(p.qi)} / ${fmtNum(p.qiMax)}',
                p.qi < p.qiMax - 1 ? _cyanMini(t.tribSpentGate) : null),
          ]),
        ))),

        // survival
        Positioned(left: 14, top: 612, child: RimPanel(
          width: 362,
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xF24A1A22), Color(0xF2280A0E)]),
          rim: const Color(0xFFE0533D),
          glow: const [BoxShadow(color: Color(0x59E0533D), blurRadius: 16)],
          child: Row(children: [
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              St(pct(p.survival), size: 26, color: const Color(0xFFFFB09A)),
              const SizedBox(height: 3),
              Text(_rating(t, p.rating).toUpperCase(), style: lbl(color: K.hpText, size: 9.5).copyWith(shadows: KOutline.thin)),
            ]),
            const SizedBox(width: 10),
            Expanded(child: RichLine(p.hpFull ? t.tribSurvivalFull : p.survivalAtFull <= p.survival ? t.tribSurvivalNow : t.tribSurvival(_rating(t, p.ratingAtFull), pct(p.survivalAtFull)),
                style: nunito(11, height: 1.3))),
            if (first) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.fromLTRB(7, 2.5, 7, 2.5),
                decoration: BoxDecoration(color: const Color(0xBF1A0804), borderRadius: BorderRadius.circular(7), border: Border.all(color: K.goldEdge, width: 1.5)),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(t.tribReward, style: baloo(10, color: K.goldEdge, height: 1.2)),
                  // icons over words: the Thunder Essence and Jade icons + their counts
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    KitImage(Art.ui('items/materials/thunder_essence'), width: 14, height: 14),
                    const SizedBox(width: 2),
                    Text('×${d.essence}', style: baloo(10, color: K.cream, height: 1.33)),
                    const SizedBox(width: 6),
                    KitImage(Art.ui('hub/cur_jade'), width: 14, height: 14),
                    const SizedBox(width: 2),
                    Text('×${d.jade}', style: baloo(10, color: K.cream, height: 1.33)),
                  ]),
                ]),
              ),
            ],
          ]),
        )),

        // the hero action
        Positioned(left: 14, top: 684, child: ActionPlaque(
          width: 362,
          height: 64,
          glyph: t.tribSeal,
          glyphSize: 30,
          glyphGap: 4,
          off: cool,
          label: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            St(t.tribFace, size: 20, color: cool ? const Color(0xFFE9E2F0) : K.white),
            const SizedBox(height: 2),
            St.thin(cool ? t.tribRetryIn(fmtClock(p.cooldown)) : t.tribFaceSub(fmtNum(p.hp), _rating(t, p.rating)), size: 10.5, color: K.hpText),
          ]),
          semantics: t.tribFaceLabel,
          onTap: () => _face(cool),
        )),

        // postpone & refill, heal first
        Positioned(left: 14, top: 758, width: 362, child: Row(children: [
          // BtnBox lays the two-line label over the whole plaque (KitButton's 9-slice border leaves it 22 px)
          Expanded(child: BtnBox(
            height: 50,
            tone: BtnTone.dark,
            semantics: t.tribPostponeLabel,
            onTap: () {
              g.modals.closeBoards({'F21'});
              g.act((sm) => sm.postponeTribulation(), sfx: 'ui_tap');
            },
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              CustomPaint(size: const Size.square(20), painter: MGlyphPainter(MGlyph.refresh, color: K.goldEdge, stroke: 2.4)),
              const SizedBox(width: 6),
              Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                St(t.tribPostpone, size: 14, color: K.goldEdge),
                const SizedBox(height: 2),
                St.thin(t.tribPostponeSub, size: 9.5, color: K.muted),
              ]),
            ]),
          )),
          const SizedBox(width: 8),
          Pressable(
            onTap: healN > 0 && p.hp < p.maxHp ? () => g.act((sm) => sm.tribHeal(), sfx: 'ui_tap') : null,
            semantics: t.tribHealLabel('$healN'),
            child: TopCountSlot(frame: Art.ui('kit/rarity/rarity_spirit'), icon: itemIcon(healingPill), size: 50, count: '$healN', countBottom: true,
                dim: healN == 0),
          ),
        ])),
        Positioned(left: 14, width: 362, top: 816, child: Text(t.tribLossRule(fmtClock(g.sim.injuryLength(injuryStackSeconds)).replaceAll(':00', ''), '${(tribRetrySeconds / 60).round()}'),
            textAlign: TextAlign.center, style: nunito(9.5, color: K.tanDim2, height: 1.25))),
      ]),
    );
  }

  String _rating(L10n t, TribRating r) => switch (r) {
        TribRating.low => t.mRatingLow,
        TribRating.fair => t.mRatingFair,
        TribRating.good => t.mRatingGood,
        TribRating.certain => t.mRatingCertain,
      };

  /// "Your heart demon" (Tribulation IV, in Heaven asks' place): you vs the mirror at 90% of your stats
  /// (its HP from your current HP, -25% with a Heart Demon Ward Pill), and how long each side lasts.
  Widget _demon(L10n t, TribulationPreview p, MirrorEstimate m) {
    final win = fmtSecondsApprox(t, m.secondsToWin), fall = fmtSecondsApprox(t, m.secondsToFall);
    final wardOwned = g.sim.count(heartDemonWardPill);
    final line = [
      if (m.ward) t.tribDemonWardOn(pct(heartDemonWardHp)) else if (wardOwned == 0) t.tribDemonWardNone(pct(heartDemonWardHp)),
      t.tribDemonTimes(win ?? t.tribNever, fall ?? t.tribNever),
    ];
    return Column(children: [
      SizedBox(height: 16, child: Row(children: [
        Expanded(child: Text(t.tribDemonAsks.toUpperCase(), style: lbl().copyWith(color: K.white, shadows: KOutline.thin))),
        SizedBox(width: 70, child: Text(t.tribDemonYou.toUpperCase(), textAlign: TextAlign.right, style: lbl(color: K.tanDim2, size: 9.5))),
        SizedBox(width: 70, child: Text(t.tribDemonIt.toUpperCase(), textAlign: TextAlign.right, style: lbl(color: K.tanDim2, size: 9.5))),
        const SizedBox(width: 24),
      ])),
      _vsRow('kit/rarity/stat_hp', t.mHp, fmtNum(p.hp), fmtNum(m.hp), p.hp >= m.hp),
      _vsRow('kit/rarity/stat_atk', t.chStatAtk, fmtNum(g.sim.atk), fmtNum(m.atk), g.sim.atk >= m.atk),
      _vsRow('kit/rarity/stat_def', t.chStatDef, fmtNum(p.defense), fmtNum(m.def), p.defense >= m.def),
      // the ward and the two times on a line each (one line drew at 6 px in id), inside the window's frame
      SizedBox(height: 20, child: Align(alignment: Alignment.centerLeft, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
          child: Text(line.join('\n'), maxLines: 2, style: nunito(9.5, color: K.tanDim2, weight: FontWeight.w800, height: 1.05))))),
    ]);
  }

  /// One "you vs it" row: your number jade when it is ahead, the mirror's in its red-violet.
  Widget _vsRow(String icon, String k, String yours, String its, bool ahead) => SizedBox(height: 24, child: Row(children: [
        KitImage(Art.ui(icon), width: 18, height: 18),
        const SizedBox(width: 6),
        Expanded(child: Text(k, style: nunito(11, color: K.muted, weight: FontWeight.w800, height: 1))),
        SizedBox(width: 70, child: St.thin(yours, size: 13, color: ahead ? K.jadeBar1 : K.hp1, align: TextAlign.right)),
        SizedBox(width: 70, child: St.thin(its, size: 13, color: const Color(0xFFE08AB8), align: TextAlign.right)),
        const SizedBox(width: 6),
        CheckDot(ahead, size: 18, border: 1.5, glyph: 11),
      ]));

  /// Tribulation III: "Strikes 4–9 · Paralysis" / "−20% healing to the end" with the status icon.
  Widget _paralysisChip(L10n t, TribulationDef d) => PlaqueBox(
        height: 36,
        padding: const EdgeInsets.fromLTRB(3, 0, 5, 0),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          KitImage(Art.ui('kit/status/st_weaken'), width: 20, height: 20),
          const SizedBox(width: 5),
          Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            St.thin(t.tribParalysisA('${d.paralysisFrom}–${d.strikes}'), size: 10.5, color: K.vioText),
            St.thin(t.tribParalysisB(pct(1 - d.paralysisHeal)), size: 9.5, color: K.muted),
          ]),
        ]),
      );

  /// A B · hanging plaque chip: rosewood with [color] text for a gold [rim], lacquer red otherwise.
  Widget _chip(String text, Color color, Color rim, EdgeInsets pad) {
    final red = rim != K.goldRim;
    return PlaqueBox(
      tone: red ? ShapeTone.red : ShapeTone.rose,
      height: (pad.vertical + 17).roundToDouble(),
      padding: EdgeInsets.fromLTRB((pad.left - 3).clamp(3.0, 8.0), 0, (pad.right - 3).clamp(3.0, 8.0), 0),
      child: St.thin(text, size: 10.5, color: red ? K.white : color),
    );
  }

  Widget _cyanMini(String text) => PlaqueBox(
        tone: ShapeTone.well,
        height: 18,
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Text(text, maxLines: 1, style: baloo(10, color: K.qi1, height: 1.5)),
      );

  Widget _askRow(String icon, String k, String need, String yours, bool ok) => SizedBox(height: 25, child: Row(children: [
        KitImage(Art.ui(icon), width: 18, height: 18),
        const SizedBox(width: 6),
        Expanded(child: Text(k, style: nunito(11, color: K.muted, weight: FontWeight.w800, height: 1))),
        SizedBox(width: 70, child: St.thin(need, size: 13, color: K.muted, align: TextAlign.right)),
        SizedBox(width: 70, child: St.thin(yours, size: 13, color: ok ? K.jadeBar1 : K.hp1, align: TextAlign.right)),
        const SizedBox(width: 6),
        CheckDot(ok, size: 18, border: 1.5, glyph: 11),
      ]));

  Widget _poolRow(String k, Color kc, double v, BarTone tone, String val, Widget? tag) => Row(children: [
        SizedBox(width: labelColumnWidth(context, [L10n.of(context).mHp, L10n.of(context).mQi]), child: St.thin(k, size: 11, color: kc)),
        const SizedBox(width: 6),
        Expanded(child: KitBar(v, tone: tone, height: 10)),
        const SizedBox(width: 6),
        SizedBox(width: 92, child: St.thin(val, size: 11, align: TextAlign.right)),
        if (tag != null) ...[const SizedBox(width: 6), tag],
      ]);

  Future<void> _face(bool cool) async {
    var skip = false;
    if (cool) {
      // "retry in 10 min / ad": the rewarded ad skips the wait
      if (!await showRewardedAd('tribulation_retry')) return;
      skip = true;
    }
    final started = g.sim.startTribulation(skipCooldown: skip);
    if (!started) {
      g.audio.sfx('ui_error');
      return;
    }
    g.modals.open('F22');
    g.act((_) {}, sfx: 'ui_tap');
  }
}

/// Falling rain streaks (`@keyframes fall`): (x, y, delay) each, [period] s, falling [dist] px.
List<Widget> rainStreaks(double tm, List<(double, double, double)> drops, double period, double dist, double len) => [
      for (final r in drops)
        Positioned(left: r.$1, top: r.$2 - 40 + (dist) * Kf.phase(tm, period, r.$3), child: Container(width: 1.5, height: len,
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0x00DCD2FF), Color(0xB3DCD2FF)])))),
    ];

/// The storm eye of F21: rotating cloud rings around a lit centre, the strikes as bolts on the rim
/// (the last one gold with its multiplier when it hits harder), and the strike count.
class StormEye extends StatelessWidget {
  final int strikes;
  final double lastMult;
  final String label;
  /// A brush glyph in place of the strike count (the Heart Demon Trial: 心魔, no lightning).
  final String? glyph;
  const StormEye({super.key, required this.strikes, required this.lastMult, required this.label, this.glyph});

  /// Bolt spots on the rim (board F21: five white, the sixth gold below right).
  static const _rim = [(34.0, 62.0, -28.0), (72.0, 14.0, -14.0), (132.0, -2.0, 0.0), (192.0, 14.0, 14.0), (230.0, 62.0, 28.0)];

  @override
  Widget build(BuildContext context) {
    final gold = lastMult > 1;
    final white = gold ? strikes - 1 : strikes;
    final spots = <(double, double, double)>[];
    if (white >= 5) {
      spots.addAll(_rim);
    } else {
      for (var i = 0; i < white; i++) {
        spots.add(_rim[white == 1 ? 2 : (i * 4 / (white - 1)).round()]);
      }
    }
    return SizedBox(
      width: 280,
      height: 220,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: Looping(builder: (c, tm) => CustomPaint(painter: _EyePainter(tm)))),
        for (final b in spots)
          Positioned(left: b.$1, top: b.$2, child: Transform.rotate(angle: b.$3 * math.pi / 180, child: _bolt(16, 40, const Color(0xE6C8B4FF), 4))),
        if (gold)
          Positioned(left: 236, top: 126, width: 30, height: 48, child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 4, top: 0, child: Looping(builder: (c, tm) {
              final k = Kf.wave(tm, 1.4);
              return Opacity(opacity: .75 + .25 * k, child: Transform.scale(scale: .9 + .2 * k, child: Transform.rotate(angle: 40 * math.pi / 180,
                  child: _bolt(20, 48, const Color(0xFFFFD45A), 6, tint: const Color(0xFFFFD45A)))));
            })),
            Positioned(left: 14, top: 30, child: KitMini('×${lastMult.toStringAsFixed(0)}', tone: MiniTone.gold)),
          ])),
        Positioned(left: 0, right: 0, top: 78, child: Column(children: [
          if (glyph != null)
            Padding(padding: const EdgeInsets.only(top: 8, bottom: 6), child: Text(glyph!, style: brush(40, color: const Color(0xFFFFB0D8), height: 1)
                .copyWith(shadows: const [Shadow(offset: Offset(0, 2), color: K.rose), Shadow(color: Color(0xCCC0306A), blurRadius: 12)])))
          else
            St('$strikes', size: 50, color: K.gold1, align: TextAlign.center),
          Transform.translate(offset: const Offset(0, 2), child: Text(label.toUpperCase(),
              style: lbl(color: K.karma1).copyWith(letterSpacing: 2, shadows: KOutline.thin))),
        ])),
      ]),
    );
  }

  static Widget _bolt(double w, double h, Color glow, double blur, {Color? tint}) => Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: ImageFilteredGlow(path: Art.ui('kit/vfx/fx_lightning'), color: glow, sigma: blur / 2, width: w, height: h)),
        KitImage(Art.ui('kit/vfx/fx_lightning'), width: w, height: h,
            filter: tint == null ? null : ColorFilter.mode(tint.withValues(alpha: .55), BlendMode.srcATop)),
      ]);
}

/// A cutout's coloured glow (`filter: drop-shadow(0 0 Npx color)`).
class ImageFilteredGlow extends StatelessWidget {
  final String path;
  final Color color;
  final double sigma, width, height;
  final BoxFit fit;
  final Alignment alignment;
  const ImageFilteredGlow({super.key, required this.path, required this.color, required this.sigma, required this.width, required this.height,
      this.fit = BoxFit.fill, this.alignment = Alignment.center});
  @override
  Widget build(BuildContext context) => ImageFiltered(
        imageFilter: blurFilter(sigma),
        child: Image.asset(plainPath(path), width: width, height: height, fit: fit, alignment: alignment, color: color,
            colorBlendMode: BlendMode.srcIn, errorBuilder: (c, e, s) => const SizedBox()),
      );
}

class _EyePainter extends CustomPainter {
  final double t;
  _EyePainter(this.t);
  @override
  void paint(Canvas c, Size s) {
    const ctr = Offset(140, 110);
    c.save();
    c.translate(ctr.dx, ctr.dy);
    c.scale(150, 112);
    c.drawCircle(Offset.zero, 1, Paint()..shader = const RadialGradient(colors: [Color(0x009C86D8), Color(0x595A4690), Color(0xE62C2244), Color(0x002C2244)],
        stops: [0, .62, .8, 1]).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)));
    c.restore();
    void ring(double rx, double ry, Color col, double w, List<double> dash, double period, {double op = .9}) {
      c.save();
      c.translate(ctr.dx, ctr.dy);
      c.rotate(Kf.spin(t, period.abs()) * (period < 0 ? -1 : 1));
      c.translate(-ctr.dx, -ctr.dy);
      final path = Path()..addOval(Rect.fromCenter(center: ctr, width: rx * 2, height: ry * 2));
      final p = Paint()
        ..color = col.withValues(alpha: op)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round;
      for (final m in path.computeMetrics()) {
        var d = 0.0, i = 0;
        while (d < m.length) {
          final on = dash[i % dash.length], off = dash[(i + 1) % dash.length];
          c.drawPath(m.extractPath(d, math.min(m.length, d + on)), p);
          d += on + off;
          i += 2;
        }
      }
      c.restore();
    }

    ring(118, 90, const Color(0xFF2A1C44), 26, const [90, 40, 60, 30, 120, 50], 22);
    ring(96, 72, const Color(0xFF4A3A78), 18, const [70, 30, 40, 26, 90, 36], -34);
    c.save();
    c.translate(ctr.dx, ctr.dy);
    c.scale(84, 64);
    c.drawCircle(Offset.zero, 1, Paint()..shader = const RadialGradient(colors: [Color(0xF2FFF6C8), Color(0xBFD9C8FF), Color(0x736A4FA8), Color(0x002A1A4A)],
        stops: [0, .22, .5, 1]).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)));
    c.restore();
    ring(122, 93, const Color(0xFFC9B8FF), 3.5, const [40, 26, 12, 30], 22, op: .95);
    ring(100, 76, const Color(0xFFEAD8FF), 2.5, const [6, 14, 28, 18], -34, op: .85);
    ring(70, 52, K.goldEdge, 3, const [18, 22], 48, op: .95);
    ring(52, 38, K.white, 1.5, const [4, 10], 48, op: .7);
  }

  @override
  bool shouldRepaint(_EyePainter o) => o.t != t;
}
