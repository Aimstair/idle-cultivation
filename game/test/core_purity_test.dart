import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

/// lib/core stays pure Dart (M1-PLAN §2.1): no Flutter or plugin imports, so it runs in isolates and tests.
/// Pure-Dart packages on this list are fine.
const allowed = {'package:crypto/crypto.dart'};
void main() {
  test('lib/core imports only dart: and core files', () {
    final bad = <String>[];
    for (final f in Directory('lib/core').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final line in f.readAsLinesSync()) {
        final m = RegExp(r'''^import\s+'([^']+)';''').firstMatch(line.trim());
        if (m != null && m.group(1)!.startsWith('package:') && !allowed.contains(m.group(1))) bad.add('${f.path}: ${m.group(1)}');
      }
    }
    expect(bad, isEmpty);
  });
}
