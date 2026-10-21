// Idle Cultivation. Shows the phone-sized game (390 x 844) scaled to the window.
// Entry points: main_dev.dart / main_prod.dart (Android flavours); plain `main()` runs dev (web, tests).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app/battle_screen.dart';
import 'app/body_screen.dart';
import 'app/character_screen.dart';
import 'app/controller.dart';
import 'app/env.dart';
import 'app/hub_screen.dart';
import 'app/result_screen.dart';
import 'app/sheets.dart';
import 'core/model.dart';

void main() => bootstrap(const Env(Flavor.dev));

void bootstrap(Env env) {
  Env.current = env;
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const IdleCultivationApp());
}

class IdleCultivationApp extends StatelessWidget {
  const IdleCultivationApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Idle Cultivation',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: const Color(0xFF120806)),
        home: const GameRoot(),
      );
}

class GameRoot extends StatefulWidget {
  const GameRoot({super.key});
  @override
  State<GameRoot> createState() => _GameRootState();
}

class _GameRootState extends State<GameRoot> with TickerProviderStateMixin {
  final g = GameController();

  @override
  void initState() {
    super.initState();
    g.init(this);
  }

  @override
  void dispose() {
    g.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
        child: FittedBox(
          child: SizedBox(
            width: 390,
            height: 844,
            child: ClipRect(
              child: Listener(
                onPointerDown: (_) => g.audio.unlock(),
                child: ListenableBuilder(
                  listenable: g,
                  builder: (context, _) {
                    if (!g.ready) return const ColoredBox(color: Color(0xFF1A0804));
                    final battle = g.state.activity == Activity.battle || (g.state.activity == Activity.train && g.state.routineReturnToBattle);
                    final train = g.state.activity == Activity.train && !battle;
                    return Stack(children: [
                      Positioned.fill(child: battle ? BattleScreen(g) : train ? BodyScreen(g) : HubScreen(g)),
                      if (g.overlay == 'character') Positioned.fill(child: CharacterScreen(g)),
                      if (g.result != null) Positioned.fill(child: ResultScreen(g, key: ValueKey(g.result))),
                      if (g.pendingOffline != null) Positioned.fill(child: OfflineDialog(g, g.pendingOffline!)),
                    ]);
                  },
                ),
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}
