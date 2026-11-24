// F68 Mail: a port of design/screens/F68_Mail.dc.html (390 x 844). The humble hut dimmed; the 书信
// header with "3 unread · 3 to claim"; the letter list (sender disc, title, sender · hourglass expiry,
// attachment slots, red unread dot; claimed letters grey out with a stamp and "claimed 12 days ago");
// the open letter on parchment (title, from and date, body, Attachments, "Expires in", "Unclaimed
// letters vanish with their gifts.", Claim, the signature, "— 1 of 4 —" and the paper seal) and
// Claim all. Local system mail in this build (welcome, quest leftovers, compensation). Rules: core
// sim/mail.dart.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/quests_vm.dart';
import 'f54_quests.dart';
import 'play_common.dart';

const _gHourglass = GlyphDef(strokes: ['M6 3h12M6 21h12M7 3c0 5 5 6 5 9s-5 4-5 9M17 3c0 5-5 6-5 9s5 4 5 9'], width: 2.6);
const _gCheck = GlyphDef(strokes: ['M5 12l5 5 9-10'], width: 3.4);

class F68Mail extends StatefulWidget {
  final GameController g;
  const F68Mail(this.g, {super.key});
  @override
  State<F68Mail> createState() => _F68MailState();
}

class _F68MailState extends State<F68Mail> {
  int? openId;
  GameController get g => widget.g;
  Sim get sim => g.sim;

  @override
  void initState() {
    super.initState();
    sim.questRoll();
  }

  MailTemplate _tpl(Letter l) => mailTemplates[l.tpl] ?? mailTemplates['compensation']!;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return ListenableBuilder(listenable: g, builder: (context, _) {
      final vm = QuestsVm(g, t);
      final box = sim.inbox;
      // the open letter: the one picked, else the top of the box (F68: it stays unread until you tap it)
      final open = box.where((l) => l.id == openId).firstOrNull ?? box.firstOrNull;
      final toClaim = sim.mailToClaim;
      return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
        ...questBackdrop(bg: 'grounds/ground00a_humble_hut', dim: .62, band: 130, bottom: 140, petals: false),
        Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => questBack(context, g), semantics: t.lfBack)),
        const Positioned(left: 60, top: 11, child: Seal('书信', size: 42, fontSize: 16.5)),
        Positioned(left: 112, top: 22, child: St(t.mlTitle, size: 21)),
        Positioned(right: 12, top: 20, child: headerChip(
            Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: K.hp2,
                boxShadow: [BoxShadow(color: K.hp2, blurRadius: 6)])),
            t.mlStatus('${sim.mailUnread}', '$toClaim'))),
        // inbox
        Positioned(left: 0, top: 60, width: 390, height: 246, child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 10),
          child: Column(children: [for (final l in box) _row(t, vm, l, l.id == open?.id)]),
        )),
        if (open != null) _letter(t, vm, open, box) else Positioned(left: 12, top: 314, width: 366, child: lockedCard(t.mlEmpty, t.mlEmptySub)),
        Positioned(left: 60, top: 768, child: BtnBox(
          tone: toClaim > 0 ? BtnTone.gold : BtnTone.off,
          width: 270,
          height: 52,
          semantics: t.qsClaimAll,
          onTap: toClaim > 0 ? () => vm.claimed(_act((sm) => sm.claimAllMail())) : null,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            St(t.qsClaimAll, size: 17, color: toClaim > 0 ? K.white : K.muted),
            if (toClaim > 0) ...[const SizedBox(width: 6), countPill('$toClaim')],
          ]),
        )),
        toastLane(g, top: 150),
      ]));
    });
  }

  QuestGrant _act(QuestGrant Function(Sim) f) {
    late QuestGrant r;
    g.act((sm) => r = f(sm));
    return r;
  }

  Widget _disc(MailTemplate tp, double size) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: K.rose, width: 2),
          gradient: RadialGradient(center: const Alignment(-.24, -.4), radius: .9, colors: [Color(tp.c1), Color(tp.c2)]),
          boxShadow: const [BoxShadow(color: K.shadow, offset: Offset(0, 2))],
        ),
        child: Stack(fit: StackFit.expand, alignment: Alignment.center, children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle,
              border: Border.all(color: const Color(0xCCFFE7A0), width: 1.5)))),
          if (tp.glyph != null)
            Center(child: Text(tp.glyph!, style: brush(17, color: K.goldEdge).copyWith(shadows: const [Shadow(offset: Offset(0, 1), color: K.rose)])))
          else if (tp.icon != null)
            Center(child: KitImage(Art.ui(tp.icon!), width: 24, height: 24)),
        ]),
      );

  Widget _row(L10n t, QuestsVm vm, Letter l, bool sel) {
    final tp = _tpl(l);
    final now = sim.clock();
    final done = l.claimed || (!l.hasGifts && l.read);
    // the Weekly Chest letter shows its chest in the list (F68); its contents show in the letter
    final slots = l.tpl == 'weekly_chest' && l.hasGifts
        ? const [RewardSlot(SlotRarity.spirit, 'kit/rewards/chest_jade', '', '')]
        : vm.slots(l.gifts, stoneIcon: 'hub/cur_stone');
    final left = (l.expiresMs - now) / 1000;
    final unclaimed = l.hasGifts && !l.claimed;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Pressable(
        sink: 0,
        semantics: t.mlOpenLetter(l.title ?? tp.title),
        onTap: () {
          g.audio.sfx('ui_tap');
          setState(() => openId = l.id);
          g.act((sm) => sm.readMail(l.id));
        },
        child: SizedBox(width: 390, height: 54, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 12, top: 0, width: 366, height: 54, child: Opacity(opacity: done ? .6 : 1, child: FrameBox(sel ? Frame.cardSel : Frame.card,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: -1, top: -1.75, child: _disc(tp, 34)),
                Positioned(left: 48, top: -2, width: 200, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                    child: St(l.title ?? tp.title, size: 12.5))),
                Positioned(left: 48, top: 16, child: Row(children: [
                  Text(tp.sender, style: baloo(10.5, color: K.tanDim2, height: 1.2)),
                  Text(' · ', style: baloo(10.5, color: K.ink2, height: 1.2)),
                  if (l.claimed)
                    Text(t.mlClaimedAgo(fmtAgo(t, (now - l.claimedMs) / 1000)), style: baloo(10.5, color: K.tanDim2, height: 1.2))
                  else ...[
                    Glyph(_gHourglass, size: 11, color: unclaimed ? K.hp1 : K.tanDim2),
                    const SizedBox(width: 4),
                    Text(fmtQuestLeft(t, left), style: baloo(10.5, color: unclaimed ? K.hp1 : K.tanDim2, height: 1.2)),
                  ],
                ])),
                Positioned(right: 0, top: -2, child: l.claimed
                    ? Padding(padding: const EdgeInsets.only(top: 2), child: KitImage(Art.ui('kit/rewards/stamp_claimed'), width: 48, height: 30))
                    : Row(children: [
                        for (final (i, s) in slots.take(3).indexed) ...[if (i > 0) const SizedBox(width: 5), rewardSlot(s, 30, font: 9)],
                      ])),
              ])))),
          if (!l.read) Positioned(left: 14, top: 21, child: Semantics(label: t.mlUnread, child: Container(width: 16, height: 16,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.badge, border: Border.all(color: K.white, width: 2),
                  boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)])))),
        ])),
      ),
    );
  }

  Widget _letter(L10n t, QuestsVm vm, Letter l, List<Letter> box) {
    final tp = _tpl(l);
    final now = sim.clock();
    final slots = vm.slots(l.gifts, stoneIcon: 'hub/cur_stone');
    final canClaim = l.hasGifts && !l.claimed;
    final idx = box.indexOf(l) + 1;
    return Positioned(left: 12, top: 314, width: 366, height: 430, child: Semantics(
      label: tp.title,
      child: KitParchment(child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 150, top: -14, child: CustomPaint(size: const Size(20, 12), painter: _Tip())),
        Positioned(right: -4, top: -6, child: PaperSeal(tp.seal, size: 44)),
        Positioned(left: 0, top: -4, width: 280, child: Text(l.title ?? tp.title, maxLines: 2, style: baloo(17, color: K.ink, height: 1.1))),
        Positioned(left: 0, top: 38, child: Text(t.mlFrom(tp.from, fmtAgo(t, (now - l.sentMs) / 1000)),
            style: nunito(11, color: K.ink2, weight: FontWeight.w800, height: 1.2))),
        const Positioned(left: 0, right: 0, top: 58, child: _InkDiv()),
        Positioned(left: 0, right: 0, top: 64, height: 92, child: Text(l.body ?? tp.body, overflow: TextOverflow.fade,
            style: nunito(12, color: K.ink, height: 1.45))),
        if (l.hasGifts) ...[
          Positioned(left: 0, top: 160, child: Text(t.mlAttachments('${slots.length}').toUpperCase(), style: lbl(color: K.ink2))),
          Positioned(left: 4, top: 178, child: Row(children: [
            for (final (i, s) in slots.take(4).indexed) ...[
              if (i > 0) const SizedBox(width: 16),
              SizedBox(width: 64, child: Column(children: [
                rewardSlot(s, 56, font: 11),
                const SizedBox(height: 5),
                SizedBox(width: 80, child: FittedBox(fit: BoxFit.scaleDown, child: Text(s.name, maxLines: 1,
                    style: nunito(10, color: K.ink, weight: FontWeight.w800, height: 1.2)))),
              ])),
            ],
          ])),
        ],
        const Positioned(left: 0, right: 0, top: 264, child: _InkDiv()),
        if (canClaim) ...[
          Positioned(left: 0, top: 286, child: Row(children: [
            const Glyph(_gHourglass, size: 11, color: K.sealPaper),
            const SizedBox(width: 5),
            Text(t.mlExpiresIn(fmtQuestLeft(t, (l.expiresMs - now) / 1000)), style: nunito(11, color: K.sealPaper, weight: FontWeight.w800, height: 1.2)),
          ])),
          Positioned(left: 0, top: 304, width: 190, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: Text(t.mlVanish, maxLines: 1, style: nunito(10, color: K.ink2, weight: FontWeight.w800, height: 1.2)))),
          Positioned(right: -4, top: 272, child: BtnBox(
            width: 140,
            height: 50,
            semantics: t.mlClaim,
            onTap: () => vm.claimed(_act((sm) => sm.claimMail(l.id))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Glyph(_gCheck, size: 16, color: K.white),
              const SizedBox(width: 6),
              St(t.mlClaim, size: 16),
            ]),
          )),
        ] else if (l.claimed)
          Positioned(left: 0, top: 286, child: Text(t.mlClaimedAgo(fmtAgo(t, (now - l.claimedMs) / 1000)),
              style: nunito(11, color: K.ink2, weight: FontWeight.w800, height: 1.2))),
        Positioned(right: 4, top: 326, child: Text(tp.sign, style: brush(17, color: K.ink2))),
        Positioned(left: 0, right: 0, top: 356, child: Text(t.mlPage('$idx', '${box.length}'), textAlign: TextAlign.center,
            style: nunito(10, color: K.ink2, weight: FontWeight.w800, height: 1.2))),
      ])),
    ));
  }
}

/// `.inkdiv`: a dashed ink rule on parchment.
class _InkDiv extends StatelessWidget {
  const _InkDiv();
  @override
  Widget build(BuildContext context) => SizedBox(height: 2, child: LayoutBuilder(builder: (c, b) => Opacity(opacity: .7, child: Row(children: [
        for (var x = 0.0; x + 6 <= b.maxWidth; x += 10) ...[Container(width: 6, height: 2, color: const Color(0xFFB89A6A)), const SizedBox(width: 4)],
      ]))));
}

/// The little paper tip pointing at the open letter's row.
class _Tip extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawPath(Path()
      ..moveTo(0, s.height)
      ..lineTo(s.width / 2, 0)
      ..lineTo(s.width, s.height)
      ..close(), Paint()..color = K.parch2);
  }

  @override
  bool shouldRepaint(_Tip o) => false;
}
