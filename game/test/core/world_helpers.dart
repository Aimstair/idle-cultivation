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

/// The M2 reference cultivator (content/maps_m2.dart) at [g]: the realm/level when this build models it
/// (else its last realm at level 9), the body and Max HP of the M2 ladder.
GameState refState2(double g) {
  final last = realms.length * 9 - 1;
  final gi = g.round().clamp(0, last);
  final s = GameState()
    ..realm = gi ~/ 9
    ..level = gi % 9 + 1;
  final (st, layer) = refBody2(g);
  s.bodyStage = st.clamp(-1, bodyStages.length - 1);
  s.bodyLayer = st < bodyStages.length ? layer : 9;
  s.hpMax = refHp2(g);
  s.hp = s.hpMax;
  s.qiMax = qiCap(s.realm, s.level);
  s.qi = s.qiMax;
  s.activity = Activity.battle;
  return s;
}
