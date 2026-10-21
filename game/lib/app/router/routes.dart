// go_router (M1-PLAN §2.7): one route per full-screen board. The play screen switches Hub (F01) / Train
// (F02) / Battle by the current activity, as the activity tiles do; Character (F30-F34) and Pavilion (F53) are routes.
// Every route sits inside the 390 x 844 phone frame with the overlay host on top.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/model.dart';
import '../controller.dart';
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
import '../ui/screens/f67_settings.dart';
import '../ui/vm/onboarding.dart';
import '../ui/screens/f23_rebirth.dart';
import '../ui/screens/f40_workers.dart';
import '../ui/screens/f41_mining.dart';
import '../ui/screens/f42_alchemy.dart';
import '../ui/screens/f43_forge.dart';
import '../ui/screens/f60_routine.dart';
import 'overlay_host.dart';

GoRouter buildRouter(GameController g) {
  ShellDirector.attach(g); // tutorial, tips, starter offer, daily login (ui/vm/onboarding.dart)
  return GoRouter(
      routes: [
        ShellRoute(
          builder: (context, state, child) => PhoneFrame(g, child: OverlayHost(g, child: child)),
          routes: [
            GoRoute(path: '/', pageBuilder: (c, s) => NoTransitionPage(child: PlayScreen(g))),
            // Character (F30-F34) and the Sword Pavilion (F53); /gear is the Hub's Gear rail (= Equipment)
            GoRoute(path: '/gear', pageBuilder: (c, s) => NoTransitionPage(child: F30Equipment(g))),
            GoRoute(path: '/character/overview', pageBuilder: (c, s) => NoTransitionPage(child: F31Overview(g))),
            GoRoute(path: '/character/equipment', pageBuilder: (c, s) => NoTransitionPage(
                child: F30Equipment(g, key: ValueKey(s.uri.toString()), initialItem: int.tryParse(s.uri.queryParameters['item'] ?? '')))),
            GoRoute(path: '/character/techniques', pageBuilder: (c, s) => NoTransitionPage(child: F33Techniques(g))),
            GoRoute(path: '/character/bag', pageBuilder: (c, s) => NoTransitionPage(child: F34Bag(g))),
            // Maps and dungeons (F12-F18): /map/region/:r and /map/stage/:m take 1-based numbers;
            // ?f=meditate|train|battle opens a filter, ?sel=map06|<ground id> a sheet, ?zone=N a zone card
            GoRoute(path: '/map', pageBuilder: (c, s) => NoTransitionPage(child: F12World(g))),
            GoRoute(path: '/map/region/:r', pageBuilder: (c, s) => NoTransitionPage(child: F13Region(g,
                key: ValueKey(s.uri.toString()),
                region: ((int.tryParse(s.pathParameters['r'] ?? '') ?? 1) - 1).clamp(0, 2),
                filter: MapFilter.values.firstWhere((f) => f.name == s.uri.queryParameters['f'], orElse: () => MapFilter.all),
                select: s.uri.queryParameters['sel']))),
            GoRoute(path: '/map/stage/:m', pageBuilder: (c, s) => NoTransitionPage(child: F15Stage(g,
                key: ValueKey(s.uri.toString()),
                map: ((int.tryParse(s.pathParameters['m'] ?? '') ?? 1) - 1).clamp(0, 7),
                zone: int.tryParse(s.uri.queryParameters['zone'] ?? '')))),
            GoRoute(path: '/map/unlock/:m', pageBuilder: (c, s) => NoTransitionPage(child: F16BossUnlock(g,
                map: ((int.tryParse(s.pathParameters['m'] ?? '') ?? 1) - 1).clamp(0, 7)))),
            GoRoute(path: '/dungeons', pageBuilder: (c, s) => NoTransitionPage(child: F17Dungeons(g))),
            GoRoute(path: '/dungeons/clear', pageBuilder: (c, s) => NoTransitionPage(child: F18DungeonClear(g))),
            GoRoute(path: '/pavilion', pageBuilder: (c, s) => NoTransitionPage(child: F53SwordPavilion(g))),
            // life skills (F40-F47), Rebirth (F23), Routine (F60); /life/forge?tab=craft|enhance|reforge|salvage
            GoRoute(path: '/life/workers', pageBuilder: (c, s) => NoTransitionPage(child: F40Workers(g))),
            GoRoute(path: '/life/mining', pageBuilder: (c, s) => NoTransitionPage(child: F41Mining(g))),
            GoRoute(path: '/life/alchemy', pageBuilder: (c, s) => NoTransitionPage(child: F42Alchemy(g))),
            GoRoute(path: '/life/forge', pageBuilder: (c, s) => NoTransitionPage(child: F43Forge(g, key: ValueKey(s.uri.toString()),
                tab: s.uri.queryParameters['tab'] ?? 'enhance'))),
            GoRoute(path: '/rebirth', pageBuilder: (c, s) => NoTransitionPage(child: F23Rebirth(g))),
            GoRoute(path: '/routine', pageBuilder: (c, s) => NoTransitionPage(child: F60Routine(g))),
            // Shell (F50-F67): shop tabs, settings, character creation on a fresh save
            GoRoute(path: '/shop', redirect: (c, s) => '/shop/featured'),
            GoRoute(path: '/shop/:tab', pageBuilder: (c, s) => NoTransitionPage(child: F50Shop(g, key: ValueKey(s.uri.toString()),
                tab: const {'jade': ShopTab.jade, 'noads': ShopTab.noAds, 'jadeshop': ShopTab.jadeShop}[s.pathParameters['tab']] ?? ShopTab.featured))),
            GoRoute(path: '/settings', pageBuilder: (c, s) => NoTransitionPage(child: F67Settings(g))),
            GoRoute(path: '/create', pageBuilder: (c, s) => NoTransitionPage(child: F63Create(g))),
          ],
        ),
      ],
    );
}

/// The phone-sized game (390 x 844) scaled to the window.
class PhoneFrame extends StatelessWidget {
  final GameController g;
  final Widget child;
  const PhoneFrame(this.g, {super.key, required this.child});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: FittedBox(
              child: SizedBox(
                width: 390,
                height: 844,
                // Settings · Reduce motion stops every loop (kit Looping reads disableAnimations)
                child: ListenableBuilder(listenable: AppPrefs.i, builder: (context, _) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(disableAnimations: AppPrefs.i.reduceMotion || MediaQuery.of(context).disableAnimations),
                  child: ClipRect(child: Listener(onPointerDown: (_) => g.audio.unlock(), child: child)),
                )),
              ),
            ),
          ),
        ),
      );
}

class PlayScreen extends StatelessWidget {
  final GameController g;
  const PlayScreen(this.g, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: Color(0xFF1A0804));
          final s = g.state;
          final battle = s.activity == Activity.battle || (s.activity == Activity.train && s.routineReturnToBattle);
          final train = s.activity == Activity.train && !battle;
          return battle ? F10Battle(g) : train ? F02Train(g) : F01Hub(g);
        },
      );
}
