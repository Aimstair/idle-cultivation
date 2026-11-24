// F06 Breakthrough · Realm reached: a 1:1 port of design/screens/F06_RealmUp.dc.html. The heavens open
// over the cultivator: the realm seal, "Realm reached", the stat jumps, the tribulation rewards, the
// new paths, the Memory Fragment line and the consolidation bar (the new pool starts near empty).
// A body stage reached (bodyStageUp) uses the same screen with the body's numbers.

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../vm/modal_vm.dart';
import 'modal_common.dart';
import 'modal_queue.dart';

class F06RealmUp extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F06RealmUp(this.g, this.e, {super.key});

  bool get body => e.d['kind'] == 'body';

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sim = g.sim, s = g.state;
    final d = e.d;
    late String title, sub, seal;
    String? sealArt;
    final chips = <(String, String, String)>[]; // icon, label, value
    List<({String icon, String name, String? sub, String? badge, bool isNew})> paths;
    int? fragment;
    double pool, poolMax;
    if (body) {
      final st = d['stage'] as int? ?? s.bodyStage;
      final prev = bodyStageAt(st - 1), now = bodyStageAt(st);
      title = now.name;
      seal = bodyHanzi(st);
      sub = t.btFromTo('${prev.name} 9', '${now.name} 1');
      chips.add(('kit/rarity/stat_def', t.chStatDef, '×${((d['defMult'] as num?)?.toDouble() ?? prev.defMult).toStringAsFixed(1)}'));
      // the stage just completed: Jade Flesh +10% Physical ATK, Golden Body +15% element resist (02-Body)
      if (prev.atkBonus > 0) chips.add(('kit/rarity/stat_atk', t.chStatAtk, pctPlus(prev.atkBonus)));
      if (prev.elemResist > 0) chips.add(('kit/status/st_shield', t.ruResist, pctPlus(prev.elemResist)));
      chips.add(('kit/rarity/stat_hp', t.ruMaxHp, fmtNum((d['hpMaxTo'] as num?)?.toDouble() ?? sim.hpMaxEff)));
      if (now.temperBonus > 0) chips.add(('kit/rarity/stat_tempering', t.ruTempering, pctPlus(now.temperBonus)));
      paths = [
        for (final x in exercises.values)
          if (x.unlockStage == st) (icon: Art.ui('screens/${x.icon}'), name: x.name, sub: t.ruExercise, badge: null, isNew: true),
        for (final b in baths.values)
          if (b.unlockStage == st) (icon: itemIcon(b.id), name: b.name, sub: t.ruBath, badge: null, isNew: false),
      ];
      pool = s.hp;
      poolMax = sim.hpMaxEff;
    } else {
      final r = d['realm'] as int? ?? s.realm, from = d['from'] as int? ?? math.max(0, r - 1);
      final now = realmAt(r), prev = realmAt(from);
      title = now.name;
      seal = now.hanzi;
      sealArt = realmSealArt(r);
      final trib = d['trib'] == null ? null : tribulations[d['trib']];
      sub = trib == null ? t.btFromTo('${prev.name} 9', '${now.name} 1') : t.ruFromToTrib('${prev.name} 9', '${now.name} 1', trib.numeral);
      chips.add(('kit/rarity/stat_atk', t.chStatAtk, _mult(now.atkMult / prev.atkMult)));
      chips.add(('kit/rarity/stat_qi', t.ruQiRate, _mult(qiRate(r, 1) / qiRate(from, 9))));
      chips.add(('hub/cap_qi', t.ruMaxQi, fmtNum(s.qiMax)));
      paths = newPaths(t, r, ids: (d['paths'] as List?)?.cast<String>());
      fragment = memoryLines.containsKey(r) ? r : null;
      pool = s.qi;
      poolMax = s.qiMax;
    }
    final essence = (d['essence'] as num?)?.toInt() ?? 0, jade = (d['jade'] as num?)?.toInt() ?? 0;
    // the new realm's robe (vm/hero_look.dart) where the board shows the Golden Core robe
    final (look: hero, box: heroBox) = modalHero(g.sim, 'stand', const Rect.fromLTWH(77, 112, 236, 354), refPose: body ? 'stand' : 'golden_core');

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        const Positioned.fill(child: BleedPaint(_HeavensPainter())), // full bleed (kit/bleed.dart)
        // twinkling sparks
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => Stack(children: [
              for (final (i, p) in const [(90.0, 250.0, 3.0, 0.0), (300.0, 210.0, 3.4, .6), (320.0, 400.0, 2.6, 1.2), (70.0, 420.0, 2.6, 1.8), (150.0, 150.0, 2.2, .3), (250.0, 130.0, 2.2, 1.5)].indexed)
                Builder(key: ValueKey(i), builder: (_) {
                  final k = Kf.twinkle(tm, 2.2, p.$4);
                  return Positioned(left: p.$1 - p.$3, top: p.$2 - p.$3, child: Opacity(opacity: k.opacity, child: Transform.scale(scale: k.scale,
                      child: Container(width: p.$3 * 2, height: p.$3 * 2, decoration: const BoxDecoration(shape: BoxShape.circle, color: K.gold1)))));
                }),
            ])))),
        Positioned(left: 5, top: 120, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 40),
            child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 380, height: 380))))),
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 85, top: 200, child: Transform.rotate(angle: Kf.spin(tm, 18),
                  child: const DashedCircle(size: 220, width: 2.5, color: Color(0xE6FFE7A0)))),
              Positioned(left: 105, top: 220, child: Transform.rotate(angle: -Kf.spin(tm, 26),
                  child: const DashedCircle(size: 180, width: 1.5, color: Color(0xE6FFF6D6), dotted: true))),
            ])))),
        // the cultivator
        Positioned.fromRect(rect: heroBox, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.translate(
            offset: Offset(0, Kf.bob(tm, 4)), child: _glowSprite(hero.path, heroBox.size))))),
        Positioned(left: 169, top: 232, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 2.6),
            child: const RadialGlow(width: 52, height: 52, colors: [Color(0xF2FFFADC), Color(0x00FFD678)]))))),
        // motes
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) {
          const mx = <double>[120, 250, 170, 220, 90, 290], my = <double>[470, 480, 460, 470, 430, 440];
          return Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 6; i++)
              Builder(builder: (_) {
                final r = Kf.rise(tm, 4.5, i * .7);
                final v = i.isOdd;
                return Positioned(left: mx[i], top: my[i] + r.dy, child: Opacity(opacity: r.opacity.clamp(0.0, 1.0), child: Transform.scale(scale: r.scale,
                    child: Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: v ? K.vio1 : const Color(0xFFFFF0B8),
                        boxShadow: [BoxShadow(color: v ? const Color(0xE69A6AE8) : const Color(0xE6FFE08A), blurRadius: 8, spreadRadius: 2)])))));
              }),
          ]);
        }))),

        // the seal
        Positioned(left: 152, top: 26, child: Transform.rotate(angle: -6 * math.pi / 180, child: SizedBox(width: 86, height: 86, child: Stack(children: [
          if (sealArt != null)
            Positioned.fill(child: KitImage(sealArt, dropShadow: const Offset(0, 4), dropColor: K.shadow))
          else
            Positioned.fill(child: Seal(seal, size: 86, fontSize: 30, angle: 0)),
          if (sealArt != null)
            Positioned.fill(child: Center(child: Text(stack2(seal), textAlign: TextAlign.center,
                style: brush(30, color: K.goldEdge, height: .9).copyWith(shadows: const [Shadow(offset: Offset(0, 1.5), color: Color(0xFF5A0A04))])))),
        ])))),

        // title
        Positioned(left: 0, right: 0, top: 474, child: Column(children: [
          Text((body ? t.ruBodyReached : t.ruRealmReached).toUpperCase(), style: lbl(color: K.goldEdge).copyWith(letterSpacing: 2,
              shadows: const [Shadow(offset: Offset(0, 1), color: K.rose)])),
          const SizedBox(height: 4),
          St(title, size: 36, align: TextAlign.center),
          const SizedBox(height: 7),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
              child: FittedBox(fit: BoxFit.scaleDown, child: St.thin(sub, size: 12, color: K.muted, align: TextAlign.center))),
        ])),

        // stat jumps
        Positioned(left: 8, right: 8, top: 548, child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final (i, c) in chips.indexed) ...[if (i > 0) const SizedBox(width: 6), _statChip(c.$1, c.$2, c.$3)],
        ]))),
        if (essence > 0 || jade > 0)
          Positioned(left: 0, right: 0, top: 582, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Shrink(Text(t.ruTribRewards, style: nunito(11.5, color: K.muted, height: 1.25)), alignment: Alignment.centerRight),
            const SizedBox(width: 6),
            KitImage(Art.ui('items/materials/thunder_essence'), width: 20, height: 20),
            const SizedBox(width: 6),
            Text(t.ruEssence('$essence'), style: nunito(11.5, weight: FontWeight.w800, height: 1.25)),
            const SizedBox(width: 6),
            KitImage(Art.ui('hub/cur_jade'), width: 20, height: 20),
            const SizedBox(width: 6),
            Text(t.ruJade('$jade'), style: nunito(11.5, weight: FontWeight.w800, height: 1.25)),
          ])),

        // new paths
        if (paths.isNotEmpty) ...[
          Positioned(left: 0, right: 0, top: 608, child: Center(child: Text(t.ruNewPaths.toUpperCase(), style: lbl(color: K.goldEdge)
              .copyWith(letterSpacing: 2, shadows: const [Shadow(offset: Offset(0, 1), color: K.rose)])))),
          for (final (i, p) in paths.indexed) Positioned(left: _pathLeft(i, paths.length), top: 626, child: _path(p, pad: (_pathW(paths.length) - 88) / 2 + 2)),
        ],

        // memory fragment (this block sits 8 px above the board: off the bottom edge on phones)
        if (fragment != null)
          Positioned(left: 22, top: 708, child: Pressable(
            sink: 0,
            onTap: () {
              closeModal(g, e);
              g.audio.sfx('ui_tap');
              g.router?.push('/memory?f=$fragment'); // the Past Life journal (F65) at this fragment
            },
            semantics: t.ruMemoryLabel(romans[fragment]),
            child: KitParchment(width: 346, height: 62 /* 58 left the label + quote 3 px short */, padding: const EdgeInsets.symmetric(horizontal: 2), child: Row(children: [
              Transform.translate(offset: const Offset(-8, 0), child: KitImage(Art.ui('kit/rewards/quest_story'), width: 40, height: 40)),
              Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.ruMemory(romans[fragment]).toUpperCase(), style: lbl(color: K.ink2, size: 9.5)),
                Text('"${_firstSentence(memoryLines[fragment]!)}"', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: nunito(11.5, color: K.ink, height: 1.2).copyWith(fontStyle: FontStyle.italic)),
              ])),
            ])),
          )),

        // consolidating
        Positioned(left: 22, right: 110, top: 784, child: Row(children: [
          Expanded(child: KitBar(poolMax <= 0 ? 0 : pool / poolMax, tone: body ? BarTone.hp : BarTone.qi, height: 12)),
          const SizedBox(width: 8),
          St.thin(t.ruConsolidating, size: 11, color: body ? K.hp1 : K.qiText),
        ])),
        // stops short of the Continue seal (left 306); a long pool line wraps to a second line
        Positioned(left: 22, right: 94, top: 802, child: Text(body ? t.ruNewPoolHp(fmtNum(pool), fmtNum(poolMax)) : t.ruNewPoolQi(fmtNum(pool), fmtNum(poolMax)),
            maxLines: 2, overflow: TextOverflow.ellipsis, style: nunito(10.5, color: K.muted, height: 1.2))),

        // continue
        Positioned(left: 306, top: 768, child: Pressable(
          onTap: () => closeModal(g, e),
          semantics: t.ruContinue,
          sink: 3,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [K.jade1, K.jade2, K.jade3], stops: [0, .55, 1]),
              border: Border.all(color: K.white, width: 3),
              boxShadow: const [
                BoxShadow(color: K.rose, spreadRadius: 2.5),
                BoxShadow(color: Color(0xE63FC79A), blurRadius: 18),
                BoxShadow(color: K.shadow50, offset: Offset(0, 4), spreadRadius: 2.5),
              ],
            ),
            alignment: Alignment.center,
            child: CustomPaint(size: const Size.square(32), painter: MGlyphPainter(MGlyph.tick, stroke: 3.6, under: K.rose, underStroke: 6)),
          ),
        )),
      ]),
    );
  }

  static String _mult(double m) => m >= 10 ? '×${m.round()}' : '×${(m * 10).round() / 10}'.replaceAll(RegExp(r'\.0$'), '');

  /// One line fits the scroll: long fragments show their first sentence (the journal F65 has the rest).
  static String _firstSentence(String s) {
    final i = s.indexOf('. ');
    return s.length > 60 && i > 0 ? s.substring(0, i + 1) : s;
  }

  double _pathLeft(int i, int n) {
    if (n == 4) return const <double>[14, 102, 198, 288][i];
    final w = _pathW(n);
    return (390 - n * w) / 2 + i * w + (w - 88) / 2;
  }

  /// Room per path: wider when there are fewer, so long names (Golden Bell Cover, Snow Lotus Cold Bath) fit.
  double _pathW(int n) => n <= 2 ? 128 : n == 3 ? 116 : 92;

  Widget _statChip(String icon, String label, String value) => Container(
        height: 26,
        padding: const EdgeInsets.fromLTRB(5, 0, 9, 0),
        decoration: BoxDecoration(
          gradient: KGrad.roseV,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: K.goldRim, width: 1.5),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1)],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          KitImage(Art.ui(icon), width: icon.contains('cap_') ? 18 : 20, height: icon.contains('cap_') ? 18 : 20),
          const SizedBox(width: 4),
          Text.rich(TextSpan(style: baloo(12.5, color: K.cream, height: 1.2), children: [
            TextSpan(text: '$label '),
            TextSpan(text: value, style: const TextStyle(color: K.goldEdge)),
          ])),
        ]),
      );

  Widget _path(({String icon, String name, String? sub, String? badge, bool isNew}) p, {double pad = 2}) => SizedBox(
        width: 88,
        height: 86,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 15, top: 0, child: Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [K.rose1, K.rose]),
              boxShadow: [BoxShadow(color: Color(0x8CFFD45A), blurRadius: 12), BoxShadow(color: K.shadow, offset: Offset(0, 3))],
            ),
            child: Stack(children: [
              Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.hilite()))),
              Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.rose, width: 2.5)))),
              Positioned.fill(child: Padding(padding: const EdgeInsets.all(2.5), child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xD9FFE7A0), width: 2))))),
              Positioned(left: 5, top: 5, child: KitImage(p.icon, width: 44, height: 44, dropShadow: const Offset(0, 2))),
            ]),
          )),
          if (p.isNew) Positioned(right: 2, top: -6, child: KitImage(Art.ui('kit/rewards/tag_new'), width: 30, height: 16)),
          if (p.badge != null) Positioned(right: 4, top: -4, child: KitChip(p.badge!, size: 10, thin: true)),
          Positioned(left: -pad, right: -pad, top: 62, child: Column(children: [
            FittedBox(fit: BoxFit.scaleDown, child: St(p.name, size: 11, align: TextAlign.center)),
            if (p.sub != null) St(p.sub!, size: 9.5, color: K.vioText, align: TextAlign.center),
          ])),
        ]),
      );

  Widget _glowSprite(String path, Size size) => Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9, tileMode: TileMode.decal),
          child: Image.asset(plainPath(path), width: size.width, height: size.height, fit: BoxFit.contain, alignment: Alignment.bottomCenter,
              color: const Color(0xBFFFECBE), colorBlendMode: BlendMode.srcIn, errorBuilder: (c, e, s) => const SizedBox()),
        )),
        KitImage(path, width: size.width, height: size.height, fit: BoxFit.contain, alignment: Alignment.bottomCenter),
      ]);
}

/// The night sky of F06: gradient, stars, the pillar of light, the great glow and two mountain bands.
class _HeavensPainter extends CustomPainter {
  const _HeavensPainter();
  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    // the sky fills the whole canvas (past the stage: the bleed, kit/bleed.dart); the hills run on past it
    c.drawRect(r.inflate(600), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF1A1030), Color(0xFF3A2A6E), Color(0xFF5A3C8E), Color(0xFF1E1428)], stops: [0, .35, .6, 1]).createShader(r));
    final star = Paint()..color = K.gold1;
    for (final p in const [(40.0, 80.0, 1.6), (120.0, 40.0, 1.2), (300.0, 60.0, 1.8), (350.0, 130.0, 1.3), (60.0, 200.0, 1.2), (340.0, 250.0, 1.6), (24.0, 330.0, 1.4), (372.0, 360.0, 1.2)]) {
      c.drawCircle(Offset(p.$1, p.$2), p.$3, star);
    }
    final pillar = Path()
      ..moveTo(160, 0)
      ..lineTo(230, 0)
      ..lineTo(300, 470)
      ..lineTo(90, 470)
      ..close();
    c.drawPath(pillar, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0x76FFF6C8), Color(0x00FFF6C8)]).createShader(const Rect.fromLTWH(90, 0, 210, 470)));
    final glowRect = Rect.fromCircle(center: const Offset(195, 300), radius: 230);
    c.drawCircle(const Offset(195, 300), 230, Paint()..shader = const RadialGradient(center: Alignment(0, -.28), radius: .5,
        colors: [Color(0xF2FFF6C8), Color(0x73FFD45A), Color(0x00FFD45A)], stops: [0, .35, 1]).createShader(glowRect));
    final m2 = Path()
      ..moveTo(-600, 1444)
      ..lineTo(-600, 640)
      ..lineTo(0, 640)
      ..quadraticBezierTo(50, 580, 110, 620)
      ..quadraticBezierTo(160, 560, 220, 610)
      ..quadraticBezierTo(280, 550, 340, 600)
      ..quadraticBezierTo(370, 580, 390, 600)
      ..lineTo(990, 600)
      ..lineTo(990, 1444)
      ..close();
    c.drawPath(m2, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF4A3478), Color(0xFF241640)]).createShader(const Rect.fromLTWH(0, 550, 390, 294)));
    final m1 = Path()
      ..moveTo(-600, 1444)
      ..lineTo(-600, 700)
      ..lineTo(0, 700)
      ..quadraticBezierTo(70, 650, 130, 690)
      ..quadraticBezierTo(200, 640, 260, 690)
      ..quadraticBezierTo(320, 650, 390, 680)
      ..lineTo(990, 680)
      ..lineTo(990, 1444)
      ..close();
    c.drawPath(m1, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF2A1A48), Color(0xFF140C20)]).createShader(const Rect.fromLTWH(0, 640, 390, 204)));
  }

  @override
  bool shouldRepaint(_HeavensPainter o) => false;
}
