// Shell services (F50-F67): the export save code, brush names, the dev store/ads fakes granting through
// the core, and the onboarding prefs.

import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/services/ads.dart';
import 'package:idle_cultivation/app/services/save_code.dart';
import 'package:idle_cultivation/app/services/store.dart';
import 'package:idle_cultivation/app/ui/screens/f63_create.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

void main() {
  test('export save code is base64(gzip(json)) and decodes back', () {
    final json = SaveCodec.encode(GameState()..name = 'Bai Xue', savedAt: 1);
    final code = exportSaveCode(json);
    expect(utf8.decode(gzip.decode(base64.decode(code))), json);
    // the web fallback (stored deflate blocks) is valid gzip too, also across block boundaries
    final big = List<int>.generate(150000, (i) => i % 251);
    expect(gzip.decode(gzipStored(big)), big);
  });

  test('brush names from the syllable lists', () {
    expect(brushOf('Lin Yue'), ('林月', 'forest moon'));
    expect(brushOf('bai  xue'), ('白雪', 'white snow'));
    expect(brushOf('Arthur'), isNull);
    expect(robeDyes.length, 7);
    expect(robeDyes.where((d) => d.hasArt).map((d) => d.id), ['moon_white']);
  });

  test('the fake store grants through the core once per transaction', () async {
    final s = GameState();
    final sim = Sim(s);
    final store = FakeStore();
    expect(store.price('jade_360'), r'$4.99');
    final o = await store.buy('jade_60');
    expect(o.status, PurchaseStatus.ok);
    final r = sim.grantPurchase('jade_60', o.txId, expiresMs: o.expiresMs);
    expect(r.jade, 120); // first buy ×2
    expect(sim.grantPurchase('jade_60', o.txId).ok, isFalse); // duplicate tx
    final card = await store.buy('monthly_card');
    expect(card.expiresMs, isNotNull);
    sim.grantPurchase('monthly_card', card.txId, expiresMs: card.expiresMs);
    expect(sim.monthlyActive, isTrue);
    expect(await Ads.current.show('daily_chest'), isTrue);
  });
}
