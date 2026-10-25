// The play screen's view (lib/app/play_view.dart): a retreat holds Battle through its warning beat and
// swaps to Train under the ink wipe; the resume point brings the matching wipe back; a tile tap swaps at
// once; Reduce Motion and debug speed skip the moves. And the boss entrance's clock (BossIntro).

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/play_view.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

void main() {
  late GameState s;
  late Sim sim;
  late PlayView v;

  void run(double seconds, {bool fast = false}) {
    for (var t = 0.0; t < seconds - 1e-9; t += 1 / 60) {
      v.update(s, sim, 1 / 60, fast: fast);
    }
  }

  void retreat() {
    s
      ..activity = Activity.train
      ..routineReturnToBattle = true;
    v.onRetreat('train');
  }

  setUp(() {
    s = GameState()..activity = Activity.battle;
    sim = Sim(s);
    v = PlayView();
    v.update(s, sim, 1 / 60, fast: false);
  });

  test('a retreat: the warning beat on Battle, the swap under the ink, then Train', () {
    expect(v.shown, PlayKey.battle);
    retreat();
    run(.5);
    expect(v.fx, PlayFx.retreat);
    expect(v.shown, PlayKey.battle);
    expect(v.warnT, isNotNull);
    expect(v.wipe, isNull); // the beat comes first
    run(.6); // 1.1 s: the ink is coming in
    expect(v.wipe, inInclusiveRange(0.0, 1.0));
    expect(v.shown, PlayKey.battle);
    run(.4); // 1.5 s: swapped under the ink
    expect(v.shown, PlayKey.train);
    expect(v.warnT, isNull);
    run(.8); // 2.3 s: done
    expect(v.fx, isNull);
    expect(v.wipe, isNull);
  });

  test('the resume point: a beat on Train, then the wipe back to Battle', () {
    retreat();
    run(2.5);
    expect(v.shown, PlayKey.train);
    s
      ..activity = Activity.battle
      ..routineReturnToBattle = false;
    run(.2);
    expect(v.fx, PlayFx.back);
    expect(v.backBeatK, isNotNull);
    expect(v.shown, PlayKey.train);
    run(.7); // .9 s: past the swap
    expect(v.shown, PlayKey.battle);
    run(.8);
    expect(v.fx, isNull);
  });

  test('a fast refill that ends under the ink still gets the wipe back once the retreat move ends', () {
    retreat();
    run(1.6); // swapped to Train under the ink
    expect(v.shown, PlayKey.train);
    s
      ..activity = Activity.battle
      ..routineReturnToBattle = false;
    run(.7); // 2.3 s: the retreat move ended, the way back starts
    expect(v.fx, PlayFx.back);
    run(1.6);
    expect(v.shown, PlayKey.battle);
    expect(v.fx, isNull);
  });

  test('a tile tap swaps at once; tapping Battle during the warning cancels the move', () {
    s.activity = Activity.meditate;
    run(.1);
    expect(v.fx, isNull);
    expect(v.shown, PlayKey.hub);
    s.activity = Activity.battle;
    run(.1);
    expect(v.shown, PlayKey.battle);
    retreat();
    run(.3);
    expect(v.fx, PlayFx.retreat);
    s.activity = Activity.battle;
    run(.1);
    expect(v.fx, isNull);
    expect(v.shown, PlayKey.battle);
  });

  test('Reduce Motion: the warning holds .7 s, then the screen swaps with no wipe; debug speed swaps at once', () {
    v.still = true;
    retreat();
    run(.5);
    expect(v.shown, PlayKey.battle);
    expect(v.wipe, isNull);
    run(.3);
    expect(v.shown, PlayKey.train);
    v.still = false;
    s.activity = Activity.battle;
    s.routineReturnToBattle = false;
    run(.1, fast: true);
    expect(v.shown, PlayKey.battle);
    retreat();
    run(.1, fast: true);
    expect(v.shown, PlayKey.train);
    expect(v.fx, isNull);
  });

  test('the boss entrance: the fight at 3 s, gone by 3.4 s; a skip after 1 s fades out in .3 s', () {
    final b = BossIntro('thunder_hawk', 'Thunder Peak');
    b.advance(.5);
    expect(b.canSkip, isFalse);
    b.advance(.6);
    expect(b.canSkip, isTrue);
    expect(b.fightAt, BossIntro.fight);
    b.advance(2.0); // 3.1 s
    expect(b.presence, lessThan(1));
    expect(b.done, isFalse);
    b.advance(.4);
    expect(b.done, isTrue);
    final c = BossIntro('thunder_hawk', 'Thunder Peak')..advance(1.2);
    c.skippedAt = c.t;
    expect(c.fightAt, closeTo(1.5, 1e-9));
    c.advance(.31);
    expect(c.done, isTrue);
  });
}
