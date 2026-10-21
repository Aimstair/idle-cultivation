// Zones and the boss button (03-Combat-Maps A9-A10).
part of '../sim.dart';

extension SimZones on Sim {
  bool get bossUnlocked => s.zoneWins[2] >= winsToClear;
  bool get bossReady => bossUnlocked && (!s.bossCleared || s.bossRespawn <= 0);

  bool challengeBoss() {
    if (!bossReady || s.activity != Activity.battle) return false;
    s.zone = 3;
    enemy = null;
    respawnTimer = 0.4;
    return true;
  }

  void setZone(int z) {
    if (z < 0 || z > 2) return;
    if (z > 0 && s.zoneWins[z - 1] < winsToClear) return;
    s.zone = z;
    enemy = null;
    respawnTimer = 0.4;
  }
}
