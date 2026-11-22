// Loadouts (content/05-Equipment "Loadouts", 02-Systems "Loadouts (v1.0)", 14-UI-Tutorial F30; board F30):
// 3 one-tap gear sets (Meditate · Battle · Tribulation), unlocked at Foundation Establishment 1.
//
// The worn set follows your gear live: whatever you equip, Auto-equip best or the Prioritise chip you
// pick while it is worn is what it holds. One tap on another set stores the worn one and puts the other
// on (its sword, armour, accessories, pill pouch and Prioritise choice). A set used for the first time
// starts as a copy of what you wear, with its own Prioritise choice (Meditate Qi, Battle Damage,
// Tribulation Body), so Auto-equip best fills it. Long-press: rename, or overwrite it with what you
// wear. A piece that is gone (salvaged) or can't be worn leaves the slot as it is. Pieces saved in a
// set are kept from salvage like the worn ones. With the Karma perk Prepared Mind the set follows the
// activity (Meditate, Train, Battle each wear their assigned set), during Routines too.
part of '../sim.dart';

extension SimLoadouts on Sim {
  LoadoutsState get lo => s.lo;
  bool get loadoutsUnlocked => isUnlocked('loadouts');
  int get activeLoadout => lo.active;

  /// Longest custom name (as the F63 name field).
  static const nameMax = 16;

  /// Items held by a stored set that isn't worn (kept from salvage like the worn gear).
  bool inLoadout(int uid) {
    for (var i = 0; i < lo.sets.length; i++) {
      if (i != lo.active && lo.sets[i].saved && lo.sets[i].gear.containsValue(uid)) return true;
    }
    return false;
  }

  /// Equipped now, or saved in another loadout: salvage leaves it alone.
  bool isKept(int uid) => isEquipped(uid) || inLoadout(uid);

  void _storeWorn(Loadout l) {
    l.gear = Map<String, int>.of(s.equipped);
    l.prio = s.gearPriority;
    l.healPill = s.healPillPct;
    l.saved = true;
  }

  /// One tap: stores the worn set and puts set [i] on. False when locked, already worn or out of range.
  bool switchLoadout(int i, {bool auto = false}) {
    if (!loadoutsUnlocked || i < 0 || i >= lo.sets.length || i == lo.active) return false;
    _storeWorn(lo.sets[lo.active]);
    final l = lo.sets[i];
    if (!l.saved) {
      // first use: a copy of what you wear, with this set's own Prioritise choice
      l.gear = Map<String, int>.of(s.equipped);
      l.healPill = s.healPillPct;
      l.saved = true;
    } else {
      for (final k in gearSlots) {
        final uid = l.gear[k.name];
        if (uid == null) {
          if (slotOpen(k)) s.equipped.remove(k.name);
          continue;
        }
        final it = itemByUid(uid);
        if (it == null || !it.isGear || it.def.kind != k || equipBlockReason(it) != null) continue; // gone or not wearable: keep the slot
        s.equipped[k.name] = uid;
      }
      s.healPillPct = l.healPill;
    }
    s.gearPriority = l.prio;
    lo.active = i;
    _gearChanged();
    s.hp = math.min(s.hp, hpMaxEff);
    emit('loadoutSwitched', {'i': i, 'auto': auto});
    return true;
  }

  /// Long-press · Overwrite: set [i] now holds what you wear (gear, pill pouch, Prioritise choice).
  bool overwriteLoadout(int i) {
    if (!loadoutsUnlocked || i < 0 || i >= lo.sets.length) return false;
    _storeWorn(lo.sets[i]);
    emit('loadoutSaved', {'i': i});
    return true;
  }

  /// Long-press · Rename (blank = the default name).
  void renameLoadout(int i, String? name) {
    if (i < 0 || i >= lo.sets.length) return;
    var n = (name ?? '').trim();
    if (n.length > nameMax) n = n.substring(0, nameMax);
    lo.sets[i].name = n.isEmpty ? null : n;
  }

  /// Prepared Mind: the set [activity] (meditate | train | battle) wears.
  void assignLoadout(String activity, int i) {
    if (!const ['meditate', 'train', 'battle'].contains(activity) || i < 0 || i >= lo.sets.length) return;
    lo.byActivity[activity] = i;
  }

  bool get preparedMind => hasPerk('prepared_mind');

  /// Per step: with Prepared Mind, the worn set follows the activity (not during a tribulation fight).
  /// Only sets already used are worn, so an untouched set never strips your gear.
  void _loadoutTick() {
    if (trib != null || !preparedMind || !loadoutsUnlocked) return;
    final want = lo.byActivity[s.activity.name];
    if (want == null || want == lo.active || !lo.sets[want].saved) return;
    switchLoadout(want, auto: true);
  }
}
