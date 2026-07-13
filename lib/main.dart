import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'src/screens/age_gate_screen.dart';
import 'src/screens/auth_screen.dart';
import 'src/screens/leaderboard_screen.dart';
import 'src/screens/lobby_screen.dart';
import 'src/screens/marketplace_screen.dart';
import 'src/screens/profile_screen.dart';
import 'src/screens/slots_screen.dart';
import 'src/screens/splash_screen.dart';
import 'screens/story_map_screen.dart';
import 'screens/slot_screen.dart';
import 'theme/fortune_trail_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const configuredSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const configuredSupabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  const fallbackSupabaseUrl = 'https://ydfbemsiijilbqyguopn.supabase.co';
  const fallbackSupabaseAnonKey =
      'sb_publishable_N51Qsvkx_46Iznfb3lKStw_Hl-OOc-w';
  final supabaseUrl = configuredSupabaseUrl.isNotEmpty
      ? configuredSupabaseUrl
      : fallbackSupabaseUrl;
  final supabaseAnonKey = configuredSupabaseAnonKey.isNotEmpty
      ? configuredSupabaseAnonKey
      : fallbackSupabaseAnonKey;

  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    throw Exception('Missing Supabase credentials.');
  }

  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);
  runApp(const SpinoraApp());
}

class SpinoraApp extends StatelessWidget {
  const SpinoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spinora Slots',
      theme: FortuneTrailTheme.theme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/age-gate': (context) => const AgeGateScreen(),
        '/auth': (context) => const AuthScreen(),
        '/home': (context) => const LobbyScreen(),
        '/lobby': (context) => const LobbyScreen(),
        '/slots': (context) => const SlotsScreen(),
        '/leaderboard': (context) => const LeaderboardScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/story-map': (context) => const StoryMapScreen(),
        '/marketplace': (context) => const MarketplaceScreen(),
        '/fortune-slot': (context) => const SlotScreen(),
      },
    );
  }
}
