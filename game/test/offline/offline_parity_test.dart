// Offline parity (M1-PLAN §2.5): the analytic offline run (closed-form Meditate/Train, sampled and
// extrapolated Battle, bulk workers) against the fine 100 ms replay, over 1 h and 8 h fixtures.
// Both runs are stochastic (the fine replay is one draw of the real fights), so for the fighting
// fixtures the test compares the means over 4 seeds within ±2% on Max Qi, Max HP, stones and kills,
// and each single run within ±6%. Meditation is deterministic and must match within ±0.1%.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'offline_fixtures.dart';

class _Run {
  final double qiMax, hpMax, stones, kills, copper;
  _Run(Sim sim, OfflineSummary sum)
      : qiMax = sim.s.qiMax,
        hpMax = sim.s.hpMax,
        stones = sum.stonesGained,
        kills = sum.kills.toDouble(),
        copper = sum.lifeSkills['mining']?['copper_ore'] ?? 0;
}

double _rel(double a, double b) => b.abs() < 1e-9 ? (a - b).abs() : (a / b - 1).abs();

void main() {
  final fixtures = {'meditate': fixtureMeditate, 'battle': fixtureBattle, 'routine': fixtureRoutine};
  for (final f in fixtures.entries) {
    for (final hours in [1.0, 8.0]) {
      test('${f.key} ${hours.round()} h: analytic matches the 100 ms replay', () {
        final seeds = f.key == 'meditate' ? [0] : [0, 1, 2, 3];
        final a = <_Run>[], b = <_Run>[];
        for (final seed in seeds) {
          final base = f.value();
          if (seed > 0) base.rng = Rng(seed * 7919);
          final sa = simOf(copyState(base)), sb = simOf(copyState(base));
          a.add(_Run(sa, sa.simulateOffline(hours * 3600)));
          b.add(_Run(sb, sb.simulateOffline(hours * 3600, fine: true)));
        }
        final single = f.key == 'meditate' ? 0.001 : 0.06;
        final metrics = <String, double Function(_Run)>{
          'Max Qi': (r) => r.qiMax, 'Max HP': (r) => r.hpMax, 'stones': (r) => r.stones, 'kills': (r) => r.kills,
          'Copper Ore (worker)': (r) => r.copper,
        };
        for (final m in metrics.entries) {
          for (var i = 0; i < seeds.length; i++) {
            expect(_rel(m.value(a[i]), m.value(b[i])), lessThanOrEqualTo(m.key == 'Copper Ore (worker)' ? 0.01 : single),
                reason: '${m.key} seed ${seeds[i]}: ${m.value(a[i])} vs ${m.value(b[i])}');
          }
          final ma = a.fold<double>(0, (x, r) => x + m.value(r)) / a.length;
          final mb = b.fold<double>(0, (x, r) => x + m.value(r)) / b.length;
          // ignore: avoid_print
          print('${f.key} ${hours.round()} h ${m.key}: analytic ${ma.toStringAsFixed(1)} · replay ${mb.toStringAsFixed(1)} '
              '(${(mb == 0 ? 0 : (ma / mb - 1) * 100).toStringAsFixed(2)}%)');
          expect(_rel(ma, mb), lessThanOrEqualTo(f.key == 'meditate' ? 0.001 : 0.02), reason: '${m.key} mean');
        }
      }, timeout: const Timeout(Duration(minutes: 5)));
    }
  }
}
