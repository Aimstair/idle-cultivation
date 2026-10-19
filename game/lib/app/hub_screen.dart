// The Cultivate hub (Meditate) and its Train variant, laid out like the ★ Hub board (390 x 844).

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/model.dart';
import '../core/sim.dart';
import 'controller.dart';
import 'sheets.dart';
import 'ui.dart';

class HubScreen extends StatefulWidget {
  final GameController g;
  const HubScreen(this.g, {super.key});
  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> with SingleTickerProviderStateMixin {
  late final AnimationController bob = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);

  @override
  void dispose() {
    bob.dispose();
    super.dispose();
  }

  GameController get g => widget.g;

  @override
  Widget build(BuildContext context) {
    final s = g.state, sim = g.sim;
    final training = s.activity == Activity.train;
    final ground = groundById(training ? s.trainGround : s.meditateGround);
    final qiCapNow = qiCap(s.realm, s.level);
    final hpCapNow = sim.bodyUnlocked ? hpCap(s.bodyStage, s.bodyLayer) + sim.gearStat(ItemKind.robe, 'hp') : sim.hpMaxEff;
    return Stack(children: [
      Positioned.fill(child: img(ground.image!, fit: BoxFit.cover)),
      Positioned.fill(
          child: DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [const Color(0x661E1428), Colors.transparent, Colors.transparent, const Color(0x521E1428)], stops: const [0, 0.16, 0.7, 1])))),
      // the cultivator
      AnimatedBuilder(
        animation: bob,
        builder: (c, _) {
          final y = math.sin(bob.value * math.pi) * (training ? 3 : 6);
          if (training) {
            return Positioned(left: 116, top: 238 - y, child: img(s.female ? 'hero_f_battle' : 'hero_m_stand', h: 300));
          }
          return Positioned(left: 70, top: 208 - y, child: img(s.female ? 'hero_f_meditate' : 'hero_m_meditate', w: 250, h: 344));
        },
      ),
      if (s.focusTime > 0)
        Positioned(left: 95, top: 250, child: IgnorePointer(child: Container(width: 200, height: 200,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [
              (training ? const Color(0xFFB8A8FF) : kGoldLight).withValues(alpha: 0.45), Colors.transparent]))))),
      _topBar(),
      // left rail: gear
      Positioned(left: 6, top: 98, child: _railIcon('gear', 'Gear', () => showBag(context, g), badge: _newGear())),
      Positioned(left: 6, top: 174, child: _railIcon('map', 'Map', () => showGrounds(context, g))),
      // pillars
      Positioned(left: 70, top: 300, height: 200,
          child: GestureDetector(onTap: () => g.setActivity(Activity.train),
              child: Column(children: [img('cap_hp', w: 30, h: 30), Expanded(child: Pillar(value: s.hp, max: sim.hpMaxEff, cap: hpCapNow))]))),
      Positioned(right: 70, top: 300, height: 200,
          child: Column(children: [img('cap_qi', w: 30, h: 30),
            Expanded(child: Pillar(value: s.qi, max: s.qiMax, cap: qiCapNow, qi: true, glow: sim.qiStatus == BtStatus.ready))])),
      // location ribbon
      Positioned(left: 77, top: 556, width: 236, height: 62, child: Stack(children: [
        img('ribbon_location', w: 236, h: 42, fit: BoxFit.fill),
        Positioned(left: 22, top: 4, child: Text(ground.kind == 'meditate' ? '静' : '练', style: brush(22, color: Colors.white))),
        Positioned(left: 58, right: 50, top: 12, child: St(ground.name, size: ground.name.length > 16 ? 12 : 14, align: TextAlign.center)),
        Positioned(left: 62, top: 43, child: Row(children: [
          St(training ? '+${fmt(sim.temperNow)} HP/s' : '+${fmt(sim.qiRateNow)} Qi/s', size: 14, color: training ? const Color(0xFFFFC8BE) : const Color(0xFF9AF6FF)),
          const SizedBox(width: 7),
          St('×${ground.mult.toStringAsFixed(2)}', size: 12, color: kGoldLight),
        ])),
      ])),
      Positioned(left: 60, top: 616, child: training ? _bodyButton(context) : _qiButton(context)),
      Positioned(left: 6, top: 650, child: _focusButton(training)),
      Positioned(right: 6, top: 650, child: _autoToggle()),
      Positioned(left: 0, right: 0, bottom: 0, child: ActivityTiles(g)),
      ToastLayer(g, top: 150),
    ]);
  }

  bool _newGear() => g.state.bag.where((i) => i.isGear).length > g.state.equipped.length && g.state.bag.any((i) => i.isGear);

  Widget _topBar() {
    final s = g.state, sim = g.sim;
    final cap = qiCap(s.realm, s.level);
    final prog = (s.qiMax / cap).clamp(0.0, 1.0);
    return Stack(children: [
      Positioned(left: 4, top: 4, width: 76, height: 76, child: Stack(children: [
        Positioned(left: 9, top: 10, width: 58, height: 56, child: ClipRect(child: OverflowBox(alignment: Alignment.topCenter, maxHeight: 400, maxWidth: 400,
            child: Transform.translate(offset: const Offset(0, 12), child: img('hero_m_stand', h: 230))))),
        img('frame_portrait', w: 76, h: 76),
        Positioned(left: -2, bottom: -6, child: Transform.rotate(angle: -0.14, child: Container(width: 27, height: 27, alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), border: Border.all(color: kGoldLight, width: 2),
                gradient: const RadialGradient(colors: [Color(0xFF3FC79A), Color(0xFF1C6A50)])),
            child: Text(realms[s.realm].hanzi.characters.first, style: brush(15))))),
      ])),
      Positioned(left: 84, top: 7, width: 128, height: 24, child: Stack(children: [
        img('plate_name', w: 128, h: 24, fit: BoxFit.fill),
        Positioned(left: 10, top: 2, child: Row(children: [Text('林月', style: brush(17)), const SizedBox(width: 6), St(s.name, size: 11, color: const Color(0xFFF2D9A8))])),
      ])),
      Positioned(left: 88, top: 35, child: St('${realms[s.realm].name} ${s.level}', size: 13, color: kGoldLight)),
      Positioned(left: 84, top: 54, width: 128, height: 16, child: Stack(children: [
        Positioned(left: 4, top: 4, child: Container(width: 120 * prog, height: 8,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0xFF9AFFD8), Color(0xFF2FC49A), Color(0xFF0E6A50)])))),
        img('bar_progress', w: 128, h: 16, fit: BoxFit.fill),
        Center(child: St('${(prog * 100).floor()}%', size: 10)),
      ])),
      _currency(222, 8, 'cur_stone', fmt(s.stones)),
      _currency(222, 40, 'cur_jade', '${s.jade}'),
      Positioned(left: 332, top: 0, child: GestureDetector(onTap: () => showDebug(context, g),
          child: SizedBox(width: 56, height: 70, child: Stack(alignment: Alignment.topCenter, children: [img('menu', w: 56, h: 56),
            const Positioned(top: 50, child: St('Menu', size: 12))])))),
      if (s.injuries.isNotEmpty) Positioned(left: 84, top: 76, child: _injuries()),
      if (sim.offline) const SizedBox(),
    ]);
  }

  Widget _injuries() {
    final s = g.state;
    final qd = s.injuries.where((i) => i.type == InjuryType.qiDeviation).toList();
    final ii = s.injuries.where((i) => i.type == InjuryType.internalInjury).toList();
    Widget badge(String label, List<Injury> l, Color c) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: GestureDetector(
            onTap: () => showInjuries(context, g),
            child: RosePill(border: c, pad: const EdgeInsets.fromLTRB(6, 2, 8, 1),
                child: Row(mainAxisSize: MainAxisSize.min, children: [img('st_injury', w: 16, h: 16), const SizedBox(width: 3),
                  St('$label ×${l.length} ${fmtTime(l.map((e) => e.remaining).reduce(math.min))}', size: 10, color: c)])),
          ),
        );
    return Row(children: [
      if (qd.isNotEmpty) badge('Qi Dev.', qd, const Color(0xFF9AF6FF)),
      if (ii.isNotEmpty) badge('Injury', ii, kHp1),
    ]);
  }

  Widget _currency(double l, double t, String icon, String v) => Positioned(left: l, top: t, width: 108, height: 26, child: Stack(clipBehavior: Clip.none, children: [
        img('bar_currency', w: 108, h: 26, fit: BoxFit.fill),
        Positioned(left: -13, top: -3, child: img(icon, w: 32, h: 32)),
        Positioned(right: 14, top: 5, child: St(v, size: 14)),
      ]));

  Widget _railIcon(String icon, String label, VoidCallback onTap, {bool badge = false}) => GestureDetector(
        onTap: () {
          g.audio.sfx('ui_tap');
          onTap();
        },
        child: SizedBox(width: 64, height: 74, child: Stack(alignment: Alignment.topCenter, children: [
          img(icon, w: 64, h: 64),
          Positioned(top: 56, child: St(label, size: 13)),
          if (badge) Positioned(right: 0, top: 0, child: Container(width: 14, height: 14,
              decoration: BoxDecoration(shape: BoxShape.circle, color: kLacquer, border: Border.all(color: Colors.white, width: 2)))),
        ])),
      );

  Widget _bigButton({required String hanzi, required String title, required String sub, Color subColor = kGoldLight, bool enabled = true, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: enabled ? 1 : 0.62,
        child: SizedBox(width: 270, height: 106, child: Stack(children: [
          if (enabled)
            Positioned(left: 20, right: 20, top: 22, bottom: 26, child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(color: const Color(0xFFFFC86E).withValues(alpha: 0.8), blurRadius: 18)]))),
          img('btn_breakthrough', w: 270, h: 106, fit: BoxFit.fill),
          Positioned(left: 44, top: 26, child: Text(hanzi, style: brush(36, color: const Color(0xFFFFD45A)).copyWith(shadows: const [Shadow(color: kRose, blurRadius: 2, offset: Offset(0, 2))]))),
          Positioned(left: 112, right: 20, top: 31, child: St(title, size: title.length > 15 ? 14.5 : title.length > 11 ? 16.5 : 19, align: TextAlign.center)),
          Positioned(left: 112, right: 20, top: 56, child: St(sub, size: 11.5, color: subColor, align: TextAlign.center)),
        ])),
      ),
    );
  }

  Widget _qiButton(BuildContext context) {
    final s = g.state, sim = g.sim;
    final st = sim.qiStatus;
    final gate = s.level >= 9;
    final target = gate ? (s.realm + 1 < realms.length ? realms[s.realm + 1].name : '') : '${realms[s.realm].id} ${s.level + 1}';
    switch (st) {
      case BtStatus.growing:
        final pct = (s.qiMax / qiCap(s.realm, s.level) * 100).floor();
        return _bigButton(hanzi: '聚气', title: 'Gathering Qi', sub: 'Max Qi $pct% of the cap', enabled: false, onTap: () => g.audio.sfx('ui_error'));
      case BtStatus.nextMilestone:
        return _bigButton(hanzi: '金丹', title: 'Golden Core', sub: 'Heavenly Tribulation · M1', enabled: false, onTap: () => g.audio.sfx('ui_error'));
      case BtStatus.needPill:
        return _bigButton(hanzi: '突破', title: 'Break Through', sub: 'Needs a Foundation Pill', subColor: kHp1, enabled: false, onTap: () => showBreakthrough(context, g));
      case BtStatus.short:
        return _bigButton(hanzi: '突破', title: 'Break Through', sub: 'Not enough Qi · refilling', subColor: kHp1, onTap: () => showBreakthrough(context, g));
      case BtStatus.ready:
        return _bigButton(hanzi: '突破', title: 'Break Through', sub: '→ $target', onTap: () {
          if (gate) {
            showBreakthrough(context, g);
          } else {
            g.act((sm) => sm.attemptQi());
          }
        });
    }
  }

  Widget _bodyButton(BuildContext context) {
    final s = g.state, sim = g.sim;
    if (!sim.bodyUnlocked) {
      return _bigButton(hanzi: '炼体', title: 'Rest & Heal', sub: 'Body Cultivation opens at Qi Condensation', enabled: false, onTap: () {});
    }
    final st = sim.bodyStatus;
    final stage = bodyStages[s.bodyStage];
    final next = s.bodyLayer >= 9 ? (s.bodyStage + 1 < bodyStages.length ? bodyStages[s.bodyStage + 1].name : '') : '${stage.name} ${s.bodyLayer + 1}';
    switch (st) {
      case BtStatus.growing:
        final pct = (s.hpMax / hpCap(s.bodyStage, s.bodyLayer) * 100).floor();
        return _bigButton(hanzi: '炼体', title: '${stage.name} ${s.bodyLayer}', sub: 'Max HP $pct% of the cap', enabled: false, onTap: () {});
      case BtStatus.nextMilestone:
        return _bigButton(hanzi: '炼体', title: 'Iron Bone peak', sub: 'Silver Marrow · M1', enabled: false, onTap: () {});
      case BtStatus.needPill:
        final mats = stage.materials.entries.map((e) => '${items[e.key]!.name} ${g.sim.count(e.key)}/${e.value}').join(' · ');
        return _bigButton(hanzi: '炼体', title: 'Temper Body', sub: mats, subColor: kHp1, enabled: false, onTap: () {});
      case BtStatus.short:
        return _bigButton(hanzi: '炼体', title: 'Temper Body', sub: 'Not enough HP · refilling', subColor: kHp1, onTap: () => showBodyConfirm(context, g));
      case BtStatus.ready:
        return _bigButton(hanzi: '炼体', title: 'Temper Body', sub: '→ $next', onTap: () => g.act((sm) => sm.attemptBody()));
    }
  }

  Widget _focusButton(bool training) {
    final s = g.state;
    final active = s.focusTime > 0;
    final cd = s.focusCd > 0 && !active;
    return GestureDetector(
      onTap: () => g.act((sm) => sm.focus(), sfx: 'shield_up'),
      child: SizedBox(width: 60, height: 74, child: Stack(alignment: Alignment.topCenter, children: [
        Container(width: 54, height: 54, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kRose, width: 2.5),
            gradient: RadialGradient(colors: active ? [kGoldLight, kGoldDeep] : [const Color(0xFF8A4A26), kRoseMid, kRose]),
            boxShadow: [BoxShadow(color: kGoldDeep, spreadRadius: active ? 3 : 1.5)]),
            alignment: Alignment.center,
            child: Text(training ? '推' : '定', style: brush(26, color: active ? kRose : kGoldLight))),
        Positioned(top: 52, child: St(active ? '${s.focusTime.ceil()}s' : cd ? '${s.focusCd.ceil()}s' : (training ? 'Push' : 'Focus'), size: 12,
            color: cd ? kDim : Colors.white)),
      ])),
    );
  }

  Widget _autoToggle() {
    final on = g.state.autoRoutine;
    return GestureDetector(
      onTap: () => g.act((sm) => sm.s.autoRoutine = !sm.s.autoRoutine, sfx: 'ui_tap'),
      child: SizedBox(width: 56, height: 70, child: Stack(alignment: Alignment.topCenter, children: [
        Opacity(opacity: on ? 1 : 0.5, child: img('act_auto', w: 56, h: 56)),
        Positioned(top: 48, child: St(on ? 'Auto' : 'Auto off', size: 12, color: on ? Colors.white : kDim)),
      ])),
    );
  }
}
