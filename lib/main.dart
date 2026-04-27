import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'controllers/game_controller.dart';
import 'data/progress_store.dart';
import 'screens/gameplay_screen.dart';
import 'screens/home_screen.dart';
import 'screens/result_screen.dart';
import 'services/voice_engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise services in the required order (Requirements 8.5, 13.1–13.3)
  final store = ProgressStore();
  await store.init();

  final voice = VoiceEngine();
  await voice.init();

  final controller = GameController();
  await controller.init(store, voice);

  runApp(
    MultiProvider(
      providers: [
        Provider<ProgressStore>.value(value: store),
        Provider<VoiceEngine>.value(value: voice),
        ChangeNotifierProvider<GameController>.value(value: controller),
      ],
      child: const SpellItApp(),
    ),
  );
}

class SpellItApp extends StatelessWidget {
  const SpellItApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spell It!',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.hotPink,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF1A0A2E),
        textTheme: TextTheme(
          displayLarge: AppTextStyles.headline(48),
          titleLarge: AppTextStyles.headline(32),
          bodyLarge: AppTextStyles.body(20),
          bodyMedium: AppTextStyles.body(16),
        ),
        useMaterial3: true,
      ),
      // Named routes (Requirements 13.1, 13.2, 13.3)
      initialRoute: '/',
      routes: {
        '/': (_) => const HomeScreen(),
        '/game': (_) => const GameplayScreen(),
        '/result': (_) => const ResultScreen(),
      },
    );
  }
}
