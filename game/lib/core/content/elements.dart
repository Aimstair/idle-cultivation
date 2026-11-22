// Wu Xing elements (03-Combat-Maps A4, content/06-Techniques).
part of '../data.dart';

enum Elem { none, metal, wood, water, fire, earth }

const elemNames = TrMap('elem', {Elem.none: 'None', Elem.metal: 'Metal', Elem.wood: 'Wood', Elem.water: 'Water', Elem.fire: 'Fire', Elem.earth: 'Earth'});

/// The glyph on nameplates and element discs (board F10/F11: 金 木 水 火 土).
const elemHanzi = {Elem.none: '', Elem.metal: '金', Elem.wood: '木', Elem.water: '水', Elem.fire: '火', Elem.earth: '土'};

/// Overcoming cycle: Wood > Earth > Water > Fire > Metal > Wood.
const elemBeats = {Elem.wood: Elem.earth, Elem.earth: Elem.water, Elem.water: Elem.fire, Elem.fire: Elem.metal, Elem.metal: Elem.wood};

/// Generating cycle (synergy): Wood -> Fire -> Earth -> Metal -> Water -> Wood.
const elemGenerates = {Elem.wood: Elem.fire, Elem.fire: Elem.earth, Elem.earth: Elem.metal, Elem.metal: Elem.water, Elem.water: Elem.wood};

double elementMod(Elem attacker, Elem target) {
  if (attacker == Elem.none || target == Elem.none) return 1.0;
  if (elemBeats[attacker] == target) return 1.25;
  if (elemBeats[target] == attacker) return 0.80;
  return 1.0;
}

/// A4: a method (or pet) whose element generates an art's element gives +10% damage on that art.
bool generates(Elem source, Elem art) => source != Elem.none && elemGenerates[source] == art;
