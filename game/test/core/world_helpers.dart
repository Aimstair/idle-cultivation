import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';

/// The reference cultivator of content/maps.dart at power point [g]: realm/level, the trailing body,
/// the reference Max HP, no gear and no arts, battling.
GameState refState(double g) {
  final gi = g.round().clamp(0, 44);
  final s = GameState()
    ..realm = gi ~/ 9
    ..level = gi % 9 + 1;
  final (st, layer) = refBody(g);
  s.bodyStage = st;
  s.bodyLayer = layer;
  s.hpMax = refHp(g);
  s.hp = s.hpMax;
  s.qiMax = qiCap(s.realm, s.level);
  s.qi = s.qiMax;
  s.activity = Activity.battle;
  return s;
}
