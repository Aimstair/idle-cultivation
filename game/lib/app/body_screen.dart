// The Train screen: the "Cultivate · Body" board's layout (stage seal + layer bar, stage ladder,
// body with meridian points, tall HP pillar, hold-to-push, Temper Through, exercise row, tiles),
// drawn in the final rosewood-and-gold style of the ★ Hub board.

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/sim.dart';
import 'controller.dart';
import 'sheets.dart';
import 'ui.dart';

const _stageHanzi = {-1: '凡体', 0: '铜皮', 1: '铁骨', 2: '银髓'};
const _stageNames = {-1: 'Mortal Body', 0: 'Copper Skin', 1: 'Iron Bone', 2: 'Silver Marrow'};

class BodyScreen extends StatefulWidget {
  final GameController g;
  const BodyScreen(this.g, {super.key});
  @override
  State<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends State<BodyScreen> with SingleTickerProviderStateMixin {
  late final AnimationController clock = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
  GameController get g => widget.g;

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = g.state, sim = g.sim;
    final ground = groundById(s.trainGround);
    final unlocked = sim.bodyUnlocked;
    final stage = s.bodyStage;
    final cap = unlocked ? hpCap(stage, s.bodyLayer) + sim.gearStat(ItemKind.robe, 'hp') : sim.hpMaxEff;
    final layerFrac = unlocked ? (s.hpMax / hpCap(stage, s.bodyLayer)).clamp(0.0, 1.0) : 0.0;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: img(ground.image!, fit: BoxFit.cover)),
      Positioned(left: 0, right: 0, top: 0, height: 150, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF1E1428).withValues(alpha: 0.6), Colors.transparent]))))),
      Positioned(left: 0, right: 0, top: 470, bottom: 0, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, const Color(0xFF1E1428).withValues(alpha: 0.55)]))))),

      // ===== header: stage seal, name, layer bar, tempering rate
      Positioned(left: 12, top: 12, child: _seal(_stageHanzi[stage]!, 46)),
      Positioned(left: 68, top: 14, child: St(unlocked ? '${_stageNames[stage]} ${s.bodyLayer}' : 'Mortal Body', size: 19)),
      Positioned(left: 68, top: 42, child: Row(children: [
        for (var i = 1; i <= 9; i++)
          Container(
            width: 22, height: 8, margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), border: Border.all(color: kRose, width: 1.5), color: kRoseDark),
            child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(
              widthFactor: !unlocked ? 0 : i < s.bodyLayer ? 1 : i == s.bodyLayer ? layerFrac : 0,
              child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(3),
                  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFE6DCFF), Color(0xFF8C7BD9), Color(0xFF5A48B0)]))),
            )),
          ),
      ])),
      Positioned(right: 12, top: 14, child: RosePill(border: const Color(0xFFB8A8FF), pad: const EdgeInsets.fromLTRB(4, 3, 10, 2), child: Row(mainAxisSize: MainAxisSize.min, children: [
        img('stat_tempering', w: 20, h: 20), const SizedBox(width: 4),
        St('+${fmt(sim.temperNow)}/s', size: 13, color: const Color(0xFFDCD6F5)),
      ]))),

      // ===== stage ladder
      Positioned(left: 12, top: 118, child: _ladder()),

      // ===== the body, with meridian points lit per tempered layer
      AnimatedBuilder(animation: clock, builder: (c, _) {
        final t = clock.value * 12;
        final pump = s.focusTime > 0 ? 3.0 * math.sin(t * math.pi * 2 * 1.5).abs() : 1.5 * math.sin(t / 2.4 * math.pi * 2);
        return Positioned(left: 116, top: 150 - pump, child: GestureDetector(
          onLongPress: () => g.act((sm) => sm.focus(), sfx: 'prg_train_start'),
          onTap: () => g.act((sm) => sm.focus(), sfx: 'prg_train_start'),
          child: SizedBox(width: 158, height: 330, child: Stack(clipBehavior: Clip.none, children: [
            if (s.focusTime > 0)
              Positioned(left: -40, top: 40, child: Container(width: 238, height: 238, decoration: const BoxDecoration(shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [Color(0x80B8A8FF), Color(0x00B8A8FF)])))),
            img(s.female ? 'hero_f_battle' : 'hero_m_stand', w: 158, h: 330),
            ..._meridians(t, unlocked ? s.bodyLayer - 1 + layerFrac : 0),
          ])),
        ));
      }),

      // ===== tall HP pillar
      Positioned(right: 30, top: 118, child: _hpPillar(s.hp, sim.hpMaxEff, cap)),
      Positioned(right: 14, top: 430, width: 64, child: Column(children: [
        img('cap_hp', w: 22, h: 22),
        St(fmt(s.hp), size: 13),
        St('/${fmt(cap)}', size: 11, color: kMuted),
      ])),

      Positioned(left: 0, right: 0, top: 490, child: Center(child: IgnorePointer(child: _pushPill()))),
      Positioned(left: 60, top: 516, child: _temperButton(context)),
      Positioned(left: 0, right: 0, top: 628, child: _exercises(context)),

      Positioned(right: 4, top: 560, child: GestureDetector(
        onTap: () => g.act((sm) => sm.s.autoRoutine = !sm.s.autoRoutine, sfx: 'ui_tap'),
        child: SizedBox(width: 50, height: 60, child: Stack(alignment: Alignment.topCenter, children: [
          Opacity(opacity: s.autoRoutine ? 1 : 0.45, child: img('act_auto', w: 48, h: 48)),
          Positioned(top: 42, child: St(s.autoRoutine ? 'Auto' : 'Off', size: 11, color: s.autoRoutine ? Colors.white : kDim)),
        ])),
      )),
      Positioned(left: 0, right: 0, bottom: 0, child: ActivityTiles(g)),
      ToastLayer(g, top: 176),
    ]);
  }

  Widget _seal(String hz, double size, {bool dim = false, bool gold = false}) => Transform.rotate(angle: -0.06, child: Container(
        width: size, height: size, alignment: Alignment.center,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: dim ? kDim : kGoldLight, width: 2),
            gradient: RadialGradient(center: const Alignment(-0.3, -0.4), colors: dim ? const [Color(0xFF6A5040), Color(0xFF2A1008)] : gold ? const [Color(0xFFFFE7A0), Color(0xFFD69A2A)] : const [Color(0xFFF04A30), Color(0xFF9E1208)]),
            boxShadow: const [BoxShadow(color: kRose, spreadRadius: 1.5)]),
        child: Text('${hz[0]}\n${hz[1]}', textAlign: TextAlign.center, style: brush(size * 0.36, color: dim ? const Color(0xFFC9B49A) : gold ? kRose : kGoldLight).copyWith(height: 0.9)),
      ));

  Widget _ladder() {
    final s = g.state;
    final rows = <Widget>[];
    for (var st = 0; st <= 2; st++) {
      final done = s.bodyStage > st;
      final now = s.bodyStage == st;
      final dim = s.bodyStage < st;
      rows.add(Stack(clipBehavior: Clip.none, children: [
        Container(padding: EdgeInsets.all(now ? 3 : 0), decoration: BoxDecoration(shape: BoxShape.circle,
            boxShadow: now ? [BoxShadow(color: kGoldLight.withValues(alpha: 0.7), blurRadius: 10, spreadRadius: 1)] : null),
            child: _seal(_stageHanzi[st]!, now ? 48 : 40, dim: dim, gold: done)),
        if (done) Positioned(right: -6, bottom: -6, child: Container(width: 18, height: 18, alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: kJade, border: Border.all(color: Colors.white, width: 2)),
            child: const Icon(Icons.check, size: 11, color: Colors.white))),
      ]));
      if (st < 2) rows.add(Container(width: 3, height: 18, margin: const EdgeInsets.only(left: 22), color: dim || now ? const Color(0x669A8A7A) : kGold));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }

  /// Nine meridian points over the body (dantian first, then outward). `lit` may be fractional.
  List<Widget> _meridians(double t, double lit) {
    const pts = [[79.0, 186.0], [79, 150], [79, 120], [54, 112], [104, 112], [40, 160], [118, 160], [64, 252], [94, 252]];
    final out = <Widget>[];
    for (var i = 0; i < pts.length; i++) {
      final on = lit >= i + 1;
      final partial = !on && lit > i;
      final pulse = 0.6 + 0.4 * math.sin(t * math.pi * 2 * 0.8 + i);
      final a = on ? pulse : partial ? (lit - i) * pulse : 0.18;
      out.add(Positioned(left: pts[i][0] - 7, top: pts[i][1] - 7, child: IgnorePointer(child: Container(width: 14, height: 14,
          decoration: BoxDecoration(shape: BoxShape.circle, color: Color.lerp(const Color(0x408C7BD9), const Color(0xFFE6DCFF), a)!.withValues(alpha: 0.35 + 0.65 * a),
              border: Border.all(color: const Color(0xFF6E5DC0).withValues(alpha: 0.6 + 0.4 * a), width: 1.5),
              boxShadow: [if (on || partial) BoxShadow(color: const Color(0xFFB8A8FF).withValues(alpha: a), blurRadius: 10, spreadRadius: 1)])))));
    }
    return out;
  }

  Widget _hpPillar(double cur, double max, double cap) {
    final fMax = cap <= 0 ? 0.0 : (max / cap).clamp(0.0, 1.0);
    final fCur = cap <= 0 ? 0.0 : (cur / cap).clamp(0.0, 1.0);
    return SizedBox(width: 30, height: 310, child: Container(
      decoration: BoxDecoration(color: kRoseDark, borderRadius: BorderRadius.circular(8), border: Border.all(color: kGold, width: 2.2),
          boxShadow: const [BoxShadow(color: kRose, spreadRadius: 1.5)]),
      child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LayoutBuilder(builder: (c, box) => Stack(alignment: Alignment.bottomCenter, children: [
        Container(height: box.maxHeight * fMax, color: const Color(0x4DF0786E)),
        AnimatedContainer(duration: const Duration(milliseconds: 200), height: box.maxHeight * fCur, decoration: const BoxDecoration(gradient: LinearGradient(
            colors: [Color(0xFF8E140A), Color(0xFFF0503A), Color(0xFFA81A0E)], stops: [0, 0.45, 1]))),
        Positioned(left: 4, top: 0, bottom: 0, child: Container(width: 4, color: Colors.white.withValues(alpha: 0.35))),
        if (fMax < 0.995) Positioned(left: 0, right: 0, bottom: box.maxHeight * fMax - 1, child: Container(height: 2, color: kGoldLight)),
      ]))),
    ));
  }

  Widget _pushPill() {
    final s = g.state;
    final active = s.focusTime > 0;
    final text = active ? 'Pushing · ${s.focusTime.ceil()}s' : s.focusCd > 0 ? 'Push in ${s.focusCd.ceil()}s' : '◎ Hold body to push · +50%';
    return RosePill(pad: const EdgeInsets.fromLTRB(9, 2, 10, 1), border: active ? const Color(0xFFB8A8FF) : kGold,
        child: Text(text, style: baloo(11, color: active ? const Color(0xFFDCD6F5) : s.focusCd > 0 ? kDim : kCream)));
  }

  Widget _temperButton(BuildContext context) {
    final s = g.state, sim = g.sim;
    var title = 'Temper Through';
    String sub;
    var lit = false;
    VoidCallback onTap = () => g.audio.sfx('ui_error');
    if (!sim.bodyUnlocked) {
      title = 'Rest & Heal';
      sub = 'Body Cultivation opens at Qi Condensation';
    } else {
      final st = sim.bodyStatus;
      final cap = hpCap(s.bodyStage, s.bodyLayer);
      final next = s.bodyLayer >= 9 ? (s.bodyStage + 1 < bodyStages.length ? bodyStages[s.bodyStage + 1].name : '') : '${_stageNames[s.bodyStage]} ${s.bodyLayer + 1}';
      switch (st) {
        case BtStatus.ready:
          sub = '→ $next';
          lit = true;
          onTap = () => g.act((sm) => sm.attemptBody());
        case BtStatus.growing:
          final left = (cap - s.hpMax) / math.max(0.01, growthEfficiency * sim.temperNow);
          sub = s.hp < sim.hpMaxEff - 0.01 ? 'Refilling HP · ${fmtTime((sim.hpMaxEff - s.hp) / math.max(0.01, sim.temperNow))}' : 'Tempering · ~${fmtTime(left)}';
        case BtStatus.short:
          sub = 'Not enough HP · refilling';
          onTap = () => showBodyConfirm(context, g);
        case BtStatus.needPill:
          final mats = bodyStages[s.bodyStage].materials.entries.map((e) => '${items[e.key]!.name} ${sim.count(e.key)}/${e.value}').join(' · ');
          sub = mats;
        case BtStatus.nextMilestone:
          title = 'Iron Bone peak';
          sub = 'Silver Marrow · M1';
      }
    }
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(width: 270, height: 106, child: Stack(clipBehavior: Clip.none, children: [
        if (lit)
          AnimatedBuilder(animation: clock, builder: (c, _) {
            final p = 0.5 + 0.5 * (0.5 + 0.5 * math.sin(clock.value * 12 / 2.2 * math.pi * 2));
            return Positioned(left: 20, right: 20, top: 22, bottom: 26, child: Opacity(opacity: p, child: Container(decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30), boxShadow: const [BoxShadow(color: Color(0xE6C8B8FF), blurRadius: 18, spreadRadius: 2)]))));
          }),
        ColorFiltered(
          colorFilter: lit ? const ColorFilter.mode(Colors.transparent, BlendMode.dst) : const ColorFilter.matrix([
            0.62, 0.25, 0.08, 0, 0, 0.18, 0.62, 0.08, 0, 0, 0.18, 0.25, 0.5, 0, 0, 0, 0, 0, 1, 0]),
          child: img('btn_breakthrough', w: 270, h: 106, fit: BoxFit.fill),
        ),
        Positioned(left: 30, top: 26, width: 84, height: 50, child: Center(child: goldHanzi('炼体', 36))),
        Positioned(left: 110, width: 138, top: 30, height: 28, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: St(title, size: 20, stroke: 4)))),
        Positioned(left: 110, width: 138, top: 58, height: 18, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
            child: St(sub, size: 12, color: lit ? kGoldLight : const Color(0xFFF2D9A8), stroke: 3)))),
      ])),
    );
  }

  Widget _exercises(BuildContext context) {
    Widget tile(String icon, String label, {bool active = false, bool locked = true, String? chip}) => GestureDetector(
          onTap: locked ? () => showSoon(context, g, label, 'Training exercises with mastery levels, Medicinal Baths and Healing Pills arrive in M1. For now every Train session uses Stone Lifting.') : null,
          child: SizedBox(width: 58, height: 70, child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
            Container(width: 54, height: 54, decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: kRose, width: 2),
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: active ? const [Color(0xFF8C7BD9), Color(0xFF4A3A9A)] : const [kRoseMid, kRose]),
                boxShadow: [BoxShadow(color: active ? const Color(0xFFDCD6F5) : kGoldDeep, spreadRadius: active ? 2 : 1)]),
                padding: const EdgeInsets.all(7), child: Opacity(opacity: locked ? 0.5 : 1, child: img(icon))),
            if (locked) const Positioned(right: 2, top: 2, child: Icon(Icons.lock, size: 13, color: Color(0xFFC9B49A))),
            Positioned(top: 50, child: Chip2(chip ?? label, color: active ? const Color(0xFFDCD6F5) : kMuted)),
          ])),
        );
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      tile('stat_def', 'Stone Lifting', active: true, locked: false, chip: 'Stone'),
      const SizedBox(width: 6),
      tile('stat_hp', 'Waterfall Endurance', chip: 'M1'),
      const SizedBox(width: 6),
      tile('stat_atk', 'Iron Sand Palm', chip: 'M1'),
      Container(width: 2, height: 46, margin: const EdgeInsets.symmetric(horizontal: 10), color: kGold.withValues(alpha: 0.6)),
      tile('item_bath_medicinal', 'Medicinal Bath', chip: 'M1'),
      const SizedBox(width: 6),
      tile('item_healing_pill', 'Healing Pill', chip: 'M1'),
    ]);
  }
}
