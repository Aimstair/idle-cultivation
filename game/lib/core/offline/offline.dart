// Offline progress (02-Systems §10): replays the fixed step, capped at 8 h.
part of '../sim.dart';

extension SimOffline on Sim {
  OfflineSummary simulateOffline(double seconds) {
    final capped = seconds > offlineCapSeconds;
    final secs = math.min(seconds, offlineCapSeconds);
    final qi0 = s.qiMax, hp0 = s.hpMax, st0 = s.stones, k0 = s.kills;
    final counts0 = {for (final it in s.bag) it.defId: count(it.defId)};
    _retreats = 0;
    _healed = 0;
    _actTime.clear();
    offline = true;
    var t = 0.0;
    while (t < secs) {
      step(combatTick);
      t += combatTick;
    }
    offline = false;
    events.removeWhere((e) => e.type != 'notice');
    final gained = <String, int>{};
    for (final it in s.bag) {
      final d = count(it.defId) - (counts0[it.defId] ?? 0);
      if (d > 0) gained[it.defId] = d;
    }
    // re-entering after offline can't carry an unfinished fight
    enemy = null;
    respawnTimer = 0.6;
    return OfflineSummary(secs, s.qiMax - qi0, s.hpMax - hp0, s.stones - st0, s.kills - k0, gained,
        Map.of(_actTime), _retreats, _healed, capped);
  }
}
