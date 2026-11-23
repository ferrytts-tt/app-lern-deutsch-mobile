import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Système d'animation de vol de récompenses (Gemmes, XP, Étoiles) style Duolingo.
/// Les particules jaillissent depuis un point source (bouton, mascotte)
/// et volent en arc de cercle dynamique jusqu'au compteur de l'en-tête.
class FlyingRewards {
  static void spawn({
    required BuildContext context,
    required Offset from,
    required Offset to,
    int count = 6,
    Color color = const Color(0xFFFFD700),
    IconData icon = Icons.bolt_rounded,
    VoidCallback? onComplete,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (ctx) => _FlyingRewardsAnimation(
        from: from,
        to: to,
        count: count,
        color: color,
        icon: icon,
        onFinished: () {
          entry.remove();
          onComplete?.call();
        },
      ),
    );

    HapticFeedback.mediumImpact();
    overlay.insert(entry);
  }
}

class _FlyingParticle {
  final Offset controlPoint;
  final double delay;
  final double size;
  final double rotation;

  _FlyingParticle({
    required this.controlPoint,
    required this.delay,
    required this.size,
    required this.rotation,
  });
}

class _FlyingRewardsAnimation extends StatefulWidget {
  final Offset from;
  final Offset to;
  final int count;
  final Color color;
  final IconData icon;
  final VoidCallback onFinished;

  const _FlyingRewardsAnimation({
    required this.from,
    required this.to,
    required this.count,
    required this.color,
    required this.icon,
    required this.onFinished,
  });

  @override
  State<_FlyingRewardsAnimation> createState() => _FlyingRewardsAnimationState();
}

class _FlyingRewardsAnimationState extends State<_FlyingRewardsAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_FlyingParticle> _particles = [];
  final math.Random _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    final midX = (widget.from.dx + widget.to.dx) / 2;
    final midY = (widget.from.dy + widget.to.dy) / 2;

    for (int i = 0; i < widget.count; i++) {
      // Déviation en cloche pour chaque particule
      final spreadX = (_rng.nextDouble() - 0.5) * 160.0;
      final spreadY = -(_rng.nextDouble() * 120.0 + 30.0);
      _particles.add(
        _FlyingParticle(
          controlPoint: Offset(midX + spreadX, midY + spreadY),
          delay: i * 0.065,
          size: 22.0 + _rng.nextDouble() * 8.0,
          rotation: (_rng.nextDouble() - 0.5) * 1.2,
        ),
      );
    }

    _controller.forward().then((_) {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Offset _quadraticBezier(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1 - t;
    return Offset(
      u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
      u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _controller.value;

          return Stack(
            children: _particles.map((p) {
              if (progress < p.delay) return const SizedBox.shrink();

              final localT = ((progress - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);
              final curveT = Curves.easeInOutCubic.transform(localT);
              final pos = _quadraticBezier(widget.from, p.controlPoint, widget.to, curveT);

              // Échelle dynamique : grossit au départ, rétrécit à l'arrivée
              final scale = localT < 0.2
                  ? (localT / 0.2) * 1.3
                  : (1.3 - 0.7 * ((localT - 0.2) / 0.8));

              final opacity = localT > 0.85 ? (1.0 - (localT - 0.85) / 0.15) : 1.0;

              return Positioned(
                left: pos.dx - (p.size * scale) / 2,
                top: pos.dy - (p.size * scale) / 2,
                child: Opacity(
                  opacity: opacity.clamp(0.0, 1.0),
                  child: Transform.rotate(
                    angle: p.rotation * (1 - curveT) * 4,
                    child: Transform.scale(
                      scale: scale.clamp(0.2, 1.4),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.color.withValues(alpha: 0.22),
                          boxShadow: [
                            BoxShadow(
                              color: widget.color.withValues(alpha: 0.6),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          widget.icon,
                          size: p.size,
                          color: widget.color,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
