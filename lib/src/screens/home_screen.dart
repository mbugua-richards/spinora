import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Map<String, dynamic>?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = SupabaseService.getCurrentProfile();
  }

  Future<void> _signOut() async {
    await SupabaseService.signOut();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spinora Casino'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final profile = snapshot.data;
          final coins =
              profile?['wallet_balance'] as int? ?? profile?['coins'] as int? ?? 0;
          final username = profile?['username'] as String? ?? 'Player';

          return RefreshIndicator(
            onRefresh: () async {
              setState(() => _profileFuture = SupabaseService.getCurrentProfile());
              await _profileFuture;
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF241014),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF7A5A25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.local_fire_department,
                            color: Color(0xFFFFD66B),
                            size: 34,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Welcome, $username',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: const Color(0xFFFFD66B),
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFF13090B),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE0B14B)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.paid, color: Color(0xFFFFD66B)),
                              const SizedBox(width: 8),
                              Text(
                                '$coins coins',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _ActionTile(
                  icon: Icons.casino,
                  title: 'Slots Floor',
                  subtitle: 'Spin server-backed reels and chase the jackpot.',
                  onTap: () => Navigator.pushNamed(context, '/slots'),
                ),
                _ActionTile(
                  icon: Icons.leaderboard,
                  title: 'Leaderboard',
                  subtitle: 'See who is sitting on the biggest stack.',
                  onTap: () => Navigator.pushNamed(context, '/leaderboard'),
                ),
                _ActionTile(
                  icon: Icons.person,
                  title: 'Player Profile',
                  subtitle: 'Review your wallet totals and player name.',
                  onTap: () => Navigator.pushNamed(context, '/profile'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'This game does not offer real money gambling or an opportunity to win real money.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFB9A98A)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFFFD66B), size: 34),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: Color(0xFFB9A98A)),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFFFFD66B)),
            ],
          ),
        ),
      ),
    );
  }
}
