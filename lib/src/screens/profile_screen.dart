import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _usernameController = TextEditingController();
  late Future<Map<String, dynamic>?> _profileFuture;
  bool _isSaving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _profileFuture = SupabaseService.getCurrentProfile();
  }

  Future<void> _saveProfile() async {
    setState(() {
      _isSaving = true;
      _message = null;
    });

    try {
      await SupabaseService.updateUsername(_usernameController.text.trim());
      setState(() {
        _message = 'Profile updated successfully.';
      });
    } catch (error) {
      setState(() {
        _message = 'Update failed: $error';
      });
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Map<String, dynamic>?>(
          future: _profileFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            final profile = snapshot.data ?? {};
            final coins =
                profile['wallet_balance'] as int? ??
                profile['coins'] as int? ??
                0;
            final email = profile['email']?.toString() ?? 'Unknown email';
            final username = profile['username']?.toString() ?? '';
            final lifetimeEarned = profile['lifetime_earned'] as int? ?? 0;
            final lifetimeSpent = profile['lifetime_spent'] as int? ?? 0;
            final lifetimePurchased =
                profile['lifetime_purchased'] as int? ?? 0;
            _usernameController.text = username;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Email: $email'),
                        const SizedBox(height: 8),
                        Text('Coins: $coins'),
                        const SizedBox(height: 8),
                        Text('Lifetime earned: $lifetimeEarned'),
                        Text('Lifetime spent: $lifetimeSpent'),
                        Text('Lifetime purchased: $lifetimePurchased'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Profile'),
                ),
                if (_message != null) ...[
                  const SizedBox(height: 12),
                  Text(_message!, style: const TextStyle(color: Colors.green)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
