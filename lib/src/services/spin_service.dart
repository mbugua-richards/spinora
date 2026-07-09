import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';

class SpinService {
  static SupabaseClient get _client => Supabase.instance.client;

  static Future<Map<String, dynamic>> spinReels(int bet) async {
    final user = AuthService.currentUser;
    if (user == null) {
      throw Exception('Not authenticated');
    }

    final response = await _client.rpc(
      'spin_reels',
      params: {'p_bet': bet},
    );

    return Map<String, dynamic>.from(response as Map);
  }
}
