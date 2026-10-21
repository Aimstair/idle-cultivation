// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get tapToGatherQi => 'Tap to gather Qi';

  @override
  String get tapToTrainFaster => 'Tap to train faster';

  @override
  String get breakthrough => 'Breakthrough';

  @override
  String get temperThrough => 'Temper Through';

  @override
  String toDestination(String target) {
    return '→ $target';
  }

  @override
  String zoneReset(String zone, int wins) {
    return 'Defeated · $zone back to 0/$wins';
  }
}
