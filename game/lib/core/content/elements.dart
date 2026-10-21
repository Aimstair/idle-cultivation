// Wu Xing elements (03-Combat-Maps A4).
part of '../data.dart';

enum Elem { none, metal, wood, water, fire, earth }

/// Overcoming cycle: Wood > Earth > Water > Fire > Metal > Wood.
double elementMod(Elem attacker, Elem target) {
  if (attacker == Elem.none || target == Elem.none) return 1.0;
  const beats = {
    Elem.wood: Elem.earth, Elem.earth: Elem.water, Elem.water: Elem.fire,
    Elem.fire: Elem.metal, Elem.metal: Elem.wood,
  };
  if (beats[attacker] == target) return 1.25;
  if (beats[target] == attacker) return 0.80;
  return 1.0;
}
