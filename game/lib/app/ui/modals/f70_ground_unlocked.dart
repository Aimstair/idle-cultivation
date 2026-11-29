// F70 Ground unlocked: a 1:1 port of design/screens/F70_GroundUnlocked.dc.html, after a boss's first
// clear. The "Ground unlocked" toast slides in at the top; the card shows the new ground (painted
// vignette, kind and element, its multiplier, min realm, upkeep, affinity / focus), how it compares
// with the ground in use, a method hint, Use now / Later.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import '../vm/modal_vm.dart';
import 'modal_common.dart';
import 'modal_queue.dart';

class F70GroundUnlocked extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F70GroundUnlocked(this.g, this.e, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final sim = g.sim;
    final gr = groundById(e.d['id'] as String);
    final med = gr.meditate;
    final fromId = e.d['from'] as String?;
    final from = fromId == null ? sim.activeGround(gr.kind) : groundById(fromId);
    final realmOk = sim.groundRealmOk(gr);
    final multNew = sim.groundEffMult(gr), multOld = sim.groundEffMult(from);
    final rateNew = med ? sim.qiRateAt(gr.id) : sim.temperAt(gr.id);
    final rateOld = med ? sim.qiRateAt(from.id) : sim.temperAt(from.id);
    final top = math.max(rateNew, rateOld);
    final gain = multOld <= 0 ? 0.0 : multNew / multOld - 1;
    final el = elemArt(gr.element);
    final method = sim.methodDef;
    final multText = fmtMult(gr.mult);
    final kind = med ? t.grMeditationSite : t.grTrainingGround;

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        const ModalDim(Color(0xA8100608)),
        // the toast, slid in at the top
        Positioned(left: 35, top: 64, child: Container(
          decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x80000000), blurRadius: 14, offset: Offset(0, 6))]),
          child: FrameBox(Frame.toast, width: 320, height: 60, child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: -10, top: -11, child: KitImage(Art.ui(med ? 'kit/map/node_ground_meditate' : 'kit/map/node_ground_train'), width: 46, height: 46,
                dropShadow: const Offset(0, 2), dropColor: K.shadow50)),
            Positioned(left: 44, top: -6, child: St(t.grToast, size: 13.5, color: K.jade1)),
            Positioned(left: 44, top: 11, child: Text(t.grToastSub(gr.name, med ? t.grMeditate : t.grTrain, multText), maxLines: 1,
                style: nunito(10.5, color: K.muted, weight: FontWeight.w800, height: 1.25))),
          ])),
        )),

        Positioned(left: 20, top: 150, width: 350, height: 516, child: Semantics(label: t.grDialogLabel(gr.name), child: Stack(clipBehavior: Clip.none, children: [
          const Positioned.fill(child: KitWindow(width: 350, height: 516, child: SizedBox())),
          Positioned(left: -8, top: -8, child: Seal(groundSeal(gr), size: 44, fontSize: 19)),
          // vignette
          Positioned(left: 28, top: 28, child: Container(
            width: 294,
            height: 132,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: K.goldRim, width: 2),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
            child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Stack(clipBehavior: Clip.hardEdge, children: [
              // the new ground revealed softly (fade + settle from 1.08), then alive: its slow breathe, light rays
              // and particles, as on the Hub (kit/ambient.dart)
              Positioned(left: -50, top: -152, width: 390, height: 844, child: RevealIn(
                alignment: const Alignment(.01, -.48), // the vignette's centre (197, 218)
                child: GroundAmbience(gr.id, rays: 1.5, child: KitImage(Art.bg(gr.art.replaceFirst('bg/', '')), width: 390, height: 844,
                    fit: BoxFit.cover)),
              )),
              const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Color(0x00140804), Color(0x00140804), Color(0x8C140804)], stops: [0, .55, 1])))),
              Positioned(left: 10, bottom: 8, child: St(gr.name, size: 17)),
              Positioned(right: 6, top: 6, child: KitImage(Art.ui('kit/rewards/tag_new'), width: 52, height: 24, dropShadow: const Offset(0, 2), dropColor: K.shadow50)),
            ])),
          )),
          Positioned(left: 28, top: 170, width: 294, child: Row(children: [
            if (el != null) ...[KitImage(el, width: 26, height: 26), const SizedBox(width: 6)],
            // all the room left before the chip (a Spacer beside it halved that and shrank the line to 7 px)
            Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(
                med ? t.grKindElement(kind, elemNames[gr.element] ?? '') : t.grKindFocus(kind, exercises[gr.focus]?.name ?? ''),
                style: nunito(12, color: K.muted, weight: FontWeight.w800, height: 1.25)))),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(9, 2.5, 9, 2.5),
              decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5),
                  boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
              child: St('${med ? t.grMeditate : t.grTrain} $multText', size: 13, color: const Color(0xFFB8FFE0)),
            ),
          ])),
          // facts
          Positioned(left: 28, top: 206, width: 294, child: Row(children: [
            Expanded(child: _fact(t.grMinRealm, '${realmAt(gr.minRealm).id} ${gr.minLevel}', K.white, met: realmOk)),
            const SizedBox(width: 6),
            Expanded(child: _fact(t.grUpkeep, gr.upkeep <= 0 ? t.grFree : t.grPerHour(fmtNum(gr.upkeep)), K.jade1)),
            const SizedBox(width: 6),
            Expanded(child: _fact(med ? t.grAffinity : t.grFocus, med ? t.grAffinityValue(elemNames[gr.element] ?? '', pctPlus(groundElementBonus))
                : t.grFocusValue(pctPlus(groundFocusXpBonus)), K.muted)),
          ])),
          // comparison
          Positioned(left: 28, top: 258, child: Container(
            width: 294,
            height: 112,
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose, K.rose3]),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: K.roseRim, width: 1.5),
            ),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: Column(children: [
                const SizedBox(height: 4),
                _cmp(_short(from), rateOld / top * .92, BarTone.qi, t.grRate(_rate(rateOld)), K.tanDim2),
                _cmp(_short(gr), rateNew / top * .92, BarTone.jade, t.grRate(_rate(rateNew)), K.jade1),
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(child: Text(med ? t.grQiWhile(fmtMult(multOld), fmtMult(multNew)) : t.grHpWhile(fmtMult(multOld), fmtMult(multNew)),
                      style: nunito(10.5, color: K.muted, weight: FontWeight.w800, height: 1.25))),
                  Container(
                    padding: const EdgeInsets.fromLTRB(8, 1.5, 8, 1.5),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jade3, Color(0xFF0A3F30)]),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: K.jade2, width: 1.5),
                    ),
                    child: St(gain >= 0 ? pctPlus(gain) : '−${pct(-gain)}', size: 13, color: K.jadeBar1),
                  ),
                ]),
              ])),
              Positioned(left: 2, top: -17, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6), color: K.rose,
                  child: Lbl(t.grCompared, drop: false))),
            ]),
          )),
          Positioned(left: 30, right: 30, top: 380, child: RichLine(_hint(t, gr, method), style: nunito(10.5, color: K.tanDim2, weight: FontWeight.w800, height: 1.35))),

          Positioned(left: 28, top: 422, child: KitButton(
            width: 176,
            height: 52,
            semantics: t.grUseNow,
            onTap: realmOk ? () => _useNow(gr) : null,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              KitImage(Art.ui(med ? 'hub/act_cultivate' : 'hub/act_train'), width: 30, height: 30),
              const SizedBox(width: 6),
              St(t.grUseNow, size: 17, color: realmOk ? K.white : K.muted),
            ]),
          )),
          Positioned(left: 212, top: 422, child: KitButton(width: 110, height: 52, tone: BtnTone.dark, semantics: t.mLater, onTap: () => _later(gr),
              child: St(t.mLater, size: 14, color: K.muted))),
          Positioned(left: 28, right: 28, top: 484, child: Text(med ? t.grUseNowNote : t.grUseNowNoteTrain, textAlign: TextAlign.center,
              style: nunito(10.5, color: K.dim, weight: FontWeight.w800, height: 1.35))),
        ]))),
      ]),
    );
  }

  /// "Bamboo Grove" for Bamboo Grove Hermitage (the board's comparison column is 104 px).
  String _short(GroundDef g) => (ContentText.lang != 'en' ? null : const {'bamboo_hermitage': 'Bamboo Grove', 'moonlit_lake_pavilion': 'Moonlit Lake', 'ruined_meditation_hall': 'Ruined Hall',
        'glacial_cave_of_stillness': 'Glacial Cave', 'pass_fort_drill_yard': 'Drill Yard', 'ember_hot_springs': 'Hot Springs',
        'thunderstruck_summit': 'Thunder Summit', 'venom_steeped_pools': 'Venom Pools', 'village_courtyard': 'Courtyard'}[g.id]) ?? g.name;

  String _rate(double r) => r >= 100 ? fmtNum(r) : r.toStringAsFixed(1);

  String _hint(L10n t, GroundDef gr, CultivationMethodDef m) {
    if (!gr.meditate) return t.grHintFocus(exercises[gr.focus]?.name ?? '', pctPlus(groundFocusXpBonus));
    final el = elemNames[gr.element] ?? '';
    if (m.element == Elem.none) return t.grHintNone(m.name, el, pctPlus(groundElementBonus));
    if (m.element == gr.element) return t.grHintMatch(m.name, pctPlus(groundElementBonus));
    return t.grHintOther(m.name, elemNames[m.element] ?? '', el, pctPlus(groundElementBonus));
  }

  Widget _fact(String k, String v, Color vc, {bool met = false}) => Container(
        padding: const EdgeInsets.fromLTRB(0, 5.5, 0, 5.5),
        decoration: BoxDecoration(color: const Color(0x991A0804), borderRadius: BorderRadius.circular(10), border: Border.all(color: K.roseRim, width: 1.5)),
        child: Stack(clipBehavior: Clip.none, children: [
          SizedBox(width: double.infinity, child: Column(children: [
            Text(k.toUpperCase(), style: nunito(9.5, color: K.dim, weight: FontWeight.w800, height: 1.2).copyWith(letterSpacing: .8)),
            const SizedBox(height: 3),
            St.thin(v, size: 12, color: vc, align: TextAlign.center),
          ])),
          if (met) const Positioned(right: -5, top: -12, child: CheckDot(true, size: 16, border: 1.5, glyph: 9)),
        ]),
      );

  Widget _cmp(String name, double v, BarTone tone, String rate, Color color) => SizedBox(height: 26, child: Row(children: [
        SizedBox(width: 104, child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(11, color: color, weight: FontWeight.w800, height: 1.2))),
        const SizedBox(width: 8),
        Expanded(child: KitBar(v, tone: tone, height: 10)),
        const SizedBox(width: 8),
        SizedBox(width: 54, child: St.thin(rate, size: 11.5, color: color, align: TextAlign.right)),
      ]));

  /// Use now (14-UI-Tutorial §5, 10:00): the new ground becomes the one in use and its activity starts,
  /// then the region map opens with the Meditate (or Train) filter on and the ground's card shown, so
  /// the player sees its ★ and multiplier (F14).
  void _useNow(GroundDef gr) {
    g.modals.close(e);
    g.act((sm) => sm.selectGround(gr.id), sfx: 'ui_tap');
    g.setActivity(gr.meditate ? Activity.meditate : Activity.train);
    final r = gr.map > 0 ? g.sim.regionOf(gr.map - 1) : -1;
    if (r >= 0) g.router?.push('/map/region/${r + 1}?f=${gr.kind}&sel=${gr.id}');
  }

  void _later(GroundDef gr) {
    g.modals.close(e);
    // a better usable ground left unused: the contextual tip (14-UI-Tutorial §6)
    final sim = g.sim;
    if (sim.groundUsable(gr.id) && sim.activeGround(gr.kind).id != gr.id && sim.groundEffMult(gr) > sim.groundEffMult(sim.activeGround(gr.kind))) {
      g.modals.open('tip', d: {'kind': 'site', 'id': gr.id}, pri: ModalPri.tip);
    }
    g.act((_) {}, sfx: 'ui_tap');
  }
}
