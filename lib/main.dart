import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'src/screens/splash_screen.dart';
import 'src/screens/age_gate_screen.dart';
import 'src/screens/auth_screen.dart';
import 'src/screens/home_screen.dart';
import 'src/screens/leaderboard_screen.dart';
import 'src/screens/profile_screen.dart';
import 'src/screens/slots_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load from .env or dart-define in production.
  const configuredSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const configuredSupabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  const fallbackSupabaseUrl = 'https://ydfbemsiijilbqyguopn.supabase.co';
  const fallbackSupabaseAnonKey = 'sb_publishable_N51Qsvkx_46Iznfb3lKStw_Hl-OOc-w';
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
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF12090B),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE0B14B),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Color(0xFF1C0B0E),
          foregroundColor: Color(0xFFFFD66B),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF241014),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Color(0xFF6C4B1F)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1A0D10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF7A5A25)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFFFD66B), width: 2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE0B14B),
            foregroundColor: const Color(0xFF1A0D10),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFFFD66B),
            side: const BorderSide(color: Color(0xFFE0B14B)),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/age-gate': (context) => const AgeGateScreen(),
        '/auth': (context) => const AuthScreen(),
        '/home': (context) => const HomeScreen(),
        '/slots': (context) => const SlotsScreen(),
        '/leaderboard': (context) => const LeaderboardScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
