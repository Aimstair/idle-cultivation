// Panels: bag & equipment, breakthrough, body confirm, injuries, grounds, combat settings,
// combat-art slots, debug, and the welcome-back (offline) screen.

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/model.dart';
import '../core/sim.dart';
import 'controller.dart';
import 'ui.dart';

Future<void> _panel(BuildContext context, GameController g, String title, Widget Function(BuildContext) body, {double width = 360}) {
  return showDialog(
    context: context,
    barrierColor: const Color(0xA0100608),
    builder: (c) => Center(
      child: Material(
        color: Colors.transparent,
        child: ListenableBuilder(
          listenable: g,
          builder: (c, _) => Container(
            width: width,
            constraints: const BoxConstraints(maxHeight: 700),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kRoseMid, kRose]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kRose, width: 2.5),
              boxShadow: const [BoxShadow(color: kGoldDeep, spreadRadius: 2), BoxShadow(color: Colors.black54, blurRadius: 30, offset: Offset(0, 10))],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: St(title, size: 18, color: kGoldLight)),
                GestureDetector(
                  onTap: () => Navigator.of(c).pop(),
                  child: Container(width: 34, height: 34, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kRose, width: 2),
                      gradient: const RadialGradient(colors: [Color(0xFFF04A30), Color(0xFF9E1208)])),
                      child: const Icon(Icons.close, color: kCream, size: 18)),
                ),
              ]),
              const SizedBox(height: 10),
              Flexible(child: SingleChildScrollView(child: body(c))),
            ]),
          ),
        ),
      ),
    ),
  );
}

Widget _button(String label, VoidCallback? onTap, {Color color = kLacquer, double width = double.infinity}) => GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Container(
          width: width,
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kRose, width: 2),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(color, Colors.white, 0.25)!, color]),
            boxShadow: const [BoxShadow(color: kGoldDeep, spreadRadius: 1), BoxShadow(color: Color(0x80140804), offset: Offset(0, 3))],
          ),
          child: St(label, size: 14, align: TextAlign.center),
        ),
      ),
    );

Widget _line(String a, String b, {Color c = kCream}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [Expanded(child: Text(a, style: nunito(13, color: kMuted))), Text(b, style: baloo(14, color: c))]),
    );

// ------------------------------------------------------------------ bag & equipment
String statText(Item it) {
  final s = it.stats;
  switch (it.def.kind) {
    case ItemKind.sword:
      return 'Damage ×${s['dmg']!.toStringAsFixed(2)}${s.containsKey('critDmg') ? ' · Crit Dmg +20%' : ''}';
    case ItemKind.robe:
      return 'HP +${s['hp']!.toStringAsFixed(0)} · DEF +${s['def']!.toStringAsFixed(1)}';
    case ItemKind.bracers:
      return 'ATK +${s['atk']!.toStringAsFixed(1)} · Crit +${(s['crit']! * 100).toStringAsFixed(1)}%';
    case ItemKind.boots:
      return 'SPD +${s['spd']!.toStringAsFixed(0)} · Dodge +${(s['dodge']! * 100).toStringAsFixed(1)}%';
    default:
      return '';
  }
}

Widget itemSlot(Item? it, {double size = 54, VoidCallback? onTap, bool equipped = false}) => GestureDetector(
      onTap: onTap,
      child: SizedBox(width: size, height: size, child: Stack(clipBehavior: Clip.none, children: [
        img(it == null ? 'slot_empty' : 'rarity_${rarityNames[it.rarity.index].toLowerCase()}', w: size, h: size),
        if (it != null) Positioned(left: size * 0.17, top: size * 0.17, child: img(it.def.icon, w: size * 0.66, h: size * 0.66)),
        if (it != null && it.count > 1)
          Positioned(right: -4, bottom: -4, child: Container(padding: const EdgeInsets.fromLTRB(5, 0, 5, 0),
              decoration: BoxDecoration(color: kRose, borderRadius: BorderRadius.circular(8), border: Border.all(color: kGold, width: 1.5)),
              child: Text('${it.count}', style: baloo(11, color: kCream, height: 1.35)))),
        if (equipped) Positioned(left: -3, top: -3, child: Container(width: 14, height: 14,
            decoration: BoxDecoration(shape: BoxShape.circle, color: kJade, border: Border.all(color: Colors.white, width: 2)))),
      ])),
    );

Future<void> showBag(BuildContext context, GameController g) => _panel(context, g, 'Gear & Bag', (c) {
      final sim = g.sim, s = g.state;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          for (final k in gearSlots)
            Column(children: [
              itemSlot(sim.equippedItem(k), size: 62, onTap: () {
                final it = sim.equippedItem(k);
                if (it != null) showItem(context, g, it);
              }),
              const SizedBox(height: 4),
              St(gearKindNames[k]!, size: 11, color: kMuted),
            ]),
        ]),
        const SizedBox(height: 10),
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0x40000000), borderRadius: BorderRadius.circular(10)),
            child: Column(children: [
              _line('ATK', fmt(sim.atk)), _line('DEF', fmt(sim.def)), _line('Max HP', fmt(sim.hpMaxEff)),
              _line('SPD · Crit · Dodge', '${sim.spd.toStringAsFixed(0)} · ${(sim.crit * 100).toStringAsFixed(1)}% · ${(sim.dodge * 100).toStringAsFixed(1)}%'),
              _line('Sword', '×${sim.swordMult.toStringAsFixed(2)}'),
            ])),
        const SizedBox(height: 10),
        Row(children: [St('Bag ${sim.bagUsed}/$bagSize', size: 13, color: kGoldLight), const Spacer(), St('${fmt(s.stones)} stones', size: 12, color: kMuted)]),
        const SizedBox(height: 8),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final it in s.bag)
            itemSlot(it, equipped: s.equipped.values.contains(it.uid), onTap: () => showItem(context, g, it)),
        ]),
      ]);
    });

Future<void> showItem(BuildContext context, GameController g, Item it) => _panel(context, g, it.def.name, (c) {
      final sim = g.sim, s = g.state;
      final equipped = s.equipped.values.contains(it.uid);
      final cur = it.isGear ? sim.equippedItem(it.def.kind) : null;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [itemSlot(it, size: 72), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          St('${rarityNames[it.rarity.index]} ${it.isGear ? gearKindNames[it.def.kind] : it.def.kind == ItemKind.pill ? 'pill' : 'material'}', size: 13, color: kGoldLight),
          const SizedBox(height: 4),
          Text(it.isGear ? statText(it) : '×${it.count}', style: nunito(13)),
          if (cur != null && !equipped) Text('Equipped: ${statText(cur)}', style: nunito(11.5, color: kDim)),
        ]))]),
        const SizedBox(height: 14),
        if (it.isGear)
          Row(children: [
            Expanded(child: _button(equipped ? 'Unequip' : 'Equip', () {
              g.act((sm) => equipped ? sm.unequip(it.def.kind) : sm.equip(it.uid), sfx: 'ui_equip');
              Navigator.of(c).pop();
            }, color: const Color(0xFF1F8F6E))),
            const SizedBox(width: 10),
            Expanded(child: _button('Salvage +${fmt(salvageStones[it.rarity.index])}', () {
              g.act((sm) => sm.salvage(it.uid), sfx: 'loot_common');
              Navigator.of(c).pop();
            }, color: kRoseMid)),
          ]),
        if (it.defId == 'mending_pill')
          _button('Use · clear all injuries', s.injuries.isEmpty ? null : () {
            g.act((sm) => sm.usePill('mending_pill'), sfx: 'ui_claim');
            Navigator.of(c).pop();
          }),
      ]);
    });

// ------------------------------------------------------------------ breakthroughs
/// The "Breakthrough modal" board: a hanging scroll (rosewood rollers, parchment) with
/// Step 1 · vessel check, Step 2 · Heaven's roll, notes, Attempt, and the ad / close row.
const kInk = Color(0xFF3A1A0C), kInkSoft = Color(0xFF7A5A44), kParch = Color(0xFFFBF1DC), kOk = Color(0xFF1F7A5C), kBad = Color(0xFFB0281A);

Widget _roller() => SizedBox(height: 22, child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 8, right: 8, top: 0, bottom: 0, child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(3), border: Border.all(color: kRose, width: 2),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF9A5A30), Color(0xFF6A3418), Color(0xFF4A2210)])))),
      for (final l in [true, false])
        Positioned(left: l ? 0 : null, right: l ? null : 0, top: -1, child: Container(width: 22, height: 24, decoration: BoxDecoration(borderRadius: BorderRadius.circular(4),
            border: Border.all(color: kRose, width: 2), gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kGoldLight, kGoldDeep])))),
    ]));

/// A parchment hanging scroll. Used by the breakthrough modal.
Widget scrollPanel({required Widget child, double width = 340}) => SizedBox(width: width + 20, child: Column(mainAxisSize: MainAxisSize.min, children: [
      _roller(),
      Container(
        width: width, padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: const BoxDecoration(border: Border.symmetric(vertical: BorderSide(color: Color(0xFFD9C29A), width: 3)),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF2E2C0), kParch, kParch, Color(0xFFF2E2C0)], stops: [0, 0.06, 0.94, 1])),
        child: child,
      ),
      _roller(),
    ]));

/// A square seal stamp with two hanzi stacked.
Widget redSeal(String hz, {double size = 54, Color ink = kBad, Color paper = kParch}) => Transform.rotate(angle: -0.05, child: Container(
      width: size, height: size, alignment: Alignment.center,
      decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(5), border: Border.all(color: ink, width: 2.5)),
      child: Container(margin: const EdgeInsets.all(3), alignment: Alignment.center, decoration: BoxDecoration(border: Border.all(color: ink.withValues(alpha: 0.5), width: 1)),
          child: Text('${hz[0]}\n${hz[1]}', textAlign: TextAlign.center, style: brush(size * 0.34, color: ink).copyWith(height: 0.95))),
    ));

Widget _card({required Widget child, Color? fill}) => Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(color: fill ?? Colors.white.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(12), border: Border.all(color: kInk, width: 2)),
      child: child,
    );

Widget _step(String t) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(t, style: baloo(10.5, color: kInkSoft).copyWith(letterSpacing: 1)));

Widget _check(bool ok, Widget label, String right) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Container(width: 24, height: 24, decoration: BoxDecoration(shape: BoxShape.circle, color: ok ? kOk : kBad, border: Border.all(color: kInk, width: 2)),
            child: Icon(ok ? Icons.check : Icons.close, size: 14, color: Colors.white)),
        const SizedBox(width: 9),
        Expanded(child: label),
        Text(right, style: baloo(12, color: ok ? kOk : kInkSoft)),
      ]),
    );

/// Round ink-outlined button with an optional tag under it (the boards' ✓ / ad / × buttons).
Widget roundBtn(Widget icon, {Color fill = Colors.white, VoidCallback? onTap, String? tag, double size = 52, Color tagFill = kOk}) => GestureDetector(
      onTap: onTap,
      child: Opacity(opacity: onTap == null ? 0.55 : 1, child: SizedBox(width: size + 16, height: size + 14, child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
        Container(width: size, height: size, alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: fill, border: Border.all(color: kInk, width: 2.5), boxShadow: const [BoxShadow(color: kInk, offset: Offset(0, 3))]),
            child: icon),
        if (tag != null) Positioned(top: size - 8, child: Container(padding: const EdgeInsets.fromLTRB(6, 1, 6, 0),
            decoration: BoxDecoration(color: tagFill, borderRadius: BorderRadius.circular(9), border: Border.all(color: kInk, width: 1.5)),
            child: Text(tag, style: baloo(10, color: Colors.white)))),
      ]))),
    );

Future<void> showBreakthrough(BuildContext context, GameController g) => showDialog(
      context: context,
      barrierColor: const Color(0xB0100608),
      builder: (c) => Center(child: Material(color: Colors.transparent, child: ListenableBuilder(listenable: g, builder: (c, _) {
        final sim = g.sim, s = g.state;
        final st = sim.qiStatus;
        final gate = s.level >= 9;
        final next = gate && s.realm + 1 < realms.length ? realms[s.realm + 1] : null;
        final chance = sim.gateChance;
        final cost = sim.qiCost;
        final full = s.qi >= cost - 1e-6;
        final pill = next?.gatePill;
        final pillOk = pill == null || sim.count(pill) > 0;
        final can = st == BtStatus.ready || st == BtStatus.short;
        final rows = <(String, String)>[
          if (chance != null) ('Base', '${(next!.gateChance! * 100).round()}%'),
          if (chance != null && s.insight > 0) ('Insight ×${s.insight}', '+${(s.insight * insightBonus * 100).round()}%'),
        ];
        return scrollPanel(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            redSeal(next != null ? next.hanzi : '突破', size: 58),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(next != null ? 'REALM BREAKTHROUGH' : 'BREAKTHROUGH', style: baloo(10.5, color: kInkSoft).copyWith(letterSpacing: 1)),
              Text(next != null ? next.name : '${realms[s.realm].name} ${s.level + 1}', style: baloo(next != null && next.name.length > 16 ? 18 : 21, color: kInk, height: 1.1)),
              Text(next != null ? '${realmLabel(s)} → ${next.name} 1' : '${realmLabel(s)} → ${s.level + 1}', style: nunito(12, color: kInkSoft)),
            ])),
          ]),
          const SizedBox(height: 12),
          _card(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _step('STEP 1 · VESSEL CHECK'),
            _check(full, Text.rich(TextSpan(style: nunito(13, color: kInk), children: [
              const TextSpan(text: 'Qi '),
              TextSpan(text: fmt(s.qi), style: baloo(13, color: kInk)),
              const TextSpan(text: ' · cost '),
              TextSpan(text: fmt(cost), style: baloo(13, color: kInk)),
            ])), 'a full pool is not required'),
            if (pill != null) _check(pillOk, Text.rich(TextSpan(style: nunito(13, color: kInk), children: [
              const TextSpan(text: 'Gate pill: '),
              TextSpan(text: items[pill]!.name, style: baloo(13, color: kInk)),
            ])), '×${sim.count(pill)} owned'),
          ])),
          const SizedBox(height: 10),
          _card(child: Row(children: [
            SizedBox(width: 96, height: 96, child: CustomPaint(painter: _RollRing(chance ?? 1.0), child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${((chance ?? 1.0) * 100).round()}%', style: baloo(24, color: kInk, height: 1)),
              Text('success', style: nunito(9.5, color: kInkSoft)),
            ])))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _step("STEP 2 · HEAVEN'S ROLL"),
              if (rows.isEmpty) Text(gate ? 'A tutorial gate: no roll. Pay the cost and rise.' : 'A minor level: no roll. Pay the cost and rise.',
                  style: nunito(12, color: kInk)),
              for (final r in rows) Padding(padding: const EdgeInsets.symmetric(vertical: 1.5), child: Row(children: [
                Expanded(child: Text(r.$1, style: nunito(12, color: kInk))),
                Text(r.$2, style: baloo(12, color: r.$1 == 'Base' ? kInk : kOk)),
              ])),
            ])),
          ])),
          const SizedBox(height: 10),
          if (!full) _note(Icons.warning_amber_rounded, kBad, 'Not enough Qi: this attempt fails. Qi drains to 0 and you take Qi Deviation (Qi rate ×0.8 for 5 min). Level and Max Qi are safe. Keep meditating: Max Qi has no cap.'),
          if (chance != null) _note(Icons.warning_amber_rounded, kBad, 'If the roll fails: lose half the Qi spent, gain +1 Insight (+5% next time). No injury.'),
          if (next != null && s.realm + 1 == m0MaxRealm) _note(Icons.auto_awesome, const Color(0xFF6E5DC0), 'Foundation is the last realm in this prototype. Golden Core and its tribulation arrive in M1.'),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: can ? () {
              Navigator.of(c).pop();
              g.act((sm) => sm.attemptQi());
            } : null,
            child: Opacity(opacity: can ? 1 : 0.5, child: Container(
              height: 56, alignment: Alignment.center,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: kInk, width: 2.5),
                  color: st == BtStatus.short ? kBad : kOk, boxShadow: const [BoxShadow(color: kInk, offset: Offset(0, 4))]),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('突破', style: brush(22, color: kGoldLight)),
                const SizedBox(width: 10),
                Text(st == BtStatus.short ? 'Try Anyway' : 'Attempt Breakthrough', style: baloo(17, color: Colors.white)),
              ]),
            )),
          ),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            roundBtn(const Icon(Icons.smart_display_outlined, color: kInk), fill: const Color(0xFFE8B23A), tag: '+10%'),
            const SizedBox(width: 10),
            roundBtn(const Icon(Icons.close, color: kInk, size: 26), onTap: () => Navigator.of(c).pop()),
          ]),
          Center(child: Text('The ad boost arrives in M1', style: nunito(10, color: kInkSoft))),
        ]));
      }))),
    );

Widget _note(IconData icon, Color c, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: Icon(icon, size: 14, color: c)),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: nunito(11.5, color: kInk))),
      ]),
    );

class _RollRing extends CustomPainter {
  final double p;
  _RollRing(this.p);
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.width / 2 - 12;
    canvas.drawCircle(c, r + 6, Paint()..color = kInk);
    canvas.drawCircle(c, r + 4, Paint()..color = const Color(0xFFE9DCC0));
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, 2 * math.pi * p, false,
        Paint()..color = kOk..style = PaintingStyle.stroke..strokeWidth = 8);
    canvas.drawCircle(c, r - 4, Paint()..color = kParch);
    final tick = Paint()..color = kInk..strokeWidth = 2;
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      final d = Offset(math.cos(a), math.sin(a));
      for (var k = -1; k <= 1; k++) {
        final n = Offset(-d.dy, d.dx) * (k * 3.0);
        canvas.drawLine(c + d * (r + 7) + n, c + d * (r + 11) + n, tick);
      }
    }
  }

  @override
  bool shouldRepaint(_RollRing o) => o.p != p;
}

Future<void> showBodyConfirm(BuildContext context, GameController g) => _panel(context, g, 'Temper the body', (c) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Not enough HP — this attempt will fail: HP drops to 1 and you take an Internal Injury (−20% Tempering for 5 min).', style: nunito(13, color: kHp1)),
        const SizedBox(height: 12),
        _button('Try anyway', () {
          g.act((sm) => sm.attemptBody());
          Navigator.of(c).pop();
        }),
      ]);
    });

Future<void> showInjuries(BuildContext context, GameController g) => _panel(context, g, 'Injuries', (c) {
      final s = g.state, sim = g.sim;
      final qd = sim.stacks(InjuryType.qiDeviation), ii = sim.stacks(InjuryType.internalInjury);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (qd > 0) _line('Qi Deviation ×$qd', 'Qi rate ×${(0.8 * 1.0).toStringAsFixed(1)}^$qd · ATK −${qd * 5}%', c: kQi1),
        if (ii > 0) _line('Internal Injury ×$ii', 'Tempering ×0.8^$ii · DEF −${ii * 5}%', c: kHp1),
        for (final i in s.injuries) _line(i.type == InjuryType.qiDeviation ? '· Qi Deviation' : '· Internal Injury', fmtTime(i.remaining)),
        const SizedBox(height: 10),
        _button('Use Meridian Mending Pill (${sim.count('mending_pill')})', sim.count('mending_pill') > 0 ? () {
          g.act((sm) => sm.usePill('mending_pill'), sfx: 'ui_claim');
          Navigator.of(c).pop();
        } : null),
      ]);
    });

// ------------------------------------------------------------------ grounds & settings
Future<void> showGrounds(BuildContext context, GameController g) => _panel(context, g, 'Cultivation Grounds', (c) {
      final s = g.state;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final gr in grounds)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Builder(builder: (_) {
              final unlocked = s.unlockedGrounds.contains(gr.id) && s.realm >= gr.minRealm;
              final active = gr.kind == 'meditate' ? s.meditateGround == gr.id : s.trainGround == gr.id;
              return GestureDetector(
                onTap: unlocked ? () => g.act((sm) => gr.kind == 'meditate' ? sm.s.meditateGround = gr.id : sm.s.trainGround = gr.id, sfx: 'ui_tap') : null,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: active ? const Color(0x553FC79A) : const Color(0x33000000),
                      border: Border.all(color: active ? kJade : kRoseMid, width: 1.5)),
                  child: Row(children: [
                    ClipRRect(borderRadius: BorderRadius.circular(6), child: Opacity(opacity: unlocked ? 1 : 0.4, child: img(gr.image!, w: 48, h: 72, fit: BoxFit.cover))),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      St(gr.name, size: 14, color: unlocked ? Colors.white : kDim),
                      Text('${gr.kind == 'meditate' ? 'Meditation Site' : 'Training Ground'} · ×${gr.mult.toStringAsFixed(2)}', style: nunito(12, color: kMuted)),
                      if (!unlocked) Text(gr.id == 'bamboo_hermitage' ? 'Defeat the Bamboo Viper King' : 'Reach ${realms[gr.minRealm].name}', style: nunito(11.5, color: kHp1)),
                    ])),
                    if (active) const Icon(Icons.check_circle, color: kJade),
                  ]),
                ),
              );
            }),
          ),
      ]);
    });

Future<void> showCombatSettings(BuildContext context, GameController g) => _panel(context, g, 'Combat settings', (c) {
      final s = g.state;
      Widget slider(String label, String help, double v, double min, double max, void Function(double) set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [Expanded(child: St(label, size: 13)), St('${(v * 100).round()}%', size: 13, color: kHp1)]),
            SliderTheme(
              data: SliderTheme.of(c).copyWith(activeTrackColor: kHp2, inactiveTrackColor: kRoseDark, thumbColor: kGoldLight, overlayColor: kGold.withValues(alpha: 0.2)),
              child: Slider(value: v, min: min, max: max, divisions: ((max - min) * 20).round(), onChanged: (x) => g.act((sm) => set(x))),
            ),
            Text(help, style: nunito(11.5, color: kMuted)),
            const SizedBox(height: 8),
          ]);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        slider('Retreat point', 'The HP % where your cultivator stops fighting to avoid dying.', s.retreatPct, 0.1, 0.9, (x) => s.retreatPct = x),
        slider('Resume point', 'With Auto on, your cultivator Trains back up to this HP before fighting again.', s.resumePct, 0.5, 1.0, (x) => s.resumePct = x),
        slider('Qi floor', 'Combat arts stop below this Qi. Set to 100% to never spend Qi in battle.', s.qiFloor, 0, 1.0, (x) => s.qiFloor = x),
        Row(children: [
          Expanded(child: St('Auto routine (Battle → Train → Battle)', size: 13)),
          Switch(value: s.autoRoutine, activeThumbColor: kJade, onChanged: (v) => g.act((sm) => sm.s.autoRoutine = v)),
        ]),
      ]);
    });

Future<void> showArts(BuildContext context, GameController g, int slot) => _panel(context, g, 'Combat art · slot ${slot + 1}', (c) {
      final s = g.state, sim = g.sim;
      if (slot >= sim.openArtSlots) {
        return Text('This slot opens at ${slot == 1 ? 'Foundation Establishment' : 'Soul Formation'}.', style: nunito(13));
      }
      if (s.knownArts.isEmpty) return Text('No combat arts yet. Defeat the Bamboo Viper King to learn Vine Bind.', style: nunito(13));
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final id in s.knownArts)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () {
                g.act((sm) => sm.slotArt(slot, id), sfx: 'ui_equip');
                Navigator.of(c).pop();
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: s.artSlots[slot] == id ? const Color(0x553FC79A) : const Color(0x33000000)),
                child: Row(children: [img(arts[id]!.icon, w: 46, h: 46), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  St(arts[id]!.name, size: 14),
                  Text('${(arts[id]!.mult * 100).round()}% ATK · ${(arts[id]!.qiCost * 100).round()}% Max Qi · ${arts[id]!.cooldown.round()} s${arts[id]!.rootChance > 0 ? ' · 25% Root' : ''}', style: nunito(12, color: kMuted)),
                ]))]),
              ),
            ),
          ),
        _button('Clear slot', () {
          g.act((sm) => sm.slotArt(slot, null));
          Navigator.of(c).pop();
        }, color: kRoseMid),
      ]);
    });

// ------------------------------------------------------------------ debug
Future<void> showDebug(BuildContext context, GameController g) => _panel(context, g, 'Menu · debug', (c) {
      final s = g.state;
      Widget row(List<Widget> ws) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [for (final w in ws) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: w))]));
      void jump(int realm, int level) => g.act((sm) {
            sm.s.realm = realm;
            sm.s.level = level;
            sm.s.qiMax = qiCap(realm, level);
            sm.s.qi = sm.s.qiMax;
            if (realm >= 1 && sm.s.bodyStage < 0) {
              sm.s.bodyStage = 0;
              sm.s.bodyLayer = 1;
              sm.s.hpMax = hpStartMax(0);
              sm.s.hp = sm.s.hpMax;
            }
          });
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        St('Time ×${g.timeScale.toStringAsFixed(0)}', size: 13, color: kGoldLight),
        const SizedBox(height: 6),
        row([for (final t in [1.0, 10.0, 100.0]) _button('×${t.toStringAsFixed(0)}', () => g.act((_) => g.timeScale = t), color: g.timeScale == t ? const Color(0xFF1F8F6E) : kRoseMid)]),
        row([
          _button('Fill Qi', () => g.act((sm) => sm.s.qi = sm.s.qiMax), color: const Color(0xFF1A8E98)),
          _button('Fill HP', () => g.act((sm) => sm.s.hp = sm.hpMaxEff)),
          _button('Qi → cost', () => g.act((sm) {
                sm.s.qiMax = math.max(sm.s.qiMax, sm.qiCost);
                sm.s.qi = sm.s.qiMax;
              }), color: const Color(0xFF1A8E98)),
        ]),
        row([
          _button('+1K stones', () => g.act((sm) => sm.s.stones += 1000), color: kRoseMid),
          _button('+Foundation', () => g.act((sm) => sm.addItem('foundation_pill')), color: kRoseMid),
          _button('+Mending', () => g.act((sm) => sm.addItem('mending_pill')), color: kRoseMid),
        ]),
        row([
          _button('Gear drop', () => g.act((sm) => sm.addGear(sm.s.rng.pick(['iron_jian', 'bamboo_saber', 'hemp_robe', 'leather_bracers', 'cloth_boots']), Rarity.values[sm.s.rng.weighted(bossRarityWeights)])), color: kRoseMid),
          _button('Learn arts', () => g.act((sm) {
                for (final a in arts.keys) {
                  if (!sm.s.knownArts.contains(a)) sm.s.knownArts.add(a);
                }
                if (sm.s.artSlots[0] == null) sm.s.artSlots[0] = 'vine_bind';
              }), color: kRoseMid),
          _button('Clear zones', () => g.act((sm) => sm.s.zoneWins = [winsToClear, winsToClear, winsToClear]), color: kRoseMid),
        ]),
        St('Jump to realm', size: 13, color: kGoldLight),
        const SizedBox(height: 6),
        row([_button('MO 5', () => jump(0, 5), color: kRoseMid), _button('QC 5', () => jump(1, 5), color: kRoseMid), _button('QS 9', () => jump(2, 9), color: kRoseMid), _button('FE 1', () => jump(3, 1), color: kRoseMid)]),
        row([
          _button('Away 1 h', () {
            Navigator.of(c).pop();
            g.debugOffline(3600);
          }, color: const Color(0xFF6E5DC0)),
          _button('Away 8 h', () {
            Navigator.of(c).pop();
            g.debugOffline(8 * 3600);
          }, color: const Color(0xFF6E5DC0)),
        ]),
        row([
          _button(g.audio.muted ? 'Sound on' : 'Mute', () => g.act((_) => g.audio.toggleMute()), color: kRoseMid),
          _button('Save now', () => g.save(), color: kRoseMid),
          _button('Reset save', () {
            Navigator.of(c).pop();
            g.resetSave();
          }),
        ]),
        Text('Played ${fmtTime(s.playSeconds)} · ${s.kills} kills · seed ${s.rng.s}', style: nunito(11, color: kDim)),
      ]);
    });

// ------------------------------------------------------------------ welcome back
/// The "Offline earnings" board: open jade chest, 闭关 seal, how the time burned (incense bar),
/// Max Qi / Max HP cards, spoils grid, ready line, ✓ and ×2 (ad, M1).
class OfflineDialog extends StatelessWidget {
  final GameController g;
  final OfflineSummary sum;
  const OfflineDialog(this.g, this.sum, {super.key});
  @override
  Widget build(BuildContext context) {
    const colors = {Activity.battle: Color(0xFFD9452E), Activity.train: Color(0xFF8C7BD9), Activity.meditate: Color(0xFF2E9E8C)};
    const names = {Activity.battle: 'Battle', Activity.train: 'Train', Activity.meditate: 'Meditate'};
    final acts = [for (final a in [Activity.battle, Activity.train, Activity.meditate]) if ((sum.activityTime[a] ?? 0) > 1) a];
    final total = acts.fold<double>(0, (t, a) => t + sum.activityTime[a]!);
    final spoils = <(String, String)>[
      if (sum.stonesGained > 0) ('cur_stone', '+${fmt(sum.stonesGained)}'),
      for (final e in sum.itemsGained.entries) (items[e.key]!.icon, '${items[e.key]!.name.split(' (').first} ×${e.value}'),
    ];
    final extras = [
      if (sum.retreats > 0) 'Retreated ${sum.retreats == 1 ? 'once' : '${sum.retreats} times'} to train',
      if (sum.injuriesHealed > 0) '${sum.injuriesHealed} ${sum.injuriesHealed == 1 ? 'injury' : 'injuries'} healed',
      if (sum.capped) 'Seclusion is capped at 8 h',
    ];
    final mins = (sum.seconds / 60).floor();
    final away = mins >= 60 ? '${mins ~/ 60}h ${mins % 60}m' : '${mins}m';
    final routine = acts.length > 1 ? 'Grind & Grow' : acts.isEmpty ? 'Rest' : names[acts.first]!;
    final s = g.state;
    return Container(
      color: const Color(0xD0100608),
      alignment: Alignment.center,
      child: SizedBox(width: 350, child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
        Padding(padding: const EdgeInsets.only(top: 140), child: Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          decoration: BoxDecoration(color: kParch, borderRadius: BorderRadius.circular(20), border: Border.all(color: kInk, width: 3),
              boxShadow: const [BoxShadow(color: kInk, offset: Offset(0, 6))]),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              redSeal('闭关', size: 50),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Welcome back from seclusion', style: baloo(18, color: kInk, height: 1.1)),
                Text('You were away $away · Routine: $routine', style: nunito(12, color: kInkSoft)),
              ])),
            ]),
            const SizedBox(height: 12),
            if (total > 0) ...[
              _step('HOW THE TIME BURNED'),
              Row(children: [
                Expanded(child: Container(height: 16, clipBehavior: Clip.antiAlias, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: kInk, width: 2)),
                    child: Row(children: [for (final a in acts) Expanded(flex: (1000 * sum.activityTime[a]! / total).round().clamp(1, 1000), child: Container(color: colors[a]))]))),
                const SizedBox(width: 3),
                Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFE8603A))),
              ]),
              const SizedBox(height: 4),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                for (final a in acts) Text('${names[a]} ${fmtTime(sum.activityTime[a]!)}', style: baloo(11, color: colors[a]!)),
              ]),
              const SizedBox(height: 10),
            ],
            Row(children: [
              Expanded(child: _gainCard('MAX QI GREW', '+${fmt(sum.qiMaxGained)}', const Color(0xFFE6F4EF), kOk)),
              const SizedBox(width: 8),
              Expanded(child: _gainCard('MAX HP GREW', '+${fmt(sum.hpMaxGained)}', const Color(0xFFEFEAFB), const Color(0xFF6E5DC0))),
            ]),
            if (spoils.isNotEmpty) ...[
              const SizedBox(height: 10),
              _step('SPOILS${sum.kills > 0 ? ' · ${sum.kills} KILLS IN ${map1.name.toUpperCase()}' : ''}'),
              Wrap(spacing: 5, runSpacing: 6, children: [
                for (final sp in spoils.take(10)) SizedBox(width: 59, child: Column(children: [
                  Container(width: 54, height: 54, padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF9A9A9A), width: 2)), child: img(sp.$1)),
                  const SizedBox(height: 2),
                  Text(sp.$2, textAlign: TextAlign.center, maxLines: 2, style: baloo(10, color: kInk, height: 1.1)),
                ])),
              ]),
            ],
            if (g.sim.qiStatus == BtStatus.ready) ...[
              const SizedBox(height: 10),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(color: const Color(0xFFFFF4CF), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE8B23A), width: 2)),
                  child: Row(children: [
                    const Icon(Icons.auto_awesome, size: 16, color: Color(0xFFC08A1A)), const SizedBox(width: 6),
                    Expanded(child: Text('Ready to break through (Qi, ${realmShort(s)} → ${s.level >= 9 && s.realm + 1 < realms.length ? realms[s.realm + 1].id : s.level + 1})', style: baloo(12, color: kInk))),
                  ])),
            ],
            if (extras.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(extras.join(' · '), style: nunito(11.5, color: kInkSoft))),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              roundBtn(const Icon(Icons.check, color: Colors.white, size: 34), fill: kOk, onTap: g.collectOffline, size: 66),
              const SizedBox(width: 8),
              roundBtn(const Icon(Icons.smart_display_outlined, color: kInk, size: 30), fill: const Color(0xFFE8B23A), tag: '×2 · M1', size: 66, tagFill: kBad),
            ]),
          ]),
        )),
        Positioned(top: 0, child: IgnorePointer(child: SizedBox(width: 240, height: 160, child: Stack(alignment: Alignment.center, children: [
          Container(width: 240, height: 160, decoration: const BoxDecoration(gradient: RadialGradient(colors: [Color(0x80FFE7A0), Color(0x00FFE7A0)]))),
          img('chest_jade_open', w: 170, h: 150),
        ])))),
      ])),
    );
  }

  Widget _gainCard(String label, String value, Color fill, Color ink) => Container(
        padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
        decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(10), border: Border.all(color: kInk, width: 2)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: baloo(10, color: ink).copyWith(letterSpacing: 0.8)),
          Text(value, style: baloo(20, color: ink, height: 1.1)),
        ]),
      );
}

/// A system that is planned but not built in the M0 prototype.
Future<void> showSoon(BuildContext context, GameController g, String title, String text) => _panel(context, g, title, (c) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: Text('未开', style: brush(40))),
        const SizedBox(height: 4),
        Text(text, textAlign: TextAlign.center, style: nunito(13, color: kMuted)),
        const SizedBox(height: 12),
        _button('Got it', () => Navigator.of(c).pop(), color: kRoseMid),
      ],
    ), width: 320);
