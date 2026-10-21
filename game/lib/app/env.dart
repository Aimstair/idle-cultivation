// Build flavour (M1-PLAN §2.2). Android flavours `dev` / `prod` pick their entry point:
//   flutter run --flavor dev -t lib/main_dev.dart
//   flutter build appbundle --flavor prod -t lib/main_prod.dart
// Service keys (Supabase, RevenueCat, AdMob) arrive later through --dart-define-from-file=env/<flavor>.json.

enum Flavor { dev, prod }

class Env {
  final Flavor flavor;
  const Env(this.flavor);

  bool get isDev => flavor == Flavor.dev;

  /// Debug tools (the Menu debug panel, ?demo= states, time scale) exist only in dev builds.
  bool get debugTools => isDev;

  static Env current = const Env(Flavor.dev);
}
