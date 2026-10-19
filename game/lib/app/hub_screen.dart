// The Cultivate hub: a 1:1 port of the ★ Hub · visual target board (HubFinal.dc.html, 390 x 844),
// driven by live state. Background = the selected Meditation Site (Cultivation Grounds were drawn
// as the hub backgrounds). Hold the cultivator for Meditation Focus.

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
  // one slow clock drives every ambient animation (halos, breath, motes, petals, bob)
  late final AnimationController clock = AnimationController(vsync: this, duration: const Duration(seconds: 36))..repeat();

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  GameController get g => widget.g;

  @override
  Widget build(BuildContext context) {
    final s = g.state, sim = g.sim;
    final ground = groundById(s.meditateGround);
    final qiCapNow = qiCap(s.realm, s.level);
    final hpCapNow = sim.bodyUnlocked ? hpCap(s.bodyStage, s.bodyLayer) + sim.gearStat(ItemKind.robe, 'hp') : sim.hpMaxEff;
    final ready = sim.qiStatus == BtStatus.ready;
    return Stack(clipBehavior: Clip.none, children: [
      // ===== painted world: the meditation site
      Positioned.fill(child: img(ground.image!, fit: BoxFit.cover)),
      Positioned(left: 0, right: 0, top: 0, height: 130, child: IgnorePointer(child: ColoredBox(color: const Color(0xFF1E1428).withValues(alpha: 0.22)))),
      Positioned(left: 0, right: 0, top: 610, bottom: 0, child: IgnorePointer(child: ColoredBox(color: const Color(0xFF1E1428).withValues(alpha: 0.32)))),

      // ===== live VFX behind the cultivator: breath glow + two halos
      AnimatedBuilder(animation: clock, builder: (c, _) {
        final t = clock.value * 36;
        final breathe = 0.5 + 0.5 * math.sin(t / 4 * math.pi * 2);
        return Stack(children: [
          Positioned(left: 55, top: 226, child: IgnorePointer(child: Transform.scale(scale: 0.96 + 0.08 * breathe, child: Opacity(opacity: 0.55 + 0.45 * breathe,
              child: Container(width: 280, height: 280, decoration: const BoxDecoration(shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [Color(0x80FFE7A0), Color(0x00FFE7A0)]))))))),
          Positioned(left: 105, top: 200, child: IgnorePointer(child: Transform.rotate(angle: t / 18 * math.pi * 2,
              child: CustomPaint(size: const Size.square(180), painter: _Ring(const Color(0xD9FFE7A0), 2, dash: true))))),
          Positioned(left: 121, top: 216, child: IgnorePointer(child: Transform.rotate(angle: -t / 26 * math.pi * 2,
              child: CustomPaint(size: const Size.square(148), painter: _Ring(const Color(0xE6FFF6D6), 1.5, dash: false))))),
        ]);
      }),

      // ===== the cultivator (hold for Meditation Focus)
      AnimatedBuilder(animation: clock, builder: (c, _) {
        final t = clock.value * 36;
        final y = 4 * math.sin(t / 4 * math.pi * 2);
        return Positioned(left: 70, top: 208 - y, child: GestureDetector(
          onLongPress: () => g.act((sm) => sm.focus(), sfx: 'shield_up'),
          onTap: () => g.act((sm) => sm.focus(), sfx: 'shield_up'),
          child: Container(
            decoration: BoxDecoration(boxShadow: [BoxShadow(color: const Color(0x8CFFECBE), blurRadius: 14, spreadRadius: -30)]),
            child: img(s.female ? 'hero_f_meditate' : 'hero_m_meditate', w: 250, h: 344),
          ),
        ));
      }),
      // golden core pulse at the dantian
      AnimatedBuilder(animation: clock, builder: (c, _) {
        final p = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(clock.value * 36 / 3 * math.pi * 2));
        return Positioned(left: 171, top: 378, child: IgnorePointer(child: Opacity(opacity: p, child: Container(width: 48, height: 48,
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0xD9FFF0B4), Color(0x00FFD678)]))))));
      }),
      if (s.focusTime > 0)
        Positioned(left: 70, top: 220, child: IgnorePointer(child: Container(width: 250, height: 250,
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0x99FFE7A0), Color(0x00FFE7A0)]))))),

      // ===== live VFX in front: rising motes and drifting petals
      AnimatedBuilder(animation: clock, builder: (c, _) {
        final t = clock.value * 36;
        final motes = <Widget>[];
        const mx = <double>[150, 236, 176, 214, 126, 262], my = <double>[500, 510, 490, 500, 470, 480];
        for (var i = 0; i < 6; i++) {
          final k = ((t - i * 0.7) % 4.5) / 4.5;
          final op = k < 0.15 ? k / 0.15 : (1 - k);
          final cyan = i % 2 == 1;
          motes.add(Positioned(left: mx[i], top: my[i] - 200 * k.toDouble(), child: Transform.scale(scale: 0.6 + 0.5 * k, child: Opacity(opacity: op.clamp(0, 1).toDouble(),
              child: Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: cyan ? const Color(0xFFB8E8FF) : const Color(0xFFFFF0B8),
                  boxShadow: [BoxShadow(color: cyan ? const Color(0xE66EB4FF) : const Color(0xE6FFE08A), blurRadius: 8, spreadRadius: 2)]))))));
        }
        const px = [320.0, 350, 300];
        const py = [150.0, 110, 180];
        for (var i = 0; i < 3; i++) {
          final k = ((t - i * 3) % 9) / 9;
          final op = k < 0.1 ? k / 0.1 : 1 - k;
          motes.add(Positioned(left: px[i] - 160 * k, top: py[i] + 260 * k, child: Transform.rotate(angle: k * 5.6, child: Opacity(opacity: (op * 0.95).clamp(0, 1).toDouble(),
              child: Container(width: 9, height: 6, decoration: const BoxDecoration(color: Color(0xFFF7B6C8), borderRadius: BorderRadius.only(topLeft: Radius.circular(6), bottomRight: Radius.circular(6))))))));
        }
        return IgnorePointer(child: Stack(children: motes));
      }),

      // ===== UI kit
      ..._topBar(),
      Positioned(left: 98, top: 84, width: 216, height: 80, child: _goalBubble()),

      // left rail
      Positioned(left: 6, top: 90, child: _rail('map', 'Map', () => showGrounds(context, g))),
      Positioned(left: 6, top: 166, child: _rail('alchemy', 'Alchemy', () => showSoon(context, g, 'Alchemy', 'The furnace and pill recipes arrive in M1. Until then the elder gifts your Foundation Pill at Qi Sea 9.'))),
      Positioned(left: 6, top: 242, child: _rail('gear', 'Gear', () => g.openOverlay('character'), badge: _gearBadge())),
      Positioned(left: 6, top: 318, child: _rail('pets', 'Pets', () => showSoon(context, g, 'Pets', 'Spirit beasts join at Nascent Soul (M2).'), wobble: true)),
      Positioned(left: 6, top: 394, child: _rail('mail', 'Mail', () => showSoon(context, g, 'Mail', 'Rewards and notices arrive with M1.'))),
      Positioned(left: 6, top: 478, child: _rail('starter', 'Starter', () => showSoon(context, g, 'Starter Pack', 'The shop and its offers arrive in M1.'), tag: 'Best Value!', wobble: true)),
      // right rail
      Positioned(right: 6, top: 90, child: _rail('quests', 'Quests', () => showSoon(context, g, 'Quests', 'Daily quests and the main quest arrive in M1; the Next Goal bubble guides you for now.'))),
      Positioned(right: 6, top: 166, child: _rail('shop', 'Shop', () => showSoon(context, g, 'Shop', 'The Sword Pavilion and Jade shop arrive in M1.'), freeTag: true)),
      Positioned(right: 6, top: 242, child: _rail('event', 'Event', () => showSoon(context, g, 'Events', 'Festivals and event maps come after launch.'), chip: 'Soon')),
      Positioned(right: 6, top: 318, child: _rail('rebirth', 'Rebirth', () => showSoon(context, g, 'Rebirth', 'Reincarnation unlocks at Golden Core (M1).'))),
      Positioned(right: 6, top: 394, child: _rail('ranks', 'Ranks', () => showSoon(context, g, 'Leaderboards', 'Realm, power and Trial Tower ranks arrive with cloud save (M2).'))),

      // HP / Qi pillars
      Positioned(left: 76, top: 296, child: GestureDetector(onTap: () => g.setActivity(Activity.train),
          child: _pillar(s.hp, sim.hpMaxEff, hpCapNow, false, false))),
      Positioned(right: 76, top: 296, child: _pillar(s.qi, s.qiMax, qiCapNow, true, ready)),

      // focus hint
      Positioned(left: 0, right: 0, top: 532, child: Center(child: IgnorePointer(child: _focusPill()))),

      // location ribbon
      Positioned(left: 77, top: 560, width: 236, height: 62, child: GestureDetector(onTap: () => showGrounds(context, g), child: Stack(children: [
        img('ribbon_location', w: 236, h: 42, fit: BoxFit.fill),
        Positioned(left: 22, top: 2, width: 36, height: 36, child: Center(child: Text(_groundGlyph(ground), style: brush(22, color: Colors.white).copyWith(
            shadows: const [Shadow(color: kRose, blurRadius: 2), Shadow(color: kRose, offset: Offset(0, 2))])))),
        Positioned(left: 62, width: 122, top: 13, child: St(ground.name, size: ground.name.length > 14 ? 12 : 15, align: TextAlign.center)),
        Positioned(left: 62, top: 43, child: Row(children: [
          St('+${fmt(sim.qiRateNow)} Qi/s', size: 15, color: const Color(0xFF9AF6FF)),
          const SizedBox(width: 7),
          St('×${ground.mult.toStringAsFixed(2)}', size: 12.5, color: kGoldLight),
        ])),
      ]))),

      // break through
      Positioned(left: 60, top: 620, child: _breakThrough(context)),

      // auto
      Positioned(right: 4, top: 660, child: GestureDetector(
        onTap: () => g.act((sm) => sm.s.autoRoutine = !sm.s.autoRoutine, sfx: 'ui_tap'),
        child: SizedBox(width: 56, height: 66, child: Stack(alignment: Alignment.topCenter, children: [
          Opacity(opacity: s.autoRoutine ? 1 : 0.45, child: img('act_auto', w: 56, h: 56)),
          Positioned(top: 48, child: St(s.autoRoutine ? 'Auto' : 'Auto off', size: 12, color: s.autoRoutine ? Colors.white : kDim)),
        ])),
      )),

      // activities
      Positioned(left: 0, right: 0, bottom: 0, child: ActivityTiles(g)),
      ToastLayer(g, top: 176),
    ]);
  }

  String _groundGlyph(GroundDef gr) => const {'bamboo_hermitage': '木', 'humble_hut': '静'}[gr.id] ?? '静';

  bool _gearBadge() {
    final sim = g.sim;
    for (final it in g.state.bag) {
      if (!it.isGear || g.state.equipped.values.contains(it.uid)) continue;
      final cur = sim.equippedItem(it.def.kind);
      if (cur == null || it.rarity.index > cur.rarity.index) return true;
    }
    return false;
  }

  // ------------------------------------------------------------------ top bar (portrait, name, realm, progress, currencies, menu)
  List<Widget> _topBar() {
    final s = g.state, sim = g.sim;
    final cap = qiCap(s.realm, s.level);
    final prog = (s.qiMax / cap).clamp(0.0, 1.0);
    final hanzi = realms[s.realm].hanzi;
    return [
      Positioned(left: 4, top: 4, width: 76, height: 76, child: GestureDetector(
        onTap: () => g.openOverlay('character'),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 9, top: 10, width: 58, height: 56, child: ClipRect(child: Container(
            decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -0.4), colors: [Color(0xFF4E6AC0), Color(0xFF1A2450)])),
            child: Stack(clipBehavior: Clip.hardEdge, children: [Positioned(left: -46, top: -14, child: img('hero_m_portrait', w: 150, h: 225))]),
          ))),
          img('frame_portrait', w: 76, h: 76),
          Positioned(left: -2, bottom: -6, child: Transform.rotate(angle: -0.14, child: Container(width: 27, height: 27, alignment: Alignment.center,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), border: Border.all(color: kGoldLight, width: 2),
                  gradient: const RadialGradient(center: Alignment(-0.3, -0.4), colors: [Color(0xFFF04A30), Color(0xFF9E1208)]),
                  boxShadow: const [BoxShadow(color: kRose, spreadRadius: 1.5)]),
              child: Text('${hanzi[0]}\n${hanzi[1]}', textAlign: TextAlign.center, style: brush(12).copyWith(height: 0.85))))),
          if (s.injuries.isNotEmpty)
            Positioned(right: -6, bottom: -6, child: GestureDetector(onTap: () => showInjuries(context, g), child: Container(
              padding: const EdgeInsets.fromLTRB(3, 2, 5, 1),
              decoration: BoxDecoration(color: kRose, borderRadius: BorderRadius.circular(10), border: Border.all(color: kHp1, width: 1.5)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [img('st_injury', w: 14, h: 14), St('×${s.injuries.length}', size: 10, color: kHp1)]),
            ))),
        ]),
      )),
      Positioned(left: 84, top: 7, width: 128, height: 24, child: Stack(children: [
        img('plate_name', w: 128, h: 24, fit: BoxFit.fill),
        Positioned(left: 10, top: 0, bottom: 0, child: Row(children: [
          Text('林月', style: brush(17).copyWith(shadows: const [Shadow(color: kRose, offset: Offset(0, 2))])),
          const SizedBox(width: 6),
          St(s.name, size: 11, color: const Color(0xFFF2D9A8)),
        ])),
      ])),
      Positioned(left: 88, top: 35, child: St('${realms[s.realm].name} ${s.level}', size: realms[s.realm].name.length > 18 ? 11.5 : 13.5, color: kGoldLight)),
      Positioned(left: 84, top: 54, width: 128, height: 16, child: Stack(children: [
        Positioned(left: 4, top: 4, child: Container(width: 120 * prog, height: 8, decoration: BoxDecoration(borderRadius: BorderRadius.circular(4),
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF9AFFD8), Color(0xFF2FC49A), Color(0xFF0E6A50)]),
            boxShadow: const [BoxShadow(color: Color(0xFF6FE0B4), blurRadius: 6)]))),
        img('bar_progress', w: 128, h: 16, fit: BoxFit.fill),
        Center(child: St('${(prog * 100).floor()}%', size: 10)),
      ])),
      _currency(8, 'cur_stone', fmt(s.stones), plus: false),
      _currency(40, 'cur_jade', '${s.jade}', plus: true),
      Positioned(left: 332, top: 0, child: GestureDetector(onTap: () => showDebug(context, g), child: SizedBox(width: 56, height: 70,
          child: Stack(alignment: Alignment.topCenter, children: [img('menu', w: 56, h: 56), const Positioned(top: 50, child: St('Menu', size: 12))])))),
      if (sim.offline) const SizedBox(),
    ];
  }

  Widget _currency(double top, String icon, String v, {required bool plus}) => Positioned(left: 222, top: top, width: 108, height: 26,
      child: Stack(clipBehavior: Clip.none, children: [
        img('bar_currency', w: 108, h: 26, fit: BoxFit.fill),
        Positioned(left: -13, top: -3, child: img(icon, w: 32, h: 32)),
        Positioned(right: 26, top: 6, child: St(v, size: 14)),
        if (plus) Positioned(right: -6, top: 0, child: GestureDetector(onTap: () => showSoon(context, g, 'Jade', 'Jade packs and the Monthly Card arrive with the shop (M1).'), child: img('btn_plus', w: 26, h: 26))),
      ]));

  // ------------------------------------------------------------------ next goal bubble
  ({String title, double prog, String count, VoidCallback go}) _goal() {
    final s = g.state, sim = g.sim;
    void battle() => g.setActivity(Activity.battle);
    void meditate() => g.setActivity(Activity.meditate);
    if (!sim.battleUnlocked) return (title: 'Reach Meridian Opening 5 to start battling', prog: s.level / 5, count: '${s.level}/5', go: meditate);
    for (var z = 0; z < 3; z++) {
      if (s.zoneWins[z] < winsToClear) {
        return (title: 'Clear ${map1.zones[z].name} in the Bamboo Grove', prog: s.zoneWins[z] / winsToClear, count: '${s.zoneWins[z]}/$winsToClear', go: battle);
      }
    }
    if (!s.bossCleared) return (title: 'Defeat the Bamboo Viper King', prog: 3 / 4, count: '3/4', go: battle);
    if (s.realm < m0MaxRealm) return (title: 'Reach Foundation Establishment', prog: (s.realm * 9 + s.level) / 27, count: '${realms[s.realm].id} ${s.level}', go: meditate);
    return (title: 'Golden Core awaits beyond the tribulation (M1)', prog: s.level / 9, count: 'FE ${s.level}', go: meditate);
  }

  Widget _goalBubble() {
    final goal = _goal();
    return Stack(clipBehavior: Clip.none, children: [
      img('bubble_goal', w: 216, h: 80, fit: BoxFit.fill),
      const Positioned(left: 14, width: 82, top: 7, child: St('Next Goal', size: 11.5, align: TextAlign.center)),
      Positioned(left: 14, top: 28, width: 150, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(goal.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: nunito(11.5, w: FontWeight.w800, height: 1.1)),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: Container(height: 9, decoration: BoxDecoration(color: const Color(0xFF120402), borderRadius: BorderRadius.circular(5),
              border: Border.all(color: const Color(0xFF8A5A1E), width: 1.5)),
              child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(widthFactor: goal.prog.clamp(0.0, 1.0),
                  child: Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFE7A0), Color(0xFFE8A030)]))))))),
          const SizedBox(width: 6),
          St(goal.count, size: 11, color: kGoldLight),
        ]),
      ])),
      Positioned(left: 168, top: 24, child: SizedBox(width: 30, height: 30, child: Stack(clipBehavior: Clip.none, children: [
        img('cur_stone', w: 30, h: 30),
      ]))),
      Positioned(left: 162, top: 54, child: GestureDetector(onTap: goal.go, child: SizedBox(width: 44, height: 24, child: Stack(children: [
        img('btn_go', w: 44, h: 24, fit: BoxFit.fill),
        const Positioned.fill(child: Padding(padding: EdgeInsets.only(bottom: 2), child: Center(child: St('Go!', size: 12)))),
      ])))),
    ]);
  }

  // ------------------------------------------------------------------ rail icon: object breaking out of a disc, label underneath
  Widget _rail(String icon, String label, VoidCallback onTap, {bool badge = false, String? tag, bool freeTag = false, String? chip, bool wobble = false}) {
    return GestureDetector(
      onTap: () {
        g.audio.sfx('ui_tap');
        onTap();
      },
      child: SizedBox(width: 64, height: 74, child: Stack(clipBehavior: Clip.none, children: [
        wobble
            ? AnimatedBuilder(animation: clock, builder: (c, child) {
                final k = (clock.value * 9) % 1;
                final a = k > 0.92 && k < 0.98 ? math.sin((k - 0.92) / 0.06 * math.pi * 3) * 0.15 : 0.0;
                return Transform.rotate(angle: a, alignment: Alignment.bottomCenter, child: child);
              }, child: img(icon, w: 64, h: 64))
            : img(icon, w: 64, h: 64),
        Positioned(left: 0, right: 0, top: 56, child: St(label, size: 13, align: TextAlign.center)),
        if (badge) Positioned(right: -1, top: 0, child: Container(width: 21, height: 21, alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2),
                gradient: const RadialGradient(center: Alignment(-0.3, -0.45), colors: [Color(0xFFFF9A7A), Color(0xFFE01C0C), Color(0xFF8E0A04)]),
                boxShadow: const [BoxShadow(color: kRose, spreadRadius: 1.5)]),
            child: const St('!', size: 12.5, stroke: 2))),
        if (tag != null) Positioned(left: -2, top: -12, child: Transform.rotate(angle: -0.14, child: Container(
            padding: const EdgeInsets.fromLTRB(7, 3, 7, 2),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: kRose, width: 2),
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFD45A), Color(0xFFF07A1A)])),
            child: St(tag, size: 10.5, stroke: 2.4)))),
        if (freeTag) Positioned(left: 14, top: -6, child: Container(
            padding: const EdgeInsets.fromLTRB(6, 2, 6, 1),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: kRose, width: 2),
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF9AFF6A), Color(0xFF2FA01A)])),
            child: const St('FREE', size: 10, stroke: 2.2))),
        if (chip != null) Positioned(left: 14, top: -6, child: Chip2(chip)),
      ])),
    );
  }

  // ------------------------------------------------------------------ HP / Qi pillar
  Widget _pillar(double cur, double max, double cap, bool qi, bool glow) {
    final fMax = cap <= 0 ? 0.0 : (max / cap).clamp(0.0, 1.0);
    final fCur = cap <= 0 ? 0.0 : (cur / cap).clamp(0.0, 1.0);
    return SizedBox(width: 24, height: 206, child: Stack(clipBehavior: Clip.none, children: [
      if (glow)
        Positioned(left: -12, top: -12, right: -12, bottom: -12, child: AnimatedBuilder(animation: clock, builder: (c, _) {
          final p = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(clock.value * 36 / 2.2 * math.pi * 2));
          return Opacity(opacity: p, child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(14),
              gradient: const RadialGradient(colors: [Color(0xCC7FE6EE), Color(0x007FE6EE)]))));
        })),
      Positioned(left: 3, right: 3, top: 8, bottom: 4, child: Container(
        decoration: BoxDecoration(color: kRoseDark, borderRadius: BorderRadius.circular(4), border: Border.all(color: kGold, width: 2),
            boxShadow: const [BoxShadow(color: kRose, spreadRadius: 1.5)]),
        child: ClipRRect(borderRadius: BorderRadius.circular(2), child: LayoutBuilder(builder: (c, box) => Stack(alignment: Alignment.bottomCenter, children: [
          Container(height: box.maxHeight * fMax, color: qi ? const Color(0x4D8FF0F6) : const Color(0x4DF0786E)),
          AnimatedContainer(duration: const Duration(milliseconds: 200), height: box.maxHeight * fCur,
              decoration: BoxDecoration(gradient: LinearGradient(colors: qi ? const [Color(0xFF0E6E78), Color(0xFF8FF0F6), Color(0xFF1A8E98)] : const [Color(0xFF8E140A), Color(0xFFF0503A), Color(0xFFA81A0E)],
                  stops: const [0, 0.45, 1]))),
          Positioned(left: 3, top: 0, bottom: 0, child: Container(width: 3, color: Colors.white.withValues(alpha: qi ? 0.5 : 0.35))),
          if (fMax < 0.995) Positioned(left: 0, right: 0, bottom: box.maxHeight * fMax - 1, child: Container(height: 2, color: kGoldLight)),
        ]))),
      )),
      Positioned(left: -3, top: qi ? -22 : -20, child: img(qi ? 'cap_qi' : 'cap_hp', w: 30, h: 30)),
    ]));
  }

  Widget _focusPill() {
    final s = g.state;
    final active = s.focusTime > 0;
    final text = active ? 'Focused · ${s.focusTime.ceil()}s' : s.focusCd > 0 ? 'Focus in ${s.focusCd.ceil()}s' : 'Hold to focus · +50% Qi';
    return RosePill(pad: const EdgeInsets.fromLTRB(8, 2, 9, 1), border: active ? kGoldLight : kGold,
        child: Text(text, style: baloo(11, color: active ? kGoldLight : s.focusCd > 0 ? kDim : kCream)));
  }

  // ------------------------------------------------------------------ the hero action
  Widget _breakThrough(BuildContext context) {
    final s = g.state, sim = g.sim;
    final st = sim.qiStatus;
    final gate = s.level >= 9;
    final target = gate ? (s.realm + 1 < realms.length ? realms[s.realm + 1].name : '') : '${realms[s.realm].name} ${s.level + 1}';
    var title = 'Break Through';
    String sub;
    var lit = true;
    switch (st) {
      case BtStatus.ready:
        sub = '→ $target';
      case BtStatus.growing:
        sub = 'Gathering Qi · ${(s.qiMax / qiCap(s.realm, s.level) * 100).floor()}%';
        lit = false;
      case BtStatus.short:
        sub = 'Refilling Qi · ${(s.qi / sim.qiCost * 100).clamp(0, 99).floor()}%';
        lit = false;
      case BtStatus.needPill:
        sub = 'Needs a Foundation Pill';
        lit = false;
      case BtStatus.nextMilestone:
        title = 'Golden Core';
        sub = 'Tribulation arrives in M1';
        lit = false;
    }
    return GestureDetector(
      onTap: () {
        if (st == BtStatus.ready && !gate) {
          g.act((sm) => sm.attemptQi());
        } else if (st == BtStatus.growing || st == BtStatus.nextMilestone) {
          g.audio.sfx('ui_error');
        } else {
          showBreakthrough(context, g);
        }
      },
      child: SizedBox(width: 270, height: 106, child: Stack(clipBehavior: Clip.none, children: [
        if (lit)
          AnimatedBuilder(animation: clock, builder: (c, _) {
            final p = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(clock.value * 36 / 2.2 * math.pi * 2));
            return Positioned(left: 20, right: 20, top: 22, bottom: 26, child: Opacity(opacity: p, child: Container(decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30), boxShadow: const [BoxShadow(color: Color(0xE6FFC86E), blurRadius: 18, spreadRadius: 2)]))));
          }),
        ColorFiltered(
          colorFilter: lit ? const ColorFilter.mode(Colors.transparent, BlendMode.dst) : const ColorFilter.matrix([
            0.62, 0.25, 0.08, 0, 0, 0.18, 0.62, 0.08, 0, 0, 0.18, 0.25, 0.5, 0, 0, 0, 0, 0, 1, 0]),
          child: img('btn_breakthrough', w: 270, h: 106, fit: BoxFit.fill),
        ),
        Positioned(left: 30, top: 26, width: 84, height: 50, child: Center(child: goldHanzi('突破', 36))),
        Positioned(left: 110, width: 138, top: 30, height: 28, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: St(title, size: 20, stroke: 4)))),
        Positioned(left: 110, width: 138, top: 58, height: 18, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
            child: St(sub, size: 12, color: lit ? kGoldLight : const Color(0xFFF2D9A8), stroke: 3)))),
      ])),
    );
  }
}

class _Ring extends CustomPainter {
  final Color color;
  final double width;
  final bool dash;
  _Ring(this.color, this.width, {required this.dash});
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    final r = s.width / 2 - width;
    final rect = Rect.fromCircle(center: Offset(s.width / 2, s.height / 2), radius: r);
    final n = dash ? 40 : 90;
    for (var i = 0; i < n; i++) {
      c.drawArc(rect, i / n * math.pi * 2, math.pi * 2 / n * (dash ? 0.55 : 0.18), false, p);
    }
  }

  @override
  bool shouldRepaint(_Ring o) => false;
}
