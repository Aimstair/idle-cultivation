// Parts shared by the activity screens F01 Hub and F02 Train: the Hub top bar, the activity tiles,
// the toast lane, the hero placement, and the sheets their controls open.

import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import '../../../core/model.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../env.dart';
import '../../sheets.dart';
import '../kit/kit.dart';
import '../vm/play_vm.dart';

/// The boards place the hero by the untrimmed cutout's box; the M1 sprites are trimmed to alpha.
/// These are the alpha boxes of the masters (art/masters/hero_official, alpha > 20) as fractions.
const _heroTrim = <String, Rect>{
  'hero_m_meditate': Rect.fromLTRB(0, 0, 1, 1), // 1015 x 1395, untrimmed
  'hero_f_meditate': Rect.fromLTRB(5 / 1024, 81 / 1536, 1013 / 1024, 1510 / 1536),
  'hero_m_stand': Rect.fromLTRB(118 / 1024, 13 / 1536, 845 / 1024, 1530 / 1536),
  'hero_f_stand': Rect.fromLTRB(7 / 1024, 19 / 1536, 970 / 1024, 1526 / 1536),
};

/// The on-screen rect of a trimmed hero sprite given the board's untrimmed box. The female masters
/// are 1024 x 1536, so they are placed by width at the same top.
Rect heroRect(String sprite, Rect boardBox) {
  final f = _heroTrim[sprite] ?? const Rect.fromLTRB(0, 0, 1, 1);
  final female = sprite.startsWith('hero_f');
  final h = female ? boardBox.width * 1536 / 1024 : boardBox.height;
  return Rect.fromLTRB(boardBox.left + f.left * boardBox.width, boardBox.top + f.top * h, boardBox.left + f.right * boardBox.width,
      boardBox.top + f.bottom * h);
}

/// A soft coloured glow around a cutout (CSS `filter: drop-shadow(0 0 Rpx color)`).
Widget glowImage(String path, Rect r, Color glow, double radius, {ColorFilter? filter, String? legacy}) => Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: radius / 2, sigmaY: radius / 2, tileMode: TileMode.decal),
        child: Image.asset(path, width: r.width, height: r.height, fit: BoxFit.fill, color: glow, colorBlendMode: BlendMode.srcIn,
            errorBuilder: (c, e, s) => const SizedBox()),
      )),
      KitImage(path, width: r.width, height: r.height, filter: filter, legacy: legacy),
    ]);

void soon(BuildContext context, GameController g, String title) {
  g.audio.sfx('ui_tap');
  showSoon(context, g, title, L10n.of(context).comingSoonBody);
}

/// The Hub top bar (F01/F02 share it).
List<Widget> topBar(BuildContext context, GameController g, PlayVm vm) {
  final t = vm.t;
  return hubTopBar(
    TopBarData(portrait: vm.portrait, nameHanzi: vm.nameHanzi, name: vm.name, realm: vm.realm, realmSeal: vm.realmSeal,
        stones: vm.stones, jade: vm.jade),
    onProfile: () => g.openOverlay('character'),
    onJade: () => soon(context, g, t.buyJade),
    onMenu: () {
      g.audio.sfx('ui_tap');
      Env.current.debugTools ? showDebug(context, g) : soon(context, g, t.menu);
    },
    menuLabel: t.menu,
    buyJadeLabel: t.buyJade,
    profileLabel: t.profileOpen(vm.name, vm.realm),
  );
}

/// The injury chip next to the profile plate (14-UI-Tutorial §1.9; not drawn on the boards, which
/// show a save without injuries): cracked orb + stack count, tap for the stacks.
List<Widget> injuryChip(BuildContext context, GameController g) {
  final n = g.state.injuries.length;
  if (n == 0) return const [];
  return [
    Positioned(left: 28, top: 58, child: Pressable(
      onTap: () => showInjuries(context, g),
      semantics: L10n.of(context).injuriesLabel('$n'),
      child: KitPill(height: 20, padding: const EdgeInsets.fromLTRB(3, 0, 6, 0), gap: 2,
          children: [KitImage(Art.ui('kit/status/st_injury'), width: 14, height: 14), St('×$n', size: 10, color: K.hp1)]),
    )),
  ];
}

/// The activity tiles with this screen's active tile.
List<Widget> tiles(GameController g, PlayVm vm, TileKind active) {
  final t = vm.t;
  void go(Activity a, bool locked) => locked ? g.audio.sfx('ui_error') : g.setActivity(a);
  return ActivityTilesBar(
    active: active,
    battle: TileData(label: t.tileBattle, chip: vm.battleChip, locked: vm.battleLocked, onTap: () => go(Activity.battle, vm.battleLocked),
        semantics: vm.battleLocked ? t.lockedUntil(t.tileBattle, vm.battleChip) : t.tileBattleLabel(vm.battleWhere)),
    cultivate: TileData(label: t.tileCultivate, chip: fmtMult(vm.meditateMult), onTap: () => go(Activity.meditate, false),
        semantics: t.tileCultivateLabel(vm.meditateGround.name, fmtMult(vm.meditateMult))),
    train: TileData(label: t.tileTrain, chip: vm.trainLocked ? vm.trainLockChip : fmtMult(vm.trainMult), locked: vm.trainLocked,
        onTap: () => go(Activity.train, vm.trainLocked),
        semantics: vm.trainLocked ? t.lockedUntil(t.tileTrain, vm.trainLockChip) : t.tileTrainLabel(vm.trainGround.name, fmtMult(vm.trainMult))),
  ).positioned();
}

/// The toast lane (F71 frame) under the goal bubble.
Widget toastLane(GameController g, {double top = 176}) {
  final ts = g.liveToasts;
  return Positioned(left: 30, right: 30, top: top, child: IgnorePointer(child: Column(children: [
    for (final x in ts) Padding(padding: const EdgeInsets.only(bottom: 4), child: KitToast(x.text)),
  ])));
}
