// Combat arts and their slots (content/06-Techniques, 00-Registry).
part of '../data.dart';

class ArtDef {
  final String id, name, icon;
  final Elem element;
  final double mult, qiCost, cooldown;
  final double rootChance;
  const ArtDef(this.id, this.name, this.icon, this.element, this.mult, this.qiCost, this.cooldown, {this.rootChance = 0});
}

const arts = <String, ArtDef>{
  'vine_bind': ArtDef('vine_bind', 'Vine Bind', 'art_vine_bind', Elem.wood, 1.0, 0.03, 6, rootChance: 0.25),
  'flying_sword': ArtDef('flying_sword', 'Flying Sword', 'art_flying_sword', Elem.metal, 1.5, 0.03, 4),
};

/// Combat-art slots open at: slot 1 from the start, slot 2 at FE 1, slot 3 at SF 1 (00-Registry).
const artSlotRealm = [0, 3, 6];
