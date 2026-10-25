// The kit's sound hook (11-Audio §6, "every action, softly"): kit widgets have no controller, so the app
// wires this to GameAudio once (GameController.init). Unwired (widget tests, previews) it stays silent.

import 'package:flutter/foundation.dart' show VoidCallback;

abstract final class KitSound {
  /// Plays a UI sound by id (GameAudio.sfx).
  static void Function(String id)? play;

  /// How many sounds were asked for so far (GameAudio.requests).
  static int Function()? count;

  /// Runs a tap's [action], then plays [fallback] only if the action asked for no sound of its own, so
  /// a button with an explicit sound ('ui_error', 'ui_open'...) never doubles up with the default tap.
  static void tap(VoidCallback action, String? fallback) {
    final before = count?.call();
    action();
    if (fallback != null && before != null && count!() == before) play?.call(fallback);
  }
}
