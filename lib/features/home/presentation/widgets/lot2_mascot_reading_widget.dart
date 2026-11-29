import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/flying_rewards_overlay.dart';
import '../../../../core/widgets/mascot_widget.dart';
import '../../../../core/widgets/transparent_sprite_video.dart';

/// Mascotte lectrice animée devant le Lot 2, sans aucun fond :
/// - Affiche la vidéo de la mascotte qui marche et lit avec ses lunettes
///   sur fond 100 % transparent (aucun rectangle ni couleur de fond vidéo).
/// - Démarre la marche à la frame 0 dès le chargement complet du sprite WebP.
/// - Ne se répète jamais (lecture unique de 84 frames à 24 fps = 3,5 s).
/// - À la fin de l'animation, reste figée calmement à sa place devant le Lot 2.
/// - Une fois arrêtée, si le candidat clique dessus : la mascotte saute sur
///   place (physique squash & stretch) et affiche l'encouragement en allemand
///   « Komm, mach hin! » avec des étincelles dorées.
class Lot2MascotReadingWidget extends StatefulWidget {
  final double width;
  final double height;
  final bool showSpeechBubble;
  final String speechText;

  const Lot2MascotReadingWidget({
    super.key,
    this.width = 224,
    this.height = 142,
    this.showSpeechBubble = false,
    this.speechText = 'Lot 2 · Lecture 📖',
  });

  @override
  State<Lot2MascotReadingWidget> createState() =>
      _Lot2MascotReadingWidgetState();
}

class _Lot2MascotReadingWidgetState extends State<Lot2MascotReadingWidget>
    with TickerProviderStateMixin {
  late final AnimationController _walkController;
  late final AnimationController _jumpController;
  late final AnimationController _phraseTimerController;

  bool _showEncouragement = false;

  @override
  void initState() {
    super.initState();
    _walkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );
    _jumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _phraseTimerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _showEncouragement = false);
        }
      });

    if (!MascotWidget.enableAnimations) {
      _walkController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _walkController.dispose();
    _jumpController.dispose();
    _phraseTimerController.dispose();
    super.dispose();
  }

  void _handleTap() {
    // Attendre que la mascotte ait fini sa marche et soit arrêtée devant le Lot 2
    if (!_walkController.isCompleted) return;

    HapticFeedback.mediumImpact();

    if (MascotWidget.enableAnimations && Overlay.maybeOf(context) != null) {
      final box = context.findRenderObject() as RenderBox?;
      final pos = box?.localToGlobal(Offset.zero) ?? const Offset(150, 300);
      FlyingRewards.spawn(
        context: context,
        from: pos + Offset(widget.width * 0.72, widget.height * 0.45),
        to: const Offset(310, 48),
        count: 6,
        color: AppColors.goldenStar,
        icon: Icons.auto_awesome_rounded,
      );
    }

    setState(() {
      _showEncouragement = true;
    });

    if (MascotWidget.enableAnimations) {
      _jumpController.forward(from: 0.0);
      _phraseTimerController.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _handleTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: _jumpController,
          builder: (context, child) {
            final jumpPhysics = _computeJumpTransform(_jumpController.value);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (widget.showSpeechBubble || _showEncouragement) ...[
                  Transform.translate(
                    offset: Offset(0, jumpPhysics.yOffset * 0.35),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (bubble, anim) => ScaleTransition(
                          scale: CurvedAnimation(
                            parent: anim,
                            curve: Curves.elasticOut,
                          ),
                          child: FadeTransition(opacity: anim, child: bubble),
                        ),
                        child: _showEncouragement
                            ? _buildEncouragementBubble()
                            : _buildDefaultBubble(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Transform.translate(
                  offset: Offset(0, jumpPhysics.yOffset),
                  child: Transform.rotate(
                    angle: jumpPhysics.rotation,
                    alignment: const Alignment(0.50, 0.95),
                    child: Transform.scale(
                      scaleX: jumpPhysics.scaleX,
                      scaleY: jumpPhysics.scaleY,
                      alignment: const Alignment(0.50, 0.95),
                      child: TransparentSpriteVideo(
                        sheetAsset:
                            'assets/animations/mascot_reading_lot2_sheet.webp',
                        extraSheetAssets: const [
                          'assets/animations/mascot_reading_lot2_sheet_2.webp',
                          'assets/animations/mascot_reading_lot2_sheet_3.webp',
                        ],
                        fallbackAsset:
                            'assets/animations/mascot_reading_lot2_final.png',
                        cols: 4,
                        rows: 7,
                        frameCount: 84,
                        duration: const Duration(milliseconds: 3500),
                        width: widget.width,
                        height: widget.height,
                        repeat: false,
                        showFallbackWhileLoading: false,
                        externalController: _walkController,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDefaultBubble() {
    return Container(
      key: const ValueKey('lot2_default_bubble'),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.lavenderBlue.withValues(alpha: 0.5),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.lavenderBlue.withValues(alpha: 0.15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.auto_stories_rounded,
            size: 12,
            color: AppColors.secondary,
          ),
          const SizedBox(width: 4),
          Text(
            widget.speechText,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEncouragementBubble() {
    return Container(
      key: const ValueKey('lot2_komm_mach_hin_bubble'),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5.5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.creatureYellow, Color(0xFFFFE97D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.playfulPink,
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.playfulPink.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bolt_rounded,
            size: 14,
            color: AppColors.playfulPink,
          ),
          SizedBox(width: 4),
          Text(
            'Komm, mach hin!',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimaryLight,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }

  _JumpTransform _computeJumpTransform(double t) {
    if (t <= 0.0 || t >= 1.0) {
      return const _JumpTransform();
    }
    if (t < 0.18) {
      final p = t / 0.18;
      final s = math.sin(p * math.pi);
      return _JumpTransform(
        yOffset: 4.0 * s,
        scaleX: 1.0 + 0.22 * s,
        scaleY: 1.0 - 0.20 * s,
      );
    }
    if (t < 0.68) {
      final p = (t - 0.18) / 0.50;
      final arc = math.sin(p * math.pi);
      return _JumpTransform(
        yOffset: -32.0 * arc,
        scaleX: 1.0 - 0.12 * arc,
        scaleY: 1.0 + 0.16 * arc,
        rotation: -0.06 * math.sin(p * 2 * math.pi),
      );
    }
    final p = (t - 0.68) / 0.32;
    final spring = Curves.elasticOut.transform(p);
    return _JumpTransform(
      scaleX: 1.0 + 0.14 * (1.0 - spring),
      scaleY: 1.0 - 0.14 * (1.0 - spring),
    );
  }
}

class _JumpTransform {
  final double yOffset;
  final double scaleX;
  final double scaleY;
  final double rotation;

  const _JumpTransform({
    this.yOffset = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.rotation = 0.0,
  });
}
