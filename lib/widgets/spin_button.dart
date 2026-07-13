import 'package:flutter/material.dart';
import 'package:spinora/theme/fortune_trail_theme.dart';

class SpinButton extends StatefulWidget {
  final VoidCallback onSpin;
  final bool canSpin;
  final String? label;

  const SpinButton({
    super.key,
    required this.onSpin,
    this.canSpin = true,
    this.label = 'SPIN',
  });

  @override
  State<SpinButton> createState() => _SpinButtonState();
}

class _SpinButtonState extends State<SpinButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1600),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.of(context).disableAnimations;

    final button = GestureDetector(
      onTap: widget.canSpin ? widget.onSpin : null,
      child: Container(
        width: 84,
        height: 84,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: FortuneTrailTheme.sunsetGradient,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B35),
              blurRadius: 18,
              spreadRadius: 6,
            ),
          ],
        ),
        child: Center(
          child: Text(
            widget.label ?? 'SPIN',
            style: TextStyle(
              fontFamily: 'Baloo 2',
              fontWeight: FontWeight.w800,
              fontSize: 22,
              color: FortuneTrailTheme.warmIvory,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );

    if (reducedMotion) return button;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(scale: _scaleAnimation.value, child: child);
      },
      child: button,
    );
  }
}
