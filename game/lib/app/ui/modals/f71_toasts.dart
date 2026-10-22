// F71 Toasts: a 1:1 port of the toast layer of design/screens/F71_Toasts.dc.html. Non-blocking and
// stacked over the Hub's centre column, never over the bottom actions: the level-up banner (chained
// breakthroughs merge into one), the contextual tip with one action, the loot / notice stack (oldest
// on top, fading) and the quest-complete toast.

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
import '../vm/quests_vm.dart' show questToastLine, questToastClaim;
import 'modal_queue.dart';

/// The lane over the activity screens (F01 Hub, F02 Train): all four toast types at their board places.
class F71ToastLane extends StatelessWidget {
  final GameController g;
  const F71ToastLane(this.g, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final q = g.modals;
    final banner = q.liveBanner;
    final tip = q.modal == null ? q.tip : null;
    final rows = <LaneRow>[
      ...q.liveRows,
      for (final x in g.liveToasts) LaneRow('notice', x.text, icon: x.kind),
    ];
    final shown = rows.length > 3 ? rows.sublist(rows.length - 3) : rows;
    // the quest toast shows for 8 s (fixtures without a time stay up)
    final qAt = q.quest?['at'] as int?;
    final quest = qAt != null && DateTime.now().millisecondsSinceEpoch - qAt > 8000 ? null : q.quest;
    return Stack(clipBehavior: Clip.none, children: [
      if (banner != null) Positioned(left: 38, top: 292, child: IgnorePointer(child: _Slide(at: banner.at, child: _banner(t, banner)))),
      if (tip != null) Positioned(left: 76, top: 176, child: _Pop(at: tip.at, child: _tip(t, tip))),
      if (shown.isNotEmpty)
        Positioned(left: 100, top: 371, width: 188, child: IgnorePointer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (i, r) in shown.indexed) ...[
            if (i > 0) const SizedBox(height: 5),
            Opacity(opacity: const [.55, .78, .92][i + 3 - shown.length], child: _row(r)),
          ],
        ]))),
      if (quest != null) Positioned(left: 60, top: 496, child: _quest(t, quest)),
    ]);
  }

  Widget _banner(L10n t, LevelBanner b) {
    final n = b.to - b.from;
    final title = b.body ? '${bodyStageAt(b.track).name} ${b.from} → ${b.to}' : '${realmAt(b.track).name} ${b.from} → ${b.to}';
    final detail = b.body
        ? t.toastTemperDetail('×${math.pow(1.06, n).toStringAsFixed(2)}')
        : t.toastBtDetail('×${math.pow(1.12, n).toStringAsFixed(2)}');
    return SizedBox(width: 314, height: 62, child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 28, right: 0, top: 6, height: 52, child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose, K.rose3], stops: [0, .7, 1]),
          borderRadius: BorderRadius.horizontal(left: Radius.circular(14), right: Radius.circular(26)),
          boxShadow: [BoxShadow(color: K.rose, spreadRadius: 2.5), BoxShadow(color: Color(0x80000000), blurRadius: 16, offset: Offset(0, 6))],
        ),
        child: Stack(children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(12), right: Radius.circular(24)),
              border: Border.all(color: const Color(0xFFD6A443), width: 2)))),
          Positioned(left: 8, right: 8, top: 3, height: 14, child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x47FFF6C8), Color(0x00FFF6C8)])))),
        ]),
      )),
      Positioned(left: -30, top: -28, child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 20),
          child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 120, height: 120)))),
      Positioned(left: 6, top: 6, child: Seal(b.body ? bodyHanzi(b.track) : realmAt(b.track).hanzi, size: 52, fontSize: 20)),
      Positioned(left: 70, top: 14, child: St(title, size: 16, color: K.goldEdge)),
      Positioned(left: 70, top: 36, child: St.thin(b.auto ? '$detail · ${t.toastAuto}' : detail, size: 10.5, color: K.jade1)),
      Positioned.fill(child: Looping(builder: (c, tm) => Stack(clipBehavior: Clip.none, children: [
            for (final sp in const [(286.0, 8.0, 5.0, 0.0), (258.0, 48.0, 4.0, .7)])
              Positioned(left: sp.$1, top: sp.$2, child: Builder(builder: (_) {
                final k = Kf.twinkle(tm, 1.9, sp.$4);
                return Opacity(opacity: k.opacity, child: Transform.scale(scale: k.scale, child: Container(width: sp.$3, height: sp.$3,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: K.gold1, boxShadow: [BoxShadow(color: Color(0xE6FFE08A), blurRadius: 6, spreadRadius: 2)]))));
              })),
          ]))),
    ]));
  }

  Widget _tip(L10n t, ModalEntry tip) {
    final kind = tip.d['kind'];
    late String icon, text, action;
    late VoidCallback onTap;
    if (kind == 'note') {
      // a contextual tip from the shell (ui/vm/onboarding.dart): icon, line, one action
      icon = tip.d['icon'] as String;
      text = tip.d['text'] as String;
      action = tip.d['action'] as String;
      onTap = () {
        g.modals.close(tip);
        g.act((_) {}, sfx: 'ui_tap');
        (tip.d['onTap'] as VoidCallback?)?.call();
      };
    } else if (kind == 'site') {
      final gr = groundById(tip.d['id'] as String);
      icon = gr.meditate ? 'kit/map/node_ground_meditate' : 'kit/map/node_ground_train';
      text = gr.meditate ? t.tipBetterSite : t.tipBetterGround;
      action = t.tipSwitch;
      onTap = () {
        g.modals.close(tip);
        g.act((sm) => sm.selectGround(gr.id), sfx: 'ui_tap');
      };
    } else {
      icon = 'hub/act_train';
      text = t.tipBodyWeak;
      action = t.tileTrain;
      onTap = () {
        g.modals.close(tip);
        g.setActivity(Activity.train);
      };
    }
    return SizedBox(width: 236, height: 52, child: Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: Container(decoration: BoxDecoration(
        gradient: KGrad.roseV,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: K.goldRim, width: 2),
        boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5), BoxShadow(color: Color(0x73000000), blurRadius: 14, offset: Offset(0, 6))],
      ))),
      // the tail pointing up-left at the Map rail icon
      const Positioned(left: -13, top: -13, child: IgnorePointer(child: CustomPaint(size: Size.square(24), painter: _Tail()))),
      Positioned(left: 4, top: 4, child: KitImage(Art.ui(icon), width: 40, height: 40, dropShadow: const Offset(0, 2), dropColor: K.shadow50)),
      Positioned(left: 50, top: 7, width: 108, child: Text(text, maxLines: 3, style: nunito(11, weight: FontWeight.w800, height: 1.25))),
      Positioned(right: 5, top: 8.5, child: Pressable(
        onTap: onTap,
        sink: 3,
        semantics: action,
        child: NineSlice(asset: Frame.btn.path, slice: Frame.btn.slice, border: const EdgeInsets.symmetric(vertical: 10, horizontal: 12), width: 70, height: 36,
            child: Center(child: St.thin(action, size: 12))),
      )),
    ]));
  }

  Widget _row(LaneRow r) {
    Widget? lead;
    if (r.kind == 'stones') {
      lead = KitImage(Art.ui('hub/cur_stone'), width: 24, height: 24);
    } else if (r.kind == 'item' && r.icon != null) {
      lead = SizedBox(width: 24, height: 24, child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: KitImage(r.frame ?? Art.ui('kit/rarity/rarity_mortal'))),
        Positioned(left: 4, top: 4, width: 16, height: 16, child: KitImage(r.icon!)),
        if (r.count != null)
          Positioned(right: -4, bottom: -4, child: Container(
            padding: const EdgeInsets.fromLTRB(4, 1, 4, 0),
            decoration: BoxDecoration(color: K.rose, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5)),
            child: Text(r.count!, style: baloo(9, color: K.cream, height: 13 / 9)),
          )),
      ]));
    } else {
      lead = KitImage(Art.ui(_noticeIcon(r.icon)), width: 24, height: 24);
    }
    return Container(
      height: 36,
      padding: const EdgeInsets.fromLTRB(6, 0, 10, 0),
      decoration: BoxDecoration(
        gradient: KGrad.roseV,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: K.goldRim, width: 1.5),
        boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 3), spreadRadius: 1)],
      ),
      child: Row(children: [
        lead,
        const SizedBox(width: 7),
        Expanded(child: RichLine(r.text, style: nunito(11.5, weight: FontWeight.w800, height: 1.2), strong: K.goldEdge, maxLines: 1)),
        if (r.isNew) ...[const SizedBox(width: 4), KitImage(Art.ui('kit/rewards/tag_new'), width: 36, height: 16)],
      ]),
    );
  }

  static String _noticeIcon(String? kind) => switch (kind) {
        'injury' || 'defeat' => 'kit/status/st_injury',
        'heal' => 'kit/status/st_regen',
        'loot' || 'gift' => 'kit/rewards/chest_wood',
        'unlock' || 'bossUnlocked' => 'kit/map/lock_badge',
        'tribulation' || 'btFail' => 'kit/vfx/fx_lightning',
        'zone' || 'fallback' || 'resume' => 'hub/act_battle',
        'bagFull' => 'hub/gear',
        _ => 'kit/rewards/tag_new',
      };

  /// "Defeat 200 monsters · +2.5K" (fixtures give the text and reward; live toasts name the quest by kind and id).
  String _questLine(L10n t, Map<String, dynamic> q) =>
      q['text'] != null ? '${q['text']} · <g>${q['reward']}</g>' : questToastLine(g, t, q);

  Widget _quest(L10n t, Map<String, dynamic> q) => Container(
        decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x73000000), blurRadius: 14, offset: Offset(0, 6))]),
        child: FrameBox(Frame.toast, width: 270, height: 60, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: -10, top: -10, child: KitImage(Art.ui('kit/rewards/quest_daily'), width: 44, height: 44, dropShadow: const Offset(0, 2), dropColor: K.shadow50)),
          Positioned(left: 38, top: -6, child: St(t.toastQuestDone, size: 13, color: K.jade1)),
          Positioned(left: 38, top: 11, width: 170, child: RichLine(_questLine(t, q), maxLines: 1,
              style: nunito(10, color: K.muted, weight: FontWeight.w800, height: 1.25))),
          Positioned(right: -8, top: 0, child: Pressable(
            onTap: () {
              g.modals.quest = null;
              questToastClaim(g, t, q); // claims through the quest system (ui/vm/quests_vm.dart)
            },
            semantics: t.toastClaim,
            child: Container(
              padding: const EdgeInsets.fromLTRB(9, 4, 9, 3),
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jade3, Color(0xFF0A3F30)]),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: K.jade2, width: 1.5),
              ),
              child: St.thin(t.toastClaim, size: 11, color: K.goldEdge),
            ),
          )),
        ])),
      );
}

class _Tail extends CustomPainter {
  const _Tail();
  @override
  void paint(Canvas c, Size s) {
    final outer = Path()..moveTo(2, 2)..lineTo(22, 7)..lineTo(7, 22)..close();
    c.drawPath(outer, Paint()..color = K.goldRim..style = PaintingStyle.stroke..strokeWidth = 4..strokeJoin = StrokeJoin.round);
    c.drawPath(outer, Paint()..color = K.rose2);
    c.drawPath(Path()..moveTo(8, 8)..lineTo(22, 7)..lineTo(7, 22)..close(), Paint()..color = K.rose2);
  }

  @override
  bool shouldRepaint(_Tail o) => false;
}

/// @keyframes slidein: from 24 px above, fading in over the first 12% of 6 s, then still.
class _Slide extends StatelessWidget {
  final DateTime at;
  final Widget child;
  const _Slide({required this.at, required this.child});
  @override
  Widget build(BuildContext context) {
    final k = (DateTime.now().difference(at).inMilliseconds / 720).clamp(0.0, 1.0);
    final e = reduceMotion(context) ? 1.0 : Kf.easeOut(k);
    return Opacity(opacity: e, child: Transform.translate(offset: Offset(0, -24 * (1 - e)), child: child));
  }
}

/// @keyframes popin: from scale .6, fading in over the first 10% of 6 s.
class _Pop extends StatelessWidget {
  final DateTime at;
  final Widget child;
  const _Pop({required this.at, required this.child});
  @override
  Widget build(BuildContext context) {
    final k = (DateTime.now().difference(at).inMilliseconds / 600).clamp(0.0, 1.0);
    final e = reduceMotion(context) ? 1.0 : Kf.easeOut(k);
    return Opacity(opacity: e, child: Transform.scale(scale: .6 + .4 * e, child: child));
  }
}
