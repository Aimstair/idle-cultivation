// Small dialogs with no board of their own: the dev debug sheet (Menu › Debug, dev builds only), the
// "coming soon" note for M2 systems (Mail, Quests, Event, Ranks, Pets), and the injury stacks behind
// the Hub's injury chip. Kit look (rosewood panel, gold rim); strings for players come from the ARB,
// the debug sheet is English-only developer UI.

import 'dart:math' as math;
import 'package:flutter/material.dart' show Material, MaterialType, showDialog, Navigator;
import 'package:flutter/widgets.dart';
import '../../core/data.dart';
import '../../core/model.dart';
import '../../core/sim.dart';
import '../../l10n/app_localizations.dart';
import '../controller.dart';
import 'vm/modal_vm.dart' show injuryEffectLine;
import 'vm/pets_fixture.dart';
import 'kit/kit.dart';

Future<void> _panel(BuildContext context, GameController g, String title, Widget Function(BuildContext) body, {double width = 340}) {
  g.audio.sfx('ui_open');
  return showDialog(
      context: context,
      barrierColor: K.modalDim,
      builder: (c) => Center(
        child: Material(
          type: MaterialType.transparency,
          child: ListenableBuilder(
            listenable: g,
            builder: (c, _) => Container(
              width: width,
              constraints: const BoxConstraints(maxHeight: 700),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose2]),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: K.rose, width: 2.5),
                boxShadow: const [BoxShadow(color: K.goldRim, spreadRadius: 2), BoxShadow(color: K.shadow50, blurRadius: 30, offset: Offset(0, 10))],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: St(title, size: 18, color: K.goldEdge)),
                  Pressable(
                    onTap: () => Navigator.of(c).pop(),
                    sound: 'ui_close',
                    semantics: L10n.of(c).mClose,
                    child: KitImage(Art.ui('kit/controls/btn_close'), width: 34, height: 34),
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

Widget _button(String label, VoidCallback? onTap, {Color color = K.lac2}) => GestureDetector(
      onTap: onTap == null ? null : () => KitSound.tap(onTap, 'ui_tap'),
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: K.rose, width: 2),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(color, K.white, 0.25)!, color]),
            boxShadow: const [BoxShadow(color: K.goldRim, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 3))],
          ),
          child: FittedBox(fit: BoxFit.scaleDown, child: St(label, size: 13, align: TextAlign.center)),
        ),
      ),
    );

Widget _line(String a, String b, {Color c = K.cream}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [Expanded(child: Text(a, style: nunito(13, color: K.muted))), Text(b, style: baloo(14, color: c))]),
    );

String _dur(L10n t, double s) {
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, sec = (s % 60).floor();
  if (h > 0) return t.tuHM('$h', '$m');
  if (m > 0) return t.tuMS('$m', '$sec');
  return t.tuS('$sec');
}

/// The kit panel (rosewood, gold rim, title, ×) with any body, for the small sheets in info_sheets.dart.
Future<void> showKitPanel(BuildContext context, GameController g, String title, Widget Function(BuildContext) body, {double width = 340}) =>
    _panel(context, g, title, body, width: width);

/// The panel's full-width button.
Widget kitPanelButton(String label, VoidCallback? onTap, {Color color = K.lac2}) => _button(label, onTap, color: color);

/// A system planned for a later milestone (M2 rails) or a short warning: a seal, one line, Got it.
Future<void> showSoon(BuildContext context, GameController g, String title, String text) {
  final t = L10n.of(context);
  return _panel(context, g, title, (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Text('未开', style: brush(40))),
        const SizedBox(height: 4),
        Text(text, textAlign: TextAlign.center, style: nunito(13, color: K.muted)),
        const SizedBox(height: 12),
        _button(t.tuOk, () => Navigator.of(c).pop(), color: K.rose1),
      ]), width: 300);
}

/// The injury stacks (Qi Deviation, Internal Injury) and the Meridian Mending Pill.
Future<void> showInjuries(BuildContext context, GameController g) => _panel(context, g, L10n.of(context).injuriesTitle, (c) {
      final s = g.state, sim = g.sim;
      final t = L10n.of(c);
      final qd = sim.stacks(InjuryType.qiDeviation), ii = sim.stacks(InjuryType.internalInjury);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (qd > 0) _line(t.injQiDeviation('$qd'), injuryEffectLine(t, InjuryType.qiDeviation, qd), c: K.qi1),
        if (ii > 0) _line(t.injInternal('$ii'), injuryEffectLine(t, InjuryType.internalInjury, ii), c: K.hp1),
        for (final i in s.injuries) _line(i.type == InjuryType.qiDeviation ? t.injQiDeviation('1') : t.injInternal('1'), _dur(t, i.remaining)),
        const SizedBox(height: 10),
        _button(t.injUseMending('${sim.count('mending_pill')}'), sim.count('mending_pill') > 0
            ? () {
                g.act((sm) => sm.usePill('mending_pill'), sfx: 'ui_claim');
                Navigator.of(c).pop();
              }
            : null),
      ]);
    });

/// Menu › Debug (dev builds): time scale, fills and grants, realm jumps, simulated time away, reset.
Future<void> showDebug(BuildContext context, GameController g) => _panel(context, g, 'Menu · debug', (c) {
      final s = g.state;
      Widget row(List<Widget> ws) => Padding(padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [for (final w in ws) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: w))]));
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
      const teal = Color(0xFF1A8E98), violet = Color(0xFF6E5DC0), green = Color(0xFF1F8F6E);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        St('Time ×${g.timeScale.toStringAsFixed(0)}', size: 13, color: K.goldEdge),
        const SizedBox(height: 6),
        row([for (final ts in [1.0, 10.0, 100.0]) _button('×${ts.toStringAsFixed(0)}', () => g.act((_) => g.timeScale = ts), color: g.timeScale == ts ? green : K.rose1)]),
        row([
          _button('Fill Qi', () => g.act((sm) => sm.s.qi = sm.s.qiMax), color: teal),
          _button('Fill HP', () => g.act((sm) => sm.s.hp = sm.hpMaxEff)),
          _button('Qi → cost', () => g.act((sm) {
                sm.s.qiMax = math.max(sm.s.qiMax, sm.qiCost);
                sm.s.qi = sm.s.qiMax;
              }), color: teal),
        ]),
        row([
          _button('+1K stones', () => g.act((sm) => sm.s.stones += 1000), color: K.rose1),
          _button('+Foundation', () => g.act((sm) => sm.addItem('foundation_pill')), color: K.rose1),
          _button('+Mending', () => g.act((sm) => sm.addItem('mending_pill')), color: K.rose1),
        ]),
        row([
          _button('Gear drop', () => g.act((sm) => sm.addGear(sm.s.rng.pick(['iron_jian', 'bamboo_saber', 'hemp_robe', 'leather_bracers', 'cloth_boots']),
              Rarity.values[sm.s.rng.weighted(bossRarityWeights)])), color: K.rose1),
          _button('Learn arts', () => g.act((sm) {
                for (final a in arts.keys) {
                  if (!sm.s.knownArts.contains(a)) sm.s.knownArts.add(a);
                }
                if (sm.s.artSlots[0] == null) sm.s.artSlots[0] = 'vine_bind';
              }), color: K.rose1),
          _button('Clear zones', () => g.act((sm) => sm.s.zoneWins = [winsToClear, winsToClear, winsToClear]), color: K.rose1),
        ]),
        St('Jump to realm', size: 13, color: K.goldEdge),
        const SizedBox(height: 6),
        row([_button('MO 5', () => jump(0, 5), color: K.rose1), _button('QC 5', () => jump(1, 5), color: K.rose1),
          _button('QS 9', () => jump(2, 9), color: K.rose1), _button('FE 1', () => jump(3, 1), color: K.rose1)]),
        row([
          _button('NS 1 preview · pets', () => g.act((sm) => PetsFixture.debugPreview(sm)), color: green),
          _button('Open Pets', () {
            Navigator.of(c).pop();
            g.router?.push('/pets');
          }, color: green),
          _button('Fields', () {
            Navigator.of(c).pop();
            g.router?.push('/life/fields');
          }, color: green),
        ]),
        row([
          _button('Away 1 h', () {
            Navigator.of(c).pop();
            g.debugOffline(3600);
          }, color: violet),
          _button('Away 8 h', () {
            Navigator.of(c).pop();
            g.debugOffline(8 * 3600);
          }, color: violet),
        ]),
        row([
          _button(g.audio.muted ? 'Sound on' : 'Mute', () => g.act((_) => g.audio.toggleMute()), color: K.rose1),
          _button('Save now', () => g.save(), color: K.rose1),
          _button('Reset save', () {
            Navigator.of(c).pop();
            g.resetSave();
          }),
        ]),
        Text('Played ${_dur(L10n.of(c), s.playSeconds)} · ${s.kills} kills · seed ${s.rng.s}', style: nunito(11, color: K.dim)),
      ]);
    });
