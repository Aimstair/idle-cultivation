// F09 Breakthrough: a port of design/screens/F09_Breakthrough.html (the mockup the user signed off,
// 2026-11-23). A full screen while a breakthrough run drains the pool (sim/bt_run.dart): the ring of 9
// meridian nodes fills around the meditating hero, the pool bar below drains, the cost is never shown.
// Beats: a pop + thump on every node, a bigger "Halfway!" beat, gold heat from 80% (shake, heartbeat
// edge, faster rays). Pills tap in mid-run (speed, Surging Qi, refills). Hold 止 to stop. Results:
// success (flash, waves, new seal, gains as paper talismans, Continue / Again), running dry (cracks,
// Qi Deviation seal, burnt talisman, Recover), realm gates (bagua dial roll at the peak). Leaving the
// screen pauses the run for btGraceSeconds, then it is cancelled.

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/cosmetics_vm.dart' show heroAuraColor;
import '../vm/play_vm.dart';
import 'play_common.dart';

/// Run-owned events: while a run exists the screen shows them; the modal queue skips them
/// (controller._route) and Continue hands the cards (F06, F21) over.
const btRunOwnedEvents = {'levelUp', 'bodyUp', 'realmUp', 'bodyStageUp', 'btFail', 'tribulationPending', 'unlocked', 'groundUnlocked'};

/// The run's cards that wait for Continue: realm / stage reached, tribulation, unlock and ground cards.
const _handOverEvents = {'realmUp', 'bodyStageUp', 'tribulationPending', 'unlocked', 'groundUnlocked'};

class F09Breakthrough extends StatefulWidget {
  final GameController g;
  const F09Breakthrough(this.g, {super.key});
  @override
  State<F09Breakthrough> createState() => _F09State();
}

enum _Phase { run, roll, win, fail }

class _F09State extends State<F09Breakthrough> with SingleTickerProviderStateMixin {
  GameController get g => widget.g;
  Sim get sim => g.sim;
  late final Ticker _ticker;
  double _now = 0, _last = 0;
  // beats
  int _litNodes = 0;
  final List<(int node, double at)> _pops = [];
  double _halfAt = -9, _kick = 0, _phaseAt = 0, _flashAt = -9;
  bool _half = false;
  _Phase _phase = _Phase.run;
  // the stop seal
  double? _holdFrom;
  // stats before the run, for the gains talismans
  late _Stats _before;
  String? _usedPill;
  double _usedAt = -9;
  final _rng = math.Random(7);

  @override
  void initState() {
    super.initState();
    _before = _Stats.of(sim);
    g.btScreen = true;
    final r = sim.btRun;
    if (r != null) {
      r.paused = false;
      r.away = 0;
      _litNodes = (r.p * btNodes).floor();
      _half = r.p >= .5;
    }
    _ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    g.btScreen = false;
    final r = sim.btRun;
    if (r != null && r.running) {
      r.paused = true; // back within the grace to carry on (the plaque reopens this screen)
    } else if (r != null) {
      _handOver();
    }
    super.dispose();
  }

  void _tick(Duration d) {
    _now = d.inMicroseconds / 1e6;
    final dt = (_now - _last).clamp(0.0, .1);
    _last = _now;
    final r = sim.btRun;
    if (r == null) return;
    // node and halfway beats from the ring's progress
    final lit = (r.p * btNodes + 1e-9).floor().clamp(0, btNodes);
    if (lit > _litNodes) {
      for (var n = _litNodes + 1; n <= lit; n++) {
        _pops.add((n, _now));
      }
      _kick = math.max(_kick, 3);
      _litNodes = lit;
    }
    _pops.removeWhere((p) => _now - p.$2 > .9);
    if (!_half && r.p >= .5) {
      _half = true;
      _halfAt = _now;
      _kick = 6;
      g.audio.sfx('prg_bt_flash');
    }
    _kick *= math.pow(.86, dt * 60).toDouble();
    // hold to stop: red ink soaks up the seal over .9 s
    if (_holdFrom != null && r.running && _now - _holdFrom! >= .9) {
      _holdFrom = null;
      g.act((s) => s.cancelBreakthrough());
      _close();
      return;
    }
    if (!r.running && _phase == _Phase.run) {
      if (r.result == 'cancel') {
        _close();
        return;
      }
      _phaseAt = _now;
      final rolled = r.gate && !r.body && r.tier + 1 < realms.length && realms[r.tier + 1].gateChance != null && r.result != 'failPool';
      _phase = rolled ? _Phase.roll : (r.succeeded ? _Phase.win : _Phase.fail);
      if (_phase == _Phase.win) _flashAt = _now;
    }
    if (_phase == _Phase.roll && _now - _phaseAt > 2.9) {
      _phaseAt = _now;
      _phase = r.succeeded ? _Phase.win : _Phase.fail;
      if (_phase == _Phase.win) _flashAt = _now;
    }
    setState(() {});
  }

  void _close() {
    if (g.router?.canPop() ?? false) {
      g.router!.pop();
    } else {
      g.router?.go('/');
    }
  }

  /// The result was seen: forget the run and hand its cards (realm reached, tribulation) to the queue.
  void _handOver() {
    final r = sim.btRun;
    if (r == null) return;
    final evs = r.events;
    sim.clearBreakthrough();
    for (final e in evs) {
      if (_handOverEvents.contains(e.type)) g.modals.onEvent(e, sim);
    }
  }

  void _continue() {
    g.audio.sfx('ui_confirm');
    _handOver();
    _close();
  }

  bool get _canAgain {
    final r = sim.btRun;
    if (r == null || r.gate || !r.succeeded) return false;
    final st = r.body ? sim.bodyStatus : sim.qiStatus;
    final level = r.body ? g.state.bodyLayer : g.state.level;
    return level < 9 && (st == BtStatus.ready || st == BtStatus.short);
  }

  void _again() {
    final body = sim.btRun?.body ?? false;
    _handOver();
    _before = _Stats.of(sim);
    if (sim.startBreakthrough(body: body) != null) return _close();
    g.audio.sfx('ui_confirm');
    setState(() {
      _phase = _Phase.run;
      _litNodes = 0;
      _half = false;
      _pops.clear();
      _halfAt = -9;
      _flashAt = -9;
    });
  }

  void _usePill(String id) {
    if (sim.count(id) == 0 || !(sim.btRun?.running ?? false)) {
      g.audio.sfx('ui_error');
      return;
    }
    late bool ok;
    g.act((s) => ok = s.useBtPill(id));
    if (!ok) {
      g.audio.sfx('ui_error');
      return;
    }
    _usedPill = id;
    _usedAt = _now;
  }

  // ------------------------------------------------------------------ build
  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final r = sim.btRun;
    if (r == null) return const SizedBox(width: 390, height: 844, child: Bleed(child: ColoredBox(color: Color(0xFF08060C))));
    final still = reduceMotion(context);
    final body = r.body;
    final p = r.p;
    final hot = _phase == _Phase.run && p >= .8;
    final heat = hot ? (p - .8) / .2 : 0.0;
    final beat = .9 - heat * .55;
    final c1 = body ? const Color(0xFFFFC2B4) : K.qi1, c2 = body ? K.hp2 : K.qi2, c3 = body ? K.hp3 : K.qi3;
    final hotC = body ? const Color(0xFFFFB347) : const Color(0xFFFFD36A);
    final win = _phase == _Phase.win, fail = _phase == _Phase.fail, roll = _phase == _Phase.roll;
    // shake: none before half, builds to 80%, then violent; node / half kicks on top
    final amp = still || win || fail ? 0.0 : (p < .5 ? 0.0 : p < .8 ? (p - .5) * 2 : .6 + heat * 4.5) + _kick;
    final shake = Offset((_rng.nextDouble() - .5) * amp * 2, (_rng.nextDouble() - .5) * amp * 2);
    final ground = PlayVm(g, t).meditateArt;
    final (look: hero, box: heroBox) = placeHero(g, 'meditate', const Rect.fromLTWH(106, 262, 178, 245));
    final flare = _now - _halfAt < .5;
    final ringFade = win || fail ? 0.0 : roll ? .15 : 1.0;

    final pool = body ? g.state.hp : g.state.qi, poolMax = body ? sim.hpMaxEff : g.state.qiMax;
    final dest = _destTitle(r);
    final from = body ? (bodyStages[r.tier].hanzi) : realms[r.tier].hanzi;
    final to = r.gate ? (body ? (r.tier + 1 < bodyStages.length ? bodyStages[r.tier + 1].hanzi : from) : (r.tier + 1 < realms.length ? realms[r.tier + 1].hanzi : from)) : from;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (_, _) {},
      child: SizedBox(width: 390, height: 844, child: BleedClipRect(child: Stack(clipBehavior: Clip.none, children: [
        // ---- the world, blurred and dark, shaking
        // full bleed past the stage (kit/bleed.dart); 20 spare on each side for the shake
        Positioned.fill(child: Bleed(child: Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: [Positioned(left: -20, top: -20, right: -20, bottom: -20, child: Transform.translate(offset: shake, child: Stack(fit: StackFit.expand, children: [
          ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4), child: Transform.scale(scale: 1.12, child: ColorFiltered(
              colorFilter: fail ? grayBright(1, .22) : grayBright(.45, .32), child: KitImage(ground, fit: BoxFit.cover)))),
          DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(0, -.06), radius: .75,
              colors: [c2.withValues(alpha: .18), const Color(0x00000000)]))),
          const DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.1), radius: 1.05,
              colors: [Color(0x00040208), Color(0xEB040208)], stops: [.35, .85]))),
          if (!fail)
            Positioned.fill(child: CustomPaint(painter: _RaysPainter(
                still ? 0 : _now * 2 * math.pi / (hot ? 9 : win ? 24 : 40),
                hot || win ? hotC : c2, win ? .85 : flare ? .75 : .08 + p * .5))),
        ])))]))),
        // ---- qi motes spiralling into the hero
        if (!win && !fail && !still) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _MotesPainter(_now, hot ? hotC : c2, 26)))),
        // ---- aura + hero
        Positioned(left: 195 - 145, top: 397 - 145, child: IgnorePointer(child: Transform.scale(
            scale: still ? 1 : (win ? 1.25 : 1 + .06 * math.sin(_now * 2 * math.pi / (hot ? beat : 2.2))),
            child: RadialGlow(width: 290, height: 290, colors: fail
                ? const [Color(0x59F0503A), Color(0x00F0503A)]
                : win || hot
                    ? const [Color(0xD9FFE28C), Color(0x59FFB43C), Color(0x00FFB43C)]
                    : [c2.withValues(alpha: .25 + p * .5), c2.withValues(alpha: 0)])))),
        Positioned.fromRect(rect: heroBox, child: IgnorePointer(child: Transform.translate(
          offset: Offset(fail && _now - _phaseAt < .5 ? -10 * math.sin((_now - _phaseAt) / .5 * math.pi) : 0, win ? -30 * _ease(_now - _phaseAt, 1.4) : 0),
          child: Transform.scale(
            scale: win ? 1 + .06 * _ease(_now - _phaseAt, 1.4) : 1 + .06 * _thump(),
            alignment: Alignment.bottomCenter,
            child: ColorFiltered(colorFilter: fail ? grayBright(.6, .7) : grayBright(0, win ? 1.12 : hot ? 1.08 : 1),
                child: heroGlow(hero, heroBox, fail ? const Color(0xCCF0503A) : win || hot ? const Color(0xF2FFDC82) : (heroAuraColor(sim) ?? c2.withValues(alpha: .9)),
                    win ? 26 : hot ? 18 : 4 + p * 14)),
          ),
        ))),
        // ---- the ring: the only measure shown
        Positioned(left: 195 - 165, top: 397 - 165, child: IgnorePointer(child: Opacity(opacity: ringFade, child: CustomPaint(
            size: const Size(330, 330),
            painter: _RingPainter(p: p, c1: c1, c2: c2, hot: hot, hotC: hotC, flare: flare, failed: fail, pops: _pops, now: _now))))),
        // ---- halfway wave + banner
        if (_now - _halfAt < 1.0) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _WavePainter((_now - _halfAt) / 1.0, c1, 5, 30)))),
        if (_now - _halfAt < 1.5) Positioned(left: 0, right: 0, top: 232, child: IgnorePointer(child: Opacity(
            opacity: _bannerOpacity(_now - _halfAt),
            child: Center(child: Transform.scale(scale: _now - _halfAt < .22 ? 1.6 - (_now - _halfAt) / .22 * .6 : 1,
                child: St(t.btHalfway, size: 30, color: const Color(0xFFFFF3C0))))))),
        // ---- heartbeat edge near full (the mockup's `box-shadow: inset`): a gold glow along the phone's
        // edges, fading inward, over the whole bleed (kit/bleed.dart). Not a BlurStyle.inner BoxShadow:
        // that fills the box inset by its spread, leaving a dark band at the edges and a flat wash inside.
        if (hot && !still) Positioned.fill(child: IgnorePointer(child: Bleed(child: CustomPaint(painter: _EdgeGlowPainter(
            Color.fromRGBO(255, 211, 106, (heat * .5 + .25) * (.6 + .4 * math.sin(_now * 2 * math.pi / beat).abs())), 30 + 15 * heat))))),
        // ---- header
        if (_phase == _Phase.run) Positioned(left: 0, right: 0, top: 54, child: Column(children: [
          Text(t.btBreaking.toUpperCase(), style: lbl(color: const Color(0xFFE8D8B8))),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            ColorFiltered(colorFilter: grayBright(.5, .75), child: Seal(from, size: 46)),
            const SizedBox(width: 12),
            // a drawn arrow: '➜' is not in the Nunito subset (drew as an empty box)
            Glyph(Glyphs.arrowRight, size: 22, color: K.goldRim.withValues(alpha: .85)),
            const SizedBox(width: 12),
            _glowSeal(to, hot ? .5 : 1.6),
          ]),
          const SizedBox(height: 8),
          St(dest, size: 28),
          const SizedBox(height: 8),
          Text(_flavor(t, p, body), style: nunito(hot ? 16 : 14, color: hot ? K.goldEdge : const Color(0xFFE8D8B8))),
        ])),
        // ---- incense: a speed pill is burning
        if (r.speedLeft > 0 && _phase == _Phase.run) Positioned(left: 326, top: 440, child: _Incense(
            frac: (r.speedLeft / (btSpeedPills.values.first.$2)).clamp(0.0, 1.0), label: '×${r.speed.round()}', now: _now)),
        // ---- foot: pills, pool, stop
        if (_phase == _Phase.run) Positioned(left: 24, right: 24, bottom: 42, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _tray(t, r),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text((body ? t.btYourHp : t.btYourQi).toUpperCase(), style: lbl(color: const Color(0xFFE8D8B8))),
            const Spacer(),
            St.thin(fmtNum(pool), size: 15),
          ]),
          const SizedBox(height: 8),
          _PoolBar(frac: poolMax <= 0 ? 0 : (pool / poolMax).clamp(0.0, 1.0), c1: c1, c2: c2, c3: c3, now: _now),
          const SizedBox(height: 12),
          Center(child: _stopSeal(t)),
        ])),
        // ---- pill flight
        if (_usedPill != null && _now - _usedAt < .5) _flight(),
        // ---- the gate roll
        if (roll) ..._rollLayer(t),
        // ---- results
        if (win) ..._winLayer(t, r, to),
        if (fail) ..._failLayer(t, r),
        // flash + shockwaves
        if (_now - _flashAt < 1.1) Positioned.fill(child: IgnorePointer(child: Bleed(child: ColoredBox(
            color: K.white.withValues(alpha: _flashOpacity(_now - _flashAt)))))),
        if (_now - _flashAt < 1.4) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _WavePainter((_now - _flashAt) / 1.2, const Color(0xFFFFF3C0), 6, 20)))),
        if (_now - _flashAt - .18 < 1.2 && _now - _flashAt > .18)
          Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _WavePainter((_now - _flashAt - .18) / 1.2, const Color(0xFFFFF3C0), 6, 20)))),
      ]))),
    );
  }

  double _thump() {
    if (_pops.isEmpty) return 0;
    final dt = _now - _pops.last.$2;
    return dt > .35 ? 0 : math.sin(dt / .35 * math.pi);
  }

  static double _ease(double t, double d) {
    final x = (t / d).clamp(0.0, 1.0);
    return 1 - math.pow(1 - x, 3).toDouble();
  }

  static double _bannerOpacity(double t) => t < .22 ? t / .22 : t < 1.1 ? 1 : (1.5 - t) / .4;
  static double _flashOpacity(double t) => t < .09 ? t / .09 : (1 - (t - .09) / 1.0).clamp(0.0, 1.0);

  Widget _glowSeal(String hz, double period) => Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), boxShadow: [
          BoxShadow(color: Color.fromRGBO(255, 211, 106, .9 * (.5 + .5 * math.sin(_now * 2 * math.pi / period)).clamp(0, 1)), blurRadius: 22),
        ]),
        child: Seal(hz, size: 46),
      );

  String _destTitle(BtRun r) {
    if (r.body) {
      if (r.gate) return r.tier + 1 < bodyStages.length ? bodyStages[r.tier + 1].name : bodyStages[r.tier].name;
      return '${bodyStages[r.tier].name} ${r.level + 1}';
    }
    if (r.gate) return r.tier + 1 < realms.length ? realms[r.tier + 1].name : realms[r.tier].name;
    return '${realms[r.tier].name} ${r.level + 1}';
  }

  String _flavor(L10n t, double p, bool body) => p < .3
      ? (body ? t.btFlavorB1 : t.btFlavor1)
      : p < .6
          ? (body ? t.btFlavorB2 : t.btFlavor2)
          : p < .8
              ? t.btFlavor3
              : p < .95
                  ? t.btFlavor4
                  : t.btFlavor5;

  // ------------------------------------------------------------------ pills
  Widget _tray(L10n t, BtRun r) {
    final ids = sim.btPillIds;
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      for (final id in ids) _pill(t, r, id),
    ]);
  }

  String _pillName(L10n t, String id) => switch (id) {
        'swift_breath_pill' => t.btPillSwift,
        'surging_qi_pill' => t.btPillSurge,
        'dragon_pulse_pill' => t.btPillDragon,
        'minor_qi_recovery_pill' => t.btPillMinorQi,
        'qi_recovery_pill' => t.btPillQi,
        'healing_pill' => t.btPillHeal,
        'greater_healing_pill' => t.btPillGreaterHeal,
        _ => items[id]?.name ?? id,
      };

  Widget _pill(L10n t, BtRun r, String id) {
    final n = sim.count(id);
    final live = btSpeedPills.containsKey(id) && r.speedLeft > 0 && btSpeedPills[id]!.$1 == r.speed;
    final frac = live ? (r.speedLeft / btSpeedPills[id]!.$2).clamp(0.0, 1.0) : 0.0;
    final def = items[id];
    final well = SizedBox(width: 54, height: 54, child: Stack(clipBehavior: Clip.none, children: [
      if (live) Positioned(left: -5, top: -5, child: CustomPaint(size: const Size(64, 64), painter: _TimerRing(frac, const Color(0xFFFFD36A)))),
      Container(
        width: 54,
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(center: Alignment(-.24, -.44), radius: .9, colors: [Color(0xFF7A3A1E), K.rose2, K.rose3], stops: [0, .6, 1]),
          border: Border.all(color: live ? K.white : const Color(0xD9FFE7A0), width: 2),
          boxShadow: [
            const BoxShadow(color: K.rose, spreadRadius: 2),
            if (live) const BoxShadow(color: Color(0xFFFFD36A), blurRadius: 16),
            const BoxShadow(color: Color(0x99140804), offset: Offset(0, 3)),
          ],
        ),
        child: def == null ? null : KitImage(Art.ui(def.icon), width: 38, height: 38),
      ),
      Positioned(right: -7, bottom: -5, child: Transform.rotate(angle: math.pi / 4, child: Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: K.rose, border: Border.all(color: K.goldRim, width: 1.5), borderRadius: BorderRadius.circular(3)),
        child: Transform.rotate(angle: -math.pi / 4, child: Text('$n', style: baloo(12, height: 1))),
      ))),
    ]));
    return Opacity(
      opacity: n == 0 ? .4 : 1,
      child: Pressable(
        onTap: () => _usePill(id),
        semantics: '${items[id]?.name ?? id} ×$n',
        child: SizedBox(width: 66, child: Column(mainAxisSize: MainAxisSize.min, children: [
          n == 0 ? ColorFiltered(colorFilter: grayBright(1, 1), child: well) : well,
          const SizedBox(height: 6),
          // 3 px clear each side so neighbouring names never touch ("Swift Breath" | "Dragon Pulse")
          Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: FittedBox(fit: BoxFit.scaleDown,
              child: Text(_pillName(t, id), textAlign: TextAlign.center, maxLines: 2, style: baloo(10, color: const Color(0xFFE8D8B8), height: 1.1)))),
        ])),
      ),
    );
  }

  Widget _flight() {
    final k = ((_now - _usedAt) / .46).clamp(0.0, 1.0);
    final ids = sim.btPillIds;
    final i = math.max(0, ids.indexOf(_usedPill!));
    final x0 = 195 + (i - (ids.length - 1) / 2) * 66, y0 = 844 - 42 - 150.0;
    final mid = Offset(x0 + (195 - x0) * .5, y0 + (397 - y0) * .5 - 70);
    final a = Offset(x0, y0), b = const Offset(195, 397);
    final pos = Offset.lerp(Offset.lerp(a, mid, k)!, Offset.lerp(mid, b, k)!, k)!;
    final def = items[_usedPill!];
    return Positioned(left: pos.dx - 23, top: pos.dy - 23, child: IgnorePointer(child: Opacity(opacity: 1 - .7 * k,
        child: Transform.scale(scale: 1 - .65 * k, child: def == null ? const SizedBox() : KitImage(Art.ui(def.icon), width: 46, height: 46)))));
  }

  // ------------------------------------------------------------------ stop
  Widget _stopSeal(L10n t) {
    final k = _holdFrom == null ? 0.0 : ((_now - _holdFrom!) / .9).clamp(0.0, 1.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _holdFrom = _now),
      onTapUp: (_) => setState(() => _holdFrom = null),
      onTapCancel: () => setState(() => _holdFrom = null),
      child: Semantics(button: true, label: t.btHoldStop, child: Row(mainAxisSize: MainAxisSize.min, children: [
        Transform.rotate(angle: -4 * math.pi / 180, child: Container(
          width: 28,
          height: 28,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(color: const Color(0x661A0804), border: Border.all(color: K.sealPaper, width: 2), borderRadius: BorderRadius.circular(3)),
          child: Stack(alignment: Alignment.center, children: [
            Positioned(left: 0, right: 0, bottom: 0, height: 24 * k, child: const ColoredBox(color: K.sealPaper)),
            Text('止', style: brush(19, color: const Color(0xFFE0503A))),
          ]),
        )),
        const SizedBox(width: 8),
        Text(t.btHoldStop, style: nunito(11, color: const Color(0xFF9C8E80), weight: FontWeight.w700)),
      ])),
    );
  }

  // ------------------------------------------------------------------ results
  List<Widget> _rollLayer(L10n t) {
    final k = _ease(_now - _phaseAt, 2.6);
    return [
      Positioned(left: 0, right: 0, top: 120, child: Column(children: [
        Text(t.btRollLbl.toUpperCase(), style: lbl(color: K.goldEdge)),
        const SizedBox(height: 8),
        St(t.btRollTitle, size: 26),
      ])),
      Positioned(left: 195 - 150, top: 397 - 150, child: Transform.rotate(angle: k * 1125 * math.pi / 180, child: const _Dial())),
      Positioned(left: 195 - 12, top: 397 - 168, child: CustomPaint(size: const Size(24, 22), painter: _PointerPainter())),
    ];
  }

  List<Widget> _winLayer(L10n t, BtRun r, String to) {
    final e = _now - _phaseAt;
    final after = _Stats.of(sim);
    final chips = r.body
        ? [('御', t.btGainDef, _gain(_before.def, after.def)), ('血', t.btGainHp, _gain(_before.hp, after.hp)), ('炼', t.btGainTemper, _gain(_before.temper, after.temper))]
        : [('力', t.btGainAtk, _gain(_before.atk, after.atk)), ('气', t.btGainQi, _gain(_before.qiRate, after.qiRate)), ('血', t.btGainHp, _gain(_before.hp, after.hp))];
    final shown = chips.where((c) => c.$3 != null).toList();
    final stampK = ((e - .5) / .55).clamp(0.0, 1.0);
    return [
      Positioned(left: 195 - 38, top: 58, child: Opacity(opacity: stampK, child: Transform.scale(scale: 3 - 2 * Curves.easeOutBack.transform(stampK),
          child: Seal(to, size: 76, fontSize: 30)))),
      Positioned(left: 0, right: 0, top: 500, child: _up(e, .8, Column(children: [
        Text(t.btRunSuccess.toUpperCase(), style: lbl(color: K.goldEdge)),
        const SizedBox(height: 8),
        St(_destTitle(r), size: 34),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final (i, c) in shown.indexed)
            Padding(padding: EdgeInsets.only(left: i == 0 ? 0 : 12, top: i == 1 ? 0 : 6), child: _Fu(c.$1, c.$2, c.$3!, appear: e - 1.0 - i * .18, tilt: const [-5.0, 2.0, 5.0][i])),
        ]),
      ]))),
      Positioned(left: 22, right: 22, bottom: 34, child: _up(e, 1.6, Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Flexible(child: _StrokeButton(label: t.btContinue, ink: false, onTap: _continue)),
        if (_canAgain) ...[const SizedBox(width: 18), _AgainStamp(label: t.btAgain, now: _now, onTap: _again)],
      ]))),
    ];
  }

  List<Widget> _failLayer(L10n t, BtRun r) {
    final e = _now - _phaseAt;
    final roll = r.result == 'failRoll';
    final injury = r.body ? InjuryType.internalInjury : InjuryType.qiDeviation;
    final seal = roll ? '天谴' : r.body ? '内伤' : '走火';
    final lblText = roll ? t.btRollFailLbl : r.body ? t.btFailHpLbl : t.btFailQiLbl;
    final title = roll ? t.btRollFailTitle : r.body ? t.btFailHpTitle : t.btFailQiTitle;
    final line = roll ? t.btRollFailLine : r.body ? t.btFailHpLine : t.btFailQiLine;
    final chip = roll ? t.btRollFailChip : t.btFailChip(r.body ? t.btFailHpTitle : t.btFailQiTitle, '${sim.stacks(injury)}', '${(injuryStackSeconds / 60).round()}');
    return [
      if (!roll) Positioned(left: 195 - 180, top: 397 - 180, child: IgnorePointer(child: CustomPaint(size: const Size(360, 360), painter: _CracksPainter((e / .35).clamp(0.0, 1.0))))),
      Positioned(left: 195 - 34, top: 70, child: Opacity(opacity: ((e - .2) / .5).clamp(0.0, 1.0), child: Transform.scale(
          scale: 3 - 2 * Curves.easeOutBack.transform(((e - .2) / .5).clamp(0.0, 1.0)),
          child: ColorFiltered(colorFilter: saturate(.6), child: Seal(seal, size: 68, fontSize: 26))))),
      Positioned(left: 0, right: 0, top: 548, child: _up(e, .4, Column(children: [
        Text(lblText.toUpperCase(), style: lbl(color: const Color(0xFFFFB0A0))),
        const SizedBox(height: 8),
        St(title, size: 30),
        const SizedBox(height: 8),
        SizedBox(width: 300, child: Text(line, textAlign: TextAlign.center, style: nunito(14, color: const Color(0xFFE8D8B8), height: 1.3))),
        const SizedBox(height: 8),
        _Burnt(chip),
      ]))),
      Positioned(left: 22, right: 22, bottom: 34, child: _up(e, .8, Center(child: SizedBox(width: 236,
          child: _StrokeButton(label: t.btRecover, ink: true, onTap: _continue))))),
    ];
  }

  static String? _gain(double a, double b) {
    if (a <= 0 || b <= a * 1.0005) return null;
    final m = b / a;
    return m >= 2 ? '×${m.toStringAsFixed(1)}' : '+${((m - 1) * 100).toStringAsFixed(m < 1.1 ? 1 : 0)}%';
  }

  Widget _up(double e, double delay, Widget child) {
    final k = ((e - delay) / .45).clamp(0.0, 1.0);
    return Opacity(opacity: k, child: Transform.translate(offset: Offset(0, 16 * (1 - Curves.easeOut.transform(k))), child: child));
  }
}

class _Stats {
  final double atk, def, hp, qiRate, temper;
  const _Stats(this.atk, this.def, this.hp, this.qiRate, this.temper);
  factory _Stats.of(Sim s) => _Stats(s.atk, s.def, s.hpMaxEff, s.qiRateNow, s.temperNow);
}

// ==================================================================== painters and parts
/// An inset glow: [color] at the box's edges fading inward over about 2 x [sigma] (CSS `box-shadow: inset 0 0 Npx`).
class _EdgeGlowPainter extends CustomPainter {
  final Color color;
  final double sigma;
  _EdgeGlowPainter(this.color, this.sigma);
  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.clipRect(r);
    final frame = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(r.inflate(sigma * 4))
      ..addRect(r);
    canvas.drawPath(frame, Paint()..color = color..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma));
  }

  @override
  bool shouldRepaint(_EdgeGlowPainter o) => o.color != color || o.sigma != sigma;
}

class _RingPainter extends CustomPainter {
  final double p, now;
  final Color c1, c2, hotC;
  final bool hot, flare, failed;
  final List<(int, double)> pops;
  _RingPainter({required this.p, required this.c1, required this.c2, required this.hot, required this.hotC, required this.flare,
      required this.failed, required this.pops, required this.now});

  static Offset _at(double f, double r) => Offset(r * math.cos(-math.pi / 2 + f * 2 * math.pi), r * math.sin(-math.pi / 2 + f * 2 * math.pi));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.drawCircle(Offset.zero, 150, Paint()..style = PaintingStyle.stroke..strokeWidth = 14..color = const Color(0xBF1A0804));
    final rim = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = K.goldRim.withValues(alpha: .7);
    canvas.drawCircle(Offset.zero, 158, rim);
    canvas.drawCircle(Offset.zero, 142, rim);
    if (p > 0) {
      final rect = Rect.fromCircle(center: Offset.zero, radius: 150);
      final colors = failed
          ? const [K.hp2, K.hp2]
          : flare
              ? const [K.white, K.white]
              : hot
                  ? [K.white, const Color(0xFFFFE7A0), const Color(0xFFFFB030)]
                  : [c1, c2];
      final glow = failed ? K.hp2 : flare ? K.white : hot ? hotC : c2;
      final sweep = p * 2 * math.pi;
      canvas.drawArc(rect, -math.pi / 2, sweep, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..color = glow.withValues(alpha: .55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, hot || flare ? 9 : 5));
      final shader = SweepGradient(colors: colors, transform: const GradientRotation(-math.pi / 2)).createShader(rect);
      canvas.drawArc(rect, -math.pi / 2, sweep, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..shader = shader);
    }
    // the 9 meridian nodes (the last one is the top)
    for (var k = 1; k <= btNodes; k++) {
      final f = k / btNodes;
      final c = _at(f, 150);
      final lit = p >= f - 1e-9;
      if (lit) canvas.drawCircle(c, 9, Paint()..color = (hot ? hotC : c2).withValues(alpha: .6)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      canvas.drawCircle(c, 6.5, Paint()..color = lit ? (hot ? const Color(0xFFFFF3C0) : c1) : const Color(0xFF1A0804));
      canvas.drawCircle(c, 6.5, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = K.goldRim);
    }
    // node pops: two rings burst off the node and sparks fly
    for (final (node, at) in pops) {
      final e = now - at;
      final c = _at(node / btNodes, 150);
      for (final (delay, col, w) in [(0.0, K.white, 3.0), (.08, hot ? hotC : c2, 2.0)]) {
        final x = ((e - delay) / .7).clamp(0.0, 1.0);
        if (x <= 0 || x >= 1) continue;
        canvas.drawCircle(c, 7 * (.6 + 4.4 * x), Paint()..style = PaintingStyle.stroke..strokeWidth = w..color = col.withValues(alpha: 1 - x));
      }
      final s = (e / .5).clamp(0.0, 1.0);
      if (s < 1) {
        for (var i = 0; i < 6; i++) {
          final a = i / 6 * 2 * math.pi + node;
          final d = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(c + d * (8 + 14 * s), c + d * (14 + 22 * s), Paint()..color = K.white.withValues(alpha: 1 - s)..strokeWidth = 2..strokeCap = StrokeCap.round);
        }
      }
    }
    if (p > 0 && p < 1 && !failed) {
      final h = _at(p, 150);
      canvas.drawCircle(h, 9, Paint()..color = K.white.withValues(alpha: .7)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawCircle(h, 5, Paint()..color = K.white);
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) => true;
}

class _RaysPainter extends CustomPainter {
  final double angle, opacity;
  final Color color;
  _RaysPainter(this.angle, this.color, this.opacity);
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * .47);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    const n = 15;
    for (var i = 0; i < n; i++) {
      final a0 = i * 2 * math.pi / n, a1 = a0 + 4 * math.pi / 180;
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(450 * math.cos(a0), 450 * math.sin(a0))
        ..lineTo(450 * math.cos(a1), 450 * math.sin(a1))
        ..close();
      canvas.drawPath(path, Paint()
        ..shader = RadialGradient(colors: [color.withValues(alpha: .22 * opacity * 2), color.withValues(alpha: 0)], stops: const [.1, 1])
            .createShader(Rect.fromCircle(center: Offset.zero, radius: 280)));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RaysPainter o) => true;
}

class _MotesPainter extends CustomPainter {
  final double now;
  final Color color;
  final int n;
  _MotesPainter(this.now, this.color, this.n);
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * .47);
    for (var i = 0; i < n; i++) {
      final dur = 1.8 + (i * 37 % 10) / 10;
      final k = ((now + i * .31) % dur) / dur;
      final a = i * 2.399 + k * 140 * math.pi / 180;
      final r0 = 150 + (i * 53 % 70);
      final r = r0 + (18 - r0) * k;
      final pos = c + Offset(math.cos(a), math.sin(a)) * r;
      final o = k < .15 ? k / .15 : 1 - k;
      canvas.drawCircle(pos, 5, Paint()..color = color.withValues(alpha: .5 * o)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
      canvas.drawCircle(pos, 2.4 * (1.1 - .8 * k), Paint()..color = K.white.withValues(alpha: o));
    }
  }

  @override
  bool shouldRepaint(_MotesPainter o) => true;
}

class _WavePainter extends CustomPainter {
  final double k, width, r0;
  final Color color;
  _WavePainter(this.k, this.color, this.width, this.r0);
  @override
  void paint(Canvas canvas, Size size) {
    if (k <= 0 || k >= 1) return;
    final c = Offset(size.width / 2, size.height * .47);
    final e = 1 - math.pow(1 - k, 2).toDouble();
    canvas.drawCircle(c, r0 * (.4 + 21.6 * e), Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * (1 - e) + 1
      ..color = color.withValues(alpha: 1 - k));
  }

  @override
  bool shouldRepaint(_WavePainter o) => true;
}

class _CracksPainter extends CustomPainter {
  final double k;
  _CracksPainter(this.k);
  static const _paths = [
    [Offset(0, -150), Offset(-14, -118), Offset(6, -96), Offset(-10, -70)],
    [Offset(130, 75), Offset(104, 62), Offset(98, 38), Offset(74, 30)],
    [Offset(-128, 78), Offset(-100, 70), Offset(-92, 46), Offset(-66, 40)],
    [Offset(-60, -138), Offset(-44, -112), Offset(-58, -90)],
    [Offset(84, -124), Offset(70, -98), Offset(86, -78)],
  ];
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFF7A60);
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = const Color(0x99F0503A)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    for (final pts in _paths) {
      final path = Path()..moveTo(pts[0].dx, pts[0].dy);
      for (final q in pts.skip(1)) {
        path.lineTo(q.dx, q.dy);
      }
      for (final m in path.computeMetrics()) {
        final part = m.extractPath(0, m.length * k);
        canvas.drawPath(part, glow);
        canvas.drawPath(part, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_CracksPainter o) => o.k != k;
}

class _TimerRing extends CustomPainter {
  final double frac;
  final Color color;
  _TimerRing(this.frac, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(2.5, 2.5, size.width - 5, size.height - 5);
    canvas.drawArc(r, -math.pi / 2, frac * 2 * math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = color);
  }

  @override
  bool shouldRepaint(_TimerRing o) => o.frac != frac;
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path.shift(const Offset(0, 2)), Paint()..color = K.rose);
    canvas.drawPath(path, Paint()..color = K.goldEdge);
  }

  @override
  bool shouldRepaint(_PointerPainter o) => false;
}

/// The bagua dial of the gate roll: eight trigrams on a dark lacquer ring.
class _Dial extends StatelessWidget {
  const _Dial();
  static const _tri = ['☰', '☱', '☲', '☳', '☴', '☵', '☶', '☷'];
  @override
  Widget build(BuildContext context) => Container(
        width: 300,
        height: 300,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(colors: [Color(0x001A0804), Color(0xD91A0804), Color(0xF23A190C), Color(0xE61A0804)], stops: [.76, .78, .98, 1]),
          border: Border.all(color: K.goldRim, width: 3),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 2), BoxShadow(color: Color(0x80FFD36A), blurRadius: 40)],
        ),
        child: Stack(children: [
          for (var i = 0; i < 8; i++)
            Positioned(
              left: 150 + 122 * math.cos(-math.pi / 2 + i * math.pi / 4) - 18,
              top: 150 + 122 * math.sin(-math.pi / 2 + i * math.pi / 4) - 18,
              child: Transform.rotate(angle: i * math.pi / 4, child: SizedBox(width: 36, height: 36, child: Center(
                  child: Text(_tri[i], style: const TextStyle(fontSize: 28, color: K.goldEdge, shadows: [Shadow(color: Color(0xCCFFD36A), blurRadius: 8)]))))),
            ),
        ]),
      );
}

class _PoolBar extends StatelessWidget {
  final double frac, now;
  final Color c1, c2, c3;
  const _PoolBar({required this.frac, required this.c1, required this.c2, required this.c3, required this.now});
  @override
  Widget build(BuildContext context) => Container(
        height: 16,
        decoration: BoxDecoration(
          color: K.rose3,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: K.goldRim, width: 2),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)],
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(7), child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(
          widthFactor: frac,
          heightFactor: 1,
          child: DecoratedBox(decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c1, c2, c3], stops: const [0, .55, 1]))),
        ))),
      );
}

class _Incense extends StatelessWidget {
  final double frac, now;
  final String label;
  const _Incense({required this.frac, required this.label, required this.now});
  @override
  Widget build(BuildContext context) => IgnorePointer(child: SizedBox(width: 40, height: 160, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 18, bottom: 40, width: 3, height: 92 * frac, child: const DecoratedBox(decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF6A2A14), Color(0xFFB0502A), Color(0xFF6A2A14)])))),
        Positioned(left: 16.5, bottom: 36 + 92 * frac, child: Container(width: 6, height: 7, decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: const RadialGradient(colors: [Color(0xFFFFF3C0), Color(0xFFFF7A30), Color(0xFFB0281A)], stops: [0, .55, 1]),
            boxShadow: [BoxShadow(color: const Color(0xFFFF7A30), blurRadius: 8 + 4 * math.sin(now * 12).abs())]))),
        for (final d in const [0.0, .9])
          Builder(builder: (_) {
            final k = ((now + d) % 1.8) / 1.8;
            return Positioned(left: 12 + 6 * math.sin(k * math.pi) - 4 * k, bottom: 40 + 92 * frac + 46 * k, child: Opacity(opacity: .8 * (1 - k),
                child: ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4), child: Container(width: 16 * (.4 + k), height: 16 * (.4 + k),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x59E6E1F0))))));
          }),
        Positioned(left: 6, bottom: 30, child: Container(width: 28, height: 13, decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(3), bottom: Radius.circular(10)),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFC08A3A), Color(0xFF6A3A14)]),
            boxShadow: [BoxShadow(color: K.rose3, spreadRadius: 1)]))),
        Positioned(left: -10, right: -10, bottom: 0, child: Center(child: Text(label, style: brush(24, color: K.goldEdge).copyWith(
            shadows: const [Shadow(color: Color(0xFFFF9A30), blurRadius: 10), Shadow(color: K.rose, offset: Offset(0, 2))])))),
      ])));
}

/// A gain as a paper talisman (fu): swallowtail foot, red double frame, a brushed hanzi.
class _Fu extends StatelessWidget {
  final String hanzi, label, value;
  final double appear, tilt;
  const _Fu(this.hanzi, this.label, this.value, {required this.appear, required this.tilt});
  @override
  Widget build(BuildContext context) {
    final k = (appear / .45).clamp(0.0, 1.0);
    final e = Curves.easeOutBack.transform(k);
    return Opacity(opacity: k, child: Transform.translate(offset: Offset(0, -40 * (1 - e)), child: Transform.rotate(
        angle: tilt * (3 - 2 * e) * math.pi / 180,
        child: Transform.scale(scale: 1.5 - .5 * e, child: ClipPath(clipper: _FuClip(), child: Container(
          width: 82,
          height: 122,
          padding: const EdgeInsets.only(top: 12),
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xFFF8E6AE), Color(0xFFE6C46A)])),
          child: Stack(children: [
            Positioned(left: 5, right: 5, top: -7, bottom: 16, child: DecoratedBox(decoration: BoxDecoration(
                border: Border.all(color: const Color(0xBFB0281A), width: 1.5)))),
            Positioned(left: 0, right: 0, top: 0, child: Column(children: [
              Text(hanzi, style: brush(36, color: K.sealPaper)),
              const SizedBox(height: 2),
              Text(label.toUpperCase(), style: baloo(10, color: K.ink2, height: 1).copyWith(letterSpacing: 1)),
              const SizedBox(height: 4),
              Text(value, style: baloo(21, color: K.ink, height: 1.05)),
            ])),
          ]),
        ))))));
  }
}

class _FuClip extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(0, 0)
    ..lineTo(s.width, 0)
    ..lineTo(s.width, s.height)
    ..lineTo(s.width / 2, s.height * .89)
    ..lineTo(0, s.height)
    ..close();
  @override
  bool shouldReclip(_FuClip o) => false;
}

/// The setback on a burnt talisman.
class _Burnt extends StatelessWidget {
  final String text;
  const _Burnt(this.text);
  @override
  Widget build(BuildContext context) => Transform.rotate(angle: -2 * math.pi / 180, child: ClipPath(clipper: _BurntClip(), child: Container(
        padding: const EdgeInsets.fromLTRB(30, 9, 30, 9),
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFFE8CF8E), Color(0xFFC9A55A)])),
        foregroundDecoration: const BoxDecoration(gradient: LinearGradient(
            colors: [Color(0xFF1A0804), Color(0x995A2A10), Color(0x00000000), Color(0x00000000), Color(0x995A2A10), Color(0xFF1A0804)],
            stops: [0, .06, .16, .84, .94, 1])),
        child: Text(text, style: baloo(13, color: const Color(0xFF5A1208), height: 1)),
      )));
}

class _BurntClip extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    const pts = [(.02, .10), (.07, 0.0), (.14, .14), (.22, .02), (.78, .04), (.86, 0.0), (.92, .16), (.98, .04), (1.0, .5), (.97, .92), (.90, .80),
      (.83, 1.0), (.20, .96), (.12, .84), (.06, 1.0), (0.0, .70)];
    final p = Path()..moveTo(pts[0].$1 * s.width, pts[0].$2 * s.height);
    for (final q in pts.skip(1)) {
      p.lineTo(q.$1 * s.width, q.$2 * s.height);
    }
    return p..close();
  }

  @override
  bool shouldReclip(_BurntClip o) => false;
}

/// Continue / Recover: a gold (or ink) brush stroke, not a capsule.
class _StrokeButton extends StatelessWidget {
  final String label;
  final bool ink;
  final VoidCallback onTap;
  const _StrokeButton({required this.label, required this.ink, required this.onTap});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        semantics: label,
        child: SizedBox(height: 64, child: Stack(fit: StackFit.expand, children: [
          Transform.translate(offset: const Offset(0, 3), child: ClipPath(clipper: _StrokeClip(), child: ColoredBox(color: ink ? const Color(0xFF000000) : K.rose3))),
          ClipPath(clipper: _StrokeClip(), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
              begin: const Alignment(-.2, -1), end: const Alignment(.2, 1),
              colors: ink ? const [Color(0xFF6A3A24), Color(0xFF3A190C), Color(0xFF1A0804)] : const [Color(0xFFFFF0B0), Color(0xFFF2C35A), Color(0xFFC27A1E)],
              stops: const [0, .45, 1])))),
          Padding(padding: const EdgeInsets.only(right: 18), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(label, style: baloo(19, color: ink ? K.cream : K.ink, height: 1)),
            const SizedBox(width: 8),
            Opacity(opacity: .75, child: Text('›', style: brush(22, color: ink ? K.cream : K.ink))),
          ])),
        ])),
      );
}

class _StrokeClip extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    final sx = s.width / 240, sy = s.height / 64;
    return Path()
      ..moveTo(9 * sx, 30 * sy)
      ..cubicTo(10 * sx, 13 * sy, 40 * sx, 7 * sy, 90 * sx, 9 * sy)
      ..cubicTo(140 * sx, 10 * sy, 190 * sx, 5 * sy, 226 * sx, 13 * sy)
      ..cubicTo(236 * sx, 16 * sy, 238 * sx, 26 * sy, 231 * sx, 31 * sy)
      ..cubicTo(238 * sx, 37 * sy, 234 * sx, 49 * sy, 221 * sx, 51 * sy)
      ..cubicTo(180 * sx, 57 * sy, 130 * sx, 53 * sy, 85 * sx, 56 * sy)
      ..cubicTo(45 * sx, 58 * sy, 14 * sx, 53 * sy, 9 * sx, 43 * sy)
      ..cubicTo(6 * sx, 38 * sy, 6 * sx, 34 * sy, 9 * sx, 30 * sy)
      ..close();
  }

  @override
  bool shouldReclip(_StrokeClip o) => false;
}

/// Again: a vermilion 再 seal you stamp.
class _AgainStamp extends StatelessWidget {
  final String label;
  final double now;
  final VoidCallback onTap;
  const _AgainStamp({required this.label, required this.now, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final pulse = .5 + .5 * math.sin(now * 2 * math.pi / 1.8);
    return Pressable(
      onTap: onTap,
      semantics: label,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Transform.rotate(angle: -7 * math.pi / 180, child: Container(
          width: 66,
          height: 66,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: const RadialGradient(center: Alignment(-.3, -.4), radius: 1, colors: [Color(0xFFFF5A3A), Color(0xFFB0180A)], stops: [0, .7]),
            border: Border.all(color: K.goldEdge, width: 3),
            boxShadow: [
              const BoxShadow(color: K.rose, spreadRadius: 2),
              const BoxShadow(color: K.rose3, offset: Offset(0, 4)),
              BoxShadow(color: Color.fromRGBO(255, 90, 58, .75 * pulse), blurRadius: 24),
            ],
          ),
          child: Text('再', style: brush(40, color: K.goldEdge)),
        )),
        const SizedBox(height: 5),
        Text(label.toUpperCase(), style: baloo(13, color: K.goldEdge, height: 1).copyWith(letterSpacing: 1.5,
            shadows: const [Shadow(color: Color(0xFF000000), offset: Offset(0, 1))])),
      ]),
    );
  }
}
