// Idle Cultivation. Entry points: main_dev.dart / main_prod.dart (Android flavours); plain `main()`
// runs dev (web, tests). Riverpod holds the services, go_router the full-screen boards.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'app/env.dart';
import 'app/providers.dart';
import 'app/router/routes.dart';
import 'l10n/app_localizations.dart';

void main() => bootstrap(const Env(Flavor.dev));

void bootstrap(Env env) {
  Env.current = env;
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // edge to edge: the status and nav bars stay, see-through over the dark frame; the game sits between them
  // (PhoneFrame's SafeArea)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0x00000000),
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0x00000000),
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarContrastEnforced: false,
  ));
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
    g.init(this).then((_) {
      if (g.initialRoute != null) router.go(g.initialRoute!);
    });
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Idle Cultivation',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: const Color(0xFF120806)),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        routerConfig: router,
      );
}
