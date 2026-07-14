import 'dart:math' show sin, pi;
import 'package:flutter/material.dart';
import 'package:spinora/theme/fortune_trail_theme.dart';
import '../models/chapter_data.dart';
import '../widgets/chapter_node.dart';
import '../widgets/trail_painter.dart';
import 'slot_screen.dart';

class StoryMapScreen extends StatefulWidget {
  const StoryMapScreen({super.key});

  @override
  State<StoryMapScreen> createState() => _StoryMapScreenState();
}

class _StoryMapScreenState extends State<StoryMapScreen> {
  @override
  void initState() {
    super.initState();
  }

  int get _currentChapterIndex =>
      chapters.indexWhere((c) => c.status == ChapterStatus.current);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [FortuneTrailTheme.deepCanopy, FortuneTrailTheme.nearBlack],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopPills(context),
              const SizedBox(height: 28),
              _buildTitle(context),
              const SizedBox(height: 8),
              _buildSubtitle(context),
              const SizedBox(height: 32),
              Expanded(child: _buildTrail()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopPills(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _Pill(
            icon: Icons.monetization_on_rounded,
            label: '12,480',
            color: FortuneTrailTheme.savannaGold,
          ),
          _Pill(
            icon: Icons.bolt_rounded,
            label: '3',
            color: FortuneTrailTheme.sunsetEmber,
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      'Fortune trail',
      style: TextStyle(
        fontFamily: 'Baloo 2',
        fontWeight: FontWeight.w800,
        fontSize: 28,
        color: FortuneTrailTheme.warmIvory,
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context) {
    final current = chapters[_currentChapterIndex];
    return Text(
      'Chapter ${current.index} of ${chapters.length} — ${current.name}',
      style: TextStyle(
        fontFamily: 'Nunito Sans',
        fontSize: 13,
        color: FortuneTrailTheme.tealCompleted.withValues(alpha: 0.8),
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildTrail() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (!size.isFinite || size.width <= 0 || size.height <= 0) {
          return const SizedBox.shrink();
        }

        final points = _generateTrailPoints(size);

        return SizedBox.fromSize(
          size: size,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: TrailPainter(points: points)),
              ),
              ...List.generate(chapters.length, (idx) {
                final chapter = chapters[idx];
                final clamped = idx.clamp(0, points.length - 1);
                final point = points[clamped];
                return Positioned(
                  left: point.dx - 28,
                  top: point.dy - 28,
                  child: ChapterNode(
                    chapter: chapter,
                    size: chapter.status == ChapterStatus.current ? 64 : 56,
                    onTap: () {
                      if (chapter.status == ChapterStatus.current) {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const SlotScreen()),
                        );
                      }
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  List<Offset> _generateTrailPoints(Size size) {
    final n = chapters.length;
    if (n == 0) return [];
    return List.generate(n, (i) {
      final t = n == 1 ? 0.0 : i / (n - 1);
      final x = size.width * (0.5 + 0.3 * sin(t * pi * 2));
      final y = size.height * (0.08 + t * 0.84);
      return Offset(x, y);
    });
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Pill({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: FortuneTrailTheme.warmIvory,
              fontWeight: FontWeight.w800,
              fontSize: 15,
              fontFamily: 'Baloo 2',
            ),
          ),
        ],
      ),
    );
  }
}
