// F55 Quests · Honours: a port of design/screens/F55_Achievements.dc.html (the fourth Quests tab; the
// header's "+31% Qi FROM ACHIEVEMENTS" lives in the shell, f54_quests.dart). Category chips (All · 47/83,
// Cultivation 6/17, Body ... Social) with a fade at the right edge; one row per achievement: the medallion
// in a ring whose tier shows the bonus size (bronze ≤3%, silver 4–9%, gold 10–19%, jade ≥20%), name, goal,
// bar and count, the bonus and its kind (PERMANENT / BREAKTHROUGH), ✓ Claim when done; locked realm rows
// say what they need; claimed rows show "+x% Qi active" under the red stamp. Footer note.
// Rules: core sim/honours.dart.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/quests_vm.dart';
import 'f54_quests.dart';

class F55Honours extends StatefulWidget {
  final GameController g;
  final QuestsVm vm;
  const F55Honours(this.g, this.vm, {super.key});
  @override
  State<F55Honours> createState() => _F55HonoursState();
}

class _F55HonoursState extends State<F55Honours> {
  String cat = 'cultivation';
  GameController get g => widget.g;
  Sim get sim => g.sim;

  String _catName(L10n t, String c) => switch (c) {
        'cultivation' => t.hnCatCultivation,
        'body' => t.hnCatBody,
        'rebirth' => t.hnCatRebirth,
        'combat' => t.hnCatCombat,
        'gear' => t.hnCatGear,
        'skills' => t.hnCatSkills,
        'collection' => t.hnCatCollection,
        _ => t.hnCatSocial,
      };

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final q = sim.q;
    final all = achievements;
    int doneIn(String? c) => all.where((a) => (c == null || a.cat == c) && q.achDone.contains(a.id)).length;
    int total(String? c) => all.where((a) => c == null || a.cat == c).length;
    final chips = <(String?, String)>[
      (null, t.hnAll('${doneIn(null)}', '${total(null)}')),
      for (final c in achCategories) (c, c == cat ? t.hnCatCount(_catName(t, c), '${doneIn(c)}', '${total(c)}') : _catName(t, c)),
    ];
    final shown = [for (final a in all) if (cat == 'all' || a.cat == cat) a];
    // order: ready to claim, then in progress (furthest first), then claimed
    double frac(AchDef a) {
      final (v, tg) = sim.achProgress(a);
      return tg <= 0 ? 0 : (v / tg).clamp(0.0, 1.0);
    }
    final nextRealm = sim.questBestPos ~/ 9 + 1;
    int rank(AchDef a) => q.achClaimed.contains(a.id) ? 3 : q.achDone.contains(a.id) ? 0 : (_realmOf(a) ?? 0) > nextRealm ? 2 : 1;
    final fr = {for (final a in shown) a.id: frac(a)};
    final order = {for (final (i, a) in shown.indexed) a.id: i}; // List.sort is not stable: the table order breaks ties
    final sorted = [...shown]..sort((a, b) {
        final r = rank(a).compareTo(rank(b));
        if (r != 0) return r;
        final f = rank(a) == 1 ? fr[b.id]!.compareTo(fr[a.id]!) : 0;
        return f != 0 ? f : order[a.id]!.compareTo(order[b.id]!);
      });
    final locked = !sim.achievementsUnlocked;
    return Stack(clipBehavior: Clip.none, children: [
      // categories
      Positioned(left: 12, top: 128, width: 366, height: 30, child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final (i, (c, label)) in chips.indexed) ...[
            if (i > 0) const SizedBox(width: 6),
            Pressable(
              sink: 0,
              semantics: label,
              onTap: () {
                g.audio.sfx('ui_tap');
                setState(() => cat = c ?? 'all');
              },
              child: _chip(label, (c ?? 'all') == cat),
            ),
          ],
          const SizedBox(width: 40),
        ]),
      )),
      Positioned(right: 0, top: 128, width: 40, height: 30, child: const IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Color(0x001E1016), Color(0xE61E1016)]))))),
      // rows
      Positioned(left: 0, top: 166, width: 390, height: 604, child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Column(children: [
          if (locked)
            Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: lockedCard(t.qsLockedHonours(unlockById('achievements').at), t.qsLockedNote)),
          for (final a in sorted) _row(t, a, locked),
        ]),
      )),
      // footer note
      Positioned(left: 18, top: 778, width: 354, child: Row(children: [
        KitImage(Art.ui('kit/controls/btn_info'), width: 24, height: 24),
        const SizedBox(width: 8),
        Expanded(child: Text(t.hnFooter, style: nunito(10.5, color: K.muted, height: 1.25))),
      ])),
    ]);
  }

  Widget _chip(String label, bool on) => Container(
        height: 26,
        padding: const EdgeInsets.fromLTRB(10, 3, 10, 0),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: on
              ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.gold1, K.gold2, K.gold3], stops: [0, .55, 1])
              : KGrad.roseV,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: on ? K.goldEdge : K.roseRim, width: 1.5),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)],
        ),
        child: on
            ? Text(label, maxLines: 1, style: baloo(11.5, color: const Color(0xFF4A2A08)))
            : St.thin(label, size: 11.5, color: K.muted),
      );

  Widget _row(L10n t, AchDef a, bool locked) {
    final q = sim.q;
    final done = q.achDone.contains(a.id), claimed = q.achClaimed.contains(a.id);
    final ready = done && !claimed && !locked;
    final (v, tg) = sim.achProgress(a);
    final realmIdx = _realmOf(a);
    final lockedRealm = !done && realmIdx != null && realmIdx > sim.questBestPos ~/ 9 + 1;
    final nextRealm = !done && realmIdx != null && realmIdx == sim.questBestPos ~/ 9 + 1;
    final kind = switch (a.kind) {
      'BREAKTHROUGH' => t.hnKindBreakthrough,
      'ONE-TIME' => t.hnKindOnce,
      'UNLOCK' => t.hnKindUnlock,
      _ => t.hnKindPermanent,
    };
    final isQi = a.fx.containsKey('qi') || a.fx.containsKey('maxQi');
    final bar = done ? BarTone.jade : isQi ? BarTone.qi : nextRealm || lockedRealm ? BarTone.violet : BarTone.gold;
    String ct;
    Color ctColor = K.goldEdge;
    if (claimed) {
      ct = t.hnActive(a.bonus);
      ctColor = K.qiText;
    } else if (done) {
      ct = t.hnDone;
    } else if ((nextRealm || lockedRealm) && a.needs != null) {
      ct = a.needs!;
      ctColor = K.hpText;
    } else {
      ct = a.id == 'closed_door_hermit' || a.id == 'iron_discipline'
          ? '${t.lfHours(v.toStringAsFixed(1))} / ${t.lfHours('${tg.round()}')}'
          : '${fmtNum(v.floorToDouble())} / ${fmtNum(tg)}';
    }
    final ringOff = !done && (nextRealm || lockedRealm);
    final medal = SizedBox(width: 60, height: 60, child: Stack(clipBehavior: Clip.none, children: [
      if (ringOff)
        Positioned(left: 2, top: 2, child: KitImage(Art.ui('kit/rewards/${a.ring}'), width: 56, height: 56))
      else
        Positioned.fill(child: KitImage(Art.ui('kit/rewards/${a.ring}'))),
      Positioned(left: 15, top: 15, width: 30, height: 30, child: KitImage(Art.ui(a.icon), dropShadow: const Offset(0, 1), dropColor: K.shadow50,
          filter: ringOff ? grayBright(.7, .75) : null)),
      if (a.hanzi != null)
        Positioned(left: 15, top: 15, width: 30, height: 30, child: Opacity(opacity: ringOff ? .6 : 1, child: Center(child: Text(stack2(a.hanzi!),
            textAlign: TextAlign.center, style: brush(12, color: K.goldEdge, height: .95).copyWith(shadows: const [Shadow(offset: Offset(0, 1), color: K.rose)]))))),
      if (ringOff) Positioned(left: 40, top: 33, child: KitImage(Art.ui('kit/map/lock_badge'), width: 26, height: 26)),
    ]));
    final card = SizedBox(width: 366, height: 78, child: Stack(clipBehavior: Clip.none, children: [
      if (ready) Positioned(left: -2, top: 0, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 2.6),
          child: const RadialGlow(width: 80, height: 80, colors: [Color(0x99FFE08A), Color(0x00FFE08A)]))))),
      Positioned.fill(child: FrameBox(ready ? Frame.cardSel : Frame.card, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: -4, top: -3, child: medal),
        Positioned(left: 66, top: 0, width: ready ? 150 : 180, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: St(a.name, size: 13.5))),
        Positioned(left: 66, top: 19, width: 192, child: Text(a.goal, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: nunito(11, color: K.muted, height: 1.2))),
        Positioned(left: 66, top: 38, width: 140, child: KitBar(done ? 1 : (tg <= 0 ? 0 : (v / tg).clamp(0.0, 1.0)), tone: bar, height: 9)),
        // a long "needs" line ("Nascent Pill + Tribulation II") shrinks to the card's right rim instead of touching it
        Positioned(left: 212, right: ready ? 54 : 0, top: 36, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: St.thin(ct, size: 10.5, color: ctColor))),
        if (!claimed)
          Positioned(right: ready ? 54 : 0, top: 4, child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            St(a.bonus, size: 15, color: a.kind == 'BREAKTHROUGH' ? K.goldEdge : K.qiText),
            const SizedBox(height: 3),
            St.thin(kind, size: 9.5, color: K.dim, spacing: .8),
          ])),
        if (ready)
          Positioned(right: -2, top: 6, child: actButton(true, () => widget.vm.claimed(_claim(a.id)), t.hnClaimLabel(a.bonus), size: 46)),
      ]))),
    ]));
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(width: 390, height: 78, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 12, top: 0, child: Opacity(opacity: claimed ? .66 : 1, child: card)),
        if (claimed) Positioned(left: 290, top: 8, child: claimedStamp(88, 55)),
      ])),
    );
  }

  QuestGrant _claim(String id) {
    late QuestGrant r;
    g.act((sm) => r = sm.claimAchievement(id));
    return r;
  }

  int? _realmOf(AchDef a) => const {
        'first_breath': 1, 'boundless_sea': 2, 'foundation_laid': 3, 'golden_core': 4, 'nascent_soul': 5, 'soul_forged': 6,
        'beyond_void': 7, 'mahayana': 8, 'on_the_brink': 9,
      }[a.id];
}
