import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static User? get currentUser => Supabase.instance.client.auth.currentUser;

  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) {
    return Supabase.instance.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) {
    return Supabase.instance.client.auth.signUp(email: email, password: password);
  }

  static Future<void> signOut() {
    return Supabase.instance.client.auth.signOut();
  }

  static Future<void> createAccountRecordsIfNeeded() async {
    final current = currentUser;
    if (current == null) return;

    await Supabase.instance.client.rpc('ensure_player_account');
  }
}
