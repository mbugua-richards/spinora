import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spinora/theme/fortune_trail_theme.dart';
import '../models/chapter_data.dart';
import '../widgets/chapter_banner.dart';
import '../widgets/reel_cell.dart';
import '../widgets/spin_button.dart';

class SlotScreen extends StatefulWidget {
  const SlotScreen({super.key});

  @override
  State<SlotScreen> createState() => _SlotScreenState();
}

class _SlotScreenState extends State<SlotScreen>
    with SingleTickerProviderStateMixin {
  static const int _maxEnergy = 10;
  static const int _energyRegenMinutes = 2;
  static const int _startBalance = 1000;
  static const int _startEnergy = 5;

  final int _wager = 50;
  int _balance = _startBalance;
  int _won = 0;
  int _streak = 0;
  int _chapterWins = 0;
  int _energy = _startEnergy;
  bool _spinning = false;
  bool _showResult = false;
  bool _winning = false;
  String? _narration;
  String? _flavor;

  final Random _random = Random();
  late final AnimationController _spinController;
  late final Animation<double> _spinCurve;
  late final List<FixedExtentScrollController> _wheelControllers;
  late List<String> _reelData;

  Timer? _energyTimer;

  Chapter get _currentChapter => chapters.firstWhere(
    (c) => c.status == ChapterStatus.current,
    orElse: () => chapters.first,
  );

  String get _actionVerb => _currentChapter.actionVerb;
  List<String> get _icons => _currentChapter.symbols;

  @override
  void initState() {
    super.initState();
    _reelData = List.of(_icons);
    _wheelControllers = List.generate(
      3,
      (_) => FixedExtentScrollController(initialItem: 0),
    );
    _spinController = AnimationController(
      duration: const Duration(milliseconds: 1400),
      vsync: this,
    );
    _spinCurve = CurvedAnimation(
      parent: _spinController,
      curve: Curves.easeInOutCubic,
    );
    _loadProgress();
    _startEnergyRegen();
  }

  @override
  void dispose() {
    _energyTimer?.cancel();
    for (final controller in _wheelControllers) {
      controller.dispose();
    }
    _spinController.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final savedBalance = prefs.getInt('fortune_trail_balance');
    final savedChapterIndex = prefs.getInt('fortune_trail_chapter_index');
    final savedChapterWins = prefs.getInt('fortune_trail_chapter_wins');
    final savedEnergy = prefs.getInt('fortune_trail_energy');
    final savedEnergyTime = prefs.getInt('fortune_trail_last_energy_time');

    if (savedBalance != null) {
      _balance = savedBalance;
    }
    if (savedChapterIndex != null && savedChapterIndex >= 0 && savedChapterIndex < chapters.length) {
      for (var i = 0; i < chapters.length; i++) {
        chapters[i].status = i == savedChapterIndex
            ? ChapterStatus.current
            : i < savedChapterIndex
                ? ChapterStatus.completed
                : ChapterStatus.locked;
      }
      _chapterWins = savedChapterWins ?? 0;
    } else {
      chapters[0].status = ChapterStatus.current;
      for (var i = 1; i < chapters.length; i++) {
        chapters[i].status = ChapterStatus.locked;
      }
      _chapterWins = 0;
    }

    if (savedEnergy != null) {
      _energy = savedEnergy.clamp(0, _maxEnergy);
    }

    if (savedEnergyTime != null) {
      final lastTime = DateTime.fromMillisecondsSinceEpoch(savedEnergyTime);
      final elapsed = DateTime.now().difference(lastTime).inMinutes;
      final regen = elapsed ~/ _energyRegenMinutes;
      if (regen > 0) {
        _energy = (_energy + regen).clamp(0, _maxEnergy);
      }
    }

    setState(() {});
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final currentIndex = chapters.indexWhere((c) => c.status == ChapterStatus.current);
    await prefs.setInt('fortune_trail_balance', _balance);
    if (currentIndex >= 0) {
      await prefs.setInt('fortune_trail_chapter_index', currentIndex);
      await prefs.setInt('fortune_trail_chapter_wins', _chapterWins);
    }
    await prefs.setInt('fortune_trail_energy', _energy);
    await prefs.setInt('fortune_trail_last_energy_time', DateTime.now().millisecondsSinceEpoch);
  }

  void _startEnergyRegen() {
    _energyTimer?.cancel();
    _energyTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      final prefs = await SharedPreferences.getInstance();
      final savedEnergyTime = prefs.getInt('fortune_trail_last_energy_time');
      if (savedEnergyTime == null) return;

      final lastTime = DateTime.fromMillisecondsSinceEpoch(savedEnergyTime);
      final elapsed = DateTime.now().difference(lastTime).inMinutes;
      final regen = elapsed ~/ _energyRegenMinutes;

      if (regen > 0 && _energy < _maxEnergy) {
        setState(() {
          _energy = (_energy + regen).clamp(0, _maxEnergy);
        });
        await _saveProgress();
      }
    });
  }

  String _pickFlavor(List<String> pool) => pool[_random.nextInt(pool.length)];

  String? _pickWinNarration(List<String>? newReel) {
    if (newReel == null || newReel.isEmpty) return null;
    if (newReel[0] == newReel[1] && newReel[1] == newReel[2]) {
      return _currentChapter.winNarrations[newReel[0]];
    }
    if (newReel[0] == newReel[1]) {
      return _currentChapter.winNarrations[newReel[0]];
    }
    if (newReel[1] == newReel[2]) {
      return _currentChapter.winNarrations[newReel[1]];
    }
    if (newReel[0] == newReel[2]) {
      return _currentChapter.winNarrations[newReel[0]];
    }
    return null;
  }

  void _tryAdvanceChapter() {
    final chapter = _currentChapter;
    if (_chapterWins < chapter.winsToUnlock) return;

    final currentIndex = chapters.indexWhere((c) => c.status == ChapterStatus.current);
    if (currentIndex < 0 || currentIndex >= chapters.length - 1) return;

    setState(() {
      chapters[currentIndex].status = ChapterStatus.completed;
      chapters[currentIndex + 1].status = ChapterStatus.current;
      _chapterWins = 0;
    });
    _saveProgress();
  }

  void _resetWheelControllers() {
    for (var i = 0; i < 3; i++) {
      final currentSelected = _wheelControllers[i].selectedItem;
      final equivalentIndex = currentSelected % _icons.length;
      _wheelControllers[i].jumpToItem(equivalentIndex);
    }
  }

  int _countMatches(List<String> reel) {
    if (reel[0] == reel[1] && reel[1] == reel[2]) return 3;
    if (reel[0] == reel[1] || reel[1] == reel[2] || reel[0] == reel[2]) return 2;
    return 0;
  }

  Future<void> _doSpin() async {
    if (_spinning) return;
    if (_balance < _wager) return;
    final energyCost = _currentChapter.energyCost;
    if (_energy < energyCost) return;

    setState(() {
      _spinning = true;
      _showResult = false;
      _won = 0;
      _winning = false;
      _narration = null;
      _flavor = null;
    });

    _spinController.forward(from: 0);
    final newReel = List.generate(
      3,
      (_) => _icons[_random.nextInt(_icons.length)],
    );

    for (var i = 0; i < 3; i++) {
      final extraCycles = 8 + i * 2;
      final targetIndex = _icons.indexOf(newReel[i]);
      final currentItem = _wheelControllers[i].selectedItem;
      final targetItem =
          currentItem + extraCycles * _icons.length + targetIndex;
      _wheelControllers[i].animateToItem(
        targetItem,
        duration: const Duration(milliseconds: 1350),
        curve: Curves.easeOutQuart,
      );
    }

    await Future.delayed(const Duration(milliseconds: 1450));

    final matchCount = _countMatches(newReel);
    final isWin = matchCount >= 2;
    final basePayout = matchCount == 3 ? _wager * 3 : (matchCount == 2 ? _wager : 0);
    final difficulty = _currentChapter.difficulty;
    final payout = (basePayout / difficulty).round();

    final narration = isWin ? _pickWinNarration(newReel) : null;
    final flavor = !isWin ? _pickFlavor(_currentChapter.lossFlavorText) : null;

    setState(() {
      _energy -= energyCost;
      if (isWin) {
        _balance += payout;
        _won = payout;
        _streak++;
        _chapterWins++;
        _winning = true;
      } else {
        _balance -= _wager;
        _won = 0;
        _streak = 0;
        _winning = false;
      }
      _reelData.setRange(0, 3, newReel);
      _spinning = false;
      _showResult = true;
      _narration = narration;
      _flavor = flavor;
    });

    _tryAdvanceChapter();
    _saveProgress();
    _resetWheelControllers();
  }

  @override
  Widget build(BuildContext context) {
    final chapter = _currentChapter;
    final remaining = (chapter.winsToUnlock - _chapterWins).clamp(0, chapter.winsToUnlock);
    final screenSize = MediaQuery.of(context).size;
    final contentMaxWidth = min(760.0, screenSize.width - 32);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: FortuneTrailTheme.duskGradient,
          borderRadius: BorderRadius.zero,
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentMaxWidth),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopBar(context),
                    const SizedBox(height: 20),
                    ChapterBanner(chapter: chapter),
                    const SizedBox(height: 24),
                    _buildReelFrame(),
                    const SizedBox(height: 24),
                    _buildBalanceRow(),
                    const SizedBox(height: 28),
                    Center(
                      child: SpinButton(
                        onSpin: _doSpin,
                        canSpin: !_spinning && _balance >= _wager && _energy >= chapter.energyCost,
                        spinning: _spinning,
                        label: _actionVerb.toUpperCase(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildProgressBar(),
                    const SizedBox(height: 10),
                    _buildProgressCaption(remaining),
                    if (_showResult && _narration != null) ...[
                      const SizedBox(height: 16),
                      _buildWinBanner(),
                    ],
                    if (_showResult && _won > 0 && _narration == null) ...[
                      const SizedBox(height: 16),
                      _buildWinBanner(),
                    ],
                    if (_showResult && _flavor != null) ...[
                      const SizedBox(height: 16),
                      _buildFlavorBanner(_flavor!),
                    ],
                    const SizedBox(height: 16),
                    _buildEnergyBar(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xFF2A2A3A).withValues(alpha: 0.6),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1A3A2A).withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: FortuneTrailTheme.savannaGold,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                '$_balance',
                style: TextStyle(
                  color: FortuneTrailTheme.warmIvory,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  fontFamily: 'Baloo 2',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEnergyBar() {
    final chapter = _currentChapter;
    final progress = _energy / _maxEnergy;
    final cost = chapter.energyCost;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2A3A).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt_rounded, color: FortuneTrailTheme.sunsetEmber, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Energy',
                      style: TextStyle(
                        fontFamily: 'Nunito Sans',
                        fontSize: 12,
                        color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$_energy / $_maxEnergy  (cost: $cost)',
                      style: TextStyle(
                        fontFamily: 'Baloo 2',
                        fontSize: 13,
                        color: FortuneTrailTheme.warmIvory,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: const Color(0xFF2A2A3A).withValues(alpha: 0.5),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _energy >= cost
                          ? FortuneTrailTheme.sunsetEmber
                          : FortuneTrailTheme.warmIvory.withValues(alpha: 0.4),
                    ),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReelFrame() {
    return AnimatedBuilder(
      animation: _spinController,
      builder: (context, child) {
        final progress = _spinCurve.value;
        final frameTilt = sin(progress * pi * 2) * 0.06;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateX(frameTilt * 0.25)
            ..rotateY(sin(progress * pi * 2) * 0.03),
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: FortuneTrailTheme.reelGoldGradient,
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [
            BoxShadow(
              color: Color(0x730A1A10),
              blurRadius: 28,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF10121A),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: FortuneTrailTheme.savannaGold.withValues(alpha: 0.22),
              width: 1.5,
            ),
          ),
          child: SizedBox(
            height: 220,
            child: Row(
              children: List.generate(3, (i) => _buildReelWheel(i)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReelWheel(int reelIndex) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF171930),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: FortuneTrailTheme.duskViolet.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ListWheelScrollView.useDelegate(
                    controller: _wheelControllers[reelIndex],
                    physics: const NeverScrollableScrollPhysics(),
                    itemExtent: 96,
                    diameterRatio: 1.35,
                    perspective: 0.01,
                    squeeze: 0.95,
                    overAndUnderCenterOpacity: 0.55,
                    childDelegate: ListWheelChildBuilderDelegate(
                      builder: (context, index) {
                        final icon = _icons[index % _icons.length];
                        final selected =
                            index == _wheelControllers[reelIndex].selectedItem;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ReelCell(
                            iconAsset: icon,
                            isWinner: selected && _winning && !_spinning,
                            tilt: selected ? 0.04 : 0.0,
                          ),
                        );
                      },
                      childCount: _icons.length * 2000,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 100,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0x8C000000),
                            Color(0x00000000),
                            Color(0x00000000),
                            Color(0x8C000000),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 16,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            FortuneTrailTheme.savannaGold.withValues(alpha: 0.9),
                            FortuneTrailTheme.savannaGold.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 16,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            FortuneTrailTheme.savannaGold.withValues(alpha: 0.05),
                            FortuneTrailTheme.savannaGold.withValues(alpha: 0.85),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceRow() {
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      children: [
        _BalanceItem(label: 'Wager', value: '$_wager'),
        _BalanceItem(
          label: 'Won',
          value: _won > 0 ? '+$_won' : '$_won',
          isWin: _won > 0,
        ),
        _BalanceItem(label: 'Streak', value: '$_streak'),
      ],
    );
  }

  Widget _buildProgressBar() {
    final chapter = _currentChapter;
    final progress = chapter.winsToUnlock == 0
        ? 1.0
        : (_chapterWins / chapter.winsToUnlock).clamp(0.0, 1.0);
    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: const Color(0xFF3A2A1A).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: FractionallySizedBox(
        widthFactor: progress,
        alignment: Alignment.centerLeft,
        child: Container(
          decoration: BoxDecoration(
            gradient: FortuneTrailTheme.progressGradient,
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressCaption(int remaining) {
    if (remaining <= 0) {
      return Text(
        '$_actionVerb again to celebrate',
        style: TextStyle(
          fontFamily: 'Nunito Sans',
          fontSize: 13,
          color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.75),
        ),
        textAlign: TextAlign.center,
      );
    }
    return Text(
      '$_actionVerb again — $remaining more $_actionVerb to unlock the next trail',
      style: TextStyle(
        fontFamily: 'Nunito Sans',
        fontSize: 13,
        color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.75),
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildWinBanner() {
    return Container(
      key: const ValueKey('win'),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: FortuneTrailTheme.sunsetEmber.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: FortuneTrailTheme.savannaGold.withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        children: [
          Text(
            '+$_won',
            style: const TextStyle(
              fontFamily: 'Baloo 2',
              fontWeight: FontWeight.w900,
              fontSize: 30,
              color: FortuneTrailTheme.savannaGold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _narration ?? 'You found the edge of the trail.',
            style: TextStyle(
              fontFamily: 'Nunito Sans',
              fontSize: 13,
              color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.85),
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFlavorBanner(String flavor) {
    return Container(
      key: const ValueKey('flavor'),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A3A).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.18),
        ),
      ),
      child: Text(
        flavor,
        style: TextStyle(
          fontFamily: 'Nunito Sans',
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.8),
          height: 1.4,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _BalanceItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isWin;

  const _BalanceItem({
    required this.label,
    required this.value,
    this.isWin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: FortuneTrailTheme.warmIvory.withValues(alpha: 0.55),
            fontFamily: 'Nunito Sans',
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            color: isWin
                ? FortuneTrailTheme.savannaGold
                : FortuneTrailTheme.warmIvory,
            fontFamily: 'Baloo 2',
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
