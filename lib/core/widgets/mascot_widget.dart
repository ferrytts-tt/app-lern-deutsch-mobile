import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';

enum MascotMood {
  idle,
  happy,
  sad,
  celebrating,
  thinking,
  angry,
  sleepy,
  proud,
  confused,
}

/// Particule Candy Crush éclatante pour les réactions tactiles
class _CandyBurstParticle {
  final double angle;
  final double distance;
  final double size;
  final int type; // 0: Star ⭐, 1: Heart ❤️, 2: Diamond 💎, 3: Sparkle ✨
  final Color color;
  final double rotationMultiplier;

  const _CandyBurstParticle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.type,
    required this.color,
    required this.rotationMultiplier,
  });
}

/// Mascotte animée vivante & interactive style Duolingo & Candy Crush.
///
/// Fonctionnalités visuelles et physiques de pointe :
/// - **Candy Crush Specular Shimmer** : Balayage lumineux liquide glossy diagonal à haute brillance.
/// - **Jelly Physics & Squash/Stretch** : Respiration organique, rebond élastique avec dépassement (overshoot),
///   et déformation en gelée Candy Crush à l'impact au sol.
/// - **Changement dynamique d'expression** : Bascule instantanément vers une pose de fête (`squirrel_celebrate.png`
///   ou `squirrel_party.png`) au tap ou lors d'une réussite.
/// - **Explosion de particules 360° au tap** : Étoiles dorées, cœurs doux, diamants cyan et étincelles multicolores.
/// - **Bulle de dialogue réactive** : Exclamations enthousiastes en allemand ("Wunderbar! ✨", "Super! 🚀", "Los geht's! 🎉").
/// - **Ombre de sol vivante** : S'étale lors de l'écrasement au sol et rétrécit/s'estompe lors des sauts.
/// - **Halo d'aura radiale pulsant** : Respire en synchronisation avec l'énergie de la mascotte.
class MascotWidget extends StatefulWidget {
  final MascotMood mood;
  final double size;
  final String? lottieAsset;
  final String? customAsset;
  final bool animate;
  final bool showAura;
  final bool showShadow;
  final VoidCallback? onTap;

  /// Permet d'activer ou désactiver globalement les animations continues (ex. lors des tests de widgets)
  static bool enableAnimations = true;

  const MascotWidget({
    super.key,
    this.mood = MascotMood.idle,
    this.size = 120,
    this.lottieAsset,
    this.customAsset,
    this.animate = true,
    this.showAura = true,
    this.showShadow = true,
    this.onTap,
  });

  @override
  State<MascotWidget> createState() => MascotWidgetState();
}

class MascotWidgetState extends State<MascotWidget> with TickerProviderStateMixin {
  late AnimationController _motionController;
  late AnimationController _gleamController;
  late AnimationController _tapController;
  late AnimationController _blinkController;

  late List<_CandyBurstParticle> _tapParticles;
  String? _tapSpeechPhrase;
  final math.Random _rng = math.Random(1337);

  static const List<String> _cheerfulGermanPhrases = [
    'Super! 🚀',
    'Wunderbar! ✨',
    'Los geht\'s! 🎉',
    'Toll gemacht! ⭐',
    'Hoppla! 🐿️',
    'Weiter so! 💪',
    'Fantastisch! 🏆',
  ];

  @override
  void initState() {
    super.initState();
    _motionController = AnimationController(
      vsync: this,
      duration: _getDurationForMood(widget.mood),
    );

    // Contrôleur de balayage spéculaire liquide (Candy Crush Shimmer)
    _gleamController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    // Contrôleur de saut élastique et squash/stretch au toucher
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    // Contrôleur de battement de paupières naturel
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    _initTapParticles();

    if (widget.animate && MascotWidget.enableAnimations) {
      _motionController.repeat();
      _gleamController.repeat();
      _blinkController.repeat();
    }
  }

  void _initTapParticles() {
    const candyColors = [
      Color(0xFFFFD700), // Or brillant
      Color(0xFFF43F5E), // Rose framboise
      Color(0xFF38BDF8), // Cyan éclatant
      Color(0xFF10B981), // Émeraude vivace
      Color(0xFFA855F7), // Violet améthyste
      Color(0xFFFB923C), // Ambre orange
    ];

    _tapParticles = List.generate(14, (i) {
      final angle = (i * (2 * math.pi / 14)) + (_rng.nextDouble() * 0.2 - 0.1);
      final dist = widget.size * (0.65 + _rng.nextDouble() * 0.45);
      return _CandyBurstParticle(
        angle: angle,
        distance: dist,
        size: widget.size * (0.14 + _rng.nextDouble() * 0.10),
        type: i % 4, // 0: Star, 1: Heart, 2: Diamond, 3: Sparkle
        color: candyColors[i % candyColors.length],
        rotationMultiplier: (i % 2 == 0 ? 1.0 : -1.0) * (1.5 + _rng.nextDouble()),
      );
    });
  }

  @override
  void didUpdateWidget(covariant MascotWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _motionController.duration = _getDurationForMood(widget.mood);
      if (widget.animate && MascotWidget.enableAnimations && !_motionController.isAnimating) {
        _motionController.repeat();
      }
    }
    if (oldWidget.size != widget.size) {
      _initTapParticles();
    }
    if (oldWidget.animate != widget.animate) {
      if (widget.animate && MascotWidget.enableAnimations) {
        if (!_motionController.isAnimating) _motionController.repeat();
        if (!_gleamController.isAnimating) _gleamController.repeat();
        if (!_blinkController.isAnimating) _blinkController.repeat();
      } else {
        _motionController.stop();
        _gleamController.stop();
        _blinkController.stop();
      }
    }
  }

  @override
  void dispose() {
    _motionController.dispose();
    _gleamController.dispose();
    _tapController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  /// Déclenche l'interaction de saut en gelée Candy Crush avec confettis et bulle vocale
  void triggerTap() {
    HapticFeedback.heavyImpact();
    setState(() {
      _tapSpeechPhrase = _cheerfulGermanPhrases[_rng.nextInt(_cheerfulGermanPhrases.length)];
    });
    if (widget.animate && MascotWidget.enableAnimations) {
      _tapController.forward(from: 0.0);
    }
    widget.onTap?.call();
  }

  static Duration _getDurationForMood(MascotMood mood) {
    switch (mood) {
      case MascotMood.celebrating:
        return const Duration(milliseconds: 1000);
      case MascotMood.happy:
        return const Duration(milliseconds: 1400);
      case MascotMood.angry:
        return const Duration(milliseconds: 450);
      case MascotMood.sad:
        return const Duration(milliseconds: 2200);
      case MascotMood.thinking:
        return const Duration(milliseconds: 1900);
      case MascotMood.sleepy:
        return const Duration(milliseconds: 2600);
      case MascotMood.proud:
        return const Duration(milliseconds: 1500);
      case MascotMood.confused:
        return const Duration(milliseconds: 1300);
      case MascotMood.idle:
        return const Duration(milliseconds: 1800);
    }
  }

  static String _getAssetForMood(MascotMood mood) {
    switch (mood) {
      case MascotMood.celebrating:
        return 'assets/images/squirrel_celebrate.png';
      case MascotMood.happy:
        return 'assets/images/squirrel_happy.png';
      case MascotMood.angry:
        return 'assets/images/squirrel_angry.png';
      case MascotMood.sad:
        return 'assets/images/squirrel_sad.png';
      case MascotMood.thinking:
        return 'assets/images/squirrel_thinking.png';
      case MascotMood.sleepy:
        return 'assets/images/squirrel_sleepy.png';
      case MascotMood.proud:
        return 'assets/images/squirrel_proud.png';
      case MascotMood.confused:
        return 'assets/images/squirrel_confused.png';
      case MascotMood.idle:
        return 'assets/images/squirrel_idle.png';
    }
  }

  static Color _getAuraColor(MascotMood mood) {
    switch (mood) {
      case MascotMood.celebrating:
        return const Color(0xFFF59E0B);
      case MascotMood.happy:
        return const Color(0xFF10B981);
      case MascotMood.proud:
        return const Color(0xFF3B82F6);
      case MascotMood.thinking:
        return const Color(0xFF8B5CF6);
      case MascotMood.angry:
        return const Color(0xFFEF4444);
      case MascotMood.sad:
        return const Color(0xFF64748B);
      case MascotMood.sleepy:
        return const Color(0xFF6366F1);
      case MascotMood.confused:
        return const Color(0xFFEC4899);
      case MascotMood.idle:
        return const Color(0xFF06B6D4);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.lottieAsset != null && widget.lottieAsset!.isNotEmpty) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: Lottie.asset(
          widget.lottieAsset!,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => _buildVectorMascot(),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shouldAnimate = widget.animate && MascotWidget.enableAnimations;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: triggerTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _motionController,
            _gleamController,
            _tapController,
            _blinkController,
          ]),
          builder: (context, child) {
            final t = shouldAnimate ? _motionController.value : 0.0;
            final gleamT = shouldAnimate ? _gleamController.value : 0.0;
            final tapT = shouldAnimate ? _tapController.value : 0.0;
            final isTapped = tapT > 0.0 && tapT < 1.0;

            // Détermination dynamique de l'asset : bascule en mode fête au tap !
            final String activeAsset;
            if (isTapped || widget.mood == MascotMood.celebrating) {
              activeAsset = 'assets/images/squirrel_celebrate.png';
            } else if (widget.customAsset != null && widget.customAsset != 'assets/images/squirrel_3d.png') {
              activeAsset = widget.customAsset!;
            } else {
              activeAsset = _getAssetForMood(widget.mood);
            }

            // Calcul des physiques de gelée (Jelly Physics)
            double yOffset = 0.0;
            double scaleX = 1.0;
            double scaleY = 1.0;
            double rotation = 0.0;
            double shadowScale = 1.0;

            if (isTapped) {
              // Cycle de saut élastique Candy Crush en 3 phases ultra-juteuses :
              if (tapT < 0.20) {
                // Phase 1 : Écrasement jelly au sol (squash préparatoire)
                final p = tapT / 0.20;
                scaleX = 1.0 + 0.30 * math.sin(p * math.pi);
                scaleY = 1.0 - 0.28 * math.sin(p * math.pi);
                yOffset = widget.size * 0.06 * p;
                shadowScale = 1.0 + 0.35 * p;
              } else if (tapT < 0.65) {
                // Phase 2 : Propulsion explosive vers le haut (stretch élancé)
                final p = (tapT - 0.20) / 0.45;
                final jumpHeight = -widget.size * 0.38 * math.sin(p * math.pi);
                yOffset = jumpHeight;
                scaleX = 1.0 - 0.15 * math.sin(p * math.pi);
                scaleY = 1.0 + 0.22 * math.sin(p * math.pi);
                rotation = 0.08 * math.sin(p * 2 * math.pi);
                shadowScale = (1.0 - 0.55 * math.sin(p * math.pi)).clamp(0.25, 1.2);
              } else {
                // Phase 3 : Atterrissage avec rebond élastique (overshoot spring)
                final p = (tapT - 0.65) / 0.35;
                final spring = Curves.elasticOut.transform(p);
                yOffset = 0.0;
                scaleX = 1.0 + 0.12 * (1.0 - spring);
                scaleY = 1.0 - 0.12 * (1.0 - spring);
                shadowScale = 1.0 + 0.15 * (1.0 - spring);
              }
            } else {
              // Physique idle organique : Respiration + Balancement de queue + Flottement
              switch (widget.mood) {
                case MascotMood.celebrating:
                  final hop = widget.size * 0.16;
                  final p = math.sin(t * math.pi);
                  yOffset = -hop * p;
                  rotation = 0.05 * math.sin(t * 2 * math.pi);
                  scaleX = 1.0 + 0.08 * (1.0 - 2 * p).abs();
                  scaleY = 1.0 + 0.08 * (2 * p - 1.0);
                  shadowScale = 1.0 - 0.40 * p;
                  break;

                case MascotMood.happy:
                  // Petit saut joyeux régulier
                  final hop = widget.size * 0.10;
                  final p = math.sin(t * math.pi);
                  yOffset = -hop * p;
                  rotation = 0.04 * math.sin(t * 2 * math.pi);
                  scaleX = 1.0 + (p < 0.25 ? 0.06 : -0.04 * p);
                  scaleY = 1.0 + (p < 0.25 ? -0.06 : 0.05 * p);
                  shadowScale = 1.0 - 0.32 * p;
                  break;

                case MascotMood.thinking:
                  rotation = 0.06 * math.sin(t * 2 * math.pi);
                  yOffset = -widget.size * 0.03 * math.sin(t * 2 * math.pi);
                  scaleX = 1.0 + 0.02 * math.cos(t * 2 * math.pi);
                  scaleY = 1.0 - 0.02 * math.cos(t * 2 * math.pi);
                  shadowScale = 1.0;
                  break;

                case MascotMood.idle:
                default:
                  // Respiration ventrale douce & balancement
                  final breath = math.sin(t * 2 * math.pi);
                  yOffset = -widget.size * 0.04 * breath;
                  scaleX = 1.0 + 0.035 * breath;
                  scaleY = 1.0 - 0.035 * breath;
                  rotation = 0.025 * math.sin(t * math.pi);
                  shadowScale = 1.0 - 0.18 * breath;
                  break;
              }
            }

            final auraColor = _getAuraColor(widget.mood);
            final auraPulse = shouldAnimate ? (0.8 + 0.2 * math.sin(t * 2 * math.pi)) : 1.0;

            return SizedBox(
              width: widget.size,
              height: widget.size,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // 1. Halo d'Aura Radiale Magique
                  if (widget.showAura)
                    Positioned.fill(
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: widget.size * (isTapped ? 1.15 : 0.95),
                          height: widget.size * (isTapped ? 1.15 : 0.95),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                auraColor.withValues(
                                  alpha: (isDark ? 0.35 : 0.24) * auraPulse * (isTapped ? 1.4 : 1.0),
                                ),
                                auraColor.withValues(
                                  alpha: (isDark ? 0.10 : 0.06) * auraPulse,
                                ),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.65, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),

                  // 2. Ombre de Sol Réactive (S'étale au sol avec flou doux)
                  if (widget.showShadow)
                    Positioned(
                      bottom: widget.size * 0.03,
                      child: Container(
                        width: (widget.size * 0.58 * shadowScale).clamp(6.0, widget.size * 1.1),
                        height: (widget.size * 0.13 * shadowScale).clamp(3.0, widget.size * 0.35),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (isDark ? Colors.black : const Color(0xFF0F172A))
                                  .withValues(alpha: (0.35 * shadowScale).clamp(0.08, 0.45)),
                              blurRadius: (8 * shadowScale).clamp(2.0, 18.0),
                              spreadRadius: 1.5,
                            ),
                          ],
                        ),
                      ),
                    ),

                  // 3. Mascotte Vivante avec Shimmer Spéculaire Candy Crush
                  Positioned(
                    bottom: widget.size * 0.06,
                    child: Transform.translate(
                      offset: Offset(0.0, yOffset),
                      child: Transform.rotate(
                        angle: rotation,
                        alignment: Alignment.bottomCenter,
                        child: Transform.scale(
                          scaleX: scaleX,
                          scaleY: scaleY,
                          alignment: Alignment.bottomCenter,
                          child: ShaderMask(
                            blendMode: BlendMode.srcATop,
                            shaderCallback: (bounds) {
                              // Balayage spéculaire liquide Candy Crush toutes les 3.2s
                              // Positionne une bande de brillance diagonale mobile
                              final sweepPos = (gleamT * 3.0) - 1.0; // de -1.0 à 2.0
                              return LinearGradient(
                                begin: Alignment(sweepPos - 0.7, -1.0),
                                end: Alignment(sweepPos + 0.7, 1.0),
                                stops: const [0.0, 0.45, 0.55, 1.0],
                                colors: [
                                  Colors.white.withValues(alpha: 0.0),
                                  Colors.white.withValues(alpha: isDark ? 0.35 : 0.45),
                                  Colors.white.withValues(alpha: isDark ? 0.35 : 0.45),
                                  Colors.white.withValues(alpha: 0.0),
                                ],
                              ).createShader(bounds);
                            },
                            child: Image.asset(
                              activeAsset,
                              width: widget.size * 0.90,
                              height: widget.size * 0.90,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (context, error, stackTrace) => _buildVectorMascot(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 4. Explosion de Particules Bonbon 360° au tap (Étoiles, Cœurs, Diamants)
                  if (isTapped && shouldAnimate)
                    ..._tapParticles.map((p) {
                      final progress = Curves.easeOutCubic.transform(tapT);
                      final dx = math.cos(p.angle) * p.distance * progress;
                      final dy = math.sin(p.angle) * p.distance * progress - (widget.size * 0.20 * math.sin(progress * math.pi));
                      final opacity = (1.0 - tapT * 0.95).clamp(0.0, 1.0);
                      final scale = (math.sin(tapT * math.pi) * 1.35).clamp(0.1, 1.4);

                      return Positioned(
                        left: (widget.size / 2) + dx - (p.size / 2),
                        top: (widget.size / 2) + dy - (p.size / 2),
                        child: Opacity(
                          opacity: opacity,
                          child: Transform.rotate(
                            angle: tapT * math.pi * p.rotationMultiplier,
                            child: Transform.scale(
                              scale: scale,
                              child: _buildCandyParticleShape(p),
                            ),
                          ),
                        ),
                      );
                    }),

                  // 5. Bulle d'exclamation enthousiaste au tap ("Wunderbar! ✨", "Super! 🚀")
                  if (isTapped && _tapSpeechPhrase != null && shouldAnimate)
                    Positioned(
                      top: -widget.size * 0.24,
                      child: Transform.scale(
                        scale: (math.sin(tapT * math.pi) * 1.15).clamp(0.2, 1.1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF10B981), Color(0xFF059669)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF10B981).withValues(alpha: 0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            _tapSpeechPhrase!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Rendu individuel d'une particule bonbon Candy Crush
  Widget _buildCandyParticleShape(_CandyBurstParticle p) {
    switch (p.type) {
      case 0:
        return Icon(Icons.star_rounded, size: p.size, color: p.color);
      case 1:
        return Icon(Icons.favorite_rounded, size: p.size, color: p.color);
      case 2:
        return Icon(Icons.diamond_rounded, size: p.size, color: p.color);
      case 3:
      default:
        return Icon(Icons.auto_awesome_rounded, size: p.size, color: p.color);
    }
  }

  /// Mascotte vectorielle de secours si image absente
  Widget _buildVectorMascot() {
    return AnimatedBuilder(
      animation: _blinkController,
      builder: (context, child) {
        final cycle = _blinkController.value;
        final isBlinking = cycle > 0.92 && cycle < 0.98;

        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _MascotPainter(
            mood: widget.mood,
            isBlinking: isBlinking,
          ),
        );
      },
    );
  }
}

class _MascotPainter extends CustomPainter {
  final MascotMood mood;
  final bool isBlinking;

  _MascotPainter({
    required this.mood,
    required this.isBlinking,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // 1. Ombre douce au sol
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(center.dx, h * 0.93), width: w * 0.65, height: h * 0.12),
      shadowPaint,
    );

    // 2. Pieds orange style Duolingo
    final footPaint = Paint()
      ..color = const Color(0xFFFF9600)
      ..style = PaintingStyle.fill;
    final footShadowPaint = Paint()
      ..color = const Color(0xFFD67E00)
      ..style = PaintingStyle.fill;

    // Pied gauche
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.32, h * 0.84, w * 0.15, h * 0.10),
        const Radius.circular(8),
      ),
      footShadowPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.32, h * 0.83, w * 0.15, h * 0.09),
        const Radius.circular(8),
      ),
      footPaint,
    );

    // Pied droit
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.53, h * 0.84, w * 0.15, h * 0.10),
        const Radius.circular(8),
      ),
      footShadowPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.53, h * 0.83, w * 0.15, h * 0.09),
        const Radius.circular(8),
      ),
      footPaint,
    );

    // 3. Corps principal
    final bodyPaint = Paint()
      ..color = const Color(0xFFE65100)
      ..style = PaintingStyle.fill;

    final bodyRect = Rect.fromLTWH(w * 0.22, h * 0.25, w * 0.56, h * 0.62);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, Radius.circular(w * 0.28)),
      bodyPaint,
    );

    // 4. Ventre clair crème
    final bellyPaint = Paint()
      ..color = const Color(0xFFFFCC80)
      ..style = PaintingStyle.fill;
    final bellyRect = Rect.fromLTWH(w * 0.32, h * 0.48, w * 0.36, h * 0.36);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bellyRect, Radius.circular(w * 0.18)),
      bellyPaint,
    );

    // 5. Yeux expressifs
    final eyeWhitePaint = Paint()..color = Colors.white;
    final eyePupilPaint = Paint()..color = const Color(0xFF1E293B);
    final eyeSparklePaint = Paint()..color = Colors.white;

    final leftEyeCenter = Offset(w * 0.38, h * 0.42);
    final rightEyeCenter = Offset(w * 0.62, h * 0.42);
    final eyeRadius = w * 0.09;

    if (isBlinking) {
      // Yeux fermés (arc joyeux)
      final blinkPaint = Paint()
        ..color = const Color(0xFF1E293B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: leftEyeCenter, radius: eyeRadius * 0.8),
        0.2,
        math.pi - 0.4,
        false,
        blinkPaint,
      );
      canvas.drawArc(
        Rect.fromCircle(center: rightEyeCenter, radius: eyeRadius * 0.8),
        0.2,
        math.pi - 0.4,
        false,
        blinkPaint,
      );
    } else {
      // Yeux ouverts pétillants
      canvas.drawCircle(leftEyeCenter, eyeRadius, eyeWhitePaint);
      canvas.drawCircle(rightEyeCenter, eyeRadius, eyeWhitePaint);

      canvas.drawCircle(leftEyeCenter, eyeRadius * 0.65, eyePupilPaint);
      canvas.drawCircle(rightEyeCenter, eyeRadius * 0.65, eyePupilPaint);

      // Reflets lumineux dans les yeux
      canvas.drawCircle(leftEyeCenter - Offset(eyeRadius * 0.25, eyeRadius * 0.25), eyeRadius * 0.22, eyeSparklePaint);
      canvas.drawCircle(rightEyeCenter - Offset(eyeRadius * 0.25, eyeRadius * 0.25), eyeRadius * 0.22, eyeSparklePaint);
    }

    // 6. Museau et nez
    final nosePaint = Paint()..color = const Color(0xFF263238);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(center.dx, h * 0.52), width: w * 0.09, height: h * 0.06),
      nosePaint,
    );

    // 7. Joues roses animées
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF5252).withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.28, h * 0.49), w * 0.06, cheekPaint);
    canvas.drawCircle(Offset(w * 0.72, h * 0.49), w * 0.06, cheekPaint);
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) {
    return oldDelegate.mood != mood || oldDelegate.isBlinking != isBlinking;
  }
}
