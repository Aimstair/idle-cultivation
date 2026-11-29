// The recovery chip on F02 Train (and the Hub, for a Mortal Body that rests): after a retreat the hero
// recovers here and goes back to battle at the resume point by itself (play_view.dart). The chip says so
// in the F71A ink language: a dark ink pill with a gold inner rim, the 養 seal stamped on its left,
// "Recovering · 63%" and "Back to battle at 80%", and a thin HP bar from the retreat point to the resume
// point that fills as HP refills (with the refill-boost sheen). At the resume point it turns gold for a
// beat ("Back to battle!", 戰) while the ink wipe takes the hero back. Train's HP gauge also gets a gold
// tick at the resume point.

import 'package:flutter/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../play_view.dart';
import '../kit/kit.dart';

/// The chip centred at [top], when a retreat is recovering (or its way back is starting); else nothing.
Widget recoveryChip(GameController g, BuildContext context, {required double top}) {
  final s = g.state;
  final beat = g.view.backBeatK;
  if (!PlayView.recovering(s) && beat == null) return const SizedBox.shrink();
  return Positioned(left: 0, right: 0, top: top, child: Center(child: _RecoveryChip(g, beat)));
}

/// Train's HP gauge (PoolPillar at 340, 172, 26 x 212): a gold tick at the resume point and its %.
Widget resumeTick(GameController g) {
  final s = g.state;
  // (at 100% the resume point is the gauge's top: nothing to mark)
  if ((!PlayView.recovering(s) && g.view.backBeatK == null) || s.resumePct >= .98) return const SizedBox.shrink();
  // the gauge's fill runs from y 380 (empty) up to y 184 (full)
  final y = 380 - 196 * s.resumePct.clamp(0.0, 1.0);
  return Positioned(left: 300, top: y - 8, width: 70, height: 16, child: IgnorePointer(child: Stack(clipBehavior: Clip.none, children: [
    Positioned(left: 40, top: 6.5, width: 28, height: 3, child: DecoratedBox(decoration: BoxDecoration(
        color: K.goldEdge, borderRadius: BorderRadius.circular(1.5),
        boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: Color(0xB3FFD45A), blurRadius: 6)]))),
    Positioned(left: 0, width: 38, top: 0, child: St.thin('${(s.resumePct * 100).round()}%', size: 10.5, color: K.goldEdge, align: TextAlign.right)),
  ])));
}

class _RecoveryChip extends StatelessWidget {
  final GameController g;
  final double? beat;
  const _RecoveryChip(this.g, this.beat);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final s = g.state;
    final max = g.sim.hpMaxEff;
    final hpPct = max <= 0 ? 0.0 : (s.hp / max).clamp(0.0, 1.0);
    final from = s.retreatPct, to = s.resumePct;
    final ready = beat != null;
    final prog = ready ? 1.0 : to <= from ? 1.0 : ((hpPct - from) / (to - from)).clamp(0.0, 1.0);
    final pct = '${(to * 100).round()}';
    final now = '${(hpPct * 100).floor()}';
    final glow = ready ? beat! : 0.0;
    Widget pill = Container(
      // 214 wide: clear of the side rails' icons and badges (Hub x 0-78 / 312-390, Train's body nodes and
      // HP gauge) with the seal's overhang
      height: 48,
      width: 214,
      padding: const EdgeInsets.fromLTRB(44, 7, 14, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xF23A190C), Color(0xF21A0804)]),
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        boxShadow: [
          const BoxShadow(color: K.rose, spreadRadius: 1.5),
          const BoxShadow(color: Color(0x59000000), blurRadius: 14, offset: Offset(0, 6)),
          if (glow > 0) BoxShadow(color: Color.fromRGBO(255, 212, 90, .55 * glow), blurRadius: 16, spreadRadius: 2),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        border: Border.all(color: Color.lerp(const Color(0xB3E8B657), K.goldEdge, glow)!, width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FitRow(children: [
          St(ready ? t.rcReady : t.pvRecovering, size: 13.5, color: ready ? K.goldEdge : K.white),
          if (!ready) ...[const SizedBox(width: 6), St.thin('$now%', size: 12, color: K.hp1)],
        ]),
        const SizedBox(height: 1),
        FitRow(children: [St.thin(ready ? t.pvToBattle : t.rcBackAt(pct), size: 10.5, color: K.tan)]),
        const SizedBox(height: 3),
        // HP from the retreat point to the resume point
        Container(
          height: 6,
          width: double.infinity,
          decoration: BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(3), border: Border.all(color: K.goldRim, width: 1)),
          child: ClipRRect(borderRadius: BorderRadius.circular(2), child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(
            widthFactor: prog,
            heightFactor: 1,
            child: Stack(fit: StackFit.expand, children: [
              DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: ready ? const [K.gold1, K.goldDeep] : const [K.hp1, K.hp3]))),
              if (prog > 0) BarSheen(boost: !ready, full: ready, period: 7),
            ]),
          ))),
        ),
      ]),
    );
    final w = Stack(clipBehavior: Clip.none, children: [
      pill,
      Positioned(left: -8, top: -2, child: Seal(ready ? '戰' : '養', size: 46, fontSize: 24, angle: -8)),
    ]);
    return Semantics(container: true, liveRegion: true, label: ready ? t.rcReady : t.rcLabel(now, pct), excludeSemantics: true,
        child: IgnorePointer(child: w));
  }
}
