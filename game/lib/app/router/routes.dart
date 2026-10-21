// go_router (M1-PLAN §2.7): one route per full-screen board. The play screen switches Hub (F01) / Train
// (F02) / Battle by the current activity, as the activity tiles do; Gear (F30) is its own route.
// Every route sits inside the 390 x 844 phone frame with the overlay host on top.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/model.dart';
import '../battle_screen.dart';
import '../character_screen.dart';
import '../controller.dart';
import '../ui/screens/f01_hub.dart';
import '../ui/screens/f02_train.dart';
import 'overlay_host.dart';

GoRouter buildRouter(GameController g) => GoRouter(
      routes: [
        ShellRoute(
          builder: (context, state, child) => PhoneFrame(g, child: OverlayHost(g, child: child)),
          routes: [
            GoRoute(path: '/', pageBuilder: (c, s) => NoTransitionPage(child: PlayScreen(g))),
            GoRoute(path: '/gear', pageBuilder: (c, s) => NoTransitionPage(child: CharacterScreen(g))),
          ],
        ),
      ],
    );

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
                child: ClipRect(child: Listener(onPointerDown: (_) => g.audio.unlock(), child: child)),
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
          return battle ? BattleScreen(g) : train ? F02Train(g) : F01Hub(g);
        },
      );
}
