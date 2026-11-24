// F54 Quests: a port of design/screens/F54_Quests.dc.html (390 x 844) and the shell of the Quests
// screen: the sect courtyard dimmed, drifting petals, the 任务 header with the reset chip, the text
// tabs Daily · Weekly · Path · Honours with badges. Daily (the board): the Daily Merit track (jade
// chest at 3/5, gold chest at 5/5, Reroll · 1 free), five quest rows (icon, name, bar, count, reward
// slots, › go / ✓ claim; claimed rows grey out under the red stamp), the Weekly Chest row, the Path
// card on parchment and Claim all. Weekly and Path are built from the same parts (no boards of their
// own); Honours is F55 (f55_achievements.dart). Rules: core sim/quests.dart.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/ads.dart';
import '../kit/kit.dart';
import '../vm/quests_vm.dart';
import 'f55_achievements.dart';
import 'play_common.dart';

enum QuestTab { daily, weekly, path, honours }

const _gCheck = GlyphDef(strokes: ['M5 12l5 5 9-10'], width: 3.6);
const _gGo = GlyphDef(strokes: ['M9 5l7 7-7 7'], width: 3.4);
const _gClock = GlyphDef(strokes: ['M12 5a8 8 0 1 0 0 16a8 8 0 1 0 0-16z', 'M12 9v4l3 2M9 3h6'], width: 2.6);
const _gReroll = GlyphDef(strokes: ['M4 12a8 8 0 0 1 13.7-5.6L20 8M20 3v5h-5M20 12a8 8 0 0 1-13.7 5.6L4 16M4 21v-5h5'], width: 2.6);
const _gCheckNode = GlyphDef(strokes: ['M5 12l5 5 9-10'], width: 3.5);

class F54Quests extends StatefulWidget {
  final GameController g;
  final QuestTab tab;
  const F54Quests(this.g, {super.key, this.tab = QuestTab.daily});
  @override
  State<F54Quests> createState() => _F54QuestsState();
}

class _F54QuestsState extends State<F54Quests> {
  late QuestTab tab = widget.tab;
  bool rerollMode = false;
  GameController get g => widget.g;
  Sim get sim => g.sim;

  @override
  void initState() {
    super.initState();
    sim.questRoll();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return ListenableBuilder(
      listenable: g,
      builder: (context, _) {
        final vm = QuestsVm(g, t);
        return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
          ...questBackdrop(),
          ..._header(context, t),
          Positioned(left: 8, top: 78, width: 374, child: _tabs(t)),
          ...switch (tab) {
            QuestTab.daily => _daily(context, t, vm),
            QuestTab.weekly => _weekly(context, t, vm),
            QuestTab.path => _path(context, t, vm),
            QuestTab.honours => [Positioned.fill(child: F55Honours(g, vm))],
          },
          toastLane(g, top: 150),
        ]));
      },
    );
  }

  // ------------------------------------------------------------------ chrome
  List<Widget> _header(BuildContext context, L10n t) => [
        Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => questBack(context, g), semantics: t.lfBack)),
        const Positioned(left: 60, top: 11, child: Seal('任务', size: 42, fontSize: 16.5)),
        Positioned(left: 112, top: 22, child: St(t.qsTitle, size: 21)),
        if (tab == QuestTab.honours)
          Positioned(right: 12, top: 14, child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            St(t.hnQiTotal('${(sim.achQiBonus * 100).round()}'), size: 15, color: K.qiText),
            const SizedBox(height: 2),
            St.thin(t.hnFromAch, size: 9.5, color: K.muted, spacing: .8),
          ]))
        else
          // the login calendar button (F72, board F54) left of the reset chip
          Positioned(right: 12, top: 10, height: 44, child: Row(mainAxisSize: MainAxisSize.min, children: [
            _loginButton(t),
            const SizedBox(width: 8),
            headerChip(const Glyph(_gClock, size: 13, color: K.goldEdge),
                t.qsResetsIn(fmtQuestLeft(t, tab == QuestTab.weekly ? sim.secondsToWeeklyReset : sim.secondsToDailyReset))),
          ])),
      ];

  /// `.rbtn` with the daily card: opens the login calendar (F72); the badge says today's gift is ready.
  Widget _loginButton(L10n t) {
    final ready = sim.loginClaimable;
    return Pressable(
      semantics: ready ? t.lgReady : t.lgDialog,
      onTap: () {
        if (!g.modals.isOpen('F72')) g.modals.open('F72');
        sim.markLoginShown();
        g.act((_) {});
      },
      child: SizedBox(width: 44, height: 44, child: Stack(clipBehavior: Clip.none, children: [
        Medallion(size: 44, child: KitImage(Art.ui('kit/rewards/daily_card'), width: 30, height: 30)),
        if (ready) const Positioned(right: -6, top: -5, child: KitBadge('!')),
      ])),
    );
  }

  Widget _tabs(L10n t) {
    final q = sim.q;
    final daily = q.daily.where((x) => x.claimable).length + (sim.merit3Ready ? 1 : 0) + (sim.merit5Ready ? 1 : 0);
    final weekly = q.weekly.where((x) => x.claimable).length + sim.weeklyTiersReady.length;
    final path = sim.pathClaimable.length + pathChapters.where(sim.chapterReady).length;
    final hon = sim.achievementsUnlocked ? sim.achClaimable.length : 0;
    String? b(int n) => n > 0 ? '$n' : null;
    final tabs = [
      (QuestTab.daily, t.qsTabDaily, b(daily)),
      (QuestTab.weekly, t.qsTabWeekly, b(weekly)),
      (QuestTab.path, t.qsTabPath, path > 0 ? '!' : null),
      (QuestTab.honours, t.qsTabHonours, b(hon)),
    ];
    return Row(children: [
      for (final (i, (k, label, badge)) in tabs.indexed) ...[
        if (i > 0) const SizedBox(width: 4),
        Expanded(child: Pressable(
          sink: 0,
          semantics: label,
          onTap: () {
            g.audio.sfx('ui_tap');
            setState(() {
              tab = k;
              rerollMode = false;
            });
          },
          child: Opacity(
            opacity: k == tab ? 1 : .8,
            child: Stack(clipBehavior: Clip.none, children: [
              FrameBox(k == tab ? Frame.tabOn : Frame.tab, height: 40, padding: const EdgeInsets.only(bottom: 9),
                  child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: St(label, size: 13)))),
              // .bdg on the tab's top-right corner, lifted 7 px so a long label ("Honours") is not covered by it
              if (badge != null) Positioned(right: 3, top: -6, child: KitBadge(badge))
            ]),
          ),
        )),
      ],
    ]);
  }

  // ------------------------------------------------------------------ Daily (the board)
  List<Widget> _daily(BuildContext context, L10n t, QuestsVm vm) {
    if (!sim.dailyQuestsUnlocked) {
      return [
        Positioned(left: 12, top: 126, width: 366, child: lockedCard(t.qsLockedDaily(unlockById('daily_quests').at), null)),
        ..._pathCard(t, vm),
      ];
    }
    final q = sim.q;
    return [
      Positioned(left: 12, top: 126, width: 366, height: 110, child: _merit(t)),
      for (final (i, x) in q.daily.indexed) ...questRow(vm, x, 246 + 74.0 * i, onGo: () => _goOrReroll(context, t, vm, i, x),
          onClaim: () => vm.claimed(g.sim.claimDaily(i)), reroll: rerollMode),
      Positioned(left: 12, top: 616, width: 366, height: 60, child: _weeklyChestRow(t, vm)),
      ..._pathCard(t, vm),
      ..._claimAll(t, vm),
    ];
  }

  void _goOrReroll(BuildContext context, L10n t, QuestsVm vm, int i, QuestSlot x) async {
    if (!rerollMode) return vm.go(vm.questDef(x.id).go);
    final free = sim.rerollsLeft > 0;
    if (!free) {
      final earned = sim.adsInstant || await Ads.current.show('quest_reroll');
      if (!earned) return;
    }
    g.act((sm) => sm.rerollDaily(i, ad: !free), sfx: 'ui_tap');
    setState(() => rerollMode = false);
  }

  Widget _merit(L10n t) {
    final n = sim.dailyDoneCount;
    final ready3 = sim.merit3Ready, ready5 = sim.merit5Ready;
    final q = sim.q;
    const fills = [0.0, .04, .26, .56, .73, 1.0];
    final rerollLabel = sim.rerollsLeft > 0 ? t.qsRerollFree('${sim.rerollsLeft}') : sim.adRerollLeft ? t.qsRerollAd : t.qsRerollNone;
    final canReroll = sim.rerollsLeft > 0 || sim.adRerollLeft;
    Widget node(double left, bool on) => Positioned(left: left, top: 12, child: Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: K.rose, width: 2),
            gradient: on
                ? const RadialGradient(center: Alignment(-.24, -.44), radius: .9, colors: [K.jade1, K.jade2, K.jade3], stops: [0, .55, 1])
                : const RadialGradient(center: Alignment(-.24, -.44), radius: .9, colors: [Color(0xFF8A6A50), Color(0xFF4A2A16)]),
          ),
          child: on ? const Glyph(_gCheckNode, size: 12, color: K.white) : null,
        ));
    return FrameBox(Frame.card, child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 0, top: 0, child: St(t.qsDailyMerit, size: 14)),
      Positioned(left: 92, top: 2, child: St.thin(t.qsMeritDone('$n', '$dailyQuestCount'), size: 11.5, color: K.jade1)),
      Positioned(right: -2, top: -2, child: BtnBox(
        tone: BtnTone.dark,
        width: 104,
        height: 34,
        side: 14,
        semantics: rerollLabel,
        onTap: canReroll
            ? () {
                setState(() => rerollMode = !rerollMode);
                toastQuest(g, rerollMode ? t.qsRerollPick : t.qsRerollCancel);
              }
            : null,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Glyph(_gReroll, size: 13, color: rerollMode ? K.jade1 : K.goldEdge),
          const SizedBox(width: 4),
          St.thin(rerollLabel, size: 11.5, color: rerollMode ? K.jade1 : K.white),
        ]),
      )),
      // the track: a rail with 5 beads, chests at 3 and 5
      Positioned(left: 4, top: 37, width: 290, height: 44, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 8, right: 8, top: 19, height: 14, child: Container(
          decoration: BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(6), border: Border.all(color: K.goldRim, width: 2),
              boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
          child: ClipRRect(borderRadius: BorderRadius.circular(4), child: Align(alignment: Alignment.centerLeft,
              child: FractionallySizedBox(widthFactor: fills[n.clamp(0, 5)], heightFactor: 1,
                  child: const DecoratedBox(decoration: BoxDecoration(gradient: KGrad.jadeBar))))),
        )),
        node(8, n >= 1),
        node(68, n >= 2),
        if (ready3) Positioned(left: 112, top: -6, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
            child: const RadialGlow(width: 56, height: 56, colors: [Color(0xBF9AFFD8), Color(0x009AFFD8)]))))),
        Positioned(left: 120, top: 0, child: _chest(t, 'chest_jade', 44, ready3, q.merit3, n >= meritChestAt, () => _openMerit(t, meritChestAt),
            t.qsOpenChest3)),
        node(196, n >= 4),
        if (ready5) Positioned(left: 242, top: -8, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
            child: const RadialGlow(width: 56, height: 56, colors: [Color(0xBFFFE08A), Color(0x00FFE08A)]))))),
        Positioned(left: 244, top: -4, child: _chest(t, 'chest_gold', 52, ready5, q.merit5, n >= dailyQuestCount,
            () => _openMerit(t, dailyQuestCount), t.qsOpenChest5)),
      ])),
      Positioned(left: 124, top: 80, width: 44, child: St.thin(ready3 ? t.qsOpen : q.merit3 ? '' : t.qsMerit3, size: 10,
          color: ready3 ? K.jade1 : K.muted, align: TextAlign.center)),
      Positioned(right: 20, top: 80, child: St.thin(ready5 ? t.qsOpen : t.qsMerit5('$meritChest5Jade'), size: 10,
          color: ready5 ? K.jade1 : K.goldEdge)),
    ]));
  }

  Widget _chest(L10n t, String art, double size, bool ready, bool opened, bool reached, VoidCallback onTap, String label) {
    final still = KitImage(Art.ui('kit/rewards/${opened ? '${art}_open' : art}'), width: size, height: size,
        dropShadow: const Offset(0, 2), dropColor: K.shadow50, opacity: ready || opened ? 1 : .9);
    final img = ready ? Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm)), child: still)) : still;
    return Pressable(
      onTap: ready ? onTap : null,
      semantics: label,
      child: SizedBox(width: size, height: size, child: Stack(clipBehavior: Clip.none, children: [
        img,
        if (!reached && !opened) Positioned(right: -4, bottom: 0, child: KitImage(Art.ui('kit/map/lock_badge'), width: 20, height: 20)),
      ])),
    );
  }

  void _openMerit(L10n t, int at) {
    final vm = QuestsVm(g, t);
    late QuestGrant gr;
    g.act((sm) => gr = sm.openMerit(at));
    vm.claimed(gr);
  }

  Widget _weeklyChestRow(L10n t, QuestsVm vm) {
    final q = sim.q;
    final ready = sim.weeklyTiersReady;
    final next = sim.nextWeeklyTier;
    String nextLine() {
      if (ready.isNotEmpty) return t.qsWeeklyReady('${ready.first.points}');
      if (next == null) return t.qsWeeklyAll;
      final r = vm.slots(sim.weeklyTierReward(next));
      return t.qsWeeklyNext('${next.points}', r.map((x) => x.name).join(' + '));
    }
    return Pressable(
      sink: ready.isEmpty ? 0 : 2,
      onTap: ready.isEmpty ? () => setState(() => tab = QuestTab.weekly) : () => vm.claimed(_act((sm) => sm.claimWeeklyChest(ready.first.points))),
      semantics: t.qsWeeklyChest,
      child: FrameBox(ready.isEmpty ? Frame.card : Frame.cardSel, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: -4, top: -4, child: KitImage(Art.ui('kit/rewards/chest_gold'), width: 44, height: 44, dropShadow: const Offset(0, 2),
            dropColor: K.shadow)),
        Positioned(left: 48, top: 0, child: Row(children: [
          St(t.qsWeeklyChest, size: 13),
          St(' ${q.weekPts} / $weeklyChestMax', size: 13, color: K.goldEdge),
        ])),
        Positioned(left: 48, top: 20, width: 294, child: Text(nextLine(), maxLines: 1, overflow: TextOverflow.ellipsis,
            style: nunito(10.5, color: K.muted, height: 1.2))),
        Positioned(right: 0, top: 4, width: 100, child: KitBar(q.weekPts / weeklyChestMax, height: 10)),
      ])),
    );
  }

  QuestGrant _act(QuestGrant Function(Sim) f) {
    late QuestGrant r;
    g.act((sm) => r = f(sm));
    return r;
  }

  List<Widget> _pathCard(L10n t, QuestsVm vm) {
    final c = sim.pathChapter;
    final cur = sim.pathCurrent;
    final steps = c == null ? const <(String, PathStep)>[] : sim.pathSteps(c);
    final idx = cur == null ? steps.length : steps.indexWhere((e) => e.$1 == cur.$1) + 1;
    return [
      Positioned(left: 12, top: 686, width: 366, height: 82, child: Pressable(
        sink: 0,
        semantics: t.qsTabPath,
        onTap: () {
          g.audio.sfx('ui_tap');
          setState(() => tab = QuestTab.path);
        },
        child: KitParchment(child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: -6, top: 0, child: KitImage(Art.ui('kit/rewards/quest_story'), width: 40, height: 40, dropShadow: const Offset(0, 2),
              dropColor: const Color(0x59140804))),
          Positioned(left: 42, top: -2, child: Text((c == null ? t.qsPathDone : t.qsPathLabel('${c.n}', '$idx', '${steps.length}')).toUpperCase(),
              style: lbl(color: K.sealPaper))),
          Positioned(left: 42, top: 14, width: 230, child: Text(cur == null ? t.qsPathDoneLine : vm.stepText(cur.$2), maxLines: 1,
              overflow: TextOverflow.ellipsis, style: baloo(14.5, color: K.ink))),
          if (c != null)
            Positioned(left: 42, top: 36, width: 214, child: Row(children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) const SizedBox(width: 3),
                Expanded(child: Container(height: 7, decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: K.rose, width: 1.5),
                  color: i < idx ? null : const Color(0xFFE2D2AE),
                  gradient: i < idx ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Color(0xFFFF9A7A), K.lac2]) : null,
                ))),
              ],
            ])),
          Positioned(right: 54, top: -6, child: PaperSeal(c?.seal ?? '飞升', size: 32)),
        ])),
      )),
    ];
  }

  List<Widget> _claimAll(L10n t, QuestsVm vm) {
    final n = sim.questClaimableCount;
    return [
      Positioned(left: 95, top: 784, child: BtnBox(
        tone: n > 0 ? BtnTone.gold : BtnTone.off,
        width: 200,
        height: 50,
        semantics: t.qsClaimAll,
        onTap: n > 0 ? () => vm.claimed(_act((sm) => sm.claimAllQuests())) : null,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          St(t.qsClaimAll, size: 16, color: n > 0 ? K.white : K.muted),
          if (n > 0) ...[const SizedBox(width: 6), countPill('$n')],
        ]),
      )),
    ];
  }

  // ------------------------------------------------------------------ Weekly
  List<Widget> _weekly(BuildContext context, L10n t, QuestsVm vm) {
    if (!sim.dailyQuestsUnlocked) {
      return [Positioned(left: 12, top: 126, width: 366, child: lockedCard(t.qsLockedDaily(unlockById('daily_quests').at), null)), ..._pathCard(t, vm)];
    }
    final q = sim.q;
    var y = 126.0;
    final out = <Widget>[];
    for (final (i, x) in q.weekly.indexed) {
      out.addAll(questRow(vm, x, y, onGo: () => vm.go(vm.questDef(x.id).go), onClaim: () => vm.claimed(g.sim.claimWeekly(i))));
      y += 74;
    }
    out.add(Positioned(left: 12, top: y, width: 366, height: 60, child: _weeklyChestRow(t, vm)));
    y += 70;
    for (final tier in weeklyChestTiers) {
      final got = q.weekClaimed.contains(tier.points), reached = q.weekPts >= tier.points;
      final slots = vm.slots(sim.weeklyTierReward(tier));
      out.add(Positioned(left: 12, top: y, width: 366, height: 60, child: Opacity(opacity: got ? .62 : 1, child: FrameBox(
        reached && !got ? Frame.cardSel : Frame.card,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: -4, top: -4, child: KitImage(Art.ui('kit/rewards/${got ? 'chest_gold_open' : 'chest_gold'}'), width: 40, height: 40,
              filter: reached ? null : grayBright(.6, .8))),
          Positioned(left: 44, top: 6, child: St(t.qsChestTier('${tier.points}'), size: 13, color: reached ? K.goldEdge : K.muted)),
          Positioned(left: 110, top: 1, child: Row(children: [
            for (final (k, sl) in slots.indexed) ...[if (k > 0) const SizedBox(width: 6), rewardSlot(sl, 34)],
          ])),
          if (reached && !got)
            Positioned(right: -1, top: -5, child: actButton(true, () => vm.claimed(_act((sm) => sm.claimWeeklyChest(tier.points))), t.qsClaim))
          else if (!reached)
            Positioned(right: 6, top: 4, child: KitImage(Art.ui('kit/map/lock_badge'), width: 26, height: 26)),
        ]),
      ))));
      if (got) out.add(Positioned(left: 290, top: y + 2, child: claimedStamp(80, 50)));
      y += 66;
    }
    return [...out, ..._claimAll(t, vm)];
  }

  // ------------------------------------------------------------------ Path
  List<Widget> _path(BuildContext context, L10n t, QuestsVm vm) {
    final c = sim.pathChapter ?? pathChapters.last;
    final steps = sim.pathSteps(c);
    final cur = sim.pathCurrent;
    final rewards = vm.slots(sim.chapterRewardPreview(c));
    final ready = sim.chapterReady(c);
    final rows = <Widget>[];
    for (final (key, st) in steps) {
      final done = sim.q.pathDone.contains(key), claimed = sim.q.pathClaimed.contains(key);
      final isCur = cur?.$1 == key;
      final (v, tg) = sim.pathProgress(st);
      // only finished steps (in order) can be claimed: a later step whose condition already holds waits its turn
      final slot = QuestSlot(key, tg.ceil(), {'jade': pathStepJade.toDouble()}, p: done ? tg : math.min(v, tg - 1e-6), claimed: claimed);
      rows.add(SizedBox(height: 74, child: Stack(clipBehavior: Clip.none, children: [
        ...questRow(vm, slot, 0, name: vm.stepText(st), icon: vm.stepIcon(st), onGo: isCur ? vm.stepGo(st) : null,
            onClaim: () => vm.claimed(_act((sm) => sm.claimPathStep(key))), dimmed: !done && !isCur,
            count: tg <= 1 && !done ? '' : '${fmtCount(done ? tg : v.floorToDouble())} / ${fmtCount(tg)}'),
      ])));
    }
    // the chapter's story beat: its opening while it runs, its close once every step is done
    final story = steps.every((e) => sim.q.pathDone.contains(e.$1)) ? c.outro : c.intro;
    return [
      // chapter header on parchment: the chapter, its story beat, the step and chapter rewards
      Positioned(left: 12, top: 126, width: 366, height: 124, child: KitParchment(child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 0, top: -4, right: 48, child: Text(t.qsChapter('${c.n}', c.name).toUpperCase(), maxLines: 1,
            overflow: TextOverflow.ellipsis, style: lbl(color: K.sealPaper))),
        if (story.isNotEmpty)
          Positioned(left: 0, top: 12, right: 46, child: Text(story, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: nunito(11, color: K.ink, height: 1.3).copyWith(fontStyle: FontStyle.italic))),
        Positioned(left: 0, top: 48, width: 250, child: Text(t.qsStepReward('$pathStepJade'), style: baloo(12.5, color: K.ink2))),
        Positioned(left: 0, top: 68, child: Text(t.qsChapterReward.toUpperCase(), style: lbl(color: K.ink2, size: 9.5))),
        Positioned(left: 110, top: 62, child: Row(children: [
          for (final (k, sl) in rewards.indexed) ...[if (k > 0) const SizedBox(width: 6), rewardSlot(sl, 30)],
        ])),
        Positioned(right: 0, top: -8, child: PaperSeal(c.seal, size: 40)),
        if (ready)
          Positioned(right: 0, top: 54, child: actButton(true, () => vm.claimed(_act((sm) => sm.claimChapter(c.n))), t.qsClaim)),
      ]))),
      Positioned(left: 0, top: 260, width: 390, height: 512, child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(children: rows),
      )),
      ..._claimAll(t, vm),
    ];
  }
}

// ==================================================================== shared parts (F54-F56, F68)
/// The sect courtyard, dimmed, with the header band, the bottom shade and three drifting petals.
List<Widget> questBackdrop({String bg = 'grounds/ground00b_village_courtyard', double dim = .6, double band = 150, double bottom = 120,
        double bottomAlpha = .85, bool petals = true}) =>
    [
      // full bleed past the stage on taller / wider phones (kit/bleed.dart)
      const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
      Positioned.fill(child: Bleed(child: KitImage(Art.bg(bg), fit: BoxFit.cover, alignment: Alignment.topCenter))),
      Positioned.fill(child: IgnorePointer(child: Bleed(child: ColoredBox(color: Color.fromRGBO(30, 16, 22, dim))))),
      Positioned(left: 0, right: 0, top: 0, height: band, child: const IgnorePointer(child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xE6100608), Color(0x8C100608), Color(0x00100608)], stops: [0, .55, 1])))))),
      Positioned(left: 0, right: 0, bottom: 0, height: bottom, child: IgnorePointer(child: EdgeBand.bottom(outer: Color.fromRGBO(26, 8, 4, bottomAlpha), child: DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [const Color(0x001A0804), Color.fromRGBO(26, 8, 4, bottomAlpha)])))))),
      // a faint drift of motes behind the content (kit/ambient.dart)
      const Positioned.fill(child: Bleed(child: AmbientMotes())),
      if (petals)
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < 3; i++)
                Builder(builder: (_) {
                  const px = <double>[330.0, 362, 300], py = <double>[130.0, 90, 160];
                  final d = Kf.drift(tm, 9, i * 3.0);
                  return Positioned(left: px[i] + d.d.dx * .75, top: py[i] + d.d.dy * .92, child: Opacity(opacity: d.opacity.clamp(0.0, 1.0),
                      child: Transform.rotate(angle: d.angle, child: Container(width: 9, height: 6, decoration: const BoxDecoration(color: Color(0xFFF7B6C8),
                          borderRadius: BorderRadius.only(topLeft: Radius.elliptical(5.4, 3.6), bottomRight: Radius.elliptical(5.4, 3.6)))))));
                }),
            ])))),
    ];

/// Back from a quest screen: pop, or the Hub when opened directly.
void questBack(BuildContext context, GameController g) {
  g.audio.sfx('ui_tap');
  if (g.router?.canPop() ?? false) {
    g.router!.pop();
  } else {
    g.router?.go('/');
  }
}

void toastQuest(GameController g, String text) => g.act((sm) => sm.notice('info', text), sfx: 'ui_tap');

/// The header's right chip (`.chip.st.thin`, padding 4 9 3, 11.5 px, gold).
Widget headerChip(Widget lead, String text) => Container(
      padding: const EdgeInsets.fromLTRB(9, 3.5, 9, 3.5),
      decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
      child: Row(mainAxisSize: MainAxisSize.min, children: [lead, const SizedBox(width: 5), St.thin(text, size: 11.5, color: K.goldEdge)]),
    );

/// The red count pill inside Claim all.
Widget countPill(String n, {double size = 12}) => Container(
      constraints: const BoxConstraints(minWidth: 22),
      padding: const EdgeInsets.fromLTRB(7, 1.5, 7, 1.5),
      decoration: BoxDecoration(gradient: KGrad.badge, borderRadius: BorderRadius.circular(9), border: Border.all(color: K.white, width: 2),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
      child: St(n, size: size, color: K.gold1, align: TextAlign.center),
    );

/// The red "claimed" stamp (rotated -8deg).
Widget claimedStamp(double w, double h) => IgnorePointer(child: Transform.rotate(angle: -8 * math.pi / 180,
    child: KitImage(Art.ui('kit/rewards/stamp_claimed'), width: w, height: h, dropShadow: const Offset(0, 2), dropColor: K.shadow50)));

/// One reward slot (`.slot` 34 px with the `.n` chip at 9.5 px).
Widget rewardSlot(RewardSlot s, double size, {double font = 9.5}) => SizedBox(width: size, height: size, child: Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: KitImage(rarityFrame(s.rarity))),
      Positioned(left: size * .17, top: size * .17, width: size * .66, height: size * .66, child: KitImage(Art.ui(s.icon))),
      if (s.count.isNotEmpty)
        Positioned(right: -5, bottom: -5, child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(color: K.rose, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5)),
          child: Text(s.count, style: baloo(font, color: K.cream, height: 13 / font)),
        )),
    ]));

/// The round › (go) or ✓ (claim) button of a quest row (44 px).
Widget actButton(bool claim, VoidCallback? onTap, String label, {double size = 44, GlyphDef? glyph}) {
  final w = Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: K.rose, width: 2.5),
      gradient: claim
          ? const RadialGradient(center: Alignment(-.24, -.44), radius: .9, colors: [K.jade1, K.jade2, K.jade3], stops: [0, .55, 1])
          : const RadialGradient(center: Alignment(-.24, -.44), radius: .9, colors: [Color(0xFF8A4A26), K.rose1, K.rose], stops: [0, .55, 1]),
      boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 3))],
    ),
    child: Stack(fit: StackFit.expand, alignment: Alignment.center, children: [
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle,
          border: Border.all(color: claim ? const Color(0xE6FFF6C8) : const Color(0xFFD6A443), width: 2)))),
      Center(child: Glyph(glyph ?? (claim ? _gCheck : _gGo), size: claim ? 24 : 22, color: claim ? K.white : K.goldEdge)),
    ]),
  );
  final btn = claim
      ? Looping(builder: (c, tm) => DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: K.jade2.withValues(alpha: .6 + .4 * Kf.wave(tm, 1.6)), blurRadius: 6 + 10 * Kf.wave(tm, 1.6))]),
          child: w))
      : w;
  return Pressable(onTap: onTap, semantics: label, child: btn);
}

/// A quest row (`.card.q`, 366 x 66 at [top]): icon, name, bar + count, reward slots, › or ✓; claimed rows
/// grey out under the red stamp. Also used for weekly quests and Path steps.
List<Widget> questRow(QuestsVm vm, QuestSlot x, double top,
    {VoidCallback? onGo, VoidCallback? onClaim, bool reroll = false, String? name, String? icon, bool dimmed = false, String? count}) {
  final t = vm.t;
  final def = name == null ? vm.questDef(x.id) : null;
  final nm = name ?? vm.dailyName(x.id, x.target);
  final ic = icon ?? def!.icon;
  final frac = x.target <= 0 ? 0.0 : (x.p / x.target).clamp(0.0, 1.0);
  final tone = x.done ? BarTone.jade : (def?.track == 'boss' ? BarTone.hp : BarTone.gold);
  final slots = vm.slots(x.reward);
  final three = slots.length >= 3; // the weekly tap quest: a shorter bar, 30 px slots
  final goTarget = def?.go ?? '';
  final canGo = onGo != null && (reroll || goTarget != 'none');
  return [
    Positioned(left: 12, top: top, width: 366, height: 66, child: Opacity(
      opacity: x.claimed ? .62 : dimmed ? .7 : 1,
      child: FrameBox(Frame.card, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: -2, top: 0, child: KitImage(Art.ui(ic), width: 42, height: 42, dropShadow: const Offset(0, 2), dropColor: K.shadow)),
        Positioned(left: 50, top: 1, width: three ? 146 : 175, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text(nm, maxLines: 1, style: nunito(12.5, weight: FontWeight.w800, height: 1.25)))),
        Positioned(left: 50, top: 24, width: three ? 88 : 118, child: KitBar(frac, tone: tone, height: 10)),
        Positioned(left: three ? 144 : 174, top: 21, child: St.thin(count ?? '${fmtCount(x.p.floorToDouble())} / ${fmtCount(x.target.toDouble())}',
            size: 11, color: K.goldEdge)),
        Positioned(left: three ? 198 : 228, top: three ? 4 : 2, child: Row(children: [
          for (final (i, s) in slots.indexed) ...[if (i > 0) SizedBox(width: three ? 3 : 6), rewardSlot(s, three ? 30 : 34)],
        ])),
        if (x.claimable)
          Positioned(right: -1, top: -1, child: actButton(true, onClaim, t.qsClaim))
        else if (!x.claimed && canGo)
          Positioned(right: -1, top: -1, child: actButton(false, onGo, t.qsGoTo(nm), glyph: reroll ? _gReroll : null)),
      ])),
    )),
    if (x.claimed) Positioned(left: 286, top: top + 2, child: claimedStamp(96, 60)),
  ];
}

/// A card that says a tab is not open yet (F54 before FE 1, F55 before GC 1).
Widget lockedCard(String title, String? sub) => FrameBox(Frame.card, height: sub == null ? 64 : 80, child: Row(children: [
      KitImage(Art.ui('kit/map/lock_badge'), width: 34, height: 34),
      const SizedBox(width: 10),
      Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        St(title, size: 14),
        if (sub != null) ...[const SizedBox(height: 4), Text(sub, style: nunito(10.5, color: K.muted, height: 1.2))],
      ])),
    ]));
