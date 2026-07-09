import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/config_service.dart';

class AgeGateScreen extends StatefulWidget {
  const AgeGateScreen({super.key});

  @override
  State<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends State<AgeGateScreen> {
  final _dobController = TextEditingController();
  final _regionController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  bool _acceptedDisclaimer = false;
  String? _regionBlocklist;

  @override
  void initState() {
    super.initState();
    _loadBlocklist();
  }

  Future<void> _loadBlocklist() async {
    final blocklist = await ConfigService.getStringList('region_blocklist');
    if (mounted) {
      setState(() => _regionBlocklist = blocklist.isNotEmpty ? blocklist.first : null);
    }
  }

  Future<void> _submitAgeGate() async {
    if (_dobController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Date of birth is required.');
      return;
    }

    if (!_acceptedDisclaimer) {
      setState(() => _errorMessage = 'You must accept the disclosure to continue.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Not authenticated');

      final parsedDate = DateTime.tryParse(_dobController.text.trim());
      if (parsedDate == null) {
        throw Exception('Invalid date format. Use YYYY-MM-DD.');
      }

      final now = DateTime.now();
      final age = now.year - parsedDate.year -
          ((now.month < parsedDate.month) ||
              (now.month == parsedDate.month && now.day < parsedDate.day)
              ? 1
              : 0);

      if (age < 18) {
        await _logComplianceEvent('age_gate_denied', {'age': age});
        throw Exception('You must be 18 or older to use this app.');
      }

      final region = _regionController.text.trim();
      if (region.isEmpty) {
        throw Exception('Please enter your region.');
      }

      if (_regionBlocklist != null && region.toUpperCase() == _regionBlocklist!.toUpperCase()) {
        await _logComplianceEvent('region_blocked', {'region': region});
        throw Exception('This app is not available in your region.');
      }

      await Supabase.instance.client
          .from('profiles')
          .update({
            'date_of_birth': parsedDate.toIso8601String().split('T').first,
            'declared_region': region,
          })
          .eq('id', user.id);

      await _logComplianceEvent('age_gate_passed', {'region': region, 'age': age});

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } catch (error) {
      setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _logComplianceEvent(String eventType, Map<String, dynamic> meta) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    await Supabase.instance.client.from('compliance_events').insert({
      'user_id': user.id,
      'event_type': eventType,
      'region': _regionController.text.trim(),
      'meta': meta,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome to Spinora')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'This game does not offer real money gambling or an opportunity to win real money.',
                      style: Theme.of(context).textTheme.titleSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      value: _acceptedDisclaimer,
                      onChanged: (value) {
                        setState(() => _acceptedDisclaimer = value ?? false);
                      },
                      title: const Text('I understand this is a social casino game.'),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _dobController,
              decoration: const InputDecoration(
                labelText: 'Date of Birth (YYYY-MM-DD)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.datetime,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _regionController,
              decoration: const InputDecoration(
                labelText: 'Region / State Code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitAgeGate,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
