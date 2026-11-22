// Breakthrough runs (board F09, decided 2026-11-23 with the user): a breakthrough is no longer instant.
// It drains its cost from current Qi (or HP for the body track) while a ring of 9 meridian nodes fills;
// the cost is never shown. Running dry fails on the spot (pool lost, Qi Deviation / Internal Injury).
// Leaving the screen pauses it for a short grace, then it is cancelled (what was put in is lost).
// Auto-Breakthrough keeps the instant path for levels 1-8 (sim/progression.dart).
part of '../data.dart';

/// Run length grows from [btMinSeconds] (Meridian Opening 1 / Copper Skin 1) to [btMaxSeconds]
/// (the last level before the M1 ceiling) on an exponential ramp; gates (level / layer 9) take
/// [btGateMult] times as long, so the Golden Core gate is about 3 minutes. Remote Config `bt_time_mult`
/// scales every run.
const btMinSeconds = 3.0, btMaxSeconds = 90.0, btGateMult = 2.0;

/// Leaving the screen (or the app) pauses a run; after this long away it is cancelled.
const btGraceSeconds = 10.0;

/// Meridian nodes on the ring (F09): the halfway and node beats, and the Surging Qi step.
const btNodes = 9;

double btDuration({required bool body, required int tier, required int level}) {
  final steps = body ? bodyStages.length * 9 - 1 : realmCeiling * 9 + 8;
  final x = ((tier * 9 + level - 1) / steps).clamp(0.0, 1.0);
  final base = btMinSeconds * math.pow(btMaxSeconds / btMinSeconds, x);
  return base * (level >= 9 ? btGateMult : 1) * Tunables.get('bt_time_mult').toDouble();
}

/// Speed pills used during a run: id -> (speed multiplier, seconds). Same cost, only faster.
const btSpeedPills = <String, (double, double)>{
  'swift_breath_pill': (2.0, 30.0),
  'dragon_pulse_pill': (3.0, 30.0),
};

/// Surging Qi: the ring leaps one node at once (its share of the cost is paid on the spot).
const btSurgePill = 'surging_qi_pill';

/// Refill pills offered on the run screen per track (existing restoration / healing pills).
const btRefillPills = <String, List<String>>{
  'qi': ['minor_qi_recovery_pill', 'qi_recovery_pill'],
  'hp': ['healing_pill', 'greater_healing_pill'],
};
