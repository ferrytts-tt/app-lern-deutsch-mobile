import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/flying_rewards_overlay.dart';

/// Mascotte lectrice avec lunettes devant le Lot 2 :
/// - Joue l'animation de marche et de lecture une seule fois (3 secondes, 72 frames).
/// - Ne se répète pas (pas de boucle infinie).
/// - À la fin de l'animation, la mascotte reste figée à sa place sur la frame finale.
/// - Un tap permet de réagir avec des étoiles étincelantes ou de relancer.
class Lot2MascotReadingWidget extends StatefulWidget {
  final double width;
  final double height;
  final bool showSpeechBubble;
  final String speechText;

  const Lot2MascotReadingWidget({
    super.key,
    this.width = 140,
    this.height = 100,
    this.showSpeechBubble = true,
    this.speechText = 'Je révise le Lot 2 ! 📖',
  });

  @override
  State<Lot2MascotReadingWidget> createState() => _Lot2MascotReadingWidgetState();
}

class _Lot2MascotReadingWidgetState extends State<Lot2MascotReadingWidget> {
  bool _isAnimationDone = false;
  Timer? _playbackTimer;
  int _playKey = 0; // Utilisé si on veut relancer manuellement au tap

  @override
  void initState() {
    super.initState();
    _startAnimationTimer();
  }

  void _startAnimationTimer() {
    _playbackTimer?.cancel();
    _isAnimationDone = false;
    // La vidéo dure exactement 72 frames à 24fps = 3000ms
    _playbackTimer = Timer(const Duration(milliseconds: 3000), () {
      if (mounted) {
        setState(() {
          _isAnimationDone = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    // Animation de récompenses étoiles dorées au tap
    final box = context.findRenderObject() as RenderBox?;
    final pos = box?.localToGlobal(Offset.zero) ?? const Offset(150, 300);
    FlyingRewards.spawn(
      context: context,
      from: pos + Offset(widget.width / 2, widget.height / 2),
      to: const Offset(310, 48),
      count: 5,
      color: AppColors.goldenStar,
      icon: Icons.auto_awesome_rounded,
    );

    // Si déjà terminé, rejouer une fois pour le plaisir
    if (_isAnimationDone) {
      setState(() {
        _playKey++;
        _startAnimationTimer();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showSpeechBubble) ...[
            Container(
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
            ),
            const SizedBox(height: 4),
          ],
          Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: const Color(0xFFB8E6E2), // Teinte Pale Aqua exacte du fond de la vidéo
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.tealBackground.withValues(alpha: 0.35),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.tealBackground.withValues(alpha: 0.22),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: _isAnimationDone
                ? Image.asset(
                    'assets/animations/mascot_reading_lot2_aqua_final.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Image.asset(
                      'assets/animations/mascot_reading_lot2_final.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
                  )
                : Image.asset(
                    'assets/animations/mascot_reading_lot2.gif',
                    key: ValueKey('reading_play_$_playKey'),
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/animations/mascot_reading_lot2_aqua_final.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
