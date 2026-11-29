// The breakthrough run (F09) plays its own loop (mus_breakthrough, 11-Audio §2) while the ring fills, over
// the ground's bed; when the screen closes, or the run ends (success, fail, cancel), the hub music returns.

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/controller.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('F09 brings the breakthrough loop while a run fills; leaving or ending it brings the hub back', (tester) async {
    final g = GameController()..audio.muted = true;
    g.debugBoard('F64D'); // a QC 1 hero on the Hub
    g.ready = true;
    g.syncAudioScene();
    final hub = g.audio.scene!.music;
    expect(hub, startsWith('mus_hub_'));

    // the screen alone (no run) keeps the hub
    g.btScreen = true;
    expect(g.audio.scene!.music, hub);
    g.btScreen = false;

    g.state.qi = g.state.qiMax;
    expect(g.sim.startBreakthrough(), isNull);
    g.btScreen = true; // F09 opens over the Hub
    expect(g.audio.scene!.music, 'mus_breakthrough');
    expect(g.audio.scene!.bed, isNotNull, reason: "the ground's bed stays under the drums");

    g.btScreen = false; // left the screen: the run pauses, the hub returns
    expect(g.audio.scene!.music, hub);
    g.btScreen = true; // back within the grace
    expect(g.audio.scene!.music, 'mus_breakthrough');

    g.sim.cancelBreakthrough(); // the run ends (the btEnd event resyncs the scene in the app)
    g.syncAudioScene();
    expect(g.audio.scene!.music, hub);
    g.btScreen = false;
  });
}
