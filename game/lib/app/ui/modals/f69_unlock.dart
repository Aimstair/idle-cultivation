// F69 Unlock card: a 1:1 port of design/screens/F69_Unlock.dc.html (the Routines card). Over the
// dimmed screen: the system's icon in a light burst, the 解锁 seal, the "New: X" ribbon, where it
// unlocked, one line on what it does, how it works (Routines: the Grind & Grow preset), where to find
// it later, Go there / Later, and the other unlocks of the same milestone as chips.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../vm/modal_vm.dart';
import 'modal_common.dart';
import 'modal_queue.dart';

class F69Unlock extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F69Unlock(this.g, this.e, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final id = e.d['card'] as String;
    final u = unlockById(id);
    final ids = (e.d['ids'] as List).cast<String>();
    final others = [for (final i in ids) if (i != id) unlockById(i)];
    final routine = id == 'routines';
    final shift = routine ? 0.0 : 140.0; // no "how it works" panel
    final chipRows = others.isEmpty ? 0 : (others.length / 3).ceil();
    final h = 486 - shift - (others.isEmpty ? 76 : (2 - chipRows) * 27);
    final top = 176 + (486 - h) / 2;

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        const ModalDim(Color(0xB3100608)),
        Positioned(left: 20, top: top, width: 350, height: h, child: Semantics(label: t.unDialogLabel(u.name), child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 75, top: -120, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 3),
              child: const RadialGlow(width: 200, height: 200, colors: [Color(0xCCFFE08A), Color(0x00FFE08A)]))))),
          Positioned(left: 65, top: -130, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 24),
              child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 220, height: 220, opacity: .9))))),
          Positioned.fill(child: KitWindow(width: 350, height: h, child: const SizedBox())),
          Positioned(left: 131, top: -62, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 2.6),
              child: const RadialGlow(width: 88, height: 88, colors: [Color(0xE6FFF0B4), Color(0x00FFD678)]))))),
          Positioned(left: 119, top: -78, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm)),
              child: KitImage(unlockIcon(id), width: 112, height: 112, dropShadow: const Offset(0, 4), dropColor: K.shadow50))))),
          Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => Stack(clipBehavior: Clip.none, children: [
                for (final (i, sp) in const [(106.0, -54.0, 0.0), (240.0, -66.0, .6), (256.0, -12.0, 1.2), (92.0, -6.0, 1.6)].indexed)
                  Builder(key: ValueKey(i), builder: (_) {
                    final k = Kf.twinkle(tm, 1.9, sp.$3);
                    return Positioned(left: sp.$1, top: sp.$2, child: Opacity(opacity: k.opacity, child: Transform.scale(scale: k.scale, child: Container(
                        width: 5, height: 5, decoration: const BoxDecoration(shape: BoxShape.circle, color: K.gold1,
                            boxShadow: [BoxShadow(color: Color(0xE6FFE08A), blurRadius: 6, spreadRadius: 2)])))));
                  }),
              ])))),
          Positioned(right: -10, top: -10, child: RoundButton(RoundKind.close, onTap: () => closeModal(g, e), semantics: t.mClose)),
          Positioned(left: -8, top: -8, child: Seal(t.unSeal, size: 44, fontSize: 17)),

          Positioned(left: 38, top: 40, child: KitRibbon(t.unNew(u.name), width: 274, fontSize: u.name.length > 16 ? 16 : 19)),
          Positioned(left: 0, right: 0, top: 96, child: St.thin(t.unAt(realmAt(u.realm).name.toUpperCase(), '${u.level}'), size: 10.5, color: K.hpText,
              spacing: 1, align: TextAlign.center)),
          Positioned(left: 30, right: 30, top: 116, child: Text(_desc(t, id), textAlign: TextAlign.center, maxLines: 2,
              style: nunito(12.5, height: 1.35))),

          if (routine) Positioned(left: 28, top: 166, child: _preset(t)),

          Positioned(left: 28, top: 306 - shift, child: KitButton(
            width: 176,
            height: 52,
            semantics: t.unGoThere,
            onTap: () => _go(id),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              St(t.unGoThere, size: 17),
              const SizedBox(width: 6),
              CustomPaint(size: const Size.square(12), painter: MGlyphPainter(MGlyph.chevron, stroke: 3.2)),
            ]),
          )),
          Positioned(left: 212, top: 306 - shift, child: KitButton(width: 110, height: 52, tone: BtnTone.dark, semantics: t.mLater,
              onTap: () => closeModal(g, e), child: St(t.mLater, size: 14, color: K.muted))),
          Positioned(left: 28, right: 28, top: 366 - shift, child: Text(_findLater(t, id), textAlign: TextAlign.center,
              style: nunito(9.5, color: K.dim, weight: FontWeight.w800, height: 1.25))),

          if (others.isNotEmpty) ...[
            Positioned(left: 30, top: 392 - shift, child: Lbl(t.unAlso(u.at), drop: false)),
            Positioned(left: 28, right: 28, top: 410 - shift, child: Wrap(spacing: 5, runSpacing: 5, children: [
              for (final o in others) _uchip(unlockIcon(o.id), unlockChip(t, o)),
            ])),
          ],
        ]))),
      ]),
    );
  }

  String _desc(L10n t, String id) => switch (id) {
        'routines' => t.unDescRoutines,
        'combat_maps' => t.unDescCombat,
        'sword_pavilion' => t.unDescPavilion,
        'body' => t.unDescBody,
        'alchemy' => t.unDescAlchemy,
        'forging' => t.unDescForging,
        'dungeon_1' => t.unDescDungeon,
        'rebirth' => t.unDescRebirth,
        'tribulations' => t.unDescTribulations,
        'woodcutting' => t.unDescWoodcutting,
        'fishing' => t.unDescFishing,
        'cooking' => t.unDescCooking,
        _ => unlockById(id).name,
      };

  String _findLater(L10n t, String id) => switch (id) {
        'routines' => t.unFindRoutines,
        'combat_maps' => t.unFindCombat,
        'sword_pavilion' => t.unFindShop,
        'body' => t.unFindBody,
        'alchemy' => t.unFindAlchemy,
        'forging' => t.unFindForge,
        'dungeon_1' => t.unFindMap,
        'rebirth' => t.unFindRebirth,
        'tribulations' => t.unFindTribulations,
        'woodcutting' || 'fishing' || 'cooking' => t.unFindWorkers,
        _ => '',
      };

  void _go(String id) {
    g.modals.close(e);
    switch (id) {
      case 'body':
        g.setActivity(Activity.train);
      case 'combat_maps':
        g.setActivity(Activity.battle);
      case 'routines' || 'alchemy' || 'forging' || 'mining' || 'rebirth' || 'sword_pavilion' || 'dungeon_1' || 'woodcutting' || 'fishing' ||
            'cooking':
        g.router?.push(const {'routines': '/routine', 'alchemy': '/life/alchemy', 'forging': '/life/forge?tab=craft', 'mining': '/life/mining',
          'rebirth': '/rebirth', 'sword_pavilion': '/pavilion', 'dungeon_1': '/dungeons', 'woodcutting': '/life/woodcutting',
          'fishing': '/life/fishing', 'cooking': '/life/cooking'}[id]!);
        g.act((_) {}, sfx: 'ui_tap');
      default:
        // Heavenly Tribulations has no screen of its own: it starts after a successful roll at a realm
        // gate (F21), so Go there just closes the card. The M2 unlocks are not shipped in M1.
        g.act((_) {}, sfx: 'ui_tap');
    }
  }

  Widget _uchip(String icon, String text) => Container(
        padding: const EdgeInsets.fromLTRB(7, 2.5, 7, 2.5),
        decoration: BoxDecoration(color: const Color(0x991A0804), borderRadius: BorderRadius.circular(9), border: Border.all(color: K.roseRim, width: 1.5)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          KitImage(icon, width: 14, height: 14),
          const SizedBox(width: 4),
          Text(text, maxLines: 1, style: baloo(10.5, color: K.muted, height: 1.3)),
        ]),
      );

  /// The Grind & Grow preset (F60's first preset): Battle until HP < 30% -> Train until HP full -> Meditate for 1 h.
  Widget _preset(L10n t) => Container(
        width: 294,
        height: 124,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose, K.rose3]),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: K.roseRim, width: 1.5),
        ),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.5),
              border: Border.all(color: const Color(0x40FFE7A0), width: 1))))),
          Positioned(left: 0, right: 0, top: -9, child: Center(child: Container(
            padding: const EdgeInsets.fromLTRB(10, 1.5, 10, 1.5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.goldEdge, Color(0xFFD6A443), K.roseRim], stops: [0, .55, 1]),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: K.rose, width: 1.5),
            ),
            child: Text(t.unPreset, style: baloo(11, color: K.rose, height: 1)),
          ))),
          Positioned(left: 10, top: 18, width: 274, child: Row(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _step('hub/act_battle', t.tileBattle, K.tileBattle, t.unUntilHp(pct(.3))),
            _arrow(),
            _step('hub/act_train', t.tileTrain, K.tileTrain, t.unUntilFull),
            _arrow(),
            _step('hub/act_cultivate', t.unMeditate, K.tileCultivate, t.unFor1h),
          ])),
          Positioned(left: 0, right: 0, bottom: 7, child: FitRow(alignment: Alignment.center, children: [
            CustomPaint(size: const Size.square(11), painter: MGlyphPainter(MGlyph.repeat, color: K.jadeBar1, stroke: 2.8)),
            const SizedBox(width: 4),
            Text(t.unRepeats, style: nunito(9.5, color: K.jadeBar1, weight: FontWeight.w800, height: 1.2)),
          ])),
        ]),
      );

  Widget _step(String icon, String label, Color color, String sub) => SizedBox(width: 70, child: Column(children: [
        KitImage(Art.ui(icon), width: 52, height: 52),
        const SizedBox(height: 4),
        St(label, size: 10.5, color: color, align: TextAlign.center),
        const SizedBox(height: 4),
        // may use the arrow's room (92 of the 96 px between step centres) and shrinks past it, so a longer
        // translation ("đến khi Khí huyết < 30%") no longer runs into the next step's line
        SizedBox(width: 70, height: 12, child: OverflowBox(maxWidth: 92, child: FittedBox(fit: BoxFit.scaleDown,
            child: Text(sub, maxLines: 1, softWrap: false, style: nunito(9.5, color: K.tanDim2, weight: FontWeight.w800, height: 1.2))))),
      ]));

  Widget _arrow() => Padding(padding: const EdgeInsets.only(top: 14),
      child: CustomPaint(size: const Size(26, 18), painter: MGlyphPainter(MGlyph.arrow, color: K.goldEdge, stroke: 3)));
}
