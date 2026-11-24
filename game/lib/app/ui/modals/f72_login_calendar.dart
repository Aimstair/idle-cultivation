// F72 Login calendar: a port of design/screens/F72A_LoginCalendar.dc.html (the Newcomer 7-day calendar),
// F72B (the Monthly 28-day calendar) and F72C (Monthly day 28: the egg-or-robe choice), drawn over the
// dimmed screen. Opens by itself once a day while a claim is open (ui/vm/onboarding.dart, after the
// offline return), and from the calendar button in the Quests header (F54). Claiming stamps today's cell,
// flies the rewards to their counters (F71A, QuestsVm.claimed) and closes the card. Rules: core
// sim/login.dart, rewards content/login.dart (11-Quests-Achievements §6).

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../screens/cosm_common.dart' show robeRewardIcon;
import '../screens/f50_shop.dart' show pulseGlow, sparks;
import '../vm/quests_vm.dart';
import 'modal_common.dart';
import 'modal_queue.dart';

const _gTick = GlyphDef(strokes: ['M5 12l5 5 9-10'], width: 4);

class F72LoginCalendar extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F72LoginCalendar(this.g, this.e, {super.key});

  Sim get sim => g.sim;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final vm = QuestsVm(g, t);
    final nc = sim.loginShowsNewcomer;
    final choice = !nc && sim.loginChoiceDue;
    final top = nc ? 122.0 : 112.0;
    final height = nc ? 616.0 : 620.0;
    final day = sim.loginDayNumber;
    final open = sim.loginClaimable;
    final String title, sub, line;
    if (nc) {
      title = t.lgNewcomerTitle;
      sub = t.lgNewcomerSub('$day');
      line = t.lgNewcomerLine;
    } else {
      title = t.lgMonthlyTitle;
      sub = t.lgMonthlySub('${open || day < monthlyLength ? sim.loginCycle : sim.loginCycle - 1}', '$day');
      line = choice ? t.lgChoiceLine(fmtCount(_jadeOf(monthlyDays[monthlyLength - 1]))) : t.lgMonthlyLine;
    }

    return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
      const ModalDim(Color(0xB3100608)),
      Positioned(left: 16, top: top, width: 358, height: height, child: Semantics(label: t.lgDialog, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 99, top: -104, child: pulseGlow(160, 160, const Color(0xCCFFE08A), period: 3)),
        Positioned(left: 89, top: -114, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 24),
            child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 180, height: 180, opacity: .85))))),
        Positioned.fill(child: KitWindow(width: 358, height: height, child: const SizedBox())),
        Positioned(left: 131, top: -66, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm)),
            child: KitImage(Art.ui('kit/rewards/chest_gold'), width: 96, height: 96, dropShadow: const Offset(0, 4), dropColor: K.shadow50))))),
        Positioned.fill(child: sparks(const [(120, -44, 0), (240, -54, .6), (236, -4, 1.2)])),
        Positioned(right: -6, top: -10, child: RoundButton(RoundKind.close, onTap: () => closeModal(g, e), semantics: t.mClose)),
        const Positioned(left: -8, top: -8, child: Seal('签到', size: 44, fontSize: 17)),
        Positioned(left: 39, top: 40, child: KitRibbon(title, width: 280, fontSize: 19)),
        Positioned(left: 8, right: 8, top: 98, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
            child: St.thin(sub, size: 10.5, color: K.hpText, spacing: 1)))),
        Positioned(left: 30, right: 30, top: 116, child: Text(line, textAlign: TextAlign.center, maxLines: 2,
            style: nunito(12, color: K.muted, height: 1.3))),
        if (nc) ..._newcomer(t, vm, day, open) else ..._monthly(t, vm, day, open, choice),
      ]))),
    ]));
  }

  static double _jadeOf(List<QReward> rs) => rs.where((r) => r.id == 'jade').fold(0.0, (a, r) => a + r.n);

  // ------------------------------------------------------------------ claim
  void _claim(L10n t, QuestsVm vm) {
    final pick = sim.loginChoiceDue ? (e.d['pick'] as String? ?? 'egg') : null;
    QuestGrant gr = QuestGrant.none;
    g.act((s) => gr = s.claimLogin(pick: pick));
    if (gr.isEmpty) return;
    vm.claimed(gr); // the ui_claim sound, the log line and the gains flying to their counters (F71A)
    g.saveSoon();
    // the stamp lands on today's cell (no pop under Reduce Motion), then the card closes
    e.d['stampedAt'] = DateTime.now().millisecondsSinceEpoch;
    Future.delayed(const Duration(milliseconds: 900), () {
      if (g.modals.entries.contains(e)) closeModal(g, e);
    });
  }

  Widget _button(L10n t, QuestsVm vm, int day, bool open, double top) => Positioned(left: 69, top: top, child: open
      ? BtnBox(width: 220, height: 54, onTap: () => _claim(t, vm), semantics: t.lgClaimDay('$day'), child: St(t.lgClaimDay('$day'), size: 19))
      : BtnBox(tone: BtnTone.off, width: 220, height: 54, child: St(t.lgNextIn(fmtQuestLeft(t, sim.secondsToDailyReset)), size: 16, color: K.muted)));

  Widget _foot(String text, double top) => Positioned(left: 20, right: 20, top: top, child: Text(text, textAlign: TextAlign.center, maxLines: 3,
      style: nunito(10.5, color: K.dim, height: 1.3)));

  /// A reward slot; a robe cosmetic (`cos_<id>`) draws its tinted robe.
  Widget _slot(QuestsVm vm, String key, double value, double size, {bool count = true}) {
    final x = vm.slots({key: value}).firstOrNull;
    if (x == null) return SizedBox(width: size, height: size);
    if (key.startsWith('cos_')) {
      return SizedBox(width: size, height: size, child: Stack(children: [
        Positioned.fill(child: KitImage(rarityFrame(x.rarity))),
        Positioned(left: size * .17, top: size * .17, child: robeRewardIcon(key.substring(4), size * .66)),
      ]));
    }
    final gear = key == 'boots_spirit' || key == 'jian_earth';
    return ItemSlot(rarity: x.rarity, icon: x.icon, size: size, count: count && !gear ? x.count : null);
  }

  Widget _stamp(double w, double h) => IgnorePointer(child: Transform.rotate(angle: -.21,
      child: KitImage(Art.ui('kit/rewards/stamp_claimed'), width: w, height: h, dropShadow: const Offset(0, 2), dropColor: K.shadow50)));

  /// The stamp landing on the cell just claimed (a short press-in; none under Reduce Motion).
  Widget _landing(Widget stamp) {
    final at = e.d['stampedAt'] as int?;
    if (at == null) return stamp;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (c, v, ch) => reduceMotion(c) ? ch! : Opacity(opacity: v.clamp(0, 1), child: Transform.scale(scale: 1.8 - .8 * v, child: ch)),
      child: stamp,
    );
  }

  Widget _todayGlow(double w, double h, double r) => IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
      child: Container(width: w, height: h, decoration: BoxDecoration(borderRadius: BorderRadius.circular(r),
          boxShadow: const [BoxShadow(color: Color(0xBF3FC79A), blurRadius: 14, spreadRadius: 4)])))));

  // ------------------------------------------------------------------ F72A Newcomer
  String _cardName(L10n t, QuestsVm vm, Map<String, double> m) {
    if (m.containsKey('stones') && m.length > 1) return t.lgStonesPills;
    final k = m.keys.first;
    return switch (k) {
      'jade' => t.lgJade,
      'insight' => t.lgInsight,
      'boots_spirit' => t.lgSpiritBoots,
      'jian_earth' => t.lgEarthJian,
      'stones' => t.mlStones,
      _ => vm.slots({k: m[k]!}).firstOrNull?.name ?? k,
    };
  }

  List<Widget> _newcomer(L10n t, QuestsVm vm, int day, bool open) {
    final days = sim.loginDays;
    final out = <Widget>[];
    for (final d in days.take(newcomerLength - 1)) {
      final i = d.day - 1;
      final x = 27.0 + (i % 3) * 104, y = 150.0 + (i ~/ 3) * 120;
      final today = d.today && open;
      final two = d.reward.length > 1;
      final size = two ? 40.0 : 52.0;
      final name = _cardName(t, vm, d.reward);
      if (today) out.add(Positioned(left: x, top: y, child: _todayGlow(96, 112, 14)));
      out.add(Positioned(left: x, top: y, width: 96, height: 112, child: Semantics(
        label: '${t.lgDay('${d.day}')}, $name${d.claimed ? ', ${t.lgClaimed}' : today ? ', ${t.lgToday}' : ''}',
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: FrameBox(today ? Frame.cardSel : Frame.card)),
          Positioned.fill(child: Opacity(opacity: d.claimed ? .42 : 1, child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 0, right: 0, top: 9, child: Center(child: St.thin(t.lgDay('${d.day}'), size: 12, color: K.goldEdge))),
            Positioned(left: 0, right: 0, top: two ? 34 : 28, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (final (j, en) in d.reward.entries.indexed) ...[
                if (j > 0) const SizedBox(width: 4),
                _slot(vm, en.key, en.value, size),
              ],
            ])),
            Positioned(left: 2, right: 2, top: 86, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
                child: St.thin(name, size: 10.5, color: today ? K.jade1 : K.cream)))),
          ]))),
          if (d.claimed) Positioned(left: 22, top: 36, child: _landingIf(d, _stamp(52, 36))),
          if (today) Positioned(left: 0, right: 0, top: -10, child: Center(child: _todayChip(t))),
        ]),
      )));
    }
    // day 7: the grand gift
    final d7 = days.last;
    final today7 = d7.today && open;
    out.add(Positioned(left: 27, top: 390, width: 304, height: 96, child: Semantics(
      label: '${t.lgDay('7')}, ${t.lgDay7Line(fmtCount(d7.reward['jade'] ?? 0))}${d7.claimed ? ', ${t.lgClaimed}' : ''}',
      child: Stack(clipBehavior: Clip.none, children: [
        if (today7) Positioned.fill(child: _todayGlow(304, 96, 14)),
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const RadialGradient(center: Alignment(-.4, -.2), radius: 1.2, colors: [Color(0xFF8A4A22), K.rose2, K.rose3], stops: [0, .7, 1]),
          border: Border.all(color: today7 ? const Color(0xFF9AFFD8) : K.gold2, width: 2.5),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5), BoxShadow(color: Color(0x8CFFD45A), blurRadius: 14)],
        ))),
        Positioned.fill(child: Opacity(opacity: d7.claimed ? .42 : 1, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 14, top: 12, child: St(t.lgDay('7'), size: 15, color: K.goldEdge)),
          Positioned(left: 14, top: 34, child: St.thin(t.lgGrandGift, size: 10, color: K.hpText, spacing: .8)),
          Positioned(left: 14, top: 52, width: 128, child: Text(t.lgDay7Line(fmtCount(d7.reward['jade'] ?? 0)), maxLines: 2,
              style: nunito(11, color: K.muted, height: 1.25))),
          Positioned(left: 150, top: 16, child: Row(children: [
            for (final (j, en) in d7.reward.entries.indexed) ...[
              if (j > 0) const SizedBox(width: 12),
              _slot(vm, en.key, en.value, 60),
            ],
          ])),
        ]))),
        if (d7.claimed) Positioned(left: 170, top: 26, child: _landingIf(d7, _stamp(64, 44))),
        if (today7) Positioned(left: 0, right: 0, top: -10, child: Center(child: _todayChip(t))),
      ]),
    )));
    out.add(_button(t, vm, day, open, 504));
    out.add(_foot(t.lgNewcomerFoot, 572));
    return out;
  }

  /// The landing animation only on the cell claimed just now.
  Widget _landingIf(LoginDay d, Widget stamp) => d.today && e.d['stampedAt'] != null ? _landing(stamp) : stamp;

  Widget _todayChip(L10n t) => Container(
        padding: const EdgeInsets.fromLTRB(8, 2, 8, 1),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3FC79A), Color(0xFF0E6A50)]),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: K.jade1, width: 1.5),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)],
        ),
        child: St.thin(t.lgToday, size: 10.5),
      );

  // ------------------------------------------------------------------ F72B / F72C Monthly
  List<Widget> _monthly(L10n t, QuestsVm vm, int day, bool open, bool choice) {
    final days = sim.loginDays;
    final out = <Widget>[];
    for (final d in days) {
      final i = d.day - 1;
      final x = 22.0 + (i % 7) * 45, y = 150.0 + (i ~/ 7) * 58;
      out.add(Positioned(left: x, top: y, child: _cell(t, vm, d, open)));
    }
    if (choice) {
      out.addAll(_choice(t, vm));
      out.add(_button(t, vm, day, open, 506));
      out.add(_foot(t.lgChoiceFoot, 572));
    } else {
      out.add(_todayCard(t, vm, day, open));
      out.add(_button(t, vm, day, open, 488));
      out.add(_foot(t.lgMonthlyFoot, 556));
    }
    return out;
  }

  Widget _cell(L10n t, QuestsVm vm, LoginDay d, bool open) {
    final today = d.today && open;
    final big = d.big;
    final pick = d.day == monthlyChoiceDay;
    final e1 = d.reward.entries.firstOrNull;
    final slot = e1 == null ? null : vm.slots({e1.key: e1.value}).firstOrNull;
    final border = today ? const Color(0xFF9AFFD8) : big ? K.gold2 : K.roseRim;
    final grad = today
        ? const RadialGradient(center: Alignment(0, -.24), colors: [Color(0xFF1E6A50), Color(0xFF0E3A2A)], stops: [0, .75])
        : big
            ? const RadialGradient(center: Alignment(0, -.24), colors: [Color(0xFF8A4A22), K.rose2], stops: [0, .72])
            : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF4A2412), K.rose3]);
    final shadows = [
      const BoxShadow(color: K.rose, spreadRadius: 1),
      if (big && !today) const BoxShadow(color: Color(0x99FFD45A), blurRadius: 9),
    ];
    final icon = big ? 29.0 : 25.0;
    Widget body = Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 4, top: 3, child: St.thin('${d.day}', size: 9, color: today ? K.jade1 : big ? K.goldEdge : K.muted)),
      if (pick) ...[
        Positioned(left: 3, top: 11, child: KitImage(Art.ui('items/materials/beast_egg'), width: 21, height: 21)),
        Positioned(left: 17, top: 17, child: robeRewardIcon(sim.loginRobeChoice ?? 'plum_blossom', 21)),
        Positioned(left: 0, right: 0, bottom: 3, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
            child: St.thin(t.lgPick, size: 9.5, color: K.goldEdge)))),
      ] else if (slot != null) ...[
        Positioned(left: (41 - icon) / 2, top: big ? 11 : 13, child: KitImage(Art.ui(slot.icon), width: icon, height: icon)),
        Positioned(left: 0, right: 0, bottom: 3, child: Center(child: St.thin(slot.count, size: 9.5))),
      ],
    ]);
    if (d.claimed) body = Opacity(opacity: .38, child: body);
    final w = SizedBox(width: 41, height: 52, child: Stack(clipBehavior: Clip.none, children: [
      if (today) Positioned.fill(child: _todayGlow(41, 52, 8)),
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: grad,
        border: Border.all(color: border, width: today ? 2.5 : big ? 2 : 1.5),
        boxShadow: shadows,
      ))),
      Positioned.fill(child: body),
      if (d.claimed) Positioned(left: 2, top: 13, child: _landingIf(d, _stamp(36, 25))),
    ]));
    return Semantics(label: '${t.lgDay('${d.day}')}${slot != null && !pick ? ', ${slot.name} ${slot.count}' : ''}'
        '${d.claimed ? ', ${t.lgClaimed}' : today ? ', ${t.lgToday}' : ''}', child: w);
  }

  Widget _todayCard(L10n t, QuestsVm vm, int day, bool open) {
    // after today's claim the card shows tomorrow
    final shown = open ? day : day % monthlyLength + 1;
    final reward = sim.resolveReward(monthlyDays[shown - 1]);
    final slots = vm.slots(reward);
    final name = [for (final s in slots) s.name.contains('×') ? s.name : '${s.name} ×${s.count}'].join(', ');
    final nextBig = ((shown - 1) ~/ 7 + 1) * 7;
    final String line;
    if (monthlyBigDay(shown)) {
      line = t.lgBigToday;
    } else {
      final r = vm.slots(sim.resolveReward(monthlyDays[nextBig - 1]));
      line = t.lgNextBig('$nextBig', [for (final s in r) s.name.contains('×') ? s.name : '${s.name} ×${s.count}'].join(', '));
    }
    final e1 = reward.entries.first;
    return Positioned(left: 20, top: 390, width: 318, height: 84, child: Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: FrameBox(open ? Frame.cardSel : Frame.card)),
      Positioned(left: 16, top: 16, child: _slot(vm, e1.key, e1.value, 52)),
      Positioned(left: 82, right: 12, top: 18, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
          child: St.thin(open ? t.lgTodayDay('$shown') : t.lgTomorrowDay('$shown'), size: 10, color: const Color(0xFF9AFFD8), spacing: .8))),
      Positioned(left: 82, right: 12, top: 32, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
          child: St(name, size: 15))),
      Positioned(left: 82, right: 12, top: 52, child: Text(line, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: nunito(10.5, color: K.muted, height: 1.2))),
    ]));
  }

  List<Widget> _choice(L10n t, QuestsVm vm) {
    final pick = e.d['pick'] as String? ?? 'egg';
    final egg = sim.loginEggChoice.entries.first;
    final robe = sim.loginRobeReward.entries.first;
    void choose(String p) {
      e.d['pick'] = p;
      g.act((_) {}, sfx: 'ui_tap');
    }

    Widget card(String id, MapEntry<String, double> r, double left) {
      final sel = pick == id;
      final x = vm.slots({r.key: r.value}).firstOrNull;
      final name = x == null ? '' : r.key == 'jade' ? t.mlJade(fmtCount(r.value)) : x.name;
      return Positioned(left: left, top: 388, width: 150, height: 104, child: Semantics(
        selected: sel,
        inMutuallyExclusiveGroup: true,
        label: name,
        child: Pressable(onTap: () => choose(id), sink: 2, child: Stack(clipBehavior: Clip.none, children: [
          if (sel) Positioned.fill(child: _todayGlow(150, 104, 14)),
          Positioned.fill(child: FrameBox(sel ? Frame.cardSel : Frame.card)),
          Positioned(left: 49, top: 8, child: _slot(vm, r.key, r.value, 52, count: r.key == 'jade')),
          Positioned(left: 6, right: 6, top: 68, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: St.thin(name, size: 11)))),
          if (sel) Positioned(right: -6, top: -6, child: Container(
            width: 26, height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(center: Alignment(-.24, -.4), colors: [Color(0xFF9AFFD8), Color(0xFF2FC49A), Color(0xFF0E6A50)], stops: [0, .55, 1]),
              border: Border.all(color: K.white, width: 2),
              boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)],
            ),
            child: const Glyph(_gTick, size: 14, color: K.white),
          )),
        ])),
      ));
    }

    return [
      Semantics(container: true, label: t.lgChoiceGroup, child: const SizedBox()),
      card('egg', egg, 20),
      Positioned(left: 171, top: 428, width: 16, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: St(t.lgOr, size: 13, color: K.goldEdge)))),
      card('robe', robe, 188),
    ];
  }
}
