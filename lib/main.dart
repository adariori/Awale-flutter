import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/game_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/rules_screen.dart';
import 'screens/settings_screen.dart';
import 'services/sound_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sound = SoundService();
  final settings = SettingsProvider(sound);
  await settings.load();

  runApp(
    MultiProvider(
      providers: [
        Provider<SoundService>.value(value: sound),
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ChangeNotifierProvider<GameProvider>(
          create: (_) => GameProvider(sound: sound),
        ),
      ],
      child: const AwaleApp(),
    ),
  );
}

class AwaleApp extends StatelessWidget {
  const AwaleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Awalé',
      debugShowCheckedModeBanner: false,
      // Le Membre 2 remplacera ce thème par celui de core/theme.dart
      theme: ThemeData(
        colorSchemeSeed: Colors.brown,
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const HomeScreen(),
        '/game': (_) => const GameScreen(),
        '/rules': (_) => const RulesScreen(),
        '/settings': (_) => const SettingsScreen(),
      },
    );
  }
}