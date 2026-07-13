import 'package:flutter/material.dart';
import 'package:spinora/theme/fortune_trail_theme.dart';

class ReelCell extends StatelessWidget {
  final String iconAsset;
  final bool isWinner;
  final double tilt;

  const ReelCell({
    super.key,
    required this.iconAsset,
    this.isWinner = false,
    this.tilt = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final cell = Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [FortuneTrailTheme.reelCellBg, Color(0xFFE8D8B8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(iconAsset, style: const TextStyle(fontSize: 34)),
      ),
    );

    final transformed = Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001)
        ..rotateX(tilt)
        ..rotateY(tilt / 2),
      child: cell,
    );

    if (!isWinner) return transformed;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: FortuneTrailTheme.sunsetEmber.withValues(alpha: 0.85),
            blurRadius: 24,
            spreadRadius: 6,
          ),
        ],
      ),
      child: transformed,
    );
  }
}
