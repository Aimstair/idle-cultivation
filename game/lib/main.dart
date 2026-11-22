// Idle Cultivation. Entry points: main_dev.dart / main_prod.dart (Android flavours); plain `main()`
// runs dev (web, tests). Riverpod holds the services, go_router the full-screen boards.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'app/env.dart';
import 'app/providers.dart';
import 'app/router/routes.dart';
import 'app/services/boot.dart';
import 'app/services/licenses.dart';
import 'app/services/locale.dart';
import 'app/services/notifications.dart';
import 'app/services/account.dart';
import 'app/services/ads.dart';
import 'app/services/store.dart';
import 'app/services/telemetry.dart';
import 'l10n/app_localizations.dart';

void main() => bootstrap(const Env(Flavor.dev));

void _immersive() => SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

Future<void> bootstrap(Env env) async {
  Env.current = env;
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses(); // Settings › Credits › Licences
  watchAppLocale();
  await Telemetry.init(); // Firebase on Android (crash handlers, analytics, Remote Config); no-op elsewhere
  await Account.i.init(); // Supabase guest account + cloud save when env keys are built in; no-op elsewhere
  Ads.init(); // AdMob on Android (consent + SDK start wait for the first ad the player asks for)
  await Store.init(); // RevenueCat (Google Play billing) when its key is built in; the dev fake elsewhere
  await Notifications.i.init(); // local notifications on Android (cancels any left from the last visit); no-op elsewhere
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // the whole phone screen: status and nav bars hide (a swipe from the edge shows them for a moment);
  // hidden again when the app comes back and a little after a swipe brought them out
  _immersive();
  AppLifecycleListener(onResume: _immersive); // the binding keeps it
  SystemChrome.setSystemUIChangeCallback((barsShown) async {
    if (barsShown) Future.delayed(const Duration(seconds: 3), _immersive);
  });
  runApp(const ProviderScope(child: IdleCultivationApp()));
}

class IdleCultivationApp extends ConsumerStatefulWidget {
  const IdleCultivationApp({super.key});
  @override
  ConsumerState<IdleCultivationApp> createState() => _IdleCultivationAppState();
}

class _IdleCultivationAppState extends ConsumerState<IdleCultivationApp> with TickerProviderStateMixin {
  late final g = ref.read(gameProvider);
  late final GoRouter router = buildRouter(g);

  @override
  void initState() {
    super.initState();
    g.router = router;
    // the save loads while the splash shows; the launch screen (F00) waits for it and then routes itself
    Boot.init = g.init(this).then((_) {
      final launching = router.routerDelegate.currentConfiguration.uri.path == Boot.route;
      if (g.initialRoute != null && !launching) router.go(g.initialRoute!);
    });
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: appLocaleNotifier, // Settings › Language (services/locale.dart): null follows the device
        builder: (context, locale, _) => MaterialApp.router(
          title: 'Idle Cultivation',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: const Color(0xFF120806)),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          locale: locale,
          routerConfig: router,
        ),
      );
}
