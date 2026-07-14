import 'dart:ui';
import 'package:flutter/material.dart';

class SpinButton extends StatefulWidget {
  final VoidCallback onSpin;
  final bool canSpin;
  final bool spinning;
  final String? label;

  const SpinButton({
    super.key,
    required this.onSpin,
    this.canSpin = true,
    this.spinning = false,
    this.label = 'SPIN',
  });

  @override
  State<SpinButton> createState() => _SpinButtonState();
}

class _SpinButtonState extends State<SpinButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _breathe;

  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2200),
      vsync: this,
    )..repeat();

    _breathe = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (!widget.canSpin || widget.spinning) return;
    setState(() => _pressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.canSpin || widget.spinning) return;
    setState(() => _pressed = false);
    widget.onSpin();
  }

  void _handleTapCancel() {
    setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.canSpin && !widget.spinning;

    final button = _SpinButtonBody(
      enabled: enabled,
      spinning: widget.spinning,
      label: widget.label ?? 'SPIN',
      onInteraction: widget.canSpin && !widget.spinning
          ? () => widget.onSpin()
          : null,
    );

    return Listener(
      onPointerDown: (event) {
        if (event.kind != PointerDeviceKind.touch &&
            event.kind != PointerDeviceKind.mouse) {
          return;
        }
        _handleTapDown(event as TapDownDetails);
      },
      onPointerUp: (event) {
        if (event.kind != PointerDeviceKind.touch &&
            event.kind != PointerDeviceKind.mouse) {
          return;
        }
        _handleTapUp(event as TapUpDetails);
      },
      onPointerCancel: (PointerCancelEvent event) => _handleTapCancel(),
      child: AnimatedBuilder(
        animation: _breathe,
        builder: (context, child) {
          final scale = _pressed ? 0.93 : _breathe.value;
          return Transform.scale(scale: scale, child: child);
        },
        child: button,
      ),
    );
  }
}

class _SpinButtonBody extends StatelessWidget {
  final bool enabled;
  final bool spinning;
  final String label;
  final VoidCallback? onInteraction;

  const _SpinButtonBody({
    required this.enabled,
    required this.spinning,
    required this.label,
    this.onInteraction,
  });

  @override
  Widget build(BuildContext context) {
    const size = 118.0;

    return GestureDetector(
      onTap: onInteraction,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFF9F6C),
              Color(0xFFFF6B35),
              Color(0xFFE04520),
            ],
            begin: Alignment(-0.6, -0.6),
            end: Alignment(0.6, 0.6),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33FFC94D),
              blurRadius: 22,
              spreadRadius: 3,
            ),
            BoxShadow(
              color: Color(0x8C000000),
              blurRadius: 16,
              offset: Offset(0, 10),
            ),
            BoxShadow(
              color: Color(0x2DFFFFFF),
              blurRadius: 6,
              spreadRadius: 1,
              offset: Offset(-2, -3),
            ),
          ],
          border: Border.all(
            color: const Color(0x59FFC94D),
            width: 1.6,
          ),
        ),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                Color(0x2DFFFFFF),
                Color(0x00FFFFFF),
              ],
              center: Alignment(-0.35, -0.35),
              radius: 0.7,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Baloo 2',
                fontWeight: FontWeight.w900,
                fontSize: 24,
                color: enabled
                    ? const Color(0xFFFFF6E9)
                    : const Color(0x73FFF6E9),
                letterSpacing: 2.5,
                height: 1.0,
                shadows: enabled
                    ? [
                        const Shadow(
                          color: Color(0x73000000),
                          offset: Offset(1.5, 1.5),
                          blurRadius: 2,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
