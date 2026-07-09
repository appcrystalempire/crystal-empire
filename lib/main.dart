import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'game/game_state.dart';
import 'i18n/strings.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Systemsprache erkennen (kann in den Einstellungen geändert werden)
  L.systemLang =
      ui.PlatformDispatcher.instance.locale.languageCode == 'de' ? 'de' : 'en';
  L.lang = L.systemLang;
  runApp(const CrystalEmpireApp());
}

class CrystalEmpireApp extends StatefulWidget {
  const CrystalEmpireApp({super.key});

  @override
  State<CrystalEmpireApp> createState() => _CrystalEmpireAppState();
}

class _CrystalEmpireAppState extends State<CrystalEmpireApp>
    with WidgetsBindingObserver {
  final GameState game = GameState();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    game.load().then((_) {
      game.startLoop();
      setState(() => _loaded = true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    game.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      game.save();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crystal Empire',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C4DFF),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF12101F),
      ),
      home: _loaded
          ? HomeScreen(game: game)
          : const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
    );
  }
}
