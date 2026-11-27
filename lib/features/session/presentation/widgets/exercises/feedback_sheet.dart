import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/audio_button.dart';
import '../../../../../core/widgets/duo_button.dart';
import '../../../../../core/widgets/german_text_annotator.dart';
import '../../../../../core/widgets/arabic_text_view.dart';
import '../../../../../core/widgets/transparent_sprite_video.dart';
import '../../../../../domain/models/phrase.dart';

/// Tiroir de feedback Duolingo ultra-dynamique, rassurant et motivant.
/// Affiche la mascotte 3D avec des expressions vivantes, un bandeau de statut
/// percutant et des boutons tactiles 3D profonds.
class FeedbackSheet extends StatelessWidget {
  final bool isSuccess;
  final Phrase phrase;
  final bool hasMinorTypo;
  final VoidCallback onContinue;
  final VoidCallback? onClose;
  final VoidCallback onPlayAudio;
  final bool isTtsPlaying;

  const FeedbackSheet({
    super.key,
    required this.isSuccess,
    required this.phrase,
    this.hasMinorTypo = false,
    required this.onContinue,
    this.onClose,
    required this.onPlayAudio,
    this.isTtsPlaying = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isSuccess
        ? (isDark ? const Color(0xFF132F20) : const Color(0xFFD7FFB8))
        : (isDark ? const Color(0xFF3B181E) : const Color(0xFFFFDFE0));

    final borderColor = isSuccess ? const Color(0xFF58CC02) : const Color(0xFFFF4B4B);
    final titleColor = isSuccess
        ? (isDark ? const Color(0xFF58CC02) : const Color(0xFF2E7D00))
        : (isDark ? const Color(0xFFFF8585) : const Color(0xFFEA2B2B));

    final String titleText;
    final IconData statusIcon;
    if (isSuccess) {
      titleText = hasMinorTypo ? 'Bien joué ! (faute de frappe)' : 'Excellent ! ✨';
      statusIcon = Icons.check_circle_rounded;
    } else {
      titleText = 'Bonne réponse :';
      statusIcon = Icons.cancel_rounded;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(
            color: borderColor,
            width: 3.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mascotSize = constraints.maxWidth >= 420 ? 136.0 : 114.0;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Mascotte 3D réactive : vidéos transparentes agrandies selon le résultat
                    TransparentSpriteVideo(
                      key: ValueKey(
                        'feedback_${isSuccess ? 'ok' : 'ko'}_${phrase.id}',
                      ),
                      sheetAsset: isSuccess
                          ? 'assets/animations/mascot_celebrate_sheet.webp'
                          : 'assets/animations/mascot_sad_sheet.webp',
                      extraSheetAssets: isSuccess
                          ? const [
                              'assets/animations/mascot_celebrate_sheet_2.webp',
                            ]
                          : const [
                              'assets/animations/mascot_sad_sheet_2.webp',
                              'assets/animations/mascot_sad_sheet_3.webp',
                              'assets/animations/mascot_sad_sheet_4.webp',
                            ],
                      fallbackAsset: isSuccess
                          ? 'assets/animations/mascot_celebrate_final.png'
                          : 'assets/animations/mascot_sad_final.png',
                      cols: isSuccess ? 6 : 4,
                      rows: 6,
                      frameCount: isSuccess ? 72 : 96,
                      duration: Duration(milliseconds: isSuccess ? 3000 : 5333),
                      width: mascotSize,
                      height: mascotSize,
                      repeat: !isSuccess,
                      showFallbackWhileLoading: true,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(statusIcon, size: 22, color: titleColor),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  titleText,
                                  style: TextStyle(
                                    color: titleColor,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (!isSuccess) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Ne t\'inquiète pas, tu vas la revoir bientôt !',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? Colors.white60
                                    : const Color(0xFF991B1B),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    AudioButton(
                      size: 46,
                      isPlaying: isTtsPlaying,
                      onPressed: onPlayAudio,
                    ),

                    if (onClose != null) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 22),
                        tooltip: 'Fermer',
                        color:
                            isDark ? Colors.white60 : const Color(0xFF6B7280),
                        onPressed: onClose,
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 10),

            // Conteneur de la phrase modèle allemande
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSuccess
                      ? (isDark ? const Color(0xFF065F46) : const Color(0xFFBBF7D0))
                      : (isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFECACA)),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GermanTextView(
                    text: phrase.de,
                    textAlign: TextAlign.start,
                    baseStyle: AppTextStyles.germanPhraseSmall(isDark: isDark).copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),

                  if (phrase.ar != null && phrase.ar!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    ArabicTextView(
                      text: phrase.ar!,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      textAlign: TextAlign.start,
                      color: isDark ? AppColors.arabicPrimaryDark : AppColors.arabicPrimaryLight,
                    ),
                  ],

                  if (phrase.fr.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      phrase.fr,
                      style: AppTextStyles.translation(isDark: isDark).copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],

                  if (phrase.note != null && phrase.note!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF332005) : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '💡 ${phrase.note}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Grand bouton 3D Duolingo Continuer
            DuoButton(
              label: 'CONTINUER',
              icon: Icons.arrow_forward_rounded,
              variant: isSuccess ? DuoButtonVariant.primary : DuoButtonVariant.secondary,
              showGloss: true,
              customColor: isSuccess ? const Color(0xFF58CC02) : const Color(0xFFFF4B4B),
              customShadowColor: isSuccess ? const Color(0xFF46A302) : const Color(0xFFD92D2D),
              onPressed: onContinue,
            ),
          ],
        );
      },
    ),
      ),
    );
  }
}
