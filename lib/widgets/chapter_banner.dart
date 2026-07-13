import 'package:flutter/material.dart';
import 'package:spinora/theme/fortune_trail_theme.dart';
import '../models/chapter_data.dart';

class ChapterBanner extends StatelessWidget {
  final Chapter chapter;

  const ChapterBanner({super.key, required this.chapter});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            FortuneTrailTheme.duskViolet,
            FortuneTrailTheme.duskViolet.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FortuneTrailTheme.savannaGold.withValues(alpha: 0.4),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chapter.name,
            style: TextStyle(
              fontFamily: 'Baloo 2',
              fontWeight: FontWeight.w700,
              fontSize: 20,
              color: FortuneTrailTheme.warmIvory,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            chapter.storyHook,
            style: TextStyle(
              fontFamily: 'Nunito Sans',
              fontSize: 13,
              color: const Color(0xFFB8A8E8),
            ),
          ),
        ],
      ),
    );
  }
}
