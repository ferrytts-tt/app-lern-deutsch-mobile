import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Système de particules flottantes d'ambiance ultra-léger (60 FPS) style Duolingo.
/// Affiche de douces étoiles scintillantes, poussières d'étoiles et orbes pastel
/// qui s'élèvent et oscillent avec poésie sans impacter les performances.
class AmbientParticles extends StatefulWidget {
  final int particleCount;
  final Widget? child;
  final bool animate;
  final List<Color>? colors;

  const AmbientParticles({
    super.key,
    this.particleCount = 20,
    this.child,
    this.animate = true,
    this.colors,
  });

  @override
  State<AmbientParticles> createState() => _AmbientParticlesState();
}

class _Particle {
  double x;
  double y;
  double size;
  double speed;
  double phase;
  double amplitude;
  int colorIndex;
  int type; // 0: star 4-branches, 1: sparkle dot, 2: mini-diamond

  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.phase,
    required this.amplitude,
    required this.colorIndex,
    required this.type,
  });
}

class _AmbientParticlesState extends State<AmbientParticles> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Particle> _particles = [];
  final math.Random _rng = math.Random(42);

  static const List<Color> _defaultColors = [
    Color(0xFFFFD700), // Or brillant
    Color(0xFF38BDF8), // Ciel pastel
    Color(0xFF34D399), // Menthe douce
    Color(0xFFA78BFA), // Lavande
    Color(0xFFF472B6), // Rose doux
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    _initParticles();

    if (widget.animate) {
      _controller.repeat();
    }
  }

  void _initParticles() {
    _particles.clear();
    final count = widget.particleCount;
    for (int i = 0; i < count; i++) {
      _particles.add(
        _Particle(
          x: _rng.nextDouble(),
          y: _rng.nextDouble(),
          size: 6.0 + _rng.nextDouble() * 12.0,
          speed: 0.035 + _rng.nextDouble() * 0.07,
          phase: _rng.nextDouble() * 2 * math.pi,
          amplitude: 12.0 + _rng.nextDouble() * 22.0,
          colorIndex: _rng.nextInt(5),
          type: _rng.nextInt(3),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors ?? _defaultColors;

    final painter = RepaintBoundary(
      child: CustomPaint(
        painter: _ParticlePainter(
          animation: _controller,
          particles: _particles,
          colors: colors,
        ),
      ),
    );

    if (widget.child == null) {
      return IgnorePointer(child: painter);
    }

    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child!,
        Positioned.fill(
          child: IgnorePointer(
            child: painter,
          ),
        ),
      ],
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final Animation<double> animation;
  final List<_Particle> particles;
  final List<Color> colors;
  final Paint _paint = Paint()..isAntiAlias = true;

  _ParticlePainter({
    required this.animation,
    required this.particles,
    required this.colors,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;

    for (final p in particles) {
      // Dérive verticale continue vers le haut
      final currentY = ((p.y - t * p.speed) % 1.0) * size.height;
      // Oscillation sinusoïdale horizontale
      final sway = math.sin((t * 2 * math.pi) + p.phase) * p.amplitude;
      final currentX = (p.x * size.width + sway).clamp(4.0, size.width - 4.0);

      // Scintillement lumineux (respiration alpha)
      final alphaBreath = 0.35 + 0.55 * math.sin((t * 4 * math.pi) + p.phase).abs();
      // Fondu aux bords supérieur et inférieur pour une disparition douce
      final edgeFade = math.sin((currentY / size.height).clamp(0.0, 1.0) * math.pi);
      final finalAlpha = (alphaBreath * edgeFade).clamp(0.0, 0.85);

      final color = colors[p.colorIndex % colors.length].withValues(alpha: finalAlpha);
      _paint.color = color;

      if (p.type == 0) {
        // Étoile à 4 branches scintillante
        _draw4PointStar(canvas, Offset(currentX, currentY), p.size, _paint);
      } else if (p.type == 1) {
        // Orbe magique doux avec lueur
        canvas.drawCircle(Offset(currentX, currentY), p.size * 0.45, _paint);
        _paint.color = color.withValues(alpha: finalAlpha * 0.35);
        canvas.drawCircle(Offset(currentX, currentY), p.size * 0.9, _paint);
      } else {
        // Losange éclatant (diamant)
        _drawDiamond(canvas, Offset(currentX, currentY), p.size * 0.6, _paint);
      }
    }
  }

  void _draw4PointStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    final inner = radius * 0.28;

    path.moveTo(center.dx, center.dy - radius);
    path.lineTo(center.dx + inner, center.dy - inner);
    path.lineTo(center.dx + radius, center.dy);
    path.lineTo(center.dx + inner, center.dy + inner);
    path.lineTo(center.dx, center.dy + radius);
    path.lineTo(center.dx - inner, center.dy + inner);
    path.lineTo(center.dx - radius, center.dy);
    path.lineTo(center.dx - inner, center.dy - inner);
    path.close();

    canvas.drawPath(path, paint);
  }

  void _drawDiamond(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    path.moveTo(center.dx, center.dy - radius);
    path.lineTo(center.dx + radius, center.dy);
    path.lineTo(center.dx, center.dy + radius);
    path.lineTo(center.dx - radius, center.dy);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
