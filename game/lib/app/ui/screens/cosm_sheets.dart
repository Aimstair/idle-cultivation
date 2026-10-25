// "Jade instead of an ad" (F57 row; 05-Monetization "Jade prices"): a small sheet listing every rewarded
// placement with what is left today and its Jade price (20, speed-up 10), same caps as the ad and
// shared with it. Placements tied to a moment (offline ×2 on the return screen, +10% at a breakthrough)
// say where they are offered. No board: drawn as the other small dialogs (sheets.dart look).

import 'package:flutter/material.dart' show Material, MaterialType, showDialog, Navigator;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/cosmetics_vm.dart';

Future<void> showAdSkip(BuildContext context, GameController g) {
  g.audio.sfx('ui_open');
  return showDialog(
      context: context,
      barrierColor: K.modalDim,
      builder: (c) => Center(child: Material(type: MaterialType.transparency, child: ListenableBuilder(listenable: g, builder: (c, _) {
        final t = L10n.of(c);
        final sim = g.sim;
        var slot = -1;
        for (var i = 0; i < g.state.workers.length && i < sim.workerSlots; i++) {
          if (!g.state.workers[i].idle) {
            slot = i;
            break;
          }
        }
        String reward(String id) => switch (id) {
              'offline_x2' => t.skOffline,
              'bt_bonus' => t.skBt,
              'dungeon_entry' => t.skDungeon,
              'qi_surge' => t.skQiSurge,
              'speedup' => t.skSpeedup,
              _ => t.skChest,
            };
        Widget rowFor(String id) {
          final cap = adPlacements[id]!.dailyCap;
          final left = sim.adLeftToday(id);
          final moment = id == 'offline_x2' || id == 'bt_bonus' || id == 'dungeon_entry';
          final why = moment ? 'moment' : sim.adBlockReason(id, slot: slot < 0 ? null : slot);
          final price = sim.adSkipPrice(id);
          return Padding(padding: const EdgeInsets.only(top: 8), child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(reward(id), style: nunito(12, color: K.cream, weight: FontWeight.w800)),
              Text(moment ? t.skWhere(id == 'offline_x2' ? t.skWhereOffline : id == 'bt_bonus' ? t.skWhereBt : t.skWhereDungeon)
                  : cap == null ? t.shPerAttempt : t.skLeft(left ?? 0, cap), style: nunito(10, color: K.tanDim2)),
            ])),
            BtnBox(tone: BtnTone.gold, width: 76, height: 34, side: 12, semantics: t.shJadePrice(price),
                onTap: why == null ? () => CosmActions.adSkip(g, t, id, slot: slot < 0 ? null : slot) : null,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  KitImage(Art.ui('hub/cur_jade'), width: 16, height: 16), const SizedBox(width: 3), St('$price', size: 13)])),
          ]));
        }

        return Container(
          width: 340,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose2]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: K.rose, width: 2.5),
            boxShadow: const [BoxShadow(color: K.goldRim, spreadRadius: 2), BoxShadow(color: K.shadow50, blurRadius: 30, offset: Offset(0, 10))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: St(t.shAdSkipTitle, size: 18, color: K.goldEdge)),
              Pressable(onTap: () => Navigator.of(c).pop(), sound: 'ui_close', semantics: t.mClose, child: const PictIcon(Pict.close, size: 20, color: K.muted)),
            ]),
            const SizedBox(height: 4),
            Text(t.skNote, style: nunito(10.5, color: K.muted, height: 1.25)),
            for (final id in adPlacements.keys) rowFor(id),
          ]),
        );
      }))),
    );
}
