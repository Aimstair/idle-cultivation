// Body stages of the HP track (content/02-Body, 03-Economy).
part of '../data.dart';

class BodyStageDef {
  final String id, name;
  final double base; // BODY_BASE (Tempering work of layer 1)
  final double defMult; // applied when the stage is COMPLETED
  final Map<String, int> materials; // to break out of this stage into the next
  const BodyStageDef(this.id, this.name, this.base, this.defMult, this.materials);
}

const bodyStages = <BodyStageDef>[
  BodyStageDef('copper', 'Copper Skin', 400, 1.4, {'copper_ore': 20, 'viper_blood': 3}),
  BodyStageDef('iron', 'Iron Bone', 12500, 1.4, {'iron_ore': 40, 'flame_ape_blood': 3}),
];

const mortalBodyHp = 100.0;
const mortalTemper = 1.0;
const baseDef = 2.0;

double hpWork(int s, int layer) {
  final b = bodyStages[s].base;
  if (layer >= 9) return 3 * b * math.pow(1.15, 7);
  return b * math.pow(1.15, layer - 1);
}

double hpCap(int s, int layer) {
  if (layer >= 9) return 1.6 * hpCap(s, 8);
  return 0.76 * hpWork(s, layer);
}

double hpStartMax(int s) => hpCap(s, 1) / 1.15;

double temperRate(int s, int layer) => 1.0 * math.pow(4, s) * math.pow(1.10, layer - 1);
