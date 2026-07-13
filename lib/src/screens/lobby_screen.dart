import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:spinora/theme/fortune_trail_theme.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  late Future<Map<String, dynamic>?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<Map<String, dynamic>?> _loadProfile() async {
    final client = Supabase.instance.client;
    final response = await client
        .from('profiles')
        .select('username,wallet_balance')
        .maybeSingle();
    return response;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: FortuneTrailTheme.duskGradient),
        child: SafeArea(
          child: FutureBuilder<Map<String, dynamic>?>(
            future: _profileFuture,
            builder: (context, snapshot) {
              final profile = snapshot.data;
              final coins = profile?['wallet_balance'] as int? ?? 0;
              final username = profile?['username'] as String? ?? 'Player';

              return ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Fortune Lobby',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: FortuneTrailTheme.warmIvory,
                              ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.settings,
                          color: FortuneTrailTheme.savannaGold,
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome back, $username',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _InfoBanner(coins: coins),
                  const SizedBox(height: 22),
                  _LobbyActionGrid(
                    onPlaySlot: () => Navigator.pushNamed(context, '/slots'),
                    onProfile: () => Navigator.pushNamed(context, '/profile'),
                    onMarketplace: () =>
                        Navigator.pushNamed(context, '/marketplace'),
                    onStoryMap: () =>
                        Navigator.pushNamed(context, '/story-map'),
                  ),
                  const SizedBox(height: 24),
                  _PromoPanel(),
                  const SizedBox(height: 18),
                  Text(
                    'Your trail, tokens, and treasure are waiting. Step into the lounge and choose your next adventure.',
                    style: TextStyle(
                      color: FortuneTrailTheme.warmIvory.withValues(
                        alpha: 0.75,
                      ),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final int coins;

  const _InfoBanner({required this.coins});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: FortuneTrailTheme.deepCanopy.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: FortuneTrailTheme.savannaGold.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: FortuneTrailTheme.sunsetGradient,
            ),
            child: const Icon(
              Icons.monetization_on_rounded,
              color: FortuneTrailTheme.nearBlack,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available coins',
                  style: TextStyle(
                    color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$coins',
                  style: const TextStyle(
                    color: FortuneTrailTheme.savannaGold,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LobbyActionGrid extends StatelessWidget {
  final VoidCallback onPlaySlot;
  final VoidCallback onProfile;
  final VoidCallback onMarketplace;
  final VoidCallback onStoryMap;

  const _LobbyActionGrid({
    required this.onPlaySlot,
    required this.onProfile,
    required this.onMarketplace,
    required this.onStoryMap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _ActionTile(
          title: 'Play Slots',
          subtitle: 'Spin reels, chase jackpots.',
          icon: Icons.casino,
          onTap: onPlaySlot,
        ),
        _ActionTile(
          title: 'Profile Lounge',
          subtitle: 'View your player stats.',
          icon: Icons.person,
          onTap: onProfile,
        ),
        _ActionTile(
          title: 'Market Place',
          subtitle: 'Buy boosts and style.',
          icon: Icons.storefront,
          onTap: onMarketplace,
        ),
        _ActionTile(
          title: 'Story Trail',
          subtitle: 'Explore the fortune map.',
          icon: Icons.map,
          onTap: onStoryMap,
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width / 2 - 26,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: FortuneTrailTheme.deepCanopy.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: FortuneTrailTheme.savannaGold.withValues(alpha: 0.25),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: FortuneTrailTheme.savannaGold.withValues(alpha: 0.17),
                ),
                child: Icon(icon, color: FortuneTrailTheme.savannaGold),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: FortuneTrailTheme.warmIvory,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: FortuneTrailTheme.sunsetGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: FortuneTrailTheme.nearBlack.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Trail Pass Offer',
            style: TextStyle(
              color: FortuneTrailTheme.nearBlack,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Unlock exclusive story rewards and boost your winnings with a limited-time Trail Pass.',
            style: TextStyle(color: FortuneTrailTheme.nearBlack, height: 1.4),
          ),
        ],
      ),
    );
  }
}
