// Parts shared by the activity screens F01 Hub and F02 Train: the Hub top bar, the activity tiles,
// the toast lane, the hero placement, and the sheets their controls open.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/prefs.dart';
import '../modals/f71_toasts.dart';
import '../sheets.dart';
import '../kit/kit.dart';
import '../vm/hero_look.dart';
import '../vm/play_vm.dart';
import 'cosm_common.dart' show frameFilter;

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

/// A soft coloured glow around a cutout (CSS `filter: drop-shadow(0 0 Rpx color)`). [path] may be a dyed
/// hero sprite (kit/hero_image.dart); a hero placed by `heroFit` passes BoxFit.contain at the bottom centre.
Widget glowImage(String path, Rect r, Color glow, double radius, {ColorFilter? filter, BoxFit fit = BoxFit.fill,
        Alignment alignment = Alignment.center}) =>
    Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: radius / 2, sigmaY: radius / 2, tileMode: TileMode.decal),
        child: Image.asset(plainPath(path), width: r.width, height: r.height, fit: fit, alignment: alignment, color: glow,
            colorBlendMode: BlendMode.srcIn, errorBuilder: (c, e, s) => const SizedBox()),
      )),
      KitImage(path, width: r.width, height: r.height, filter: filter, fit: fit, alignment: alignment),
    ]);

/// The hero (a [HeroLook]) where the board drew the official sprite [ref] in [refBox] (the board's
/// untrimmed box): the realm robe's sprite on the same feet line, in the worn dye, with its glow.
/// With [centreX] the body axis (kit/hero_image.dart heroAxis) sits on that x whatever the robe: the
/// Hub and Train centre the cultivator on the screen's centre line (user, 2026-11-29).
({HeroLook look, Rect box}) placeHero(GameController g, String pose, Rect refBox, {String? refPose, double? centreX}) {
  final look = heroLook(g.sim, pose);
  final ref = boardSprite(g.state.female, refPose ?? pose);
  final box = heroFit(look.sprite, ref, heroRect(ref, refBox));
  return (look: look, box: centreX == null ? box : centreHeroOnAxis(look.sprite, box, centreX));
}

Widget heroGlow(HeroLook look, Rect r, Color glow, double radius, {ColorFilter? filter}) =>
    glowImage(look.path, r, glow, radius, filter: filter, fit: BoxFit.contain, alignment: Alignment.bottomCenter);

void soon(BuildContext context, GameController g, String title) {
  g.audio.sfx('ui_tap');
  showSoon(context, g, title, L10n.of(context).comingSoonBody);
}

/// The ground picker (F14): the region map of the current combat map with the Meditate or Train filter.
void openGrounds(GameController g, String kind) {
  g.audio.sfx('ui_tap');
  final r = g.sim.regionOf(g.state.mapIdx);
  g.router?.push('/map/region/${(r < 0 ? 0 : r) + 1}?f=$kind');
}

/// The Menu panel (F66; dev builds reach the debug sheet from it).
void openMenu(GameController g) {
  if (!g.modals.isOpen('F66')) g.modals.open('F66');
  g.act((_) {}, sfx: 'ui_tap');
}

/// A Shop tab (F50 featured, F51 jade, noads, F57 jadeshop).
void openShop(GameController g, [String tab = 'featured']) {
  g.audio.sfx('ui_tap');
  g.router?.push('/shop/$tab');
}

/// The Starter Pack offer (F52) from its rail icon.
void openStarterOffer(GameController g) {
  if (!g.modals.isOpen('F52')) g.modals.open('F52');
  g.act((_) {}, sfx: 'ui_tap');
}

/// The tap target over the cultivator (Hub, Train): a tap = one second of the rate; with Settings ·
/// Hold to auto-tap, holding keeps tapping at 5 taps/s (14-UI-Tutorial §9). Each tap gives a soft
/// squash (scale .97 at the feet, back over 180 ms, ease-out) and, with [ripple], one qi ring from the
/// [dantian] (a point in the child's box; 600 ms, at most three alive). None under Reduce Motion.
class HeroTap extends StatefulWidget {
  final GameController g;
  final Widget child;
  final Color? ripple;
  final Offset dantian;
  const HeroTap(this.g, {super.key, required this.child, this.ripple, this.dantian = Offset.zero});
  @override
  State<HeroTap> createState() => _HeroTapState();
}

class _HeroTapState extends State<HeroTap> with SingleTickerProviderStateMixin {
  Timer? _hold;
  // tap feedback: one ticker, only running while a squash or a ring is alive
  final _clock = Stopwatch()..start();
  late final Ticker _fx = createTicker((_) => _frame());
  final _rings = <double>[];
  double _last = -10, _now = 0;

  double get _secs => _clock.elapsedMicroseconds / 1e6;

  void _tap() {
    final s = widget.g.state;
    final hint = s.activity == Activity.train ? 'tap_train' : 'tap_qi'; // the first-use tap hint is done
    if (!s.tipsSeen.contains(hint)) s.tipsSeen.add(hint);
    widget.g.act((sm) => sm.tap(), sfx: 'tap_qi'); // every tap drips, even one that gains nothing (merges with tapGained's)
    if (!mounted || reduceMotion(context)) return;
    _now = _last = _secs;
    if (widget.ripple != null) {
      _rings.add(_now);
      if (_rings.length > 3) _rings.removeAt(0);
    }
    if (!_fx.isActive) _fx.start();
    setState(() {});
  }

  void _frame() {
    _now = _secs;
    _rings.removeWhere((r) => _now - r >= QiRipplePainter.life);
    if (_rings.isEmpty && _now - _last > .25) _fx.stop();
    setState(() {});
  }

  /// .97 within 50 ms, then back to 1 over 180 ms (ease-out).
  double get _squash {
    final d = _now - _last;
    if (d < 0 || d >= .23) return 1;
    return d < .05 ? 1 - .03 * Kf.easeOut(d / .05) : .97 + .03 * Kf.easeOut((d - .05) / .18);
  }

  void _stop() {
    _hold?.cancel();
    _hold = null;
  }

  @override
  void dispose() {
    _stop();
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) {
          _tap();
          if (AppPrefs.i.holdAutoTap) {
            _stop();
            _hold = Timer.periodic(const Duration(milliseconds: 200), (_) => _tap());
          }
        },
        onPointerUp: (_) => _stop(),
        onPointerCancel: (_) => _stop(),
        child: Stack(clipBehavior: Clip.none, fit: StackFit.passthrough, children: [
          Transform.scale(scale: _squash, alignment: Alignment.bottomCenter, child: RepaintBoundary(child: widget.child)),
          if (widget.ripple != null && _rings.isNotEmpty)
            Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: QiRipplePainter(_rings, _now, widget.dantian, widget.ripple!)))),
        ]),
      );
}

/// The Hub top bar (F01/F02 share it). The Hub passes [menu] false: its Menu fan is a side-rail icon
/// (f01_hub.dart); Train has no rails and keeps the fan in the row.
List<Widget> topBar(BuildContext context, GameController g, PlayVm vm, {bool menu = true}) {
  final t = vm.t;
  return hubTopBar(
    TopBarData(portrait: vm.portrait, nameHanzi: vm.nameHanzi, name: vm.name, realm: vm.realm, realmSeal: vm.realmSeal,
        stones: vm.stones, jade: vm.jade, stonesN: g.state.stones, jadeN: g.state.jade.toDouble(),
        frame: frameFilter(g.sim.wornFrame)), // the worn portrait frame + name plate (F35)
    onProfile: () => g.openOverlay('overview'),
    onJade: () => openShop(g, 'jade'),
    onMenu: () => openMenu(g),
    menuLabel: t.menu,
    buyJadeLabel: t.buyJade,
    profileLabel: t.profileOpen(vm.name, vm.realm),
    menu: menu,
  );
}

/// The injury chip next to the profile plate (14-UI-Tutorial §1.9; not drawn on the boards, which
/// show a save without injuries): cracked orb + stack count, tap for the stacks.
List<Widget> injuryChip(BuildContext context, GameController g) {
  final n = g.state.injuries.length;
  if (n == 0) return const [];
  return [
    Positioned(left: 40, top: 67, child: Pressable(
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
    cultivate: TileData(label: t.tileCultivate, chip: '', onTap: () => go(Activity.meditate, false),
        semantics: t.tileCultivateLabel(vm.meditateGround.name, fmtMult(vm.meditateMult))),
    train: TileData(label: t.tileTrain, chip: vm.trainLocked ? vm.trainLockChip : '', locked: vm.trainLocked,
        onTap: () => go(Activity.train, vm.trainLocked),
        semantics: vm.trainLocked ? t.lockedUntil(t.tileTrain, vm.trainLockChip) : t.tileTrainLabel(vm.trainGround.name, fmtMult(vm.trainMult))),
  ).positioned();
}

/// The F71A toast lane (seal strips, tips, resource gains): ui/modals/f71_toasts.dart. The Hub (and
/// Train, [at]) put the strip under the top bar and fly gains to its counters; other screens pass the
/// [top] of their content (under the header and tabs): the strip sits 48 px above it, gains rise under it.
Widget toastLane(GameController g, {double? top, ToastPlaces? at}) {
  final strip = top == null ? 92.0 : math.max(72.0, top - 48);
  return Positioned.fill(child: F71ToastLane(g,
      at: at ?? (top == null ? ToastPlaces.hub : ToastPlaces(stripTop: strip, origin: Offset(195, strip + 110)))));
}
