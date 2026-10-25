// Secondary-screen header (SCREENS-BRIEF §3.3, 14-UI-Tutorial §1.6): back button 44 x 44 at (10, 12) (board (8, 10), nudged in for rounded phone corners),
// the screen's seal (44 px at x 60), the title (`.st` 21 px at x 112), and on the right either the
// currencies the screen spends or one status widget.

import 'package:flutter/widgets.dart';
import 'buttons.dart';
import 'seals.dart';
import 'text.dart';

class ScreenHeader extends StatelessWidget {
  final String title, seal;
  final VoidCallback onBack;
  final String backLabel;
  /// Right side: `CurrencyStack` or a status pill, placed at its own position by the caller.
  final Widget? trailing;
  const ScreenHeader({super.key, required this.title, required this.seal, required this.onBack, this.backLabel = 'Back', this.trailing});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 64,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: onBack, semantics: backLabel)),
          Positioned(left: 60, top: 11, child: Seal(seal, size: 44, fontSize: 17)),
          Positioned(left: 112, top: 22, child: St(title, size: 21)),
          if (trailing != null) Positioned(right: 8, top: 10, child: trailing!),
        ]),
      );
}
