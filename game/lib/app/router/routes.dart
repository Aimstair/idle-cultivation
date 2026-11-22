// go_router (M1-PLAN §2.7): one route per full-screen board. The play screen switches Hub (F01) / Train
// (F02) / Battle by the current activity, as the activity tiles do; Character (F30-F34) and Pavilion (F53) are routes.
// Every route sits inside the 390 x 844 phone frame with the overlay host on top.

import 'dart:math' as math;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/app_localizations.dart';
import '../controller.dart';
import '../play_view.dart';
import '../services/boot.dart';
import '../ui/kit/bleed.dart';
import '../ui/kit/ink_wipe.dart';
import '../ui/screens/f09_breakthrough.dart';
import '../ui/screens/f00_launch.dart';
import '../ui/screens/f01_hub.dart';
import '../ui/screens/f02_train.dart';
import '../ui/screens/f10_battle.dart';
import '../ui/screens/f12_world.dart';
import '../ui/screens/f13_region.dart';
import '../ui/screens/f15_stage.dart';
import '../ui/screens/f17_dungeons.dart';
import '../ui/screens/f18_dungeon_clear.dart';
import '../ui/modals/f16_boss_unlock.dart';
import '../ui/screens/f30_equipment.dart';
import '../ui/screens/f31_overview.dart';
import '../ui/screens/f33_techniques.dart';
import '../ui/screens/f34_bag.dart';
import '../ui/screens/f53_sword_pavilion.dart';
import '../services/prefs.dart';
import '../ui/screens/f50_shop.dart';
import '../ui/screens/f63_create.dart';
import '../ui/screens/f35_cosmetics.dart';
import '../ui/screens/f58_event.dart';
import '../ui/screens/f59_wheel.dart';
import '../ui/screens/f67_settings.dart';
import '../ui/vm/onboarding.dart';
import '../ui/screens/f23_rebirth.dart';
import '../ui/screens/f40_workers.dart';
import '../ui/screens/f41_mining.dart';
import '../ui/screens/f42_alchemy.dart';
import '../ui/screens/f43_forge.dart';
import '../ui/screens/skill_cooking.dart';
import '../ui/screens/skill_gather.dart';
import '../ui/screens/f60_routine.dart';
import '../../core/data.dart' show PerkBranch, maps, regions;
import '../ui/screens/f19_trial_tower.dart';
import '../ui/screens/f24_karma.dart';
import '../ui/screens/f62_intro.dart';
import '../ui/screens/f65_memory.dart';
import '../ui/screens/f54_quests.dart';
import '../ui/screens/f56_leaderboards.dart';
import '../ui/screens/f68_mail.dart';
import '../env.dart';
import '../ui/screens/dev_dyes.dart';
import '../ui/screens/f37_pets.dart';
import '../ui/screens/f38_pet_detail.dart';
import '../ui/screens/f44_fields.dart';
import 'overlay_host.dart';

GoRouter buildRouter(GameController g) {
  ShellDirector.attach(g); // tutorial, tips, starter offer, daily login (ui/vm/onboarding.dart)
  // every start opens on the launch (F00: splash -> loading -> ready), which then goes to the Hub or the
  // opening cutscene; dev board states (?board=, ?demo=) open their screen at once (services/boot.dart)
  final launch = Boot.showLaunch;
  return GoRouter(
      initialLocation: launch ? Boot.route : null,
      overridePlatformDefaultLocation: launch,
      routes: [
        ShellRoute(
          // the pages' navigator must not clip to the stage: screens paint their backgrounds into the
          // bleed (kit/bleed.dart); PhoneFrame clips to the phone
          clipBehavior: Clip.none,
          builder: (context, state, child) => PhoneFrame(g, child: OverlayHost(g, child: child)),
          routes: [
            GoRoute(path: Boot.route, pageBuilder: (c, s) => NoTransitionPage(child: F00Launch(g))),
            GoRoute(path: '/', pageBuilder: (c, s) => FadeRisePage(child: PlayScreen(g))),
            // Character (F30-F34) and the Sword Pavilion (F53); /gear is the Hub's Gear rail (= Equipment)
            GoRoute(path: '/gear', pageBuilder: (c, s) => FadeRisePage(child: F30Equipment(g))),
            GoRoute(path: '/character/overview', pageBuilder: (c, s) => FadeRisePage(child: F31Overview(g))),
            GoRoute(path: '/character/equipment', pageBuilder: (c, s) => FadeRisePage(
                child: F30Equipment(g, key: ValueKey(s.uri.toString()), initialItem: int.tryParse(s.uri.queryParameters['item'] ?? '')))),
            GoRoute(path: '/character/techniques', pageBuilder: (c, s) => FadeRisePage(child: F33Techniques(g))),
            GoRoute(path: '/character/bag', pageBuilder: (c, s) => FadeRisePage(child: F34Bag(g))),
            // Maps and dungeons (F12-F18): /map/region/:r and /map/stage/:m take 1-based numbers;
            // ?f=meditate|train|battle opens a filter, ?sel=map06|<ground id> a sheet, ?zone=N a zone card
            GoRoute(path: '/map', pageBuilder: (c, s) => FadeRisePage(child: F12World(g))),
            GoRoute(path: '/map/region/:r', pageBuilder: (c, s) => FadeRisePage(child: F13Region(g,
                key: ValueKey(s.uri.toString()),
                region: ((int.tryParse(s.pathParameters['r'] ?? '') ?? 1) - 1).clamp(0, regions.length - 1),
                filter: MapFilter.values.firstWhere((f) => f.name == s.uri.queryParameters['f'], orElse: () => MapFilter.all),
                select: s.uri.queryParameters['sel']))),
            GoRoute(path: '/map/stage/:m', pageBuilder: (c, s) => FadeRisePage(child: F15Stage(g,
                key: ValueKey(s.uri.toString()),
                map: ((int.tryParse(s.pathParameters['m'] ?? '') ?? 1) - 1).clamp(0, maps.length - 1),
                zone: int.tryParse(s.uri.queryParameters['zone'] ?? '')))),
            GoRoute(path: '/map/unlock/:m', pageBuilder: (c, s) => FadeRisePage(child: F16BossUnlock(g,
                map: ((int.tryParse(s.pathParameters['m'] ?? '') ?? 1) - 1).clamp(0, maps.length - 1)))),
            GoRoute(path: '/dungeons', pageBuilder: (c, s) => FadeRisePage(child: F17Dungeons(g, key: ValueKey(s.uri.toString()),
                select: s.uri.queryParameters['sel']))), // ?sel=d1|d2 selects a card
            GoRoute(path: '/dungeons/clear', pageBuilder: (c, s) => FadeRisePage(child: F18DungeonClear(g))),
            GoRoute(path: '/pavilion', pageBuilder: (c, s) => FadeRisePage(child: F53SwordPavilion(g))),
            // life skills (F40-F47), Rebirth (F23), Routine (F60); /life/forge?tab=craft|enhance|reforge|salvage
            GoRoute(path: '/life/workers', pageBuilder: (c, s) => FadeRisePage(child: F40Workers(g))),
            GoRoute(path: '/life/mining', pageBuilder: (c, s) => FadeRisePage(child: F41Mining(g))),
            GoRoute(path: '/life/alchemy', pageBuilder: (c, s) => FadeRisePage(child: F42Alchemy(g))),
            GoRoute(path: '/life/forge', pageBuilder: (c, s) => FadeRisePage(child: F43Forge(g, key: ValueKey(s.uri.toString()),
                tab: s.uri.queryParameters['tab'] ?? 'enhance'))),
            GoRoute(path: '/rebirth', pageBuilder: (c, s) => FadeRisePage(child: F23Rebirth(g))),
            // M2 Pets (F37, F38 /pets/:id) and Spirit Fields (F44)
            GoRoute(path: '/pets', pageBuilder: (c, s) => FadeRisePage(child: F37Pets(g))),
            GoRoute(path: '/pets/:id', pageBuilder: (c, s) => FadeRisePage(child: F38PetDetail(g, key: ValueKey(s.uri.toString()),
                id: s.pathParameters['id'] ?? ''))),
            GoRoute(path: '/life/fields', pageBuilder: (c, s) => FadeRisePage(child: F44Fields(g))),
            // M2 Woodcutting, Fishing, Cooking (F41's layout, 14-UI-Tutorial "Skill detail")
            GoRoute(path: '/life/woodcutting', pageBuilder: (c, s) => FadeRisePage(child: GatherScreen(g, skill: 'woodcutting'))),
            GoRoute(path: '/life/fishing', pageBuilder: (c, s) => FadeRisePage(child: GatherScreen(g, skill: 'fishing'))),
            GoRoute(path: '/life/cooking', pageBuilder: (c, s) => FadeRisePage(child: CookingScreen(g))),
            // M2: Past-Life Perks (?branch=dao|body|fortune&sel=<perk>), Trial Tower, Memory Fragments (?f=N), opening (?frame=1-4, ?replay=1)
            GoRoute(path: '/karma', pageBuilder: (c, s) => FadeRisePage(child: F24Karma(g, key: ValueKey(s.uri.toString()),
                branch: PerkBranch.values.where((b) => b.name == s.uri.queryParameters['branch']).firstOrNull, select: s.uri.queryParameters['sel']))),
            GoRoute(path: '/tower', pageBuilder: (c, s) => FadeRisePage(child: F19TrialTower(g))),
            GoRoute(path: '/memory', pageBuilder: (c, s) => FadeRisePage(child: F65Memory(g, key: ValueKey(s.uri.toString()),
                open: int.tryParse(s.uri.queryParameters['f'] ?? '')))),
            GoRoute(path: '/intro', pageBuilder: (c, s) => FadeRisePage(child: F62Intro(g, key: ValueKey(s.uri.toString()),
                frame: int.tryParse(s.uri.queryParameters['frame'] ?? '') ?? 1, replay: s.uri.queryParameters['replay'] == '1'))),
            // M2 quests (F54 Daily / Weekly / Path, F55 Honours = /achievements), ranks (F56), mail (F68)
            GoRoute(path: '/quests', pageBuilder: (c, s) => FadeRisePage(child: F54Quests(g, key: ValueKey(s.uri.toString()),
                tab: QuestTab.values.firstWhere((x) => x.name == s.uri.queryParameters['tab'], orElse: () => QuestTab.daily)))),
            GoRoute(path: '/achievements', pageBuilder: (c, s) => FadeRisePage(child: F54Quests(g, tab: QuestTab.honours))),
            GoRoute(path: '/ranks', pageBuilder: (c, s) => FadeRisePage(child: F56Leaderboards(g, key: ValueKey(s.uri.toString()),
                tab: s.uri.queryParameters['tab'], naming: s.uri.queryParameters['name'] == '1'))), // ?tab=realm|power|tower, &name=1 the name sheet
            GoRoute(path: '/mail', pageBuilder: (c, s) => FadeRisePage(child: F68Mail(g))),
            GoRoute(path: '/routine', pageBuilder: (c, s) => FadeRisePage(child: F60Routine(g))),
            // Shell (F50-F67): shop tabs, settings, character creation on a fresh save
            GoRoute(path: '/shop', redirect: (c, s) => '/shop/featured'),
            GoRoute(path: '/shop/:tab', pageBuilder: (c, s) => FadeRisePage(child: F50Shop(g, key: ValueKey(s.uri.toString()),
                tab: const {'jade': ShopTab.jade, 'noads': ShopTab.noAds, 'jadeshop': ShopTab.jadeShop}[s.pathParameters['tab']] ?? ShopTab.featured))),
            GoRoute(path: '/settings', pageBuilder: (c, s) => FadeRisePage(child: F67Settings(g))),
            // F09: the full-screen breakthrough run (sim/bt_run.dart)
            GoRoute(path: '/breakthrough', pageBuilder: (c, s) => FadeRisePage(child: F09Breakthrough(g))),
            GoRoute(path: '/create', pageBuilder: (c, s) => FadeRisePage(child: F63Create(g))),
            // M2 cosmetics and the event (F35, F58, F59); /cosmetics?tab=auras, /wheel?odds=1 opens the Odds sheet
            GoRoute(path: '/cosmetics', pageBuilder: (c, s) => FadeRisePage(child: F35Cosmetics(g, key: ValueKey(s.uri.toString()),
                tab: s.uri.queryParameters['tab'] == 'auras' ? 1 : 0))),
            GoRoute(path: '/event', pageBuilder: (c, s) => FadeRisePage(child: F58Event(g))),
            GoRoute(path: '/wheel', pageBuilder: (c, s) => FadeRisePage(child: F59Wheel(g, odds: s.uri.queryParameters['odds'] == '1'))),
          ],
        ),
        // dev: the robe-dye check sheet, full window (screens/dev_dyes.dart)
        if (Env.current.debugTools) GoRoute(path: '/dev/dyes', pageBuilder: (c, s) => const NoTransitionPage(child: DevDyes())),
      ],
    );
}

/// The phone-sized game (390 x 844) scaled to the window. On a phone (immersive, main.dart: the status and
/// nav bars hidden) it covers the whole screen when that trims at most 3% off two edges (a 20:9 phone loses
/// ~5 px a side); a very different shape (tablet, desktop window) shows the whole stage with dark bands.
class PhoneFrame extends StatelessWidget {
  final GameController g;
  final Widget child;
  const PhoneFrame(this.g, {super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // the whole 390 x 844 stage always shows (contain: the UI is never trimmed); what the phone has
    // beyond it on either axis is the bleed, which screens fill with their own backgrounds (kit/bleed.dart)
    final body = LayoutBuilder(builder: (context, box) {
      final s = math.min(box.maxWidth / 390, box.maxHeight / 844);
      final bx = math.max(0.0, (box.maxWidth / s - 390) / 2), by = math.max(0.0, (box.maxHeight / s - 844) / 2);
      final stage = SizedBox(
        width: 390,
        height: 844,
        // Settings · Reduce motion stops every loop (kit Looping reads disableAnimations)
        child: ListenableBuilder(listenable: AppPrefs.i, builder: (context, _) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: AppPrefs.i.reduceMotion || MediaQuery.of(context).disableAnimations),
          child: StageBleed(x: bx, y: by, child: ClipRect(
              clipper: _BleedClip(bx, by), // past the stage only as far as the phone reaches
              child: Listener(onPointerDown: (_) => g.audio.unlock(), child: child))),
        )),
      );
      // the stage keeps its 390 x 844 layout whatever the phone; the scale fits it
      return ClipRect(child: SizedBox.expand(child: Transform.scale(scale: s,
          child: OverflowBox(minWidth: 390, maxWidth: 390, minHeight: 844, maxHeight: 844, child: stage))));
    });
    final phone = defaultTargetPlatform == TargetPlatform.android;
    return Scaffold(backgroundColor: const Color(0xFF1A0804), body: phone ? body : SafeArea(child: body));
  }
}

class _BleedClip extends CustomClipper<Rect> {
  final double x, y;
  _BleedClip(this.x, this.y);
  @override
  Rect getClip(Size size) => Rect.fromLTRB(-x, -y, size.width + x, size.height + y);
  @override
  bool shouldReclip(_BleedClip o) => o.x != x || o.y != y;
}

/// The routes' page: a soft fade with an 8 px rise (220 ms, ease-out cubic) on push, the reverse on pop.
/// Siblings swapped in place (Character tabs, quest tabs) update the same page and do not animate.
/// Under Reduce Motion the page appears at once (the route still takes its 220 ms, unseen).
class FadeRisePage<T> extends CustomTransitionPage<T> {
  const FadeRisePage({required super.child})
      : super(
          transitionDuration: const Duration(milliseconds: 220),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          transitionsBuilder: _fadeRise,
        );

  static Widget _fadeRise(BuildContext context, Animation<double> a, Animation<double> b, Widget child) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    final k = a.drive(CurveTween(curve: Curves.easeOutCubic)); // listens to the route only while shown
    return FadeTransition(
      opacity: k,
      child: AnimatedBuilder(animation: k, child: child, builder: (c, child) => Transform.translate(offset: Offset(0, 8 * (1 - k.value)), child: child)),
    );
  }
}

class PlayScreen extends StatelessWidget {
  final GameController g;
  const PlayScreen(this.g, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: Color(0xFF1A0804));
          // what shows is the view's (play_view.dart): a retreat holds Battle through its warning beat,
          // then swaps under the ink wipe; a tile tap swaps at once
          final v = g.view;
          final shown = v.key(g.state, g.sim);
          // Hub / Train / Battle crossfade (350 ms) when the activity changes; at once under Reduce Motion
          // or under the ink
          final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
          final wipe = v.wipe;
          final t = L10n.of(context);
          return Stack(children: [
            Positioned.fill(child: AnimatedSwitcher(
              duration: still || v.fx != null ? Duration.zero : const Duration(milliseconds: 350),
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut,
              child: KeyedSubtree(
                key: ValueKey(shown),
                child: switch (shown) { PlayKey.battle => F10Battle(g), PlayKey.train => F02Train(g), PlayKey.hub => F01Hub(g) },
              ),
            )),
            if (wipe != null)
              Positioned.fill(child: v.fx == PlayFx.retreat
                  ? InkWipe(progress: wipe, seal: v.retreatTo == 'meditate' ? '調息' : '養', line: v.retreatTo == 'meditate' ? t.pvResting : t.pvRecovering)
                  : InkWipe(progress: wipe, fromRight: true, seal: '戰', line: t.pvToBattle)),
          ]);
        },
      );
}
