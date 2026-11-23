// Renaming the hero (pure; F56 name sheet, 05-Monetization "Name Talisman"): the name picked at creation
// (F63) is free; the first rename after it is free too; every later rename uses one Name Talisman, sold in
// the Jade shop (F57). The app renames only after the leaderboard server accepts the name, then calls
// [SimNaming.applyRename], which uses the free rename or a talisman only then.
part of '../sim.dart';

/// What the next rename costs: the free one, one Name Talisman, or none owned (buy one first).
enum RenameCost { free, talisman, buy }

extension SimNaming on Sim {
  RenameCost get renameCost =>
      !s.freeRenameUsed ? RenameCost.free : (s.nameTalismans > 0 ? RenameCost.talisman : RenameCost.buy);
  bool get canRename => renameCost != RenameCost.buy;

  /// Jade shop: one Name Talisman for [nameTalismanJade] Jade (no limit).
  bool buyNameTalisman() {
    if (s.jade < nameTalismanJade) return false;
    s.jade -= nameTalismanJade;
    s.nameTalismans++;
    emit('nameTalismanBought', {'owned': s.nameTalismans});
    return true;
  }

  /// Renames the hero to [name] (brush name [hanzi]) once the server took it: uses the free rename, else
  /// one Name Talisman. The same name again costs nothing. False (nothing changes) when neither is left.
  bool applyRename(String name, {String hanzi = ''}) {
    if (name == s.name) {
      s.nameHanzi = hanzi;
      return true;
    }
    switch (renameCost) {
      case RenameCost.free:
        s.freeRenameUsed = true;
      case RenameCost.talisman:
        s.nameTalismans--;
      case RenameCost.buy:
        return false;
    }
    s.name = name;
    s.nameHanzi = hanzi;
    emit('renamed', {'name': name, 'talismans': s.nameTalismans});
    return true;
  }
}
