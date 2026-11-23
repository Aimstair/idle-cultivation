// F11 Combat settings: the panel over the Battle view (design/screens/F11_CombatSettings.dc.html). The
// 战法 seal, "<map> · applies to every map", Retreat point (10-90% HP), Resume point (above the
// retreat point), Qi floor (0-100%), Healing Pill auto-use (default below 40%), the Void Labyrinth's
// paths (auto / choose, once D5 is open; 04-Dungeons D5), the healer-pet line and the live estimate footer.
// Values go to the core through Sim.setCombatSettings.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/battle_vm.dart';

class F11CombatSettings extends StatelessWidget {
  final GameController g;
  final VoidCallback onClose;
  const F11CombatSettings(this.g, {super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final vm = BattleVm(g, t);
    final s = g.state;
    void set({double? retreat, double? resume, double? qiFloor, double? healPill}) =>
        g.act((sm) => sm.setCombatSettings(retreat: retreat, resume: resume, qiFloor: qiFloor, healPill: healPill));
    String pct(double v) => '${(v * 100).round()}%';
    final healRestore = ((items['healing_pill']?.hpPct ?? .3) * 100).round();
    final sim = g.sim;
    final ap = sim.activePet;
    final healer = ap != null && petDef(ap.id)!.assist.kind == 'heal' ? ap : null; // the active healer pet (sim/pets.dart)
    return Stack(children: [
      Positioned.fill(child: GestureDetector(onTap: () => KitSound.tap(onClose, 'ui_close'), child: const Bleed(child: ColoredBox(color: K.modalDim)))),
      Positioned(left: 12, right: 12, top: 104, child: Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        label: t.bvSettingsTitle,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose, K.rose3], stops: [0, .7, 1]),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: K.rose, width: 2.5),
            boxShadow: const [BoxShadow(color: Color(0xA6000000), offset: Offset(0, 14), blurRadius: 36)],
          ),
          foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(15.5), border: Border.all(color: const Color(0xFFD6A443), width: 2)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // header
            Row(children: [
              const Seal('战法', size: 40, fontSize: 15),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                St(t.bvSettingsTitle, size: 19, color: K.goldEdge),
                const SizedBox(height: 3),
                Text(t.bvSettingsSub(vm.settingsMapName), maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: nunito(11, color: K.tanDim2, weight: FontWeight.w800, height: 1.2)),
              ])),
              RoundButton(RoundKind.close, size: 40, onTap: onClose, semantics: t.bvClose),
            ]),
            const SizedBox(height: 14),
            _row(t.bvRetreatPoint, t.bvPctHp(pct(s.retreatPct)), K.hp1,
                KitSlider(value: s.retreatPct, min: .10, max: .90, tone: SliderTone.hp, semantics: t.bvRetreatPoint,
                    onChanged: (v) => set(retreat: v)),
                t.bvRetreatHint),
            const SizedBox(height: 17),
            _row(t.bvResumePoint, t.bvPctHp(pct(s.resumePct)), K.hp1,
                KitSlider(value: s.resumePct, fillFrom: s.retreatPct, tone: SliderTone.hp2, semantics: t.bvResumePoint,
                    onChanged: (v) => set(resume: v < s.retreatPct + .05 ? s.retreatPct + .05 : v)),
                t.bvResumeHint),
            const SizedBox(height: 17),
            _row(t.bvQiFloor, t.bvPctQi(pct(s.qiFloor)), K.qiText,
                KitSlider(value: s.qiFloor, tone: SliderTone.qi, semantics: t.bvQiFloor, onChanged: (v) => set(qiFloor: v)),
                t.bvQiFloorHint),
            const SizedBox(height: 17),
            _row(t.bvHealPill, t.bvBelowHp(pct(s.healPillPct)), K.goldEdge,
                KitSlider(value: s.healPillPct, max: .95, tone: SliderTone.pill, semantics: t.bvHealPill, onChanged: (v) => set(healPill: v)),
                null,
                icon: KitImage(Art.ui('items/pills/pill_healing'), width: 22, height: 22),
                hint: Text.rich(TextSpan(style: nunito(11.5, color: K.muted, height: 1.35), children: [
                  TextSpan(text: '${t.bvHealPillRestores('$healRestore')} '),
                  TextSpan(text: t.bvInPouch(vm.healPillCount), style: const TextStyle(color: K.goldEdge, fontWeight: FontWeight.w800)),
                  TextSpan(text: ' · ${t.bvRefillAlchemy}'),
                ]))),
            if (sim.dungeonUnlocked('d5')) ...[
              const SizedBox(height: 12),
              // D5 Void Labyrinth: the run picks its paths, or waits for yours
              Semantics(
                toggled: s.labyrinthManual,
                label: '${t.bvLabyrinthPaths}, ${s.labyrinthManual ? t.bvPathsChoose : t.bvPathsAuto}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => g.act((sm) => sm.setLabyrinthManual(!s.labyrinthManual), sfx: 'ui_toggle'),
                  child: Row(children: [
                    Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(t.bvLabyrinthPaths, size: 13.5))),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s.labyrinthManual ? t.bvPathsChoose : t.bvPathsAuto, maxLines: 1, overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right, style: nunito(11.5, color: K.muted, height: 1.2))),
                    const SizedBox(width: 8),
                    KitImage(Art.ui(s.labyrinthManual ? 'kit/controls/toggle_on' : 'kit/controls/toggle_off'), width: 40, height: 20),
                  ]),
                ),
              ),
            ],
            const SizedBox(height: 14),
            // healer pet
            DarkBox(
              radius: 12,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(children: [
                KitImage(Art.ui('hub/pets'), width: 36, height: 36, filter: healer == null ? grayBright(.7, .8) : null),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  St.thin(healer == null ? t.bvHealerNone : t.bvHealerPet(petDef(healer.id)!.name(healer.stage)), size: 12,
                      color: healer == null ? K.muted : K.jade1),
                  const SizedBox(height: 2),
                  Text(healer == null ? (sim.petsUnlocked ? t.bvHealerNoneYet : t.bvHealerHint) : t.bvHealerHeals(fmtNum(sim.petHealPerMin(healer))),
                      style: nunito(11, color: K.tanDim2, height: 1.3)),
                ])),
              ]),
            ),
            const SizedBox(height: 10),
            // estimate footer
            Container(
              height: 30,
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jade3, Color(0xFF0A3F30)]),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: K.jade2, width: 1.5),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)],
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const PictIcon(Pict.clock, size: 14, color: K.jade1),
                const SizedBox(width: 8),
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: St.thin(vm.settingsEstimate, size: 12, color: K.jade1))),
              ]),
            ),
          ]),
        ),
      )),
    ]);
  }

  Widget _row(String label, String value, Color valueColor, Widget slider, String? hintText, {Widget? icon, Widget? hint}) => Semantics(
        container: true,
        label: '$label, $value',
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            if (icon != null) ...[icon, const SizedBox(width: 6)],
            St(label, size: 13.5),
            const Spacer(),
            St(value, size: 14, color: valueColor),
          ]),
          const SizedBox(height: 6),
          Padding(padding: const EdgeInsets.fromLTRB(2, 4, 2, 2), child: SizedBox(height: 16, child: OverflowBox(maxHeight: 28, child: slider))),
          if (hint != null || hintText != null) ...[
            const SizedBox(height: 6),
            hint ?? Text(hintText!, style: nunito(11.5, color: K.muted, height: 1.35)),
          ],
        ]),
      );
}
