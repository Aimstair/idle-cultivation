// Shared frame of the Character screens (F30 Equipment, F31 Overview, F33 Techniques, F34 Bag): the
// painted Cloud Sea Peak backdrop with its dim layer and header band, the secondary-screen header
// (back, seal, title), the six-medallion sub-nav, the toast lane, and a layer for a card on top (F32).
// Tabs replace each other (`go`), so Back always returns to the activity screen.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/gear_vm.dart';
import 'play_common.dart';

/// The sub-nav order (14-UI-Tutorial §1.7).
enum CharTab { overview, equipment, techniques, bag, pets, cosmetics }

const charPaths = {
  CharTab.overview: '/character/overview',
  CharTab.equipment: '/character/equipment',
  CharTab.techniques: '/character/techniques',
  CharTab.bag: '/character/bag',
  CharTab.pets: '/pets',
  CharTab.cosmetics: '/cosmetics',
};

/// Back from a Character / Pavilion screen: pop if pushed, else back to the activity screen.
void leaveScreen(BuildContext context, GameController g) {
  g.audio.sfx('ui_tap');
  final r = GoRouter.of(context);
  if (r.canPop()) {
    r.pop();
  } else {
    r.go('/');
  }
}

/// Whether the router has a route for [path] (screens built by other agents may not exist yet).
bool hasRoute(BuildContext context, String path) {
  bool walk(List<RouteBase> rs) {
    for (final r in rs) {
      if (r is GoRoute && r.path == path) return true;
      if (walk(r.routes)) return true;
    }
    return false;
  }

  return walk(GoRouter.of(context).configuration.routes);
}

/// Shows a short toast through the sim's notice lane (F71A strip; the error sound takes the muted seal).
void toast(GameController g, String text, {String kind = 'info', String sfx = 'ui_error'}) =>
    g.act((sm) => sm.notice(kind, text, {if (sfx == 'ui_error') 'tone': 'error'}), sfx: sfx);

class CharacterPage extends StatelessWidget {
  final GameController g;
  final CharTab tab;
  final String title, seal;
  final double dim;
  final List<Widget> Function(BuildContext context, GearVm vm) body;
  final Widget? Function(BuildContext context, GearVm vm)? modal;
  const CharacterPage({super.key, required this.g, required this.tab, required this.title, required this.seal, this.dim = .6,
      required this.body, this.modal});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final vm = GearVm(g, t);
          final top = modal?.call(context, vm);
          return SizedBox(
            width: 390,
            height: 844,
            child: Stack(clipBehavior: Clip.none, children: [
              const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
              Positioned.fill(child: ScreenBackdrop(Art.bg('grounds/ground12_cloud_sea_peak'), dim: dim)),
              // a faint drift of motes behind the content (kit/ambient.dart)
              const Positioned.fill(child: Bleed(child: AmbientMotes())),
              Positioned(left: 0, top: 0, right: 0, child: ScreenHeader(title: title, seal: seal, onBack: () => leaveScreen(context, g),
                  backLabel: t.chBack)),
              ...body(context, vm),
              Positioned(left: 0, bottom: 0, child: characterNav(context, g, t, tab)),
              ?top,
              toastLane(g, top: 120),
            ]),
          );
        },
      );
}

Widget characterNav(BuildContext context, GameController g, L10n t, CharTab active) {
  final petsLocked = !g.sim.petsUnlocked; // NS 1, by the deepest realm reached (sim/pets.dart)
  void go(CharTab c) {
    if (c == active) return;
    if (c == CharTab.pets && petsLocked) return g.audio.sfx('ui_error');
    final p = charPaths[c];
    if (p != null) {
      g.audio.sfx('ui_tap');
      GoRouter.of(context).go(p);
    } else if (c == CharTab.pets && petsLocked) {
      g.audio.sfx('ui_error');
    } else {
      toast(g, t.chComingLater(c == CharTab.pets ? t.chNavPets : t.chNavCosmetics));
    }
  }

  return CharacterNav(active: active.index, tabs: [
    NavTab(t.chNavOverview, Glyphs.navOverview, onTap: () => go(CharTab.overview)),
    NavTab(t.chNavEquipment, Glyphs.navEquipment, onTap: () => go(CharTab.equipment)),
    NavTab(t.chNavTechniques, Glyphs.navTechniques, onTap: () => go(CharTab.techniques)),
    NavTab(t.chNavBag, Glyphs.navBag, onTap: () => go(CharTab.bag)),
    NavTab(t.chNavPets, Glyphs.navPets, locked: petsLocked, onTap: () => go(CharTab.pets),
        semantics: petsLocked ? t.lockedUntil(t.chNavPets, '${realms[unlockById('pets').realm].name} 1') : t.chNavPets),
    NavTab(t.chNavCosmetics, Glyphs.navCosmetics, onTap: () => go(CharTab.cosmetics)),
  ]);
}

/// The 1.5 px rosewood line between rows (`border-bottom: 1px solid rgba(232,182,87,.25)`).
const rowRule = BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x40E8B657))));

/// Body copy on the boards (`.body`: Nunito 700/800).
Text bodyText(String s, {double size = 11, Color color = K.muted, FontWeight weight = FontWeight.w700, double height = 1.25, int? maxLines,
        TextAlign align = TextAlign.left}) =>
    Text(s, maxLines: maxLines, overflow: maxLines == null ? null : TextOverflow.ellipsis, textAlign: align,
        style: nunito(size, color: color, weight: weight, height: height));

// ---- the Character screens' spacing (F30-F38), one set for all the tabs (2026-11-29)
/// The clear space between two sections (cards, windows, rows of controls), visible edge to visible edge.
const charGap = 8.0;

/// The space from a container's visible rim to its content: the same at the top, the bottom and the sides.
const charPad = 10.0;

/// A small caps label sits this far above its value, a title this far above its body text.
const charLabelGap = 4.0;

/// [KitWindow]: its rim drawn inside the box, out to the inner gold line (of the 22 px nine-slice border).
const charWinRim = 11.0;

/// A titled window: the visible foot of its banner (the 36 px banner frame drawn at top 2), from the window's top.
const charWinBanner = 33.0;

/// The kit's frames (KitWindow, KitCard, KitParchment) draw their visible edge this far inside their box at
/// the top and at the foot: two framed boxes [charBoxGap] apart show [charGap] between them.
const charFrameTop = 2.0, charFrameFoot = 2.5;
const charBoxGap = charGap - charFrameTop - charFrameFoot;

/// The sub-nav ledge's visible top (characterNav at y 744: its ledge art shows from 2.5 px under it), and the
/// visible foot of a Character screen's content, [charGap] above it.
const charNavLedge = 746.5;
const charContentBottom = charNavLedge - charGap;

/// The box foot of a framed section that ends the content ([charContentBottom] on screen).
const charFramedBottom = charContentBottom + charFrameFoot;

/// A [KitWindow] with a centred banner [title]: [child] sits [charPad] under the banner and [charPad]
/// above the inner rim, 21 px in from the sides (the rim plus [charPad]). With [scroll], content taller than
/// the window scrolls: it runs under the padding bands, which fade it out, so at rest (and scrolled to the end)
/// it keeps the same [charPad] at the top and the bottom.
Widget titledWindow(String title, double bannerW, Widget child, {bool scroll = false}) => Stack(clipBehavior: Clip.none, children: [
      const Positioned.fill(child: KitWindow(child: SizedBox.expand())),
      if (!scroll)
        Positioned(left: charWinRim + charPad, right: charWinRim + charPad, top: charWinBanner + charPad, bottom: charWinRim + charPad,
            child: child)
      else
        Positioned(left: charWinRim + charPad, right: charWinRim + charPad, top: charWinBanner, bottom: charWinRim,
            child: LayoutBuilder(builder: (c, box) {
              final f = charPad / box.maxHeight;
              return ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (r) => LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: const [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                    stops: [0, f, 1 - f, 1]).createShader(r),
                child: SingleChildScrollView(physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: charPad), child: child),
              );
            })),
      Positioned(left: 0, right: 0, top: 2, child: Center(child: FrameBox(Frame.banner, width: bannerW, height: 36,
          child: Center(child: St(title, size: 14))))),
    ]);
