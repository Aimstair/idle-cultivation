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
