// The title picker behind the F31 title row (no board of its own): the titles you have earned
// (11-Quests §5: realm titles, Thunder-Tempered, Diamond Body ... and the ones tribulations and life
// skills grant), each with its small bonus; tap one to wear it (one at a time). Kit look of the small
// dialogs (sheets.dart). Rules: core sim/honours.dart.

import 'package:flutter/material.dart' show Material, MaterialType, showDialog, Navigator;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';

Future<void> showTitles(BuildContext context, GameController g) {
  g.audio.sfx('ui_open');
  return showDialog(
    context: context,
    barrierColor: K.modalDim,
    builder: (c) => Center(child: Material(
      type: MaterialType.transparency,
      child: ListenableBuilder(listenable: g, builder: (c, _) {
        final t = L10n.of(c);
        final sim = g.sim;
        final owned = sim.titlesOwned;
        final worn = sim.equippedTitleName;
        // (worn follows your rank until you pick one)
        Widget row(String? name, String bonus) {
          final on = name == worn;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Pressable(
              semantics: name == null ? t.hnTitleNone : titleText(name),
              onTap: () => g.act((sm) => sm.equipTitle(name), sfx: 'ui_tap'),
              child: FrameBox(on ? Frame.cardSel : Frame.card, height: 48, child: Row(children: [
                Expanded(child: St(name == null ? t.hnTitleNone : titleText(name), size: 13.5, color: on ? K.jade1 : K.white)),
                if (bonus.isNotEmpty) Text(bonus, style: baloo(11, color: K.qiText)),
                if (on) ...[const SizedBox(width: 8), St.thin(t.hnTitleOn, size: 10, color: K.jade1)],
              ])),
            ),
          );
        }

        return Container(
          width: 340,
          constraints: const BoxConstraints(maxHeight: 600),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose2]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: K.rose, width: 2.5),
            boxShadow: const [BoxShadow(color: K.goldRim, spreadRadius: 2), BoxShadow(color: K.shadow50, blurRadius: 30, offset: Offset(0, 10))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const PaperSeal('称号', size: 30),
              const SizedBox(width: 10),
              Expanded(child: St(t.hnTitles, size: 18, color: K.goldEdge)),
              Pressable(onTap: () => Navigator.of(c).pop(), sound: 'ui_close', semantics: t.mClose,
                  child: KitImage(Art.ui('kit/controls/btn_close'), width: 34, height: 34)),
            ]),
            const SizedBox(height: 10),
            Flexible(child: SingleChildScrollView(child: Column(children: [
              row(null, ''),
              for (final n in owned) row(n, titleByName(n)?.bonus ?? ''),
            ]))),
          ]),
        );
      }),
    )),
  );
}
