// The refill boost look (2026-10-25, 14-UI-Tutorial): a pool refilling at x4 gets a brighter, faster
// sheen that eases back at full; Reduce Motion keeps it static (a slightly brighter fill, no sweep).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/ui/kit/ambient.dart';

Widget _host(bool boost, {bool still = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: SizedBox(width: 20, height: 200, child: BarSheen(vertical: true, boost: boost, period: 7))),
      ),
    );

void main() {
  testWidgets('boosted sheen animates, then eases back when the pool is full', (t) async {
    await t.pumpWidget(_host(true));
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(CustomPaint), findsWidgets);
    await t.pumpWidget(_host(false)); // the pool filled
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('Reduce Motion: no ticker, a static brighter fill only while boosted', (t) async {
    await t.pumpWidget(_host(true, still: true));
    expect(find.byType(ColoredBox), findsOneWidget);
    expect(find.byType(CustomPaint), findsNothing);
    await t.pumpWidget(_host(false, still: true));
    expect(find.byType(ColoredBox), findsNothing);
    expect(t.hasRunningAnimations, isFalse);
  });
}
