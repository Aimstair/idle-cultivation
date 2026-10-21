// Breakthrough results, after the "Result · success" and "Result · Qi Deviation" boards:
// realm (or body stage) reached with rays, seal, glowing hero, multiplier chips and new paths;
// and the three failures (empty vessel, failed roll, body pushed too early).

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/model.dart';
import '../core/sim.dart';
import 'controller.dart';
import 'sheets.dart';
import 'ui.dart';

/// What each realm opens in the M0 build (icon, label).
const _realmPaths = {
  1: [('act_train', 'Body Training'), ('stat_tempering', 'Copper Skin')],
  3: [('art_flying_sword', 'Art slot 2')],
};

class ResultScreen extends StatefulWidget {
  final GameController g;
  const ResultScreen(this.g, {super.key});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with SingleTickerProviderStateMixin {
  late final AnimationController clock = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
  GameController get g => widget.g;

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = g.result!;
    final type = r['type'] as String;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      builder: (c, v, child) => Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.scale(scale: 0.9 + 0.1 * v, child: child)),
      child: type == 'realm' || type == 'body' ? _success(r, type == 'body') : _fail(r, type),
    );
  }

  // ------------------------------------------------------------------ success
  Widget _success(Map<String, dynamic> r, bool body) {
    final s = g.state;
    late String hz, label, name;
    final chips = <(String, String)>[];
    var paths = <(String, String)>[];
    if (body) {
      final st = r['stage'] as int;
      hz = st == 1 ? '铁骨' : '铜皮';
      label = 'BODY STAGE REACHED';
      name = bodyStages[st].name;
      chips.add(('stat_def', 'DEF ×${bodyStages[st - 1].defMult.toStringAsFixed(1)}'));
      chips.add(('stat_hp', 'Max HP ${fmt(s.hpMax)}'));
    } else {
      final to = r['realm'] as int, from = r['from'] as int;
      hz = realms[to].hanzi;
      label = 'REALM REACHED';
      name = realms[to].name;
      chips.add(('stat_atk', 'ATK ×${(realms[to].atkMult / realms[from].atkMult).toStringAsFixed(2).replaceAll(RegExp(r'0$'), '')}'));
      chips.add(('stat_qi', 'Qi ×${(realms[to].rate / realms[from].rate).toStringAsFixed(1).replaceAll('.0', '')}'));
      paths = _realmPaths[to] ?? [];
    }
    const purple = Color(0xFF8C7BD9);
    return Stack(children: [
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(0, -0.35), radius: 1.1,
          colors: body ? const [Color(0xFF8A5A3A), Color(0xFF3A2016), Color(0xFF180A06)] : const [Color(0xFF7A62C8), Color(0xFF3A2A66), Color(0xFF150E26)], stops: const [0, 0.5, 1])))),
      Positioned.fill(child: AnimatedBuilder(animation: clock, builder: (c, _) => CustomPaint(painter: _Rays(clock.value, body ? kGoldLight : const Color(0xFFDCD6F5))))),
      Positioned(left: 0, right: 0, top: 44, child: Center(child: redSeal(hz, size: 80))),
      // hero with halo
      Positioned(left: 0, right: 0, top: 150, child: Center(child: SizedBox(width: 300, height: 300, child: AnimatedBuilder(animation: clock, builder: (c, _) {
        final t = clock.value * 20;
        return Stack(alignment: Alignment.center, children: [
          Container(width: 290, height: 290, decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: RadialGradient(colors: [(body ? kGoldLight : const Color(0xFFE6DCFF)).withValues(alpha: 0.55), Colors.transparent]))),
          Transform.rotate(angle: t * 0.15, child: CustomPaint(size: const Size(240, 240), painter: _DotRing(kGold))),
          Container(width: 200, height: 200, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2))),
          Positioned(bottom: 18 + 3 * math.sin(t * 1.2), child: img(s.female ? 'hero_f_meditate' : 'hero_m_meditate', w: 230, h: 230)),
        ]);
      })))),
      Positioned(left: 0, right: 0, top: 470, child: Column(children: [
        Text(label, style: baloo(12, color: body ? kGoldLight : const Color(0xFFCFC4FF)).copyWith(letterSpacing: 1.5)),
        St(name, size: name.length > 18 ? 26 : 32, align: TextAlign.center, stroke: 5),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final ch in chips) Container(
            margin: const EdgeInsets.symmetric(horizontal: 4), padding: const EdgeInsets.fromLTRB(6, 3, 12, 3),
            decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(16), border: Border.all(color: kRose, width: 2)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [img(ch.$1, w: 20, h: 20), const SizedBox(width: 4), Text(ch.$2, style: baloo(13, color: kRose))]),
          ),
        ]),
        if (paths.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text('NEW PATHS OPEN', style: baloo(12, color: body ? kGoldLight : const Color(0xFFCFC4FF)).copyWith(letterSpacing: 1.5)),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (final p in paths) Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Column(children: [
              Container(width: 62, height: 62, padding: const EdgeInsets.all(10), decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kRoseMid, kRose]),
                  border: Border.all(color: kGold, width: 2.5), boxShadow: const [BoxShadow(color: Colors.black54, offset: Offset(0, 3))]), child: img(p.$1)),
              const SizedBox(height: 4),
              St(p.$2, size: 11),
            ])),
          ]),
        ],
      ])),
      Positioned(left: 0, right: 0, bottom: 40, child: Center(child: GestureDetector(
        onTap: g.closeResult,
        child: Container(width: 76, height: 76, decoration: BoxDecoration(shape: BoxShape.circle, color: body ? kJade : purple,
            border: Border.all(color: Colors.white, width: 3), boxShadow: [const BoxShadow(color: Colors.black45, spreadRadius: 6), BoxShadow(color: (body ? kJade : purple).withValues(alpha: 0.6), blurRadius: 20)]),
            child: const Icon(Icons.check, size: 40, color: Colors.white)),
      ))),
    ]);
  }

  // ------------------------------------------------------------------ failures
  Widget _fail(Map<String, dynamic> r, String type) {
    final s = g.state;
    final roll = type == 'roll', bodyFail = type == 'bodyFail';
    final accent = bodyFail ? const Color(0xFFC0392B) : const Color(0xFF3A7BD5);
    final hz = roll ? '天劫' : bodyFail ? '内伤' : '走火';
    final title = roll ? 'Heaven Refused' : bodyFail ? 'Internal Injury' : 'Qi Deviation';
    final sub = roll ? 'The roll failed (${(((r['chance'] as num?) ?? 0) * 100).round()}% chance). The Qi slipped away.'
        : bodyFail ? 'Your body was not ready to temper through.' : 'Your Qi ran wild before it could break through.';
    final had = (r['had'] as num?)?.toDouble() ?? 0, need = (r['need'] as num?)?.toDouble() ?? 1;
    final mending = g.sim.count('mending_pill');
    final injury = bodyFail ? InjuryType.internalInjury : InjuryType.qiDeviation;
    final stacks = g.sim.stacks(injury);
    final left = s.injuries.where((i) => i.type == injury).fold<double>(0, (m, i) => math.max(m, i.remaining));
    return Stack(children: [
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: bodyFail ? const [Color(0xFF3A1A16), Color(0xFF1A0A08)] : const [Color(0xFF1E2A44), Color(0xFF0E1220)])))),
      Positioned(left: 0, right: 0, top: 40, child: Center(child: redSeal(hz, size: 66, ink: accent))),
      Positioned(left: 0, right: 0, top: 128, child: Center(child: AnimatedBuilder(animation: clock, builder: (c, _) => Transform.translate(
          offset: Offset(0, 3 * math.sin(clock.value * 20 * 1.3)),
          child: CustomPaint(size: const Size(220, 220), painter: _CrackedOrb(bodyFail ? const Color(0xFFF0B8A8) : const Color(0xFFBCD6EE), clock.value)))))),
      Positioned(left: 0, right: 0, top: 360, child: Column(children: [
        St(title, size: 28, align: TextAlign.center, stroke: 5),
        const SizedBox(height: 4),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 30), child: Text(sub, textAlign: TextAlign.center, style: nunito(13, color: kMuted))),
      ])),
      Positioned(left: 18, right: 18, top: 440, child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(color: kParch, borderRadius: BorderRadius.circular(18), border: Border.all(color: kInk, width: 3), boxShadow: const [BoxShadow(color: kInk, offset: Offset(0, 5))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (!roll) ...[
            Row(children: [
              img(bodyFail ? 'stat_hp' : 'stat_qi', w: 18, h: 18),
              const SizedBox(width: 6),
              Expanded(child: LayoutBuilder(builder: (c, box) => SizedBox(height: 18, child: Stack(clipBehavior: Clip.none, children: [
                Container(decoration: BoxDecoration(color: const Color(0xFFF0E2C8), borderRadius: BorderRadius.circular(9), border: Border.all(color: kInk, width: 2))),
                FractionallySizedBox(widthFactor: (had / need).clamp(0.02, 1.0), child: Container(margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), color: accent.withValues(alpha: 0.45)))),
                Positioned(right: 0, top: -3, bottom: -3, child: Container(width: 3, color: kBad)),
              ])))),
            ]),
            const SizedBox(height: 3),
            Row(children: [
              const SizedBox(width: 24),
              Text('had ${fmt(had)}', style: baloo(11, color: kInkSoft)),
              const Spacer(),
              Text('needed ${fmt(need)}', style: baloo(11, color: kBad)),
            ]),
            const SizedBox(height: 10),
          ],
          if (roll)
            _info(Icons.auto_awesome, const Color(0xFF6E5DC0), 'Insight ×${s.insight}', 'Next try: +${(s.insight * insightBonus * 100).round()}% chance. Your pill was kept and you took no injury.')
          else
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: accent, width: 2)),
              child: Row(children: [
                Stack(clipBehavior: Clip.none, children: [
                  img('st_injury', w: 40, h: 40),
                  Positioned(right: -6, top: -6, child: Container(padding: const EdgeInsets.fromLTRB(4, 0, 4, 0), decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white, width: 1.5)), child: Text('×$stacks', style: baloo(10, color: Colors.white)))),
                ]),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text.rich(TextSpan(children: [
                    TextSpan(text: bodyFail ? 'Tempering ×0.8  ' : 'Qi rate ×0.8  ', style: baloo(13, color: accent)),
                    TextSpan(text: bodyFail ? 'DEF −5%' : 'ATK −5%', style: baloo(13, color: kBad)),
                  ])),
                  Text('Heals by itself in ${fmtClock(left)}', style: nunito(12, color: kInkSoft)),
                ])),
              ]),
            ),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.shield_outlined, size: 14, color: kOk),
            const SizedBox(width: 6),
            Expanded(child: Text(bodyFail ? 'Your layer and Max HP are safe. HP dropped to 1.' : 'Your level and Max Qi are safe. Only the Qi you had is gone.', style: nunito(11.5, color: kInk))),
          ]),
        ]),
      )),
      Positioned(left: 0, right: 0, bottom: 44, child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
        if (!roll) roundBtn(img('item_mending_pill', w: 36, h: 36), fill: const Color(0xFF8C7BD9), tag: '×$mending', tagFill: kInk, onTap: mending > 0 && stacks > 0 ? () {
          g.act((sm) => sm.usePill('mending_pill'), sfx: 'ui_claim');
        } : null),
        const SizedBox(width: 10),
        roundBtn(img(bodyFail ? 'act_train' : 'act_cultivate', w: 56, h: 56), fill: kOk, size: 82, tag: bodyFail ? 'Train' : 'Meditate', tagFill: kInk, onTap: () {
          g.closeResult();
          g.setActivity(bodyFail ? Activity.train : Activity.meditate);
        }),
        const SizedBox(width: 10),
        roundBtn(const Icon(Icons.close, color: kInk, size: 28), onTap: g.closeResult),
      ])),
    ]);
  }

  Widget _info(IconData icon, Color c, String head, String text) => Row(children: [
        Icon(icon, color: c, size: 26),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(head, style: baloo(14, color: c)),
          Text(text, style: nunito(12, color: kInk)),
        ])),
      ]);
}

String fmtClock(double s) {
  final t = s.ceil();
  return '${t ~/ 60}:${(t % 60).toString().padLeft(2, '0')}';
}

class _Rays extends CustomPainter {
  final double t;
  final Color c;
  _Rays(this.t, this.c);
  @override
  void paint(Canvas canvas, Size size) {
    final o = Offset(size.width / 2, size.height * 0.36);
    for (var i = 0; i < 14; i++) {
      final a = i / 14 * 2 * math.pi + t * 2 * math.pi * 0.25;
      final w = 0.05 + 0.03 * math.sin(i * 1.7);
      final path = Path()
        ..moveTo(o.dx, o.dy)
        ..lineTo(o.dx + 900 * math.cos(a - w), o.dy + 900 * math.sin(a - w))
        ..lineTo(o.dx + 900 * math.cos(a + w), o.dy + 900 * math.sin(a + w))
        ..close();
      canvas.drawPath(path, Paint()..shader = RadialGradient(colors: [c.withValues(alpha: 0.32), c.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: o, radius: 480)));
    }
    final rnd = math.Random(7);
    for (var i = 0; i < 24; i++) {
      final x = rnd.nextDouble() * size.width, y0 = rnd.nextDouble() * size.height;
      final y = (y0 - t * size.height * (0.4 + rnd.nextDouble())) % size.height;
      canvas.drawCircle(Offset(x, y), 1.5 + rnd.nextDouble() * 2, Paint()..color = c.withValues(alpha: 0.7));
    }
  }

  @override
  bool shouldRepaint(_Rays o) => true;
}

class _DotRing extends CustomPainter {
  final Color c;
  _DotRing(this.c);
  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero), r = size.width / 2;
    final p = Paint()..color = c;
    for (var i = 0; i < 48; i++) {
      final a = i / 48 * 2 * math.pi;
      canvas.drawCircle(o + Offset(math.cos(a), math.sin(a)) * r, 1.8, p);
    }
  }

  @override
  bool shouldRepaint(_DotRing o) => false;
}

class _CrackedOrb extends CustomPainter {
  final Color fill;
  final double t;
  _CrackedOrb(this.fill, this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero), r = size.width / 2 - 14;
    canvas.drawCircle(o, r + 12, Paint()..color = fill.withValues(alpha: 0.18));
    canvas.drawCircle(o, r, Paint()..shader = RadialGradient(center: const Alignment(-0.3, -0.4), colors: [Colors.white, fill, Color.lerp(fill, Colors.black, 0.25)!])
        .createShader(Rect.fromCircle(center: o, radius: r)));
    canvas.drawCircle(o, r, Paint()..color = const Color(0xFF2E4A50)..style = PaintingStyle.stroke..strokeWidth = 5);
    final crack = Paint()..color = const Color(0xFF2A1A18)..style = PaintingStyle.stroke..strokeWidth = 3.5..strokeJoin = StrokeJoin.round..strokeCap = StrokeCap.round;
    Offset p(double x, double y) => o + Offset(x, y) * r;
    canvas.drawPath(Path()..moveTo(p(-0.05, -1).dx, p(-0.05, -1).dy)..lineTo(p(-0.12, -0.55).dx, p(-0.12, -0.55).dy)..lineTo(p(0.12, -0.25).dx, p(0.12, -0.25).dy)
      ..lineTo(p(-0.15, 0.2).dx, p(-0.15, 0.2).dy)..lineTo(p(0.05, 0.55).dx, p(0.05, 0.55).dy)..lineTo(p(-0.05, 1).dx, p(-0.05, 1).dy), crack);
    canvas.drawLine(p(0.12, -0.25), p(0.55, -0.38), crack);
    canvas.drawLine(p(-0.15, 0.2), p(-0.6, 0.3), crack);
    // stray Qi motes leaking out
    for (var i = 0; i < 5; i++) {
      final a = i * 1.3 + 0.4;
      final d = r + 18 + 14 * ((t * 20 * 0.3 + i * 0.37) % 1);
      final q = o + Offset(math.cos(a), math.sin(a)) * d;
      canvas.drawCircle(q, 4, Paint()..color = const Color(0xFF5FD3E0).withValues(alpha: 0.85));
      canvas.drawLine(q, q + Offset(math.cos(a), math.sin(a)) * 16, Paint()..color = const Color(0x995FD3E0)..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_CrackedOrb o) => true;
}
