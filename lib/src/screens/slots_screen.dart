import 'package:flutter/material.dart';
import '../services/spin_service.dart';
import '../services/wallet_service.dart';

class SlotsScreen extends StatefulWidget {
  const SlotsScreen({super.key});

  @override
  State<SlotsScreen> createState() => _SlotsScreenState();
}

class _SlotsScreenState extends State<SlotsScreen> {
  static const int _spinCost = 50;
  static const List<String> _symbols = [
    'CHERRY',
    'BELL',
    'SEVEN',
    'LEMON',
    'STAR',
  ];
  static const Map<String, int> _payouts = {
    'SEVEN': 500,
    'STAR': 250,
    'BELL': 180,
    'CHERRY': 150,
    'LEMON': 120,
  };

  List<String> _reels = const ['CHERRY', 'CHERRY', 'CHERRY'];
  bool _isSpinning = false;
  String? _message;
  bool _messageIsError = false;
  int _coins = 0;

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    try {
      final balance = await WalletService.getBalance();
      if (mounted) {
        setState(() => _coins = balance['balance'] ?? 0);
      }
    } catch (error) {
      _showError('Unable to load balance: $error');
    }
  }

  Future<void> _spin() async {
    if (_isSpinning) return;
    if (_coins < _spinCost) {
      setState(() {
        _message = 'Not enough coins to spin.';
        _messageIsError = true;
      });
      return;
    }

    setState(() {
      _isSpinning = true;
      _message = 'Spinning...';
      _messageIsError = false;
    });

    try {
      final result = await SpinService.spinReels(_spinCost);
      final reels = List<String>.from(result['reels'] as List? ?? _reels);
      final payout = result['payout'] as int? ?? 0;
      final newBalance = result['balance_after'] as int? ?? _coins;

      setState(() {
        _reels = reels;
        _coins = newBalance;
        _message = payout > 0 ? 'You won $payout coins!' : 'No win. Try again!';
        _messageIsError = payout == 0;
      });
    } catch (error) {
      _showError('Spin failed: $error');
    } finally {
      if (mounted) {
        setState(() => _isSpinning = false);
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      setState(() {
        _message = message;
        _messageIsError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final paytableSummary =
        '${_symbols.length} symbols, ${_payouts.length} jackpot payouts';

    return Scaffold(
      appBar: AppBar(title: const Text('Spinora Slots')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF241014),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE0B14B), width: 2),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'JACKPOT REELS',
                      style: TextStyle(
                        color: Color(0xFFFFD66B),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Chip(
                      avatar: const Icon(Icons.paid, size: 18),
                      label: Text('$_coins'),
                      backgroundColor: const Color(0xFF13090B),
                      side: const BorderSide(color: Color(0xFFE0B14B)),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: _reels
                      .map(
                        (symbol) => Expanded(
                          child: Container(
                            height: 92,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0E0709),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFFFD66B),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              symbol,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFFFF2BC),
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: _isSpinning ? null : _spin,
                  icon: const Icon(Icons.casino),
                  label: Text(_isSpinning ? 'Spinning...' : 'Spin $_spinCost'),
                ),
                const SizedBox(height: 12),
                if (_message != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _messageIsError
                          ? const Color(0xFF3A1117)
                          : const Color(0xFF14331F),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _message!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _messageIsError
                            ? const Color(0xFFFFA1AC)
                            : const Color(0xFF89E7A4),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Paytable ($paytableSummary)',
                    style: const TextStyle(
                      color: Color(0xFFFFD66B),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('SEVEN SEVEN SEVEN = 500 coins'),
                  const Text('STAR STAR STAR = 250 coins'),
                  const Text('BELL BELL BELL = 180 coins'),
                  const Text('CHERRY CHERRY CHERRY = 150 coins'),
                  const Text('LEMON LEMON LEMON = 120 coins'),
                  const Text('Any two matching symbols = 50 coins'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
