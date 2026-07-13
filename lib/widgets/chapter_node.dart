import 'package:flutter/material.dart';
import '../theme/fortune_trail_theme.dart';
import '../models/chapter_data.dart';

class ChapterNode extends StatelessWidget {
  final Chapter chapter;
  final VoidCallback? onTap;
  final double size;

  const ChapterNode({
    super.key,
    required this.chapter,
    this.onTap,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrent = chapter.status == ChapterStatus.current;
    final isCompleted = chapter.status == ChapterStatus.completed;

    Color fillColor;
    if (isCurrent) {
      fillColor = FortuneTrailTheme.sunsetEmber;
    } else if (isCompleted) {
      fillColor = FortuneTrailTheme.tealCompleted;
    } else {
      fillColor = FortuneTrailTheme.grayLocked;
    }

    final reducedMotion = MediaQuery.of(context).disableAnimations;

    if (isCurrent && !reducedMotion) {
      return _PulsingNode(
        fillColor: fillColor,
        size: size,
        label: '${chapter.index}',
        onTap: onTap,
      );
    }

    return GestureDetector(
      onTap: (chapter.status == ChapterStatus.current) ? onTap : null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fillColor,
        ),
        child: Center(
          child: Text(
            '${chapter.index}',
            style: const TextStyle(
              color: FortuneTrailTheme.warmIvory,
              fontWeight: FontWeight.w800,
              fontSize: 22,
              fontFamily: 'Baloo 2',
            ),
          ),
        ),
      ),
    );
  }
}

class _PulsingNode extends StatefulWidget {
  final Color fillColor;
  final double size;
  final String label;
  final VoidCallback? onTap;

  const _PulsingNode({
    required this.fillColor,
    required this.size,
    required this.label,
    this.onTap,
  });

  @override
  State<_PulsingNode> createState() => _PulsingNodeState();
}

class _PulsingNodeState extends State<_PulsingNode>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1400),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1.0 + (_controller.value * 0.06);
        final shadowBlur = 18.0 + (_controller.value * 12.0);

        return Transform.scale(
          scale: scale,
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.fillColor,
                boxShadow: [
                  BoxShadow(
                    color: FortuneTrailTheme.sunsetEmber.withValues(alpha: 0.65),
                    blurRadius: shadowBlur,
                    spreadRadius: 6,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    color: FortuneTrailTheme.warmIvory,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    fontFamily: 'Baloo 2',
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
