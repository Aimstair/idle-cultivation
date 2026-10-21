// Cultivation Grounds (content/15-Cultivation-Grounds).
part of '../data.dart';

class GroundDef {
  final String id, name, kind; // kind: meditate | train
  final double mult;
  final int minRealm;
  final String? image;
  const GroundDef(this.id, this.name, this.kind, this.mult, this.minRealm, this.image);
}

const grounds = <GroundDef>[
  GroundDef('humble_hut', 'Humble Hut', 'meditate', 1.0, 0, 'ground_humble_hut'),
  GroundDef('village_courtyard', 'Village Courtyard', 'train', 1.0, 1, 'ground_village_courtyard'),
  GroundDef('bamboo_hermitage', 'Bamboo Grove Hermitage', 'meditate', 1.10, 0, 'ground_bamboo_hermitage'),
];

GroundDef groundById(String id) => grounds.firstWhere((g) => g.id == id);
