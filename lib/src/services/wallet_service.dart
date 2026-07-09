import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';

class WalletService {
  static SupabaseClient get _client => Supabase.instance.client;

  static Stream<int> watchBalance() {
    final user = AuthService.currentUser;
    if (user == null) return const Stream.empty();

    return _client
        .from('wallets')
        .stream(primaryKey: ['id'])
        .eq('profile_id', user.id)
        .map((rows) => rows.isEmpty ? 0 : rows.first['balance'] as int? ?? 0);
  }

  static Future<void> disposeRealtime() async {}

  static Future<Map<String, int>> getBalance() async {
    final user = AuthService.currentUser;
    if (user == null) return {'balance': 0, 'lifetime_earned': 0, 'lifetime_spent': 0, 'lifetime_purchased': 0};

    final response = await _client
        .from('wallets')
        .select('balance, lifetime_earned, lifetime_spent, lifetime_purchased')
        .eq('profile_id', user.id)
        .maybeSingle();

    final data = response;
    if (data == null) return {'balance': 0, 'lifetime_earned': 0, 'lifetime_spent': 0, 'lifetime_purchased': 0};

    return {
      'balance': (data['balance'] as int?) ?? 0,
      'lifetime_earned': (data['lifetime_earned'] as int?) ?? 0,
      'lifetime_spent': (data['lifetime_spent'] as int?) ?? 0,
      'lifetime_purchased': (data['lifetime_purchased'] as int?) ?? 0,
    };
  }

  static Future<int> changePlayerCoins(
    int delta, {
    String reason = 'spin',
    String type = 'ledger',
  }) async {
    final user = AuthService.currentUser;
    if (user == null) throw 'Player not signed in.';

    final walletResponse = await _client
        .from('wallets')
        .select()
        .eq('profile_id', user.id)
        .maybeSingle();

    final wallet = walletResponse;
    if (wallet == null) throw 'Wallet not found for current player.';

    final currentBalance = wallet['balance'] as int? ?? 0;
    final updatedBalance = currentBalance + delta;
    final lifetimeEarned = wallet['lifetime_earned'] as int? ?? 0;
    final lifetimeSpent = wallet['lifetime_spent'] as int? ?? 0;
    final lifetimePurchased = wallet['lifetime_purchased'] as int? ?? 0;

    await _client
        .from('wallets')
        .update({
          'balance': updatedBalance,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
          'lifetime_earned': delta > 0 ? lifetimeEarned + delta : lifetimeEarned,
          'lifetime_spent': delta < 0 ? lifetimeSpent + delta.abs() : lifetimeSpent,
          'lifetime_purchased': reason == 'purchase'
              ? lifetimePurchased + delta.abs()
              : lifetimePurchased,
        })
        .eq('profile_id', user.id);

    final walletId = wallet['id'] as String;
    await _recordWalletLedger(
      walletId: walletId,
      delta: delta,
      reason: reason,
      type: type,
      meta: {'balance_before': currentBalance, 'balance_after': updatedBalance},
    );

    await _client
        .from('profiles')
        .update({'coins': updatedBalance})
        .eq('id', user.id);

    return updatedBalance;
  }

  static Future<void> _recordWalletLedger({
    required String walletId,
    required int delta,
    required String reason,
    required String type,
    Map<String, dynamic>? meta,
  }) async {
    final user = AuthService.currentUser;
    if (user == null) return;

    await _client.from('wallet_ledger').insert({
      'wallet_id': walletId,
      'profile_id': user.id,
      'delta': delta,
      'type': type,
      'reason': reason,
      'meta': meta,
    });
  }
}
