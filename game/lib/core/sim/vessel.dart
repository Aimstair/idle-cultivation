// Activities and tap to cultivate (Vessel Model v2, design/screens/VESSEL-V2.md).
part of '../sim.dart';

extension SimVessel on Sim {
  void setActivity(Activity a) {
    if (a == Activity.battle && !battleUnlocked) return;
    if (trib != null) return; // mid-tribulation: the fight finishes first
    s.activity = a;
    s.routineReturnToBattle = false;
    s.refillPlan = 0; // a manual choice ends Postpone & refill
    if (!rt3.driving) pauseRoutine(); // tapping a tile pauses the Routine (14-UI-Tutorial §2: "Routine paused")
    if (a == Activity.battle) {
      respawnTimer = 0.6;
      enemy = null;
    }
  }

  /// Tap to cultivate (online only): one second of the current rate, at most once per 0.1 s.
  /// The gain follows the vessel rules (fill the pool, then raise Max at 25%). Returns the gain.
  double tap() {
    if (s.activity == Activity.battle) return 0;
    if (s.lastTapAt >= 0 && s.playSeconds - s.lastTapAt < tapMinInterval - 1e-9) return 0;
    s.lastTapAt = s.playSeconds;
    final meditate = s.activity == Activity.meditate;
    final amount = (meditate ? qiRateNow : temperNow) * tapSeconds * perkTapMult; // Steady Palm (sim/karma.dart)
    if (meditate) {
      _addQi(amount, true);
    } else {
      _addHp(amount, true);
    }
    emit('tapGained', {'amount': amount, 'kind': meditate ? 'qi' : 'hp'});
    return amount;
  }
}
