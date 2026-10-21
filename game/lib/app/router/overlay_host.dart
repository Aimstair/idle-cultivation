// Draws the queued result cards and the offline return over every route (M1-PLAN §2.7).
// Unlock cards and toasts driven by SimEvents join this queue as their boards are built.

import 'package:flutter/material.dart';
import '../controller.dart';
import '../result_screen.dart';
import '../sheets.dart';

class OverlayHost extends StatelessWidget {
  final GameController g;
  final Widget child;
  const OverlayHost(this.g, {super.key, required this.child});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) => Stack(children: [
          Positioned.fill(child: child),
          if (g.result != null) Positioned.fill(child: ResultScreen(g, key: ValueKey(g.result))),
          if (g.pendingOffline != null) Positioned.fill(child: OfflineDialog(g, g.pendingOffline!)),
        ]),
      );
}
