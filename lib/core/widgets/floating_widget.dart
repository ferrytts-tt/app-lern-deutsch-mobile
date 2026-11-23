import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Widget d'animation de flottement continu (idle hover) style Duolingo.
/// Permet à n'importe quel élément (nuage 3D, badges, mascottes) de flotter
/// avec une physique douce de lévitation sinusoïdale et micro-inclinaison.
class FloatingWidget extends StatefulWidget {
  final Widget child;
  final double distance;
  final Duration duration;
  final double maxRotation;
  final bool animate;

  const FloatingWidget({
    super.key,
    required this.child,
    this.distance = 6.0,
    this.duration = const Duration(milliseconds: 2400),
    this.maxRotation = 0.025,
    this.animate = true,
  });

  @override
  State<FloatingWidget> createState() => _FloatingWidgetState();
}

class _FloatingWidgetState extends State<FloatingWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant FloatingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      if (widget.animate) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOutSine.transform(_controller.value);
        final dy = (t * 2.0 - 1.0) * widget.distance;
        final rot = (t * 2.0 - 1.0) * widget.maxRotation;

        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: rot,
            child: widget.child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
