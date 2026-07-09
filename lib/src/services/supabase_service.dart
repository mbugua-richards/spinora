import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static User? get currentUser => client.auth.currentUser;

  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) {
    return client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) {
    return client.auth.signUp(email: email, password: password);
  }

  static Future<void> signOut() {
    return client.auth.signOut();
  }

  static Future<Map<String, dynamic>?> getCurrentProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final profileResponse = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (profileResponse == null) {
      return null;
    }

    final profile = Map<String, dynamic>.from(
      profileResponse,
    );

    final walletResponse = await client
        .from('wallets')
        .select()
        .eq('profile_id', user.id)
        .maybeSingle();

    final wallet = walletResponse != null
        ? Map<String, dynamic>.from(walletResponse)
        : <String, dynamic>{};

    final balance = wallet['balance'] as int? ?? profile['coins'] as int? ?? 0;
    profile['wallet_balance'] = balance;
    profile['wallet_id'] = wallet['id'];
    profile['lifetime_earned'] = wallet['lifetime_earned'] as int? ?? 0;
    profile['lifetime_spent'] = wallet['lifetime_spent'] as int? ?? 0;
    profile['lifetime_purchased'] = wallet['lifetime_purchased'] as int? ?? 0;

    return profile;
  }

  static Future<void> createProfileIfNeeded() async {
    final user = currentUser;
    if (user == null) return;

    await client.rpc('ensure_player_account');
  }

  static Future<void> updateUsername(String username) async {
    final user = currentUser;
    if (user == null) return;

    await client
        .from('profiles')
        .update({'username': username})
        .eq('id', user.id);
  }

  static Future<int> changePlayerCoins(
    int delta, {
    String reason = 'spin',
    String type = 'ledger',
  }) async {
    final user = currentUser;
    if (user == null) {
      throw 'Player not signed in.';
    }

    await createProfileIfNeeded();

    final walletResponse = await client
        .from('wallets')
        .select()
        .eq('profile_id', user.id)
        .maybeSingle();

    final wallet = walletResponse;
    if (wallet == null) {
      throw 'Wallet not found for current player.';
    }

    final currentBalance = wallet['balance'] as int? ?? 0;
    final updatedBalance = currentBalance + delta;
    final lifetimeEarned = wallet['lifetime_earned'] as int? ?? 0;
    final lifetimeSpent = wallet['lifetime_spent'] as int? ?? 0;
    final lifetimePurchased = wallet['lifetime_purchased'] as int? ?? 0;

    await client
        .from('wallets')
        .update({
          'balance': updatedBalance,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
          'lifetime_earned': delta > 0
              ? lifetimeEarned + delta
              : lifetimeEarned,
          'lifetime_spent': delta < 0
              ? lifetimeSpent + delta.abs()
              : lifetimeSpent,
          'lifetime_purchased': reason == 'purchase'
              ? lifetimePurchased + delta.abs()
              : lifetimePurchased,
        })
        .eq('profile_id', user.id);

    final walletId = wallet['id'] as String;
    await recordWalletLedger(
      walletId: walletId,
      delta: delta,
      reason: reason,
      type: type,
      meta: {'balance_before': currentBalance, 'balance_after': updatedBalance},
    );

    await client
        .from('profiles')
        .update({'coins': updatedBalance})
        .eq('id', user.id);

    return updatedBalance;
  }

  static Future<void> recordSlotSpin({
    required int bet,
    required int payout,
    required List<String> result,
  }) async {
    final user = currentUser;
    if (user == null) return;

    final walletResponse = await client
        .from('wallets')
        .select()
        .eq('profile_id', user.id)
        .maybeSingle();

    final wallet = walletResponse;
    await client.from('slot_spins').insert({
      'user_id': user.id,
      'wallet_id': wallet?['id'],
      'bet': bet,
      'payout': payout,
      'result': {'reels': result},
    });
  }

  static Future<void> recordWalletLedger({
    required String walletId,
    required int delta,
    required String reason,
    required String type,
    Map<String, dynamic>? meta,
  }) async {
    final user = currentUser;
    if (user == null) return;

    await client.from('wallet_ledger').insert({
      'wallet_id': walletId,
      'profile_id': user.id,
      'delta': delta,
      'type': type,
      'reason': reason,
      'meta': meta,
    });
  }

  static Future<List<Map<String, dynamic>>> fetchLeaderboard() async {
    final response = await client
        .from('wallets')
        .select('balance,profile_id,profiles(username)')
        .order('balance', ascending: false)
        .limit(20);

    final rows = List<Map<String, dynamic>>.from(response);

    return rows
        .map(
          (row) => {
            'username':
                (row['profiles'] as Map<String, dynamic>?)?['username'] ??
                'Player',
            'coins': row['balance'] as int? ?? 0,
          },
        )
        .toList();
  }
}
