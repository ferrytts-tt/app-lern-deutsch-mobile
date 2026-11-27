import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/duo_button.dart';
import '../../../../core/widgets/transparent_sprite_video.dart';

/// En-tête de séance style Duolingo avec jauge bonbon (Candy Progress Bar),
/// compteur XP/Combo dynamique et dialogue de pause bienveillant avec mascotte.
class SessionProgressHeader extends StatelessWidget {
  final double progress;
  final int current;
  final int total;

  const SessionProgressHeader({
    super.key,
    required this.progress,
    required this.current,
    required this.total,
  });

  void _confirmClose(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            width: 1.5,
          ),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
        title: Column(
          children: [
            const TransparentSpriteVideo(
              sheetAsset: 'assets/animations/mascot_pause_sleep_sheet.webp',
              extraSheetAssets: [
                'assets/animations/mascot_pause_sleep_sheet_2.webp',
                'assets/animations/mascot_pause_sleep_sheet_3.webp',
              ],
              fallbackAsset: 'assets/animations/mascot_pause_sleep_final.png',
              cols: 4,
              rows: 8,
              frameCount: 96,
              duration: Duration(milliseconds: 4000),
              width: 175,
              height: 136,
              repeat: true,
              showFallbackWhileLoading: true,
            ),
            const SizedBox(height: 8),
            Text(
              'Faire une pause ?',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 20,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Text(
          'Ta progression sur les phrases vues est déjà sauvegardée. Tu peux reprendre quand tu veux !',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : const Color(0xFF64748B),
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        actions: [
          DuoButton(
            label: 'Continuer la séance',
            variant: DuoButtonVariant.primary,
            showGloss: true,
            icon: Icons.play_arrow_rounded,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          const SizedBox(height: 8),
          DuoButton(
            label: 'Quitter pour l\'instant',
            variant: DuoButtonVariant.outline,
            icon: Icons.logout_rounded,
            onPressed: () {
              Navigator.of(ctx).pop();
              context.pop();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clampedProgress = progress.clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        children: [
          // Bouton Fermer circulaire tactile
          Material(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => _confirmClose(context),
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Barre de progression style "Candy Bar" Duolingo
          Expanded(
            child: Container(
              height: 16,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                  width: 1,
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final fillWidth = constraints.maxWidth * clampedProgress;

                  return Stack(
                    children: [
                      // Remplissage vert éclatant
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        width: fillWidth,
                        height: 16,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF58CC02),
                              Color(0xFF46A302),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF58CC02).withValues(alpha: 0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // Reflet blanc brillant supérieur (glossy candy)
                            Positioned(
                              top: 1.5,
                              left: 4,
                              right: 4,
                              height: 5,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.55),
                                      Colors.white.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Badge compteur de progression (ex: ⚡ 3/10)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF332005) : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.5),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  size: 15,
                  color: Color(0xFFD97706),
                ),
                const SizedBox(width: 4),
                Text(
                  '$current/$total',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFB45309),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
