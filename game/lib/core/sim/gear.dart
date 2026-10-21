// Bag, gear rolls, equip/salvage, pills and combat-art slots (content/05-Equipment).
part of '../sim.dart';

extension SimGear on Sim {
  int count(String defId) => s.bag.where((i) => i.defId == defId).fold(0, (a, b) => a + b.count);

  int get bagUsed => s.bag.length;

  Item? addItem(String defId, {int count = 1, Rarity rarity = Rarity.mortal, Map<String, double>? stats}) {
    final def = items[defId]!;
    final stack = def.kind == ItemKind.material || def.kind == ItemKind.pill;
    if (stack) {
      for (final it in s.bag) {
        if (it.defId == defId) {
          it.count += count;
          return it;
        }
      }
    }
    if (s.bag.length >= bagSize) {
      if (!stack) {
        s.stones += salvageStones[rarity.index];
        notice('bagFull', 'Bag full · ${def.name} salvaged');
        return null;
      }
    }
    final it = Item(s.nextUid++, defId, rarity: rarity, count: count, stats: stats);
    s.bag.add(it);
    return it;
  }

  void removeItem(String defId, int n) {
    for (final it in s.bag.toList()) {
      if (it.defId != defId || n <= 0) continue;
      final take = math.min(n, it.count);
      it.count -= take;
      n -= take;
      if (it.count <= 0) s.bag.remove(it);
    }
  }

  Map<String, double> rollGearStats(ItemKind k, Rarity r, String? swordType) {
    final i = r.index;
    double rr(List<List<double>> t) => s.rng.range(t[i][0], t[i][1]);
    switch (k) {
      case ItemKind.sword:
        return {'dmg': rr(swordDamage), if (swordType == 'saber') 'critDmg': 0.20};
      case ItemKind.robe:
        return {'hp': rr(robeHp).roundToDouble(), 'def': rr(robeDef)};
      case ItemKind.bracers:
        return {'atk': rr(bracerAtk), 'crit': rr(bracerCrit)};
      case ItemKind.boots:
        return {'spd': rr(bootSpd).roundToDouble(), 'dodge': rr(bootDodge)};
      default:
        return {};
    }
  }

  Item? addGear(String defId, Rarity r) {
    final def = items[defId]!;
    return addItem(defId, rarity: r, stats: rollGearStats(def.kind, r, def.swordType));
  }

  void equip(int uid) {
    final it = s.bag.firstWhere((i) => i.uid == uid);
    if (!it.isGear) return;
    s.equipped[it.def.kind.name] = uid;
    s.hp = math.min(s.hp, hpMaxEff);
  }

  void unequip(ItemKind k) {
    s.equipped.remove(k.name);
    s.hp = math.min(s.hp, hpMaxEff);
  }

  void salvage(int uid) {
    final it = s.bag.firstWhere((i) => i.uid == uid);
    if (!it.isGear) return;
    s.equipped.removeWhere((k, v) => v == uid);
    s.bag.remove(it);
    s.stones += salvageStones[it.rarity.index];
    s.hp = math.min(s.hp, hpMaxEff);
  }

  bool usePill(String defId) {
    if (count(defId) == 0) return false;
    if (defId == 'mending_pill') {
      if (s.injuries.isEmpty) return false;
      s.injuries.clear();
      removeItem(defId, 1);
      notice('heal', 'Meridians mended · all injuries cleared');
      return true;
    }
    return false;
  }

  void slotArt(int slot, String? artId) {
    if (slot >= openArtSlots) return;
    for (var i = 0; i < s.artSlots.length; i++) {
      if (s.artSlots[i] == artId) s.artSlots[i] = null;
    }
    s.artSlots[slot] = artId;
  }
}
