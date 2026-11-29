// F38 Pet detail: a port of design/screens/F38_PetDetail.dc.html (390 x 844). The pet on its spring
// stone; the left column (element, rarity, Bond 2 / 5 with pips and "+20% passive"); the evolution
// line (Stage 1 → 2 → 3 medallions); the stage / line / source chips; the Active · Passive · Rest
// switch; the level card (XP bar, XP to the next level, stage cap); the abilities card (assist and
// passive); the Feed card (food grid with owned counts and XP, quantity); the Evolve card
// (requirements and their sources); Evolve · the big round Feed · Max.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart';
import 'character_common.dart';
import 'life_common.dart';
import 'pets_common.dart';
import 'play_common.dart';

/// The bowl of the Feed actions (F38 inline SVG, 24- and 32-unit boxes).
const _bowlFill = GlyphDef(fills: ['M4 12h16a8 8 0 0 1-16 0z']);
const _bowlLine = GlyphDef(strokes: ['M4 12h16a8 8 0 0 1-16 0z', 'M3 12h18'], width: 1.6);
const _bowlSteam = GlyphDef(strokes: ['M9 9c0-2 1.5-2 1.5-4M13 9c0-2 1.5-2 1.5-4'], width: 1.6);
const _bigBowlFill = GlyphDef(fills: ['M5 16h22a11 11 0 0 1-22 0z']);
const _bigBowlLine = GlyphDef(strokes: ['M5 16h22a11 11 0 0 1-22 0z', 'M4 16h24'], width: 2.4);
const _bigSteam = GlyphDef(strokes: ['M12 12c0-3 2-3 2-6M18 12c0-3 2-3 2-6'], width: 2.4);
const _bigRim = GlyphDef(strokes: ['M9 22h14'], width: 2.4);

Widget _bowl(double size) => SizedBox(width: size, height: size, child: Stack(children: [
      Glyph(_bowlFill, size: size, color: K.goldRim),
      Glyph(_bowlLine, size: size, color: K.rose),
      Glyph(_bowlSteam, size: size, color: K.cream),
    ]));

class F38PetDetail extends StatefulWidget {
  final GameController g;
  final String id;
  const F38PetDetail(this.g, {super.key, required this.id});
  @override
  State<F38PetDetail> createState() => _F38State();
}

class _F38State extends State<F38PetDetail> {
  GameController get g => widget.g;
  Sim get sim => g.sim;
  String? _food;
  int _qty = 1;

  /// The three food tiles: the best pet food owned, the highest Beast Core owned, the best pet pill owned.
  List<String> _foods() {
    String best(List<String> ids) => ids.lastWhere((id) => sim.count(id) > 0, orElse: () => ids.first);
    return [
      best([for (final f in petFoods) if (f.tier > 0) f.id]),
      best([for (var t = 1; t <= 9; t++) 'beast_core_t$t'].where((id) => items.containsKey(id)).toList()),
      best([for (final f in petFoods) if (f.tier == 0) f.id]),
    ];
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final p = sim.ownedPet(widget.id);
          final d = petDef(widget.id);
          if (p == null || d == null) {
            return Stack(children: [
              ...lifeBackdrop(petsBg, dim: const Color(0x8016121A)),
              Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => leaveScreen(context, g), semantics: t.ptBackToPets)),
              Center(child: Text(t.ptNotOwned, style: nunito(13, color: K.muted))),
            ]);
          }
          final foods = _foods();
          final food = foods.contains(_food) ? _food! : foods.firstWhere((f) => sim.count(f) > 0, orElse: () => foods.first);
          final qty = math.max(1, math.min(_qty, math.max(1, sim.count(food))));
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            ...lifeBackdrop(petsBg, dim: const Color(0x8016121A)),
            Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => leaveScreen(context, g), semantics: t.ptBackToPets)),
            Positioned(left: 60, top: 11, child: Seal(d.hanzi.isNotEmpty && p.stage == 1 ? d.hanzi : '灵兽', size: 44, fontSize: 17)),
            Positioned(left: 112, top: 22, right: 96, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: St(d.name(p.stage), size: 21))),
            Positioned(right: 14, top: 14, child: pill([KitImage(Art.ui('items/materials/beast_core'), width: 20, height: 20),
              pillText(fmtInt(sim.count(foods[1]).toDouble()), color: K.goldEdge)], height: 22)),
            Positioned(right: 14, top: 40, child: pill([_bowl(18), pillText(fmtInt(sim.count(food).toDouble()), color: K.goldEdge)], height: 22)),
            // the pet on its spring stone
            // (18 px higher than the board: the cards below get room for charPad inside and charGap between)
            ...springStone(aura: const Offset(60, 52), auraSize: 270, halo: const Offset(98, 88), haloSize: 194, halo2: const Offset(116, 106),
                halo2Size: 158, stone: const Offset(45, 230), stoneW: 300,
                motes: const [Mote.jade(110, 244, 0), Mote.jade(200, 250, 1.2), Mote(160, 238, 2.4), Mote.jade(250, 244, 3.4), Mote(130, 252, 4)]),
            Positioned(left: 112, top: 90, child: bobbingPet(petArt(d), 166, 170, semantics: d.name(p.stage))),
            Positioned(left: 150, top: 240, child: stonePulse(90, 28)),
            Positioned(left: 12, top: 76, width: 64, child: _leftColumn(t, d, p)),
            // the evolution line
            Positioned(right: 16, top: 68, child: St.thin(t.ptLine.toUpperCase(), size: 9.5, color: K.muted, spacing: 1)),
            // 60 tall: a 40 px medallion and room for a two-line stage name ("Lunar Jade Rabbit"), 4 px apart; the
            // column ends charGap over the chips row
            for (var st = 1; st <= 3; st++) Positioned(right: 14, top: 84 + 64.0 * (st - 1), width: 66, height: 60, child: _stage(t, d, p, st)), // board right 10
            Positioned(left: 0, right: 0, top: 280, child: FitRow(alignment: Alignment.center, children: [
              mini(t.ptStageOf('${p.stage}'), kind: MiniKind.gold),
              const SizedBox(width: 4),
              mini(t.ptLineOf(d.name(1))),
              const SizedBox(width: 4),
              mini(t.ptFrom('${d.tier}', _sourceText(t, d))),
            ])),
            Positioned(left: 0, right: 0, top: 304, child: Center(child: _roleSwitch(t, p))),
            // the cards, charGap apart on screen
            Positioned(left: 10, right: 10, top: _levelTop, height: _levelH, child: _levelCard(t, p)),
            Positioned(left: 10, right: 10, top: _abilTop, height: _abilH, child: _abilities(t, d, p)),
            Positioned(left: 10, right: 10, top: _feedTop, height: _feedH, child: _feedCard(t, d, p, foods, food, qty)),
            Positioned(left: 10, right: 10, top: _evoTop, height: _evoH, child: _evolveCard(t, d, p)),
            ..._actions(t, d, p, food, qty),
            toastLane(g, top: 120),
          ]));
        },
      );

  // under the role switch (y 304, 31 tall); the last card ends charGap over the Feed button's ring (y 726)
  static const _levelTop = 304 + 31 + charGap - charFrameTop, _levelH = 58.0, _abilH = 88.0, _feedH = 118.0, _evoH = 106.0;
  static const _abilTop = _levelTop + _levelH + charBoxGap;
  static const _feedTop = _abilTop + _abilH + charBoxGap;
  static const _evoTop = _feedTop + _feedH + charBoxGap;

  String _sourceText(L10n t, PetDef d) => switch (d.source) {
        'capture' => t.ptSrcCapture(d.boss ?? ''),
        'd6' => t.ptSrcD6,
        _ => t.ptSrcEgg,
      };

  Widget _leftColumn(L10n t, PetDef d, PetState p) => Column(children: [
        KitImage(Art.ui('kit/rarity/el_${d.element.name}'), width: 40, height: 40, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
        const SizedBox(height: 6),
        St.thin(elemNames[d.element]!, size: 10.5, color: K.tileCultivateChip),
        const SizedBox(height: 6),
        rarityMini(d.rarity),
        const SizedBox(height: 6),
        mini(t.ptBondOf('${p.bond}', '$petBondMax'), kind: MiniKind.violet),
        const SizedBox(height: 6),
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < petBondMax; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Container(width: 9, height: 9, decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: i < p.bond ? null : K.rose3,
              gradient: i < p.bond ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.vio1, K.vio2]) : null,
              border: Border.all(color: i < p.bond ? K.rose : K.roseRim, width: 1),
            )),
          ],
        ]),
        const SizedBox(height: 6),
        Text(t.ptBondPassive('${(p.bond * petBondPassive * 100).round()}'), textAlign: TextAlign.center, style: nunito(8.5, color: K.dim, height: 1.1)),
      ]);

  Widget _stage(L10n t, PetDef d, PetState p, int st) {
    final cur = st == p.stage, done = st < p.stage, lock = st > p.stage;
    return Semantics(
      label: t.ptStageLabel('$st', d.name(st), cur ? t.ptCurrent : done ? t.ptDone : t.ptLocked),
      child: Column(children: [
        Stack(clipBehavior: Clip.none, children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(center: const Alignment(-.24, -.44), radius: .95, stops: const [0, .6, 1],
                  colors: lock ? const [Color(0xFF5A4A40), Color(0xFF2A1A12), Color(0xFF120804)] : const [Color(0xFF3A5A80), Color(0xFF16233E), Color(0xFF0A1020)]),
              border: Border.all(color: K.rose, width: 2.5),
              boxShadow: [const BoxShadow(color: K.shadow, offset: Offset(0, 3)), if (cur) const BoxShadow(color: Color(0xF23FC79A), blurRadius: 14)],
            ),
            foregroundDecoration: BoxDecoration(shape: BoxShape.circle,
                border: Border.all(color: cur ? K.gold1 : const Color(0xCCFFE7A0), width: 2)),
            child: ClipOval(child: Center(child: KitImage(petArt(d), width: 34, height: 34, fit: BoxFit.contain, filter: lock ? silhouette : null))),
          ),
        ]),
        const SizedBox(height: 2),
        Text(d.name(st), textAlign: TextAlign.center, maxLines: 2,
            style: baloo(9.5, color: cur ? K.jade1 : lock && st > p.stage + 1 ? K.dim : K.muted, height: .95).copyWith(shadows: KOutline.thin)),
      ]),
    );
  }

  Widget _roleSwitch(L10n t, PetState p) {
    final role = sim.petRole(p.id);
    final labels = [t.ptRoleActive, t.ptRolePassive, t.ptRoleRest];
    const ids = ['active', 'passive', 'rest'];
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        gradient: KGrad.roseV,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: K.goldRim, width: 1.5),
        boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1)],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          Pressable(
            sink: 0,
            semantics: labels[i],
            onTap: () {
              if (role == ids[i]) return;
              if (!sim.setPetRole(p.id, ids[i])) return lifeToast(g, t.ptNoSlot);
              g.act((_) {}, sfx: 'ui_toggle');
            },
            child: Container(
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: role == ids[i]
                  ? BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jade1, K.jade2, K.jade3],
                          stops: [0, .55, 1]),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: K.gold1, width: 1.5),
                      boxShadow: const [BoxShadow(color: Color(0xE63FC79A), blurRadius: 10)])
                  : null,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (i == 0) ...[Glyph(pawGlyph, size: 12, color: role == ids[i] ? const Color(0xFF0E3A2C) : K.muted), const SizedBox(width: 4)],
                Text(labels[i], style: baloo(11.5, color: role == ids[i] ? const Color(0xFF0E3A2C) : K.muted, height: 1.2)),
              ]),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _levelCard(L10n t, PetState p) {
    final cap = sim.petCap(p);
    final atCap = p.level >= cap;
    final need = petXpToNext(p.level);
    return KitCard(padding: const EdgeInsets.symmetric(horizontal: 2), child: Row(children: [
      Transform.translate(offset: const Offset(0, -4), child: St(t.ptLv('${p.level}'), size: 24, color: K.goldEdge)),
      const SizedBox(width: 10),
      Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Row(children: [
          Expanded(child: thinBar(atCap ? 1 : p.xp / need, height: 11)),
          const SizedBox(width: 6),
          St.thin(atCap ? t.ptAtCap : t.ptXpOf(fmtInt(p.xp), fmtInt(need)), size: 11, color: K.muted),
        ]),
        const SizedBox(height: 1),
        Row(children: [
          Text(atCap ? t.ptEvolveToGrow : t.ptXpToLv(fmtInt(need - p.xp), '${p.level + 1}'), style: nunito(10.5, color: K.muted)),
          const Spacer(),
          mini(t.ptStageCap('$cap')),
        ]),
      ])),
    ]));
  }

  Widget _abilities(L10n t, PetDef d, PetState p) {
    final pas = sim.petPassive(p);
    final stat = d.passive.keys.first;
    final lv = sim.petStageLevels(p);
    final role = sim.petRole(p.id);
    return KitCard(padding: const EdgeInsets.symmetric(horizontal: 2), child: CenterCol(children: [
      Row(children: [
        KitImage(Art.ui(petAssistIcon(d)), width: 30, height: 30, dropShadow: const Offset(0, 2), dropColor: K.shadow),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(height: 16, child: Row(children: [
            St.thin(t.ptAssistRole(petRoleTitle(t, d)), size: 12, color: K.jade1),
            const SizedBox(width: 6),
            mini(petEvery(t, d), kind: MiniKind.jade, size: 9.5, height: 16),
          ])),
          const SizedBox(height: 2),
          RichLineLite(petAssistLine(t, sim, p, you: true), maxLines: 1, style: nunito(10.5, color: K.muted, height: 1.2)),
        ])),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        KitImage(Art.ui(petPassiveIcon(stat)), width: 30, height: 30, dropShadow: const Offset(0, 2), dropColor: K.shadow),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(height: 16, child: Row(children: [
            St.thin(t.ptPassive, size: 12, color: K.goldEdge),
            const SizedBox(width: 6),
            mini(t.ptPassiveFrom(stageMultText(sim.petStageMultOf(p)), '$lv'), size: 9.5, height: 16),
          ])),
          const SizedBox(height: 2),
          RichLineLite('<b>${petPassiveLine(t, pas)}</b> · ${role == 'rest' ? t.ptRestNote : t.ptAnySlot}', maxLines: 1,
              style: nunito(10.5, color: K.muted, height: 1.2)),
        ])),
      ]),
    ]));
  }

  Widget _feedCard(L10n t, PetDef d, PetState p, List<String> foods, String food, int qty) {
    final xp = sim.petFoodXp(p, food);
    final reach = sim.petLevelAfter(p, xp * qty);
    final cap = sim.petCap(p);
    final tierBonus = petFoods.any((f) => f.id == food && f.tier > d.tier);
    final ft = petFoods.where((f) => f.id == food).firstOrNull?.tier ?? 0;
    return KitCard(padding: const EdgeInsets.symmetric(horizontal: 2), child: CenterCol(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        St(t.ptFeed, size: 13.5),
        const SizedBox(width: 6),
        Expanded(child: RichLineLite(t.ptFeedLine(petMaterialName(food), '$qty', fmtInt(xp * qty), '$reach') + (reach >= cap ? t.ptCapMark : ''),
            maxLines: 1, style: nunito(10.5, color: K.muted, height: 1.2))),
      ]),
      const SizedBox(height: charLabelGap),
      Text(tierBonus ? t.ptFoodRuleBonus('$ft', '${d.tier}') : t.ptFoodRule, maxLines: 1, style: nunito(9.5, color: K.dim, height: 1)),
      const SizedBox(height: 9 + 5), // the tiles' XP tags stand 9 px over them
      Row(children: [
        for (final (i, f) in foods.indexed) ...[
          if (i > 0) const SizedBox(width: 12),
          _foodTile(t, p, f, f == food),
        ],
        const Spacer(),
        _qtyButton(false, () => setState(() => _qty = math.max(1, qty - 1)), t.ptFewer),
        SizedBox(width: 38, child: St('×$qty', size: 18, align: TextAlign.center)),
        _qtyButton(true, () => setState(() => _qty = math.min(math.max(1, sim.count(food)), qty + 1)), t.ptMore),
      ]),
    ]));
  }

  Widget _qtyButton(bool plus, VoidCallback onTap, String label) => Pressable(sink: 2, onTap: onTap, semantics: label, child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: craftMedGrad, border: Border.all(color: K.rose, width: 2),
            boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 2))]),
        foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFD6A443), width: 1.5)),
        child: Glyph(plus ? CraftGlyphs.plus : CraftGlyphs.minus, size: 14, color: K.goldEdge, width: 3.4),
      ));

  Widget _foodTile(L10n t, PetState p, String id, bool sel) {
    final xp = sim.petFoodXp(p, id);
    final feast = petFoods.any((f) => f.id == id && f.tier > 0);
    final frame = id.startsWith('beast_core') ? SlotRarity.spirit : feast ? SlotRarity.earth : SlotRarity.spirit;
    final icon = id.startsWith('beast_core') ? 'items/materials/beast_core' : items[id]?.icon ?? 'items/pills/pill_beast_growth';
    final tierBonus = petFoods.any((f) => f.id == id && f.tier > petDef(p.id)!.tier);
    return Pressable(
      sink: 2,
      onTap: () => setState(() {
        _food = id;
        _qty = 1;
      }),
      semantics: t.ptFoodLabel(petMaterialName(id), '${sim.count(id)}', fmtInt(xp)),
      child: SizedBox(width: 50, height: 50, child: Stack(clipBehavior: Clip.none, children: [
        if (sel) Positioned(left: -4, top: -4, right: -4, bottom: -4, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(
            opacity: Kf.pulse(tm), child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),
                border: Border.all(color: K.jadeBar1, width: 2.5), boxShadow: const [BoxShadow(color: Color(0xF23FC79A), blurRadius: 14)])))))),
        Positioned.fill(child: KitImage(rarityFrame(frame))),
        Positioned(left: 8, top: 8, child: KitImage(Art.ui(icon), width: 34, height: 34, opacity: sim.count(id) > 0 ? 1 : .45)),
        Positioned(left: 0, right: 0, top: -9, child: Center(child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), border: Border.all(color: K.rose, width: 1.5),
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: tierBonus ? const [K.jade1, K.jade2] : const [K.goldEdge, Color(0xFFD6A443)])),
          child: Text('+${fmtInt(xp)}', style: baloo(9.5, color: const Color(0xFF0E3A2C), height: 13 / 9.5)),
        ))),
        Positioned(right: -4, bottom: -4, child: countChip(fmtInt(sim.count(id).toDouble()), size: 10.5)),
      ])),
    );
  }

  Widget _evolveCard(L10n t, PetDef d, PetState p) {
    final reqs = sim.petEvolveReqs(p);
    if (reqs.isEmpty) {
      return KitParchment(child: Center(child: Text(t.ptMaxStage, style: baloo(14, color: K.ink))));
    }
    final next = d.name(p.stage + 1);
    Widget row(EvolveReq r) {
      final ok = r.ok;
      final mark = Container(width: 18, height: 18, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle,
          border: Border.all(color: K.rose, width: 1.5),
          gradient: RadialGradient(center: const Alignment(-.24, -.44), radius: .95,
              colors: ok ? const [K.jade1, K.jade2, K.jade3] : const [Color(0xFF8A6A50), Color(0xFF4A2A16)], stops: ok ? const [0, .55, 1] : null)),
          child: ok ? const Glyph(CraftGlyphs.tick, size: 11, color: K.white, width: 4) : null);
      final valColor = ok ? K.jade3 : K.sealPaper;
      return SizedBox(height: 20, child: Row(children: [
        mark,
        const SizedBox(width: 7),
        if (r.kind == 'item') ...[KitImage(Art.ui(r.item!.startsWith('beast_core') ? 'items/materials/beast_core' : items[r.item!]?.icon ?? 'items/materials/beast_core'),
            width: 18, height: 18), const SizedBox(width: 7)],
        if (r.kind == 'stones') ...[KitImage(Art.ui('hub/cur_stone'), width: 18, height: 18), const SizedBox(width: 7)],
        // shrinks (never cut: the amount is the point) beside the Stage 3 chip
        Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(switch (r.kind) {
          'level' => t.ptReqLevel(fmtInt(r.need)),
          'stones' => fmtInt(r.need), // the stone icon says what (the word squeezed it to 4 px beside the Stage 3 chip)
          _ => '${petMaterialName(r.item!)} ×${fmtInt(r.need)}',
        }, maxLines: 1, style: nunito(11, color: K.ink)))),
        if (r.kind == 'level') ...[
          SizedBox(width: 80, child: Container(
            height: 12,
            decoration: BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(7), border: Border.all(color: ok ? K.goldRim : K.sealPaper, width: 2)),
            child: ClipRRect(borderRadius: BorderRadius.circular(5), child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(
                widthFactor: clamp01(r.have / r.need), heightFactor: 1,
                child: const DecoratedBox(decoration: BoxDecoration(gradient: KGrad.goldFill))))),
          )),
          const SizedBox(width: 7),
        ],
        if (r.kind == 'stones' && p.stage == 1) ...[
          const SizedBox(width: 6),
          PlaqueBox(
            height: 17,
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Text(t.ptStage3Later(d.sigName, '$petSigCount'), style: baloo(10, color: K.cream, height: 1.2)),
          ),
          const SizedBox(width: 7),
        ],
        Text(r.kind == 'stones' ? fmtNum(r.have) : '${fmtInt(r.have)} / ${fmtInt(r.need)}', style: baloo(12, color: valColor)),
      ]));
    }

    return KitParchment(child: Stack(clipBehavior: Clip.none, children: [
      const Positioned(right: -8, top: -21, child: PaperSeal('进化', size: 34)),
      Positioned.fill(left: 2, right: 2, child: CenterCol(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(t.ptEvolveTo(next), style: baloo(14, color: K.ink)),
          const SizedBox(width: 6),
          PlaqueBox(
            tone: ShapeTone.red,
            height: 18,
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Text(t.ptStageN('${p.stage + 1}'), style: baloo(10, color: K.cream, height: 1.2)),
          ),
        ]),
        const SizedBox(height: 3),
        for (final r in reqs) Padding(padding: const EdgeInsets.only(bottom: 1), child: row(r)),
      ])),
    ]));
  }

  List<Widget> _actions(L10n t, PetDef d, PetState p, String food, int qty) {
    final ready = sim.canEvolvePet(p);
    final atCap = sim.petAtCap(p);
    final canFeed = !atCap && sim.count(food) >= qty;
    return [
      Positioned(left: 14, top: 750, width: 132, height: 48, child: ready
          ? KitButton(tone: BtnTone.gold, height: 48, onTap: () => g.act((sm) => sm.evolvePet(p.id), sfx: 'ui_claim'),
              child: St(t.ptEvolveBtn, size: 13))
          : KitButton(tone: BtnTone.off, height: 48, semantics: t.ptEvolveLocked('${sim.petCap(p)}'), onTap: () => lifeToast(g, p.stage >= 3 ? t.ptMaxStage : t.ptEvolveNeeds),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Glyph(CraftGlyphs.lock, size: 14, color: K.white),
                const SizedBox(width: 4),
                St(p.stage >= 3 ? t.ptMaxStage : t.ptEvolveLocked('${sim.petCap(p)}'), size: 13),
              ]))),
      Positioned(left: 176, top: 726, child: ActButton(
        tone: canFeed ? ActTone.gold : ActTone.off,
        ready: canFeed,
        label: t.ptFeed,
        semantics: t.ptFeedLabel('$qty', petMaterialName(food)),
        onTap: () {
          if (atCap) return lifeToast(g, t.ptAtCapToast);
          if (sim.count(food) < qty) return lifeToast(g, t.ptNoFood(petMaterialName(food)));
          g.act((sm) => sm.feedPet(p.id, food, qty), sfx: 'ui_claim');
          setState(() => _qty = 1);
        },
        child: SizedBox(width: 52, height: 52, child: Stack(children: [
          Glyph(_bigBowlFill, size: 39, color: K.gold1),
          Glyph(_bigBowlLine, size: 39, color: const Color(0xFF4A2A08)),
          const Glyph(_bigSteam, size: 39, color: K.white),
          const Glyph(_bigRim, size: 39, color: K.gold3),
        ].map((w) => Positioned(left: 0, top: 0, child: w)).toList())),
      )),
      Positioned(left: 300, top: 748, child: ActButton(
        label: t.ptMax,
        semantics: t.ptMaxLabel,
        onTap: () {
          final n = sim.petFeedMaxCount(p, food);
          if (n <= 0) return lifeToast(g, atCap ? t.ptAtCapToast : t.ptNoFood(petMaterialName(food)));
          g.audio.sfx('ui_tap');
          setState(() => _qty = n);
        },
        child: Glyph(CraftGlyphs.toTen, size: 24, width: 2.8),
      )),
    ];
  }
}
