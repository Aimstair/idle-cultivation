// Riverpod providers (M1-PLAN §2.6). The game controller is one long-lived service; screens still
// receive it directly and rebuild through its ChangeNotifier. Services (auth, purchases, ads) join in S5.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'controller.dart';

final gameProvider = Provider<GameController>((ref) {
  final g = GameController();
  ref.onDispose(g.dispose);
  return g;
});
