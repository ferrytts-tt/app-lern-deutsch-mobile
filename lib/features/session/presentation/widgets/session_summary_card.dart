import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ambient_particles.dart';
import '../../../../core/widgets/custom_card.dart';
import '../../../../core/widgets/duo_button.dart';
import '../../../../core/widgets/duo_confetti.dart';
import '../../../../core/widgets/transparent_sprite_video.dart';

/// Carte de bilan de fin de séance style Duolingo avec célébration magique,
/// mascotte 3D, particules, métriques bonbons et ajustement du rythme.
class SessionSummaryCard extends StatelessWidget {
  final int reviewedCount;
  final int newCount;
  final int elapsedMinutes;
  final int successRate;
  final int streakDays;
  final bool streakFreezeUsed;
  final bool streakReset;
  final DateTime? nextReviewDate;
  final String? selectedFeedback;
  final Function(String) onSelectFeedback;
  final VoidCallback? onAddTenMore;
  final VoidCallback? onAddFiveMore;
  final VoidCallback? onStartMasterXp;
  final VoidCallback onFinish;

  const SessionSummaryCard({
    super.key,
    required this.reviewedCount,
    required this.newCount,
    required this.elapsedMinutes,
    this.successRate = 100,
    this.streakDays = 1,
    this.streakFreezeUsed = false,
    this.streakReset = false,
    this.nextReviewDate,
    required this.selectedFeedback,
    required this.onSelectFeedback,
    this.onAddTenMore,
    this.onAddFiveMore,
    this.onStartMasterXp,
    required this.onFinish,
  });

  String _formatNextReview(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(now);
    if (diff.isNegative) {
      return 'Disponible maintenant';
    } else if (diff.inMinutes < 60) {
      return 'Dans ${diff.inMinutes.clamp(1, 60)} min';
    } else if (diff.inHours < 24) {
      return 'Dans ${diff.inHours} h';
    } else if (diff.inDays == 1) {
      return 'Demain';
    } else {
      return 'Dans ${diff.inDays} jours';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DuoConfettiOverlay(
      isPlaying: true,
      child: Stack(
        children: [
          const Positioned.fill(
            child: AmbientParticles(particleCount: 24),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: Column(
                  children: [
                    // Vidéo transparente agrandie de la mascotte en fête sans arrière-plan
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final mascotSize = constraints.maxWidth >= 420 ? 210.0 : 176.0;
                        return TransparentSpriteVideo(
                          sheetAsset: 'assets/animations/mascot_summary_sheet.webp',
                          extraSheetAssets: const [
                            'assets/animations/mascot_summary_sheet_2.webp',
                            'assets/animations/mascot_summary_sheet_3.webp',
                            'assets/animations/mascot_summary_sheet_4.webp',
                          ],
                          fallbackAsset: 'assets/animations/mascot_summary_final.png',
                          cols: 4,
                          rows: 6,
                          frameCount: 96,
                          duration: const Duration(milliseconds: 8000),
                          width: mascotSize,
                          height: mascotSize,
                          repeat: true,
                        );
                      },
                    ),

                    const SizedBox(height: 8),

                    // Titre triomphal en relief
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ).createShader(bounds),
                      child: const Text(
                        'Séance terminée ! 🎉',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Beau travail ! Ta régularité est la clé de la réussite.',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 20),

                    // Résumé des 4 métriques dans une grille de cartes pastel bonbon
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryCardPill(
                            isDark: isDark,
                            icon: Icons.sync_rounded,
                            iconColor: const Color(0xFF0284C7),
                            bgColor: isDark ? const Color(0xFF0C243B) : const Color(0xFFE0F2FE),
                            borderColor: const Color(0xFF7DD3FC),
                            value: '$reviewedCount',
                            label: 'Révisées',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SummaryCardPill(
                            isDark: isDark,
                            icon: Icons.auto_stories_rounded,
                            iconColor: const Color(0xFF7C3AED),
                            bgColor: isDark ? const Color(0xFF2E1065) : const Color(0xFFEDE9FE),
                            borderColor: const Color(0xFFC4B5FD),
                            value: '$newCount',
                            label: 'Nouvelles',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: _SummaryCardPill(
                            isDark: isDark,
                            icon: Icons.check_circle_rounded,
                            iconColor: const Color(0xFF059669),
                            bgColor: isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5),
                            borderColor: const Color(0xFF6EE7B7),
                            value: '$successRate %',
                            label: 'Précision',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SummaryCardPill(
                            isDark: isDark,
                            icon: Icons.local_fire_department_rounded,
                            iconColor: const Color(0xFFEA580C),
                            bgColor: isDark ? const Color(0xFF431407) : const Color(0xFFFFEDD5),
                            borderColor: const Color(0xFFFDBA74),
                            value: '$streakDays j',
                            label: 'Série',
                          ),
                        ),
                      ],
                    ),

                    if (streakFreezeUsed) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0C243B) : const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.5)),
                        ),
                        child: const Row(
                          children: [
                            Text('❄️', style: TextStyle(fontSize: 22)),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Gel de série utilisé ! Ta flamme a été protégée hier.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0284C7),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    if (streakReset) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2B1D0E) : const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF97316).withValues(alpha: 0.5)),
                        ),
                        child: const Row(
                          children: [
                            Text('🐿️', style: TextStyle(fontSize: 22)),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Chaque jour est un nouveau départ ! Ta nouvelle série commence aujourd\'hui.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFC2410C),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Indication de la prochaine révision
                    if (nextReviewDate != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF132F20) : const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFF58CC02).withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.schedule_rounded, size: 18, color: Color(0xFF16A34A)),
                            const SizedBox(width: 8),
                            Text(
                              'Prochaine révision : ${_formatNextReview(nextReviewDate!)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF15803D),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 22),

                    // Question d'adaptation
                    CustomCard(
                      padding: const EdgeInsets.all(16),
                      borderRadius: 22,
                      child: Column(
                        children: [
                          Text(
                            'Comment était cette séance ?',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Ta réponse adapte automatiquement le quota de demain.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? Colors.white60 : const Color(0xFF64748B),
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _FeedbackOption(
                                  label: 'Trop dur',
                                  emoji: '💪',
                                  subtitle: '-2 demain',
                                  isSelected: selectedFeedback == 'too_hard',
                                  onTap: () => onSelectFeedback('too_hard'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _FeedbackOption(
                                  label: 'Parfait',
                                  emoji: '👍',
                                  subtitle: 'Même rythme',
                                  isSelected: selectedFeedback == 'perfect',
                                  onTap: () => onSelectFeedback('perfect'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _FeedbackOption(
                                  label: 'Facile',
                                  emoji: '🤩',
                                  subtitle: '+2 demain',
                                  isSelected: selectedFeedback == 'too_easy',
                                  onTap: () => onSelectFeedback('too_easy'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Boutons d'action tactiles 3D
                    if (onAddTenMore != null) ...[
                      DuoButton(
                        label: 'Passer aux 10 phrases suivantes ➔',
                        icon: Icons.fast_forward_rounded,
                        variant: DuoButtonVariant.primary,
                        showGloss: true,
                        onPressed: onAddTenMore,
                      ),
                      const SizedBox(height: 10),
                    ],

                    if (onStartMasterXp != null) ...[
                      DuoButton(
                        label: '👑 DÉFI MASTER XP (+50 XP)',
                        icon: Icons.workspace_premium_rounded,
                        variant: DuoButtonVariant.secondary,
                        showGloss: true,
                        customColor: const Color(0xFFF59E0B),
                        customShadowColor: const Color(0xFFB45309),
                        onPressed: onStartMasterXp,
                      ),
                      const SizedBox(height: 10),
                    ],

                    if (onAddFiveMore != null) ...[
                      DuoButton(
                        label: '+ 5 phrases légères',
                        icon: Icons.add_circle_outline_rounded,
                        variant: DuoButtonVariant.outline,
                        onPressed: onAddFiveMore,
                      ),
                      const SizedBox(height: 10),
                    ],

                    DuoButton(
                      label: "TERMINER ET RETOURNER À L'ACCUEIL",
                      icon: Icons.home_rounded,
                      variant: onAddTenMore != null ? DuoButtonVariant.outline : DuoButtonVariant.primary,
                      showGloss: onAddTenMore == null,
                      onPressed: onFinish,
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCardPill extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color borderColor;
  final String value;
  final String label;

  const _SummaryCardPill({
    required this.isDark,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.borderColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor.withValues(alpha: isDark ? 0.4 : 0.7), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor, size: 22),
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 19,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isDark ? Colors.white60 : const Color(0xFF475569),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedbackOption extends StatelessWidget {
  final String label;
  final String emoji;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _FeedbackOption({
    required this.label,
    required this.emoji,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF58CC02)
              : (isDark ? AppColors.surfaceDark : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF46A302)
                : (isDark ? AppColors.borderDark : const Color(0xFFE2E8F0)),
            width: isSelected ? 2.0 : 1.2,
          ),
          boxShadow: [
            if (isSelected)
              const BoxShadow(
                color: Color(0xFF46A302),
                offset: Offset(0, 3),
                blurRadius: 0,
              )
            else if (!isDark)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                offset: const Offset(0, 2),
                blurRadius: 3,
              ),
          ],
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 12.5,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white : const Color(0xFF0F172A)),
              ),
            ),
            const SizedBox(height: 1),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.9)
                    : (isDark ? Colors.white60 : const Color(0xFF64748B)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
