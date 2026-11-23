// Draws the modal at the head of the overlay queue (ui/modals/modal_queue.dart: the player's flow,
// then realm reached F06 -> unlock card F69 -> ground card F70; tips go to the F71 toast lane) and the
// offline return over every route (M1-PLAN §2.7). One modal at a time, so cards never stack.

import 'package:flutter/material.dart';
import '../controller.dart';
import '../services/boot.dart';
import '../ui/modals/f03_breakthrough.dart';
import '../ui/modals/f05_body_stage.dart';
import '../ui/modals/f06_realm_up.dart';
import '../ui/modals/f07_qi_deviation.dart';
import '../ui/modals/f08_roll_fail.dart';
import '../ui/modals/f21_tribulation.dart';
import '../ui/modals/f22_tribulation_fight.dart';
import '../ui/modals/f69_unlock.dart';
import '../ui/modals/f61_offline.dart';
import '../ui/modals/f70_ground_unlocked.dart';
import '../ui/modals/f71_toasts.dart';
import '../ui/modals/modal_queue.dart';
import '../ui/modals/f52_starter_offer.dart';
import '../ui/modals/f64_tutorial.dart';
import '../ui/modals/f66_menu.dart';
import '../ui/modals/f72_login_calendar.dart';
import '../ui/vm/onboarding.dart';

class OverlayHost extends StatelessWidget {
  final GameController g;
  final Widget child;
  const OverlayHost(this.g, {super.key, required this.child});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          // nothing opens over the launch (F00): queued modals and the offline return wait for the Hub
          final path = g.router?.routerDelegate.currentConfiguration.uri.path ?? '/';
          final launching = path == Boot.route;
          final m = launching ? null : g.modals.modal;
          return Stack(children: [
            Positioned.fill(child: child),
            // the F71A lane for the routes that draw none of their own (maps, dungeons, cosmetics, memories),
            // so a strip raised there shows instead of going stale
            if (lanelessRoute(path)) Positioned.fill(child: F71ToastLane(g, at: const ToastPlaces(stripTop: 122, origin: Offset(195, 232)))),
            // F64 tutorial layer (only on the activity screens, never under a modal)
            if (ShellDirector.current?.step case final st?) Positioned.fill(child: F64Tutorial(g, st)),
            if (m != null) Positioned.fill(child: _Appear(key: ValueKey(m.seq), child: modalFor(g, m))),
            if (g.pendingOffline != null && !launching) Positioned.fill(child: F61Offline(g, g.pendingOffline!)),
          ]);
        },
      );
}

/// The widget of a queued modal (`boardId` = the entry's board).
Widget modalFor(GameController g, ModalEntry e) => switch (e.board) {
      'F03' => F03Breakthrough(g, e),
      'F05' => F05BodyStage(g, e),
      'F06' => F06RealmUp(g, e),
      'F07' => F07QiDeviation(g, e),
      'F08' => F08RollFail(g, e),
      'F21' => F21Tribulation(g, e),
      'F22' => F22TribulationFight(g, e),
      'F69' => F69Unlock(g, e),
      'F70' => F70GroundUnlocked(g, e),
      'F52' => F52StarterOffer(g, e),
      'F66' => F66Menu(g, e),
      'F72' => F72LoginCalendar(g, e),
      _ => const SizedBox.shrink(),
    };

/// A short fade + settle when a modal appears (none under Reduce Motion).
class _Appear extends StatelessWidget {
  final Widget child;
  const _Appear({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      builder: (c, v, ch) => Opacity(opacity: v, child: Transform.scale(scale: .97 + .03 * v, child: ch)),
      child: child,
    );
  }
}

/// Routes whose screens draw no F71A toast lane of their own (the play screen, Character, life skills,
/// shop, quests and the rest call toastLane(); the launch, the opening and creation, and the boss-unlock
/// storyboard show no toasts).
bool lanelessRoute(String path) =>
    (path.startsWith('/map') && !path.startsWith('/map/unlock')) || path.startsWith('/dungeons') || path == '/memory' || path == '/cosmetics';
