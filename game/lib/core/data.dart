// Game data: content tables (content/) and balance constants (balance/), one part per design doc,
// so tuning never touches the simulation code. Every number comes from the design docs
// (03-Economy, content/01-Realms, 02-Body, 03-Combat-Maps, 05-Equipment, 06-Techniques).
// Pure Dart: no Flutter imports.

import 'dart:math' as math;

part 'content/realms.dart';
part 'content/body.dart';
part 'balance/vessel.dart';
part 'content/grounds.dart';
part 'content/elements.dart';
part 'content/maps.dart';
part 'content/items.dart';
part 'content/arts.dart';
part 'balance/player.dart';
