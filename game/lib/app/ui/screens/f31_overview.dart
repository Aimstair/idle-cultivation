// F31 Character overview: a 1:1 port of design/screens/F31_Overview.dc.html (390 x 844). Hero card
// (portrait with the realm seal, name plate, realm and body lines with their hanzi), Combat Power,
// the Title row, the Stats window (HP and Qi current / max, ATK, DEF, SPD, Crit, Dodge, Crit Dmg,
// element and what it beats) and the Multipliers window (Qi rate, Tempering, Damage, Spirit Stones,
// Life skills, each with its sources), and the injury line.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../modals/f32_item_compare.dart';
import '../vm/gear_vm.dart';
import '../vm/play_vm.dart';
import 'character_common.dart';
import 'cosm_common.dart' show frameFilter;
import '../modals/titles_sheet.dart';

class F31Overview extends StatelessWidget {
  final GameController g;
  const F31Overview(this.g, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return CharacterPage(g: g, tab: CharTab.overview, title: t.chCharacterTitle, seal: '修士', dim: .66, body: (c, vm) => _body(c, vm, t));
  }

  /// The worn portrait frame + name plate cosmetic's tint (cosm_common.dart frameFilter).
  Widget _framed(Widget art) {
    final f = frameFilter(g.sim.wornFrame);
    return f == null ? art : ColorFiltered(colorFilter: f, child: art);
  }

  List<Widget> _body(BuildContext context, GearVm vm, L10n t) {
    final sim = g.sim, s = g.state;
    final pv = PlayVm(g, t);
    final body = sim.bodyUnlocked ? pv.stage(s.bodyStage) : pv.stage(-1);
    return [
      // portrait with the realm seal (4 px in from the board, the seal 4 px further: rounded phone corners)
      Positioned(left: 12, top: 70, width: 76, height: 76, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 9, top: 10, width: 58, height: 56, child: ClipRect(child: DecoratedBox(
          decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.4), radius: .9, colors: [Color(0xFF4E6AC0), Color(0xFF1A2450)])),
          child: Stack(clipBehavior: Clip.hardEdge, children: [
            Positioned(left: -46, top: -14, width: 150, height: 225, child: KitImage(pv.portrait, width: 150, height: 225)),
          ]),
        ))),
        // the worn portrait frame + name plate cosmetic (F35) tints the frame and the plate
        Positioned.fill(child: _framed(KitImage(Art.ui('hub/frame_portrait')))),
        Positioned(left: 2, top: 51, child: MiniSeal(realms[s.realm].hanzi)),
      ])),
      // name plate
      Positioned(left: 92, top: 70, width: 128, height: 32, child: Stack(children: [
        Positioned.fill(child: _framed(KitImage(Art.ui('hub/plate_name')))),
        // a long name shrinks inside the plate (10 px in from each rolled end)
        Positioned(left: 10, top: 0, bottom: 0, width: 108, child: FitRow(children: [
          if (pv.nameHanzi.isNotEmpty) ...[
            Text(pv.nameHanzi, style: brush(16, color: K.goldEdge).copyWith(shadows: const [Shadow(offset: Offset(0, 2), color: K.rose)])),
            const SizedBox(width: 6),
          ],
          St(pv.name, size: 11, color: K.tan),
        ])),
      ])),
      // realm and body: a long (translated) realm shrinks short of the power panel (x 240)
      Positioned(left: 96, top: 104, width: 138, child: FitRow(children: [
        St(pv.realm, size: 13, color: K.goldEdge),
        const SizedBox(width: 6),
        Text(realms[s.realm].hanzi, style: brush(14, color: K.goldEdge).copyWith(shadows: KOutline.drop15)),
      ])),
      Positioned(left: 96, top: 123, width: 138, child: FitRow(children: [
        St(pv.bodyTitle, size: 13, color: K.vioText),
        const SizedBox(width: 6),
        Text(body.hanzi, style: brush(14, color: K.vioText).copyWith(shadows: KOutline.drop15)),
      ])),
      // combat power
      Positioned(right: 10, top: 74, width: 140, height: 66, child: Semantics(label: t.chPowerLabel(vm.power), child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose]),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: K.rose, width: 2.5),
          boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 3))],
        ),
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(9.5), border: Border.all(color: const Color(0xFFD6A443), width: 2)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            lblSt(t.chCombatPower, size: 9.5),
            const SizedBox(height: 2),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              KitImage(Art.ui('kit/rarity/stat_atk'), width: 22, height: 22),
              const SizedBox(width: 5),
              St(vm.power, size: 22, color: K.goldEdge),
            ]),
          ]),
        ),
      ))),
      // title row (charGap under the realm seal on the portrait, which ends at y 150)
      Positioned(left: 10, right: 10, top: 158, height: 44, child: Pressable(
        sink: 0,
        semantics: t.chTitleRowLabel(vm.fx?.title ?? sim.equippedTitleLabel ?? t.chNoTitle),
        onTap: () => showTitles(context, g), // the title picker (modals/titles_sheet.dart; titles: sim/honours.dart)
        child: FrameBox(Frame.field, padding: const EdgeInsets.symmetric(horizontal: 4), child: Row(children: [
          const PaperSeal('称号', size: 24),
          const SizedBox(width: 8),
          Text(t.chTitleCaps.toUpperCase(), style: lbl(color: K.ink2, size: 9.5)),
          const SizedBox(width: 8),
          Expanded(child: Text(vm.fx?.title ?? sim.equippedTitleLabel ?? t.chNoTitle, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: baloo(14, color: K.ink))),
          if ((vm.fx?.titleBonus ?? sim.equippedTitle?.bonus ?? '').isNotEmpty)
            Text(vm.fx?.titleBonus ?? sim.equippedTitle!.bonus, style: baloo(11, color: K.jade3)),
          const SizedBox(width: 8),
          const Glyph(Glyphs.chevronDown, size: 14, color: K.ink2),
        ])),
      )),
      // stats: the content sits charPad under the banner and charPad above the rim (titledWindow); the
      // window is as tall as its rows (_statsH).
      Positioned(left: 10, right: 10, top: _statsTop, height: _statsWinH, child: titledWindow(t.chStatsTitle, 150, _stats(context, vm, t))),
      // multipliers: a save with more sources than the window holds scrolls inside it instead of running off its frame
      Positioned(left: 10, right: 10, top: _multTop, bottom: 844 - charFramedBottom, child: titledWindow(t.chMultipliersTitle, 170,
          _mults(vm, t), scroll: true)),
    ];
  }

  // the title row's field ends at 202 (its art fills the box)
  static const _statsTop = 202 + charGap - charFrameTop;
  // pools 20 + 4 + 20, the six stats 3 x 20, the element row 27, with 6 between the blocks
  static const _statsH = 20 + 4 + 20 + 6 + 60 + 6 + 27.0;
  static const _statsWinH = charWinBanner + charPad + _statsH + charPad + charWinRim;
  static const _multTop = _statsTop + _statsWinH + charBoxGap;

  Widget _stats(BuildContext context, GearVm vm, L10n t) {
    final sim = g.sim, s = g.state;
    final hpMax = sim.hpMaxEff;
    final kw = labelColumnWidth(context, [t.chStatHp, t.chStatQi], min: 26);
    Widget pool(String icon, String label, double cur, double max, BarTone tone, Color c) => SizedBox(height: 20, child: Row(children: [
          KitImage(Art.ui('kit/rarity/$icon'), width: 20, height: 20),
          const SizedBox(width: 6),
          SizedBox(width: kw, child: St.thin(label, size: 11)),
          const SizedBox(width: 6),
          Expanded(child: KitBar(max <= 0 ? 0 : cur / max, tone: tone, height: 13)),
          const SizedBox(width: 6),
          SizedBox(width: 112, child: Align(alignment: Alignment.centerRight, child: FittedBox(fit: BoxFit.scaleDown, child: Text.rich(TextSpan(children: [
            TextSpan(text: fmtCount(cur), style: TextStyle(color: c)),
            TextSpan(text: ' / ${fmtCount(max)}'),
          ]), maxLines: 1, style: baloo(12).copyWith(shadows: KOutline.thin))))),
        ]));
    Widget srow(String icon, String k, String v, {Color color = K.cream}) => SizedBox(height: 20, child: Row(children: [
          KitImage(Art.ui('kit/rarity/$icon'), width: 20, height: 20),
          const SizedBox(width: 6),
          Expanded(child: Text(k, maxLines: 1, style: nunito(11.5, color: K.muted, weight: FontWeight.w800, height: 1))),
          St.thin(v, size: 13.5, color: color),
        ]));
    final e = sim.methodElement;
    final beats = elemBeats[e];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      pool('stat_hp', t.chStatHp, s.hp, hpMax, BarTone.hp, K.hp1),
      const SizedBox(height: 4),
      pool('stat_qi', t.chStatQi, s.qi, s.qiMax, BarTone.qi, K.qiText),
      const SizedBox(height: 6),
      Row(children: [
        Expanded(child: Column(children: [
          srow('stat_atk', t.chStatAtk, fmtNum(sim.atk)),
          srow('stat_spd', t.chStatSpd, fmtInt(sim.spd)),
          srow('stat_dodge', t.chStatDodge, fmtPct(sim.dodge, fixed: true)),
        ])),
        const SizedBox(width: 14),
        Expanded(child: Column(children: [
          srow('stat_def', t.chStatDef, fmtNum(sim.def)),
          srow('stat_crit', t.chStatCrit, fmtPct(sim.crit, fixed: true), color: K.goldEdge),
          srow('stat_critdmg', t.chStatCritDmg, '+${fmtPct(sim.critDmg)}', color: K.goldEdge),
        ])),
      ]),
      const SizedBox(height: 6),
      Container(
        height: 27,
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0x4DE8B657)))),
        child: Row(children: [
          if (e != Elem.none) KitImage(Art.ui('kit/rarity/el_${e.name}'), width: 20, height: 20),
          if (e != Elem.none) const SizedBox(width: 6),
          Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text.rich(TextSpan(children: [
            TextSpan(text: '${t.chElementWord} '),
            TextSpan(text: elemNames[e], style: baloo(11.5, color: K.white).copyWith(shadows: KOutline.thin)),
            TextSpan(text: ' · ${sim.methodDef.name}'),
          ]), maxLines: 1, style: nunito(10.5, color: K.muted, height: 1.2)))),
          if (beats != null) ...[const SizedBox(width: 6), Tag.jade(t.chBeatsElement(elemNames[beats]!))],
        ]),
      ),
    ]);
  }

  Widget _mults(GearVm vm, L10n t) {
    final rows = vm.multipliers;
    final inj = g.state.injuries.length;
    Tag chip(SourceChip c) => switch (c.tone) {
          ChipTone.jade => Tag.jade(c.text, height: 17, padding: const EdgeInsets.symmetric(horizontal: 6)),
          ChipTone.red => Tag.red(c.text, height: 17, padding: const EdgeInsets.symmetric(horizontal: 6)),
          ChipTone.violet => Tag.violet(c.text, height: 17, padding: const EdgeInsets.symmetric(horizontal: 6)),
          ChipTone.gold => Tag.gold(c.text, height: 17, padding: const EdgeInsets.symmetric(horizontal: 6)),
          ChipTone.plain => Tag(text: c.text, height: 17, padding: const EdgeInsets.symmetric(horizontal: 6)),
        };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < rows.length; i++)
        Container(
          // 5 above and below each rule; the first row starts at the window's padding
          padding: EdgeInsets.only(top: i == 0 ? 0 : 5, bottom: 5),
          decoration: i == rows.length - 1 ? null : rowRule,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              KitImage(Art.ui(rows[i].icon), width: 22, height: 22),
              const SizedBox(width: 7),
              Expanded(child: St.thin(rows[i].label, size: 13)),
              St(rows[i].total, size: 17, color: rows[i].color),
            ]),
            const SizedBox(height: charLabelGap),
            Padding(padding: const EdgeInsets.only(left: 29), child: Wrap(spacing: 4, runSpacing: 4, children: [
              for (final c in rows[i].sources) chip(c),
            ])),
          ]),
        ),
      const SizedBox(height: 5),
      Row(children: [
        KitImage(Art.ui(inj == 0 ? 'kit/status/st_regen' : 'kit/status/st_injury'), width: 16, height: 16),
        const SizedBox(width: 6),
        Expanded(child: bodyText(inj == 0 ? t.chNoInjuries : t.chInjuriesLine('$inj'), color: inj == 0 ? K.jadeBar1 : K.hp1)),
      ]),
    ]);
  }
}
