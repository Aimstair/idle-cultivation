// F46 Forge · Reforge: a 1:1 port of design/screens/F46_ForgeReforge.dc.html (in the Forge shell of
// f43_forge.dart). The piece on the anvil with a Dao Pattern Stone circling it; "+HP 5.2% → 4 – 7%"
// over the anvil; the Reroll value / Reroll type switch and the rules behind an info button; the
// selected piece with its affixes (pick one: value and range), the cost (Dao Pattern Stone, Spirit
// Stones) and the Forging XP; the equipped strip with the sealed Reforge II chip; the last rolls and
// the rule; History · Reforge · Lock (sealed until Reforge II).

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart';
import '../vm/life_fixture.dart';
import 'f43_forge.dart';
import 'life_common.dart';
import 'play_common.dart';

class F46ForgeReforge extends StatefulWidget {
  final GameController g;
  final ValueChanged<int> onTab;
  const F46ForgeReforge(this.g, {super.key, required this.onTab});
  @override
  State<F46ForgeReforge> createState() => _F46ForgeReforgeState();
}

class _F46ForgeReforgeState extends State<F46ForgeReforge> {
  int? _uid;
  String? _key;
  int _mode = 0; // 0 value, 1 type
  GameController get g => widget.g;
  Sim get sim => g.sim;
  /// Reforge II (affix locks) is not built yet (unlocks.dart `reforge_2`, not shipped).
  bool get _lockSoon => !unlockById('reforge_2').shipped;

  List<String> _keys(Item it) => it.def.isAccessory ? it.stats.keys.toList() : it.affixes.keys.toList();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final vm = GearVm(g, t);
          final gear = equippedGear(sim);
          final fx = LifeFixture.of(g);
          Item? it = _uid == null ? null : sim.itemByUid(_uid!);
          it ??= fx?.reforgeKind == null ? null : sim.equippedItem(fx!.reforgeKind!);
          it ??= gear.where((x) => _keys(x).isNotEmpty).firstOrNull ?? gear.firstOrNull;
          final keys = it == null ? const <String>[] : _keys(it);
          final key = keys.contains(_key) ? _key! : keys.firstOrNull;
          return ForgeShell(
            g: g,
            tab: 2,
            onTab: widget.onTab,
            xpLine: t.lfXpAStrike(fmtNum(forgeXpEnhance)),
            onAnvil: [
              if (it != null) ...[
                Positioned(left: 135, top: 48, child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 14), child: SizedBox(
                    width: 120, height: 120, child: Stack(clipBehavior: Clip.none, children: [
                  const Positioned.fill(child: DashedCircle(size: 120, width: 2, color: Color(0xBFFFE7A0))),
                  Positioned(left: 46, top: -14, child: glowImage(Art.ui('items/materials/dao_pattern_stone'), const Rect.fromLTWH(0, 0, 28, 28),
                      const Color(0xF2DCD6F5), 6)),
                ]))))),
                anvilPiece(it.def.icon, glow: const Color(0xD9C8FFE6)),
              ],
            ],
            body: it == null
                ? [Positioned(left: 30, right: 30, top: 400, child: Text(t.lfNothingEquipped, textAlign: TextAlign.center, style: nunito(13, color: K.cream)))]
                : _body(t, vm, it, gear, keys, key),
          );
        },
      );

  /// "5.2%" / "×1.29": the value without the sign of a percentage.
  String _val(String key, double v) => fmtStat(key, v).replaceFirst(RegExp(r'^\+'), '');

  /// "4 – 7%" for percentages, "×1.10 – ×1.25" for multipliers, "+4 – +7" for flat stats.
  String _range(String key, List<double> r) {
    if (isMultStat(key) || isFlatStat(key)) return '${fmtStat(key, r[0])} – ${fmtStat(key, r[1])}';
    String p(double v) {
      final x = v * 100;
      return (x - x.roundToDouble()).abs() < .05 ? x.round().toString() : x.toStringAsFixed(1);
    }

    return '${p(r[0])} – ${p(r[1])}%';
  }

  /// "+HP" from "+HP %" (the anvil headline writes the value after it).
  String _short(GearVm vm, Item it, String key) => vm.statName(it, key).replaceFirst(RegExp(r'\s*%$'), '');

  List<Widget> _body(L10n t, GearVm vm, Item it, List<Item> gear, List<String> keys, String? key) {
    final q = key == null ? null : sim.reforgeQuote(it.uid, key);
    final log = g.state.reforgeLog[it.uid] ?? const <double>[];
    final daoHave = sim.count('dao_pattern_stone');
    final blocked = q == null ? t.lfNoAffixes : q.blocked;
    return [
      if (q != null)
        Positioned(left: 0, right: 0, top: 138, child: Semantics(
          label: t.lfRerollHeadLabel(vm.statName(it, key!), _val(key, q.value), _range(key, q.range)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            St('${_short(vm, it, key)} ${_val(key, q.value)}', size: 26, color: K.goldEdge),
            const SizedBox(width: 10),
            const ArrowGlyph(),
            const SizedBox(width: 10),
            St(_mode == 1 ? t.lfNewAffix : _range(key, q.range), size: 30, color: K.jadeBar1),
          ]),
        )),
      Positioned(left: 0, right: 0, top: 328, child: Center(child: SegSwitch(
        labels: [t.lfRerollValue, t.lfRerollType],
        selected: _mode,
        onSelect: (i) {
          g.audio.sfx('ui_tap');
          setState(() => _mode = i);
        },
      ))),
      Positioned(right: 10, top: 328, child: infoButton(g, t.lfReforgeInfo, t.lfReforgeInfoLabel)),
      // the selected piece
      Positioned(left: 10, right: 10, top: 378, height: 180, child: Semantics(
        label: t.lfReforgeCardLabel('${vm.name(it)} +${it.enh}', '${keys.length}'),
        child: KitCard(selected: true, padding: const EdgeInsets.symmetric(horizontal: 2), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Row(children: [
            GearSlot(size: 48, rarity: GearVm.slotRarity(it.rarity), icon: it.def.icon, chip: '+${it.enh}'),
            const SizedBox(width: 9),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              St(vm.name(it), size: 16),
              const SizedBox(height: 5),
              Row(children: [
                mini(t.lfRarityTier(vm.rarityName(it.rarity), '${it.def.tier}'), kind: MiniKind.jade),
                const SizedBox(width: 5),
                mini(it.def.isAccessory ? t.lfStatsN('${keys.length}') : t.lfEnhAffixes('${it.enh}', '${keys.length}'), kind: MiniKind.gold),
              ]),
            ])),
          ]),
          const SizedBox(height: 7),
          SizedBox(height: 66, child: SingleChildScrollView(child: Column(children: [
            for (final (i, k) in keys.indexed) ...[if (i > 0) const SizedBox(height: 6), _affixRow(t, vm, it, k, k == key)],
          ]))),
          const SizedBox(height: 7),
          Row(children: [
            pill([
              KitImage(Art.ui('items/materials/dao_pattern_stone'), width: 20, height: 20),
              pillText('$reforgeDao', color: daoHave >= reforgeDao ? K.goldEdge : K.hp1),
              Text('/ $daoHave', style: nunito(10, color: K.dim, height: 1)),
            ], height: 26, padding: const EdgeInsets.fromLTRB(6, 0, 8, 0)),
            const SizedBox(width: 6),
            pill([KitImage(Art.ui('hub/cur_stone'), width: 20, height: 20), pillText(fmtInt(q?.stones ?? 0), color: K.goldEdge)], height: 26),
            const Spacer(),
            mini(t.lfXpPlus(fmtNum(q?.xp ?? 0)), kind: MiniKind.gold),
          ]),
        ])),
      )),
      ...equippedStrip(t, t.lfEquippedReforge, gear, it.uid, (p) {
        g.audio.sfx('ui_tap');
        setState(() {
          _uid = p.uid;
          _key = null;
        });
      }, top: 564, corner: Positioned(right: 18, top: 567, child: mini(t.lfReforge2At(realmAbbr(7)), height: 17, color: K.tanDim2, gap: 4,
          icon: KitImage(Art.ui('kit/map/lock_badge'), width: 13, height: 13)))),
      Positioned(left: 10, right: 10, top: 636, child: NoteBand(
        width: 370,
        height: 60,
        label: t.lfLastRolls,
        row: [
          if (log.isEmpty) mini(t.lfNoRolls, color: K.dim),
          for (final (i, v) in log.indexed)
            i == log.length - 1 && key != null
                ? mini(t.lfRollNow(_val(key, v)), kind: MiniKind.jade)
                : mini(key == null ? '$v' : _val(key, v)),
        ],
        text: t.lfReforgeRule,
      )),
      Positioned(left: 62, top: 734, child: ActButton(
        label: t.lfHistory,
        semantics: t.lfHistoryLabel,
        onTap: () => lifeToast(g, log.isEmpty || key == null ? t.lfNoRolls : t.lfHistoryToast([for (final v in log) _val(key, v)].join(' · ')), sfx: 'ui_tap'),
        child: Glyph(CraftGlyphs.history, size: 24),
      )),
      Positioned(left: 147, top: 708, child: ActButton(
        tone: blocked == null ? ActTone.gold : ActTone.off,
        ready: blocked == null,
        label: t.lfReforge,
        labelSize: 16,
        semantics: key == null ? t.lfReforge : t.lfReforgeLabel(vm.statName(it, key), '$reforgeDao', fmtInt(q?.stones ?? 0)),
        onTap: () => _reforge(t, vm, it, key, blocked),
        child: ShapeArt(_reforgeGlyph, viewBox: const Size(64, 64), width: 56, height: 56),
      )),
      Positioned(left: 276, top: 734, child: ActButton(
        label: t.lfLock,
        labelColor: K.tanDim2,
        dim: true,
        // affix locks are Reforge II (00-Registry: VB 1), not in this build: say so rather than "opens at VB 1"
        semantics: _lockSoon ? t.chComingLater(t.lfLock) : t.lfLockLabel(realmAbbr(unlockById('reforge_2').realm)),
        onTap: () => lifeToast(g, _lockSoon ? t.comingSoonBody : t.lfLockToast(realmAbbr(unlockById('reforge_2').realm))),
        child: Glyph(CraftGlyphs.lock, size: 22, color: K.white),
      )),
    ];
  }

  /// "+HP %" for a percentage affix (the board's row label), the stat name otherwise.
  String _label(GearVm vm, Item it, String k) {
    final n = vm.statName(it, k);
    return !it.def.isAccessory && !isMultStat(k) && !isFlatStat(k) && !n.endsWith('%') ? '$n %' : n;
  }

  Widget _affixRow(L10n t, GearVm vm, Item it, String k, bool sel) {
    final q = sim.reforgeQuote(it.uid, k);
    return Pressable(
      sink: 0,
      semantics: t.lfAffixLabel(vm.statName(it, k), _val(k, q.value), _range(k, q.range)),
      onTap: () {
        g.audio.sfx('ui_tap');
        setState(() => _key = k);
      },
      child: Container(
        height: 30,
        padding: const EdgeInsets.fromLTRB(6, 0, 8, 0),
        decoration: BoxDecoration(
          color: sel ? const Color(0x8C0E3A2C) : const Color(0x991A0804),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: sel ? K.jade2 : K.roseRim, width: 1.5),
          boxShadow: sel ? const [BoxShadow(color: Color(0x8C3FC79A), blurRadius: 10)] : null,
        ),
        child: Row(children: [
          Container(
            width: 16,
            height: 16,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: sel ? null : K.rose3,
              gradient: sel ? const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [K.jade1, K.jade2, K.jade3], stops: [0, .55, 1]) : null,
              border: Border.all(color: sel ? K.jade1 : K.goldRim, width: 2),
            ),
            child: sel ? const Glyph(CraftGlyphs.tick, size: 11, color: Color(0xFF0E3A2C)) : null,
          ),
          const SizedBox(width: 8),
          KitImage(GearVm.statIcon(k), width: 22, height: 22),
          const SizedBox(width: 8),
          Expanded(child: St.thin(_label(vm, it, k), size: 12.5)),
          const SizedBox(width: 8),
          St(_val(k, q.value), size: 15, color: sel ? K.goldEdge : K.muted),
          const SizedBox(width: 8),
          mini(_range(k, q.range), kind: sel ? MiniKind.jade : MiniKind.plain, height: 17, padding: const EdgeInsets.fromLTRB(6, 0, 6, 0)),
        ]),
      ),
    );
  }

  void _reforge(L10n t, GearVm vm, Item it, String? key, String? blocked) {
    if (key == null) return lifeToast(g, t.lfNoAffixes);
    if (blocked != null) return lifeToast(g, blocked);
    String? nk;
    g.act((sm) => nk = sm.reforge(it.uid, key, type: _mode == 1));
    if (nk == null) return lifeToast(g, t.lfStrikeShort);
    final v = (it.def.isAccessory ? it.stats[nk] : it.affixes[nk]) ?? 0;
    setState(() => _key = nk);
    lifeToast(g, t.lfReforged(vm.statName(it, nk!), _val(nk!, v)), sfx: 'ui_confirm');
  }
}

final _reforgeGlyph = <Shape>[
  const Shape('M32 10a22 22 0 1 1-15.6 6.4', stroke: K.rose, width: 9, round: true),
  const Shape('M32 10a22 22 0 1 1-15.6 6.4', stroke: K.gold1, width: 5, round: true),
  const Shape('M10 8v10h10', stroke: K.rose, width: 9, round: true),
  const Shape('M10 8v10h10', stroke: K.gold1, width: 5, round: true),
  const Shape('M32 24l2.5 5 5.5 2.5-5.5 2.5-2.5 5-2.5-5-5.5-2.5 5.5-2.5z', fill: K.white, stroke: K.rose, width: 2),
];
