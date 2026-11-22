// F43 Forge · Enhance: a 1:1 port of design/screens/F43_Forge.dc.html (390 x 844), and the Forge shell
// the four tabs share (F43 Enhance, F45 Craft, F46 Reforge, F47 Salvage): the Volcano Crater Forge
// (smithy side), dimmed; header with Spirit Stones and Refining Stones; "Forging 28 · +10 XP a strike";
// text-only tabs; the anvil with the piece on it, the hammer striking every 2.6 s (flash, sparks,
// motes). Enhance: "+6 → +7" over the anvil; the 15-pip track with the realm caps; the selected
// piece (Damage × before → after, success and its pity, the cost, the failure rule); the equipped
// strip to pick from; the next milestones and the rule; To +10 · Strike · Transfer.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart';
import 'f45_forge_craft.dart';
import 'f46_forge_reforge.dart';
import 'f47_forge_salvage.dart';
import 'life_common.dart';
import 'play_common.dart';

const forgeTabs = ['craft', 'enhance', 'reforge', 'salvage'];

/// The Forge route (`/life/forge?tab=craft|enhance|reforge|salvage`): switches tabs in place.
class F43Forge extends StatefulWidget {
  final GameController g;
  final String tab;
  const F43Forge(this.g, {super.key, this.tab = 'enhance'});
  @override
  State<F43Forge> createState() => _F43ForgeState();
}

class _F43ForgeState extends State<F43Forge> {
  late int _tab = math.max(0, forgeTabs.indexOf(widget.tab));
  void _set(int i) {
    if (i == _tab) return;
    widget.g.audio.sfx('ui_tap');
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) => switch (_tab) {
        0 => F45ForgeCraft(widget.g, onTab: _set),
        2 => F46ForgeReforge(widget.g, onTab: _set),
        3 => F47ForgeSalvage(widget.g, onTab: _set),
        _ => F43ForgeEnhance(widget.g, onTab: _set),
      };
}

/// The shared Forge frame: backdrop, header, currencies, Forging level, tabs, the anvil station
/// (aura, anvil, [onAnvil], flash, hammer, sparks, motes) and the tab's own [body].
class ForgeShell extends StatelessWidget {
  final GameController g;
  final int tab;
  final ValueChanged<int> onTab;
  final String xpLine;
  final List<Widget> onAnvil;
  final List<Widget> body;
  const ForgeShell({super.key, required this.g, required this.tab, required this.onTab, required this.xpLine, required this.onAnvil,
      required this.body});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sim = g.sim;
    final lvl = sim.skillLevel('forging');
    final into = sim.skillXpInto('forging'), next = sim.skillXpToNext('forging');
    return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
      ...lifeBackdrop('grounds/ground13_volcano_crater_forge', dim: const Color(0x9E160E1A), align: Alignment.bottomCenter),
      ...lifeHeader(context, g, seal: '锻造', title: t.lfForgeTitle, backLabel: t.lfBackWorkers, toWorkers: true),
      Positioned(left: 264, top: 12, child: CurrencyBar(coin: Art.ui('hub/cur_stone'), amount: g.state.stones)),
      Positioned(left: 264, top: 44, child: SizedBox(width: 108, height: 26, child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: KitImage(Art.ui('hub/bar_currency'))),
        Positioned(left: -11, top: -2, child: KitImage(Art.ui('items/materials/refining_stone'), width: 30, height: 30)),
        Positioned(right: 26, top: 6, child: St(fmtNum(sim.count('refining_stone').toDouble()), size: 14)),
      ]))),
      Positioned(left: 14, width: 240, top: 68, child: Row(children: [
        St(t.lfForgingLv('$lvl'), size: 13, color: K.goldEdge),
        const SizedBox(width: 8),
        Expanded(child: thinBar(next <= 0 ? 1 : into / next, height: 10)),
        const SizedBox(width: 8),
        St.thin(xpLine, size: 10, color: K.muted),
      ])),
      Positioned(left: 8, top: 92, child: TextTabs(
        width: (374 - 12) / 4,
        gap: 4,
        selected: tab,
        onSelect: onTab,
        tabs: [TextTab(t.lfTabCraft), TextTab(t.lfTabEnhance), TextTab(t.lfTabReforge), TextTab(t.lfTabSalvage)],
      )),
      Positioned(left: 0, top: 132, width: 390, height: 200, child: IgnorePointer(child: _Station(onAnvil))),
      ...body,
      toastLane(g, top: 120),
    ]));
  }
}

// ------------------------------------------------------------------ the anvil station
const _ir = LinG([(0, Color(0xFFE4DEEC)), (.5, Color(0xFF8A8E98)), (1, Color(0xFF3E424C))]);
const _face = LinG([(0, Color(0xFFFFFFFF)), (.5, Color(0xFFC8CED8)), (1, Color(0xFF7E8698))], x2: 1, y2: 0);
const _wd = LinG([(0, Color(0xFF8A4A26)), (1, K.rose2)]);
const _hd = LinG([(0, K.gold1), (.5, K.gold2), (1, K.gold4)]);
const _hot = RadG([(0, Color(0xFFFFF2A0)), (.5, Color(0xCCFFA020)), (1, Color(0x00E8301A))]);

final _anvil = <Shape>[
  Shape(ellipsePath(195, 188, 96, 12), fill: const Color(0xFF120604), opacity: .6),
  const Shape('M130 150 H260 L254 190 H136Z', fill: _wd, stroke: K.rose, width: 3, roundJoin: true),
  const Shape('M140 160 h18 M150 176 h26 M228 162 h14 M222 178 h20', stroke: K.rose, width: 2, round: true, opacity: .6),
  const Shape('M160 132 H230 L236 152 H154Z', fill: _ir, stroke: K.rose, width: 3, roundJoin: true),
  const Shape('M172 116 H218 V132 H172Z', fill: Color(0xFF6E7482), stroke: K.rose, width: 2.5),
  const Shape('M96 102 C96 94 104 90 114 90 H282 C296 90 304 96 304 104 V110 C304 114 300 116 294 116 H130 C116 116 104 112 96 102Z',
      fill: _ir, stroke: K.rose, width: 3, roundJoin: true),
  const Shape('M118 94 H280', stroke: _face, width: 3, round: true, opacity: .9),
  Shape(ellipsePath(200, 92, 52, 7), fill: _hot),
];

final _hammer = <Shape>[
  const Shape('M292 152 L238 76', stroke: K.rose, width: 12, round: true),
  const Shape('M292 152 L238 76', stroke: _wd, width: 7, round: true),
  const Shape('M286 146 L246 90', stroke: K.white, width: 1.4, round: true, opacity: .45),
  Shape(rectPath(210, 56, 52, 28, 5), fill: _hd, stroke: K.rose, width: 3, rotate: -54, rcx: 236, rcy: 70),
  Shape(rectPath(216, 61, 18, 6, 2), fill: K.white, opacity: .75, rotate: -54, rcx: 236, rcy: 70),
  const Shape('M236 56v28', stroke: K.rose, width: 2, opacity: .5, rotate: -54, rcx: 236, rcy: 70),
];

/// `strike`: 0-60% still, 70% −26deg, 78% +4deg, 84% back (2.6 s).
double _strike(double t) {
  final k = Kf.phase(t, 2.6) * 100;
  double ease(double a, double b, double x) => a + (b - a) * (x * x * (3 - 2 * x));
  final deg = k < 60 ? 0.0 : k < 70 ? ease(0, -26, (k - 60) / 10) : k < 78 ? ease(-26, 4, (k - 70) / 8) : k < 84 ? ease(4, 0, (k - 78) / 6) : 0.0;
  return deg * math.pi / 180;
}

class _Station extends StatelessWidget {
  final List<Widget> onAnvil;
  const _Station(this.onAnvil);
  @override
  Widget build(BuildContext context) => Looping(builder: (c, tm) {
        final b = Kf.breathe(tm);
        final k = Kf.phase(tm, 2.6) * 100;
        final flash = k < 77 ? 0.0 : k < 79 ? (k - 77) / 2 : k < 90 ? 1 - (k - 79) / 11 : 0.0;
        final a = _strike(tm);
        final m = Matrix4.identity()
          ..translateByDouble(20, 0, 0, 1)
          ..translateByDouble(290, 150, 0, 1)
          ..rotateZ(a)
          ..translateByDouble(-290, -150, 0, 1);
        return Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 75, top: 10, child: Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale,
              child: const RadialGlow(width: 240, height: 200, colors: [Color(0x80FFAA5A), Color(0x00FFAA5A)])))),
          ShapeArt(_anvil, viewBox: const Size(390, 200), width: 390, height: 200),
          ...onAnvil,
          if (!reduceMotion(c))
            Positioned(left: 150, top: 214, child: Opacity(opacity: flash.clamp(0.0, 1.0),
                child: const RadialGlow(width: 110, height: 40, colors: [Color(0xF2FFF0B4), Color(0x00FFC864)]))),
          Positioned.fill(child: Transform(transform: m, child: ShapeArt(_hammer, viewBox: const Size(390, 200), width: 390, height: 200))),
          if (!reduceMotion(c))
            for (final (x, y, s, d) in const [(150.0, 60.0, 22.0, 0.0), (236.0, 44.0, 16.0, .4), (120.0, 96.0, 14.0, .9), (262.0, 102.0, 18.0, .2)])
              Builder(builder: (_) {
                final tw = Kf.twinkle(tm, 1.3, d);
                return Positioned(left: x, top: y, child: Opacity(opacity: tw.opacity, child: Transform.scale(scale: tw.scale,
                    child: KitImage(Art.ui('kit/vfx/fx_spark'), width: s, height: s))));
              }),
          const MoteLayer([Mote.red(170, 150, 0), Mote.red(224, 144, 1.1), Mote(198, 156, 2.2), Mote.red(140, 140, 3.1)]),
        ]);
      });
}

/// The piece on the anvil: 104 px at (143, 56) with a warm glow (`drop-shadow(0 0 12px ...)`).
Widget anvilPiece(String icon, {Color glow = const Color(0xE6FFC878), double size = 104, double left = 143, double top = 56}) =>
    Positioned(left: left, top: top, child: glowImage(Art.ui(icon), Rect.fromLTWH(0, 0, size, size), glow, 12));

// ------------------------------------------------------------------ shared Forge parts

/// The equipped gear in slot order (sword, robe, bracers, boots, talisman, ring, pendant).
List<Item> equippedGear(Sim sim) => [for (final k in gearSlots) if (sim.equippedItem(k) != null) sim.equippedItem(k)!];

/// The strip of equipped gear (`.gear` 44 px, `+N` chips, the selection ring) in its dark well.
List<Widget> equippedStrip(L10n t, String label, List<Item> gear, int? selUid, ValueChanged<Item> onPick, {double top = 542, Widget? corner}) => [
      Positioned(left: 10, right: 10, top: top, height: 64, child: const DarkWell()),
      Positioned(left: 22, top: top + 5, child: St.thin(label.toUpperCase(), size: 9.5, color: K.muted, spacing: 1)),
      ?corner,
      Positioned(left: 20, right: 20, top: top + 17, child: Row(mainAxisAlignment: gear.length >= 7 ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
          children: [
        for (final (i, it) in gear.indexed) ...[
          if (i > 0 && gear.length < 7) const SizedBox(width: 12),
          Pressable(
            sink: 0,
            semantics: t.lfGearPickLabel(it.def.name, '${it.enh}'),
            onTap: () => onPick(it),
            child: GearSlot(size: 44, rarity: GearVm.slotRarity(it.rarity), icon: it.def.icon, selected: it.uid == selUid,
                overlay: Positioned(right: -4, bottom: -4, child: countChip('+${it.enh}', size: 9.5))),
          ),
        ],
      ])),
    ];

/// `.info` (44 px hit, 34 px kit info button).
Widget infoButton(GameController g, String text, String semantics) => Pressable(
      sink: 0,
      semantics: semantics,
      onTap: () => lifeToast(g, text, sfx: 'ui_tap'),
      child: SizedBox(width: 44, height: 44, child: Center(child: KitImage(Art.ui('kit/controls/btn_info'), width: 34, height: 34,
          dropShadow: const Offset(0, 2), dropColor: K.shadow))),
    );

/// The arrow between two numbers on the anvil (28 x 20 viewBox).
class ArrowGlyph extends StatelessWidget {
  final double width, height, stroke;
  final Color color;
  final bool outline;
  const ArrowGlyph({super.key, this.width = 28, this.height = 20, this.stroke = 3.5, this.color = K.white, this.outline = true});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(width, height), painter: _ArrowPainter(stroke, color, outline));
}

class _ArrowPainter extends CustomPainter {
  final double stroke;
  final Color color;
  final bool outline;
  _ArrowPainter(this.stroke, this.color, this.outline);
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 28, s.height / 20);
    final p = svgPath('M2 10h20M15 3l8 7-8 7');
    Paint pen(Color col, double w) => Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (outline) c.drawPath(p, pen(K.rose, stroke + 2.5));
    c.drawPath(p, pen(color, stroke));
    c.restore();
  }

  @override
  bool shouldRepaint(_ArrowPainter o) => o.color != color;
}

/// The hammer glyph of Strike / Forge (64-unit viewBox).
class HammerGlyph extends StatelessWidget {
  final double size;
  const HammerGlyph({super.key, this.size = 58});
  @override
  Widget build(BuildContext context) => Transform.translate(offset: const Offset(0, 5), child: ShapeArt(_glyph, viewBox: const Size(64, 64),
      width: size, height: size));
  static final _glyph = <Shape>[
    const Shape('M22 50L42 22', stroke: K.rose, width: 9, round: true),
    const Shape('M22 50L42 22', stroke: Color(0xFFC07A3E), width: 5, round: true),
    Shape(rectPath(32, 10, 24, 16, 3), fill: K.gold1, stroke: K.rose, width: 3, rotate: -55, rcx: 44, rcy: 18),
    Shape(rectPath(35, 13, 9, 3.5, 1.5), fill: K.white, rotate: -55, rcx: 44, rcy: 18),
    const Shape('M14 20l2 4 4 2-4 2-2 4-2-4-4-2 4-2z', fill: K.gold1),
  ];
}

// ------------------------------------------------------------------ Enhance
class F43ForgeEnhance extends StatefulWidget {
  final GameController g;
  final ValueChanged<int> onTab;
  const F43ForgeEnhance(this.g, {super.key, required this.onTab});
  @override
  State<F43ForgeEnhance> createState() => _F43ForgeEnhanceState();
}

class _F43ForgeEnhanceState extends State<F43ForgeEnhance> {
  int? _uid;
  bool _transfer = false;
  GameController get g => widget.g;
  Sim get sim => g.sim;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final vm = GearVm(g, t);
          final gear = equippedGear(sim);
          final it = (_uid == null ? null : sim.itemByUid(_uid!)) ?? (gear.isEmpty ? null : gear.first);
          final xp = forgeXpEnhance * math.max(1, it?.def.tier ?? 1);
          return ForgeShell(
            g: g,
            tab: 1,
            onTab: widget.onTab,
            xpLine: t.lfXpAStrike(fmtNum(xp)),
            onAnvil: [if (it != null) anvilPiece(it.def.icon)],
            body: it == null
                ? [Positioned(left: 30, right: 30, top: 400, child: Text(t.lfNothingEquipped, textAlign: TextAlign.center,
                    style: nunito(13, color: K.cream)))]
                : _body(context, t, vm, it, gear),
          );
        },
      );

  /// The main stat an enhancement raises: × Damage on swords, the first stat otherwise.
  String _mainKey(Item it) => it.def.kind == ItemKind.sword ? 'dmg' : it.stats.keys.first;

  double _mainAt(Item it, int enh) {
    final cur = it.enh;
    it.enh = enh;
    final v = sim.effStats(it)[_mainKey(it)] ?? 0;
    it.enh = cur;
    return v;
  }

  List<Widget> _body(BuildContext context, L10n t, GearVm vm, Item it, List<Item> gear) {
    final q = sim.enhanceQuote(it.uid);
    final key = _mainKey(it);
    final cap = enhanceCap(g.state.realm);
    final ref = sim.count('refining_stone');
    final now = _mainAt(it, it.enh), nxt = _mainAt(it, math.min(15, it.enh + 1));
    final blocked = q.blocked != null;
    final short = !blocked && (g.state.stones < q.stones - 1e-9 || ref < q.refining);
    final pity = enhancePityStep * 100;
    double pipX(int i) => 30 + 8 + i * (330 - 16) / 14;
    final capName = cap >= 15 ? '' : cap >= 10 ? realmAbbr(4) : realmAbbr(3);
    final prevCap = cap >= 10 ? 5 : 0;
    String mainFmt(double v) => fmtStat(key, v);
    final semanticsMain = it.def.kind == ItemKind.sword ? t.lfDamage : statLabel(key);
    return [
      // the level jump, riding above the anvil
      Positioned(left: 0, right: 0, top: 140, child: Semantics(label: t.lfEnhanceFromTo('${q.from}', '${q.to}'), child: Row(
          mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
        St('+${q.from}', size: 30, color: K.goldEdge),
        const SizedBox(width: 10),
        const ArrowGlyph(),
        const SizedBox(width: 10),
        St('+${q.to}', size: 40, color: const Color(0xFFFF9A7A)),
      ]))),
      // the 15-pip track
      Positioned(left: 30, right: 30, top: 338, height: 16, child: Semantics(label: t.lfPipsLabel('${it.enh}', '${q.to}', '$cap'), child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        for (var i = 1; i <= 15; i++) _pip(i <= it.enh ? 2 : i == it.enh + 1 && i <= cap ? 3 : i <= cap ? 1 : 0),
      ]))),
      if (prevCap > 0)
        Positioned(left: 30, top: 356, child: mini(t.lfCapAtPrev('$prevCap', realmAbbr(3)), color: K.dim, height: 16,
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 0))),
      if (cap > 0 && cap < 15)
        Positioned(left: pipX(cap - 1) + 16, top: 356, child: mini(t.lfCapAt('$cap', capName), kind: MiniKind.gold, height: 16,
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 0))),
      // the selected piece
      Positioned(left: 10, right: 10, top: 382, height: 146, child: Semantics(label: t.lfSelectedLabel('${vm.name(it)} +${it.enh}'),
          child: KitCard(selected: true, padding: const EdgeInsets.symmetric(horizontal: 2), child: Column(children: [
        Row(children: [
          GearSlot(size: 52, rarity: GearVm.slotRarity(it.rarity), icon: it.def.icon, chip: '+${it.enh}'),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            St(vm.name(it), size: 16),
            const SizedBox(height: 5),
            Row(children: [
              mini(t.lfRarityTier(vm.rarityName(it.rarity), '${it.def.tier}'), kind: _rarityMini(it.rarity)),
              const SizedBox(width: 5),
              mini(it.def.swordType != null ? '${vm.swordTypeName(it)} · ${vm.swordTraitOf(it)}' : vm.slotName(it.def.kind), kind: MiniKind.gold),
            ]),
          ])),
          Transform.translate(offset: const Offset(8, 0), child: infoButton(g, t.lfEnhanceInfo('${(enhanceSwordStep * 100).round()}',
              '${(enhanceTransferShare * 100).round()}'), t.lfEnhanceInfoLabel)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          St.thin(semanticsMain.toUpperCase().replaceAll('× ', ''), size: 9, color: K.qi1, spacing: 1),
          const SizedBox(width: 6),
          St(mainFmt(now), size: 18, color: K.muted),
          const SizedBox(width: 6),
          const ArrowGlyph(width: 16, height: 12, stroke: 4, color: K.goldEdge, outline: false),
          const SizedBox(width: 6),
          St(mainFmt(nxt), size: 22, color: K.jadeBar1),
          const Spacer(),
          St(blocked ? '—' : '${(q.chance * 100).round()}%', size: 24, color: K.jade1),
          const SizedBox(width: 6),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            St.thin(t.lfSuccess.toUpperCase(), size: 9, color: K.muted, spacing: 1),
            const SizedBox(height: 2),
            Text(t.lfPerMiss('${pity.round()}'), style: nunito(9, color: K.dim, height: 1)),
          ]),
        ]),
        const SizedBox(height: 9),
        Row(children: [
          pill([KitImage(Art.ui('hub/cur_stone'), width: 20, height: 20), pillText(fmtInt(q.stones), color: K.goldEdge)], height: 26),
          const SizedBox(width: 6),
          pill([
            KitImage(Art.ui('items/materials/refining_stone'), width: 20, height: 20),
            pillText('${q.refining}', color: K.goldEdge),
            Text('/ $ref', style: nunito(10, color: K.dim, height: 1)),
          ], height: 26),
          const Spacer(),
          Shrink(mini(t.lfFailKeeps('${it.enh}'), kind: MiniKind.jade, gap: 4, icon: KitImage(Art.ui('kit/status/st_shield'), width: 13, height: 13)),
              alignment: Alignment.centerRight, flex: 4),
        ]),
      ])))),
      // the rest of the loadout
      ...equippedStrip(t, t.lfEquippedEnhance, gear, it.uid, (p) {
        g.audio.sfx('ui_tap');
        setState(() => _uid = p.uid);
      }),
      // next milestones + the rule
      Positioned(left: 10, right: 10, top: 616, child: NoteBand(
        width: 370,
        height: 80,
        label: t.lfNext,
        row: [
          if (it.enh < 15) mini('+${it.enh + 1} ${mainFmt(nxt)}', kind: MiniKind.gold,
              glow: const [BoxShadow(color: Color(0xBFFFD45A), blurRadius: 8)]),
          if (cap > it.enh + 1 && cap < 15) mini(t.lfMilestoneCap('$cap', mainFmt(_mainAt(it, cap)))),
          if (it.enh + 1 < 15) mini(t.lfMilestoneGlow('15', mainFmt(_mainAt(it, 15))), kind: MiniKind.violet),
        ],
        text: t.lfEnhanceRule('${(enhanceSwordStep * 100).round()}', '${it.enh}'),
      )),
      // actions
      Positioned(left: 62, top: 734, child: ActButton(
        label: t.lfToPlus('$cap'),
        semantics: t.lfToPlusLabel('$cap'),
        onTap: () => _toCap(t, it, cap),
        child: Glyph(CraftGlyphs.toTen, size: 26),
      )),
      Positioned(left: 147, top: 708, child: ActButton(
        tone: blocked ? ActTone.off : ActTone.red,
        ready: !blocked,
        label: t.lfStrike,
        labelSize: 16,
        semantics: t.lfStrikeLabel(vm.name(it), '${q.to}', fmtInt(q.stones), '${q.refining}', '${(q.chance * 100).round()}'),
        onTap: () => _strikeOnce(t, it, q, short),
        child: const HammerGlyph(),
      )),
      Positioned(left: 276, top: 734, child: ActButton(
        label: t.lfTransfer,
        semantics: t.lfTransferLabel('${it.enh}', '${(enhanceTransferShare * 100).round()}'),
        onTap: () {
          g.audio.sfx('ui_tap');
          setState(() => _transfer = !_transfer);
        },
        child: Glyph(CraftGlyphs.transfer, size: 24),
      )),
      if (_transfer) ..._transferSheet(t, vm, it),
    ];
  }

  MiniKind _rarityMini(Rarity r) => switch (r) {
        Rarity.mortal => MiniKind.mortal,
        Rarity.spirit => MiniKind.cyan,
        Rarity.earth => MiniKind.jade,
        Rarity.heaven => MiniKind.violet,
        _ => MiniKind.gold,
      };

  /// `.pip`: 0 beyond the cap, 1 open, 2 reached, 3 next (pulsing).
  Widget _pip(int s) {
    Widget d(double k) => Transform.rotate(angle: math.pi / 4, child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: s == 0 ? K.rose : s == 1 ? K.rose3 : null,
            gradient: s == 2
                ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [K.gold1, K.gold2, K.gold3], stops: [0, .5, 1])
                : s == 3 ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [K.goldEdge, K.lac1]) : null,
            border: Border.all(color: K.rose, width: 1.5),
            boxShadow: s == 3 ? [BoxShadow(color: Color.fromRGBO(255, 106, 68, .95 * k), blurRadius: 10)] : null,
          ),
          foregroundDecoration: BoxDecoration(border: Border.all(
              color: s == 0 ? K.roseRim : s == 1 ? K.rose1 : K.gold1, width: 1)),
        ));
    return s == 3 ? Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 1.6), child: d(1))) : d(0);
  }

  void _strikeOnce(L10n t, Item it, EnhanceQuote q, bool short) {
    if (q.blocked != null) return lifeToast(g, q.blocked!);
    if (short) return lifeToast(g, t.lfStrikeShort);
    String r = '';
    g.act((sm) => r = sm.forgeEnhance(it.uid));
    switch (r) {
      case 'success':
        lifeToast(g, t.lfStrikeOk('${g.sim.displayName(it)} +${it.enh}'), sfx: 'ui_confirm');
      case 'fail':
        lifeToast(g, t.lfStrikeFail('${it.enh}'), sfx: 'ui_error');
    }
  }

  void _toCap(L10n t, Item it, int cap) {
    final q = sim.enhanceQuote(it.uid);
    if (q.blocked != null) return lifeToast(g, q.blocked!);
    var n = 0;
    g.act((sm) => n = sm.forgeEnhanceTo(it.uid, cap));
    lifeToast(g, n == 0 ? t.lfStrikeShort : t.lfStrikesMade('$n', '${it.enh}'), sfx: n == 0 ? 'ui_error' : 'ui_confirm');
  }

  /// Transfer: the same-slot pieces in the Bag below this level, with their cost.
  List<Widget> _transferSheet(L10n t, GearVm vm, Item it) {
    final cands = [for (final b in g.state.bag) if (b.isGear && b.def.kind == it.def.kind && b.uid != it.uid && b.enh < it.enh) b]
      ..sort((a, b) => b.def.tier.compareTo(a.def.tier));
    return [
      Positioned.fill(child: GestureDetector(onTap: () => KitSound.tap(() => setState(() => _transfer = false), 'ui_close'),
          child: const Bleed(child: ColoredBox(color: Color(0x99100608))))), // the whole phone (kit/bleed.dart)
      Positioned(left: 14, right: 14, top: 470, child: KitWindow(padding: const EdgeInsets.all(4), child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Seal('传承', size: 30, fontSize: 10.5),
          const SizedBox(width: 8),
          St(t.lfTransferTitle, size: 15),
        ]),
        const SizedBox(height: 6),
        Text(t.lfTransferBody('${it.enh}', '${(enhanceTransferShare * 100).round()}'), style: nunito(11, color: K.muted, height: 1.25)),
        const SizedBox(height: 8),
        if (cands.isEmpty)
          Text(t.lfTransferNone(vm.slotName(it.def.kind)), style: nunito(11.5, color: K.hp1))
        else
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final c in cands.take(10))
              Pressable(
                sink: 0,
                semantics: t.lfTransferTo(vm.name(c), fmtInt(sim.transferCost(it.uid, c.uid))),
                onTap: () {
                  var ok = false;
                  g.act((sm) => ok = sm.transferEnhance(it.uid, c.uid));
                  lifeToast(g, ok ? t.lfTransferDone(vm.name(c), '${c.enh}') : t.lfStrikeShort, sfx: ok ? 'ui_confirm' : 'ui_error');
                  if (ok) setState(() => _transfer = false);
                },
                child: Column(children: [
                  GearSlot(size: 44, rarity: GearVm.slotRarity(c.rarity), icon: c.def.icon, chip: '+${c.enh}', chipFont: 9.5),
                  const SizedBox(height: 4),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    KitImage(Art.ui('hub/cur_stone'), width: 12, height: 12),
                    const SizedBox(width: 2),
                    St.thin(fmtNum(sim.transferCost(it.uid, c.uid)), size: 10, color: K.goldEdge),
                  ]),
                ]),
              ),
          ]),
      ]))),
    ];
  }
}
