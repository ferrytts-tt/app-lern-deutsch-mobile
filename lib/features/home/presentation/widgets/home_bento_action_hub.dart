import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/duo_button.dart';
import '../../../../domain/models/phrase.dart';
import '../../../../domain/models/user_phrase.dart';
import '../../../palier_exam/domain/palier_exam_rating.dart';

/// Hub Bento à 2 colonnes (ou empilé sur écran étroit < 440px) regroupant :
/// 1. Le Grand Examen de Palier (30 questions, seuil 20/30)
/// 2. Les Répétitions & Ancrage SRS (correction des erreurs en priorité)
class HomeBentoActionHub extends StatelessWidget {
  final bool isDark;
  final int currentBatchIndex;
  final int maxUnlockedBatch;
  final List<Phrase> allPhrases;
  final Map<String, UserPhrase> userProgress;
  final bool isExamPassed;
  final int? lastExamScore;
  final bool isPalierReadyForExam;
  final VoidCallback onOpenExam;
  final VoidCallback onLockedExamTap;
  final VoidCallback onStartRepetitions;

  const HomeBentoActionHub({
    super.key,
    required this.isDark,
    required this.currentBatchIndex,
    required this.maxUnlockedBatch,
    required this.allPhrases,
    required this.userProgress,
    required this.isExamPassed,
    required this.lastExamScore,
    required this.isPalierReadyForExam,
    required this.onOpenExam,
    required this.onLockedExamTap,
    required this.onStartRepetitions,
  });

  static bool isPhraseStarted(UserPhrase? prog) =>
      prog != null && (prog.level > 0 || prog.reps > 0);

  static bool hasRealError(UserPhrase? prog) =>
      prog != null &&
      (prog.lastResult == false ||
          prog.consecutiveErrors > 0 ||
          (prog.lapses > 0 && prog.level <= 1) ||
          prog.isDifficult);

  @override
  Widget build(BuildContext context) {
    if (allPhrases.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 440;
        if (isNarrow) {
          return Column(
            children: [
              _buildPalierExamTile(stretchHeight: false),
              const SizedBox(height: 12),
              _buildRepetitionsTile(stretchHeight: false),
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildPalierExamTile(stretchHeight: true)),
              const SizedBox(width: 12),
              Expanded(child: _buildRepetitionsTile(stretchHeight: true)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPalierExamTile({required bool stretchHeight}) {
    final palierIndex = (currentBatchIndex ~/ 3) + 1;
    final palierStart = (palierIndex - 1) * 30;
    final palierEnd = (palierIndex * 30).clamp(0, allPhrases.length);
    final palierPhrases = allPhrases.sublist(palierStart, palierEnd);
    final palierTotal = palierPhrases.length;

    final completedInPalier =
        palierPhrases.where((p) => isPhraseStarted(userProgress[p.id])).length;

    final List<({int lotNum, int completed, int total})> lotStats = [];
    for (int k = 0; k < 3; k++) {
      final lotIdx = (palierIndex - 1) * 3 + k;
      final start = lotIdx * 10;
      final end = ((lotIdx + 1) * 10).clamp(0, allPhrases.length);
      if (end > start) {
        final slice = allPhrases.sublist(start, end);
        final done =
            slice.where((p) => isPhraseStarted(userProgress[p.id])).length;
        lotStats.add((lotNum: lotIdx + 1, completed: done, total: slice.length));
      }
    }

    final List<Color> cardGradient;
    final Color borderColor;
    final Color shadowColor;
    final Color pillBg;
    final Color pillText;
    final IconData pillIcon;
    final String statusText;
    final Color statusBg;
    final Color statusTextColor;
    final IconData? statusIcon;
    final Color emblemBg;
    final Color emblemBorder;
    final Color emblemIconColor;
    final IconData emblemIcon;
    final String titleText;
    final String subtitleText;
    final Color barFillColor;

    if (isExamPassed) {
      cardGradient = isDark
          ? const [Color(0xFF1E293B), Color(0xFF102A20)]
          : const [Colors.white, Color(0xFFF2FDF8)];
      borderColor = AppColors.primary.withValues(alpha: 0.55);
      shadowColor = AppColors.primary;
      pillBg = isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5);
      pillText = isDark ? const Color(0xFF34D399) : const Color(0xFF065F46);
      pillIcon = Icons.workspace_premium_rounded;
      final scoreVal = lastExamScore ?? 20;
      final rating = PalierExamRating.fromScore(scoreVal);
      statusText = '${rating.rating} ($scoreVal/$palierTotal)';
      statusBg = isDark ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7);
      statusTextColor =
          isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
      statusIcon = Icons.check_circle_rounded;
      emblemBg = isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5);
      emblemBorder = isDark ? const Color(0xFF059669) : const Color(0xFFA7F3D0);
      emblemIconColor = AppColors.primary;
      emblemIcon = Icons.emoji_events_rounded;
      titleText = 'Examen validé · ${rating.rating}';
      subtitleText = 'Palier $palierIndex maîtrisé · ${rating.sublabel}';
      barFillColor = AppColors.primary;
    } else if (isPalierReadyForExam) {
      final hasFailedAttempt = lastExamScore != null;
      cardGradient = isDark
          ? const [Color(0xFF1E293B), Color(0xFF1E1B4B)]
          : const [Colors.white, Color(0xFFF5F7FF)];
      borderColor = const Color(0xFF6366F1).withValues(alpha: 0.65);
      shadowColor = const Color(0xFF4F46E5);
      pillBg = isDark ? const Color(0xFF312E81) : const Color(0xFFE0E7FF);
      pillText = isDark ? const Color(0xFFA5B4FC) : const Color(0xFF3730A3);
      pillIcon = Icons.school_rounded;
      final failedRating = hasFailedAttempt ? PalierExamRating.fromScore(lastExamScore!) : null;
      statusText =
          hasFailedAttempt ? '${failedRating!.rating} ($lastExamScore/$palierTotal)' : 'Prêt';
      statusBg = hasFailedAttempt
          ? (isDark
              ? const Color(0xFF431E0B)
              : AppColors.gentleErrorBackground)
          : (isDark ? const Color(0xFF3B270C) : AppColors.accentLight);
      statusTextColor = hasFailedAttempt
          ? (isDark ? const Color(0xFFFDBA74) : const Color(0xFFC2410C))
          : (isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309));
      statusIcon =
          hasFailedAttempt ? Icons.refresh_rounded : Icons.auto_awesome_rounded;
      emblemBg = isDark ? const Color(0xFF312E81) : const Color(0xFFEEF2FF);
      emblemBorder = isDark ? const Color(0xFF4F46E5) : const Color(0xFFC7D2FE);
      emblemIconColor =
          isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4F46E5);
      emblemIcon = Icons.school_rounded;
      titleText = hasFailedAttempt ? 'Refaire l\'examen (${failedRating!.rating})' : 'Examen débloqué';
      subtitleText = hasFailedAttempt
          ? 'Dernier score : $lastExamScore/$palierTotal · Seuil requis 20/$palierTotal'
          : '$palierTotal questions · Seuil 20/$palierTotal';
      barFillColor = const Color(0xFF4F46E5);
    } else {
      cardGradient = isDark
          ? const [Color(0xFF1E293B), Color(0xFF171E36)]
          : const [Colors.white, Color(0xFFF8FAFF)];
      borderColor = isDark
          ? const Color(0xFF3730A3).withValues(alpha: 0.7)
          : const Color(0xFFC7D2FE);
      shadowColor = const Color(0xFF6366F1);
      pillBg = isDark ? const Color(0xFF1E1B4B) : const Color(0xFFEEF2FF);
      pillText = isDark ? const Color(0xFFA5B4FC) : const Color(0xFF3730A3);
      pillIcon = Icons.lock_rounded;
      statusText = lastExamScore != null
          ? '$lastExamScore/$palierTotal pts'
          : 'Seuil 20/$palierTotal';
      statusBg = lastExamScore != null
          ? (isDark
              ? const Color(0xFF431E0B)
              : AppColors.gentleErrorBackground)
          : (isDark ? const Color(0xFF1E1B4B) : const Color(0xFFEEF2FF));
      statusTextColor = lastExamScore != null
          ? (isDark ? const Color(0xFFFDBA74) : const Color(0xFFC2410C))
          : (isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4338CA));
      statusIcon = null;
      emblemBg = isDark ? const Color(0xFF1E1B4B) : const Color(0xFFEEF2FF);
      emblemBorder = isDark ? const Color(0xFF3730A3) : const Color(0xFFC7D2FE);
      emblemIconColor =
          isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4F46E5);
      emblemIcon = Icons.quiz_rounded;
      titleText = 'Grand Examen ($palierTotal Q)';
      subtitleText =
          'Lots requis : ${lotStats.map((l) => 'L${l.lotNum}').join(', ')}';
      barFillColor = const Color(0xFF6366F1);
    }

    final trackColor =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0);

    return _BentoCardShell(
      key: const Key('bento_palier_exam_card'),
      isDark: isDark,
      gradientColors: cardGradient,
      borderColor: borderColor,
      shadowColor: shadowColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: stretchHeight ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: _BentoPill(
                    label: 'PALIER $palierIndex',
                    backgroundColor: pillBg,
                    textColor: pillText,
                    icon: pillIcon,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: _BentoPill(
                    label: statusText,
                    backgroundColor: statusBg,
                    textColor: statusTextColor,
                    icon: statusIcon,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _BentoTitleHeader(
            isDark: isDark,
            icon: emblemIcon,
            iconColor: emblemIconColor,
            iconBgColor: emblemBg,
            iconBorderColor: emblemBorder,
            title: titleText,
            subtitle: subtitleText,
          ),
          if (stretchHeight) const Spacer() else const SizedBox(height: 14),
          SizedBox(
            height: 22,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < lotStats.length; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          _LotMiniChip(
                            isDark: isDark,
                            lotNum: lotStats[i].lotNum,
                            isDone: lotStats[i].completed >= lotStats[i].total &&
                                lotStats[i].total > 0,
                            isStarted: lotStats[i].completed > 0,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$completedInPalier/$palierTotal',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: isExamPassed
                        ? AppColors.primary
                        : (isDark
                            ? const Color(0xFFA5B4FC)
                            : const Color(0xFF4F46E5)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              for (int i = 0; i < lotStats.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: _ProgressSegment(
                    fraction: lotStats[i].total > 0
                        ? lotStats[i].completed / lotStats[i].total
                        : 0.0,
                    fillColor: lotStats[i].completed >= lotStats[i].total &&
                            lotStats[i].total > 0
                        ? AppColors.primary
                        : barFillColor,
                    trackColor: trackColor,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          DuoButton(
            label: isExamPassed
                ? 'Refaire l\'examen'
                : (isPalierReadyForExam
                    ? (lastExamScore != null
                        ? 'Refaire l\'examen'
                        : 'Passer l\'examen')
                    : 'Verrouillé ($completedInPalier/$palierTotal)'),
            height: 46,
            depth: 4,
            borderRadius: 14,
            variant: (!isExamPassed && isPalierReadyForExam)
                ? DuoButtonVariant.primary
                : DuoButtonVariant.outline,
            customColor: (!isExamPassed && isPalierReadyForExam)
                ? const Color(0xFF4F46E5)
                : null,
            customShadowColor: (!isExamPassed && isPalierReadyForExam)
                ? const Color(0xFF3730A3)
                : null,
            showGloss: !isExamPassed && isPalierReadyForExam,
            icon: isExamPassed
                ? Icons.replay_rounded
                : (isPalierReadyForExam
                    ? (lastExamScore != null
                        ? Icons.replay_rounded
                        : Icons.school_rounded)
                    : Icons.lock_outline_rounded),
            onPressed: (isExamPassed || isPalierReadyForExam)
                ? onOpenExam
                : onLockedExamTap,
          ),
        ],
      ),
    );
  }

  Widget _buildRepetitionsTile({required bool stretchHeight}) {
    final maxPhraseIndex =
        ((maxUnlockedBatch + 1) * 10).clamp(0, allPhrases.length);
    final poolPhrases = allPhrases.sublist(0, maxPhraseIndex);

    final realErrorPhrases =
        poolPhrases.where((p) => hasRealError(userProgress[p.id])).toList();
    final studiedInPool =
        poolPhrases.where((p) => isPhraseStarted(userProgress[p.id])).length;

    final int errorCount = realErrorPhrases.length;
    final bool hasErrors = errorCount > 0;
    final int currentLotNum = maxUnlockedBatch + 1;
    final int activeStudied =
        studiedInPool > errorCount ? studiedInPool : errorCount;
    final int masteredCount =
        (activeStudied - errorCount).clamp(0, activeStudied);

    final List<Color> cardGradient = hasErrors
        ? (isDark
            ? const [Color(0xFF1E293B), Color(0xFF2B1D0E)]
            : const [Colors.white, Color(0xFFFFFBF2)])
        : (isDark
            ? const [Color(0xFF1E293B), Color(0xFF0F2438)]
            : const [Colors.white, Color(0xFFF5FAFF)]);

    final Color borderColor = hasErrors
        ? const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.55 : 0.65)
        : (isDark
            ? const Color(0xFF0284C7).withValues(alpha: 0.5)
            : const Color(0xFFBAE6FD));

    final Color shadowColor =
        hasErrors ? const Color(0xFFF59E0B) : const Color(0xFF0284C7);

    final Color srsPillBg = hasErrors
        ? (isDark ? const Color(0xFF3B270C) : const Color(0xFFFEF3C7))
        : (isDark ? const Color(0xFF0C243B) : const Color(0xFFE0F2FE));
    final Color srsPillText = hasErrors
        ? (isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309))
        : (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0369A1));

    final String rightBadgeText =
        hasErrors ? '$errorCount ${errorCount == 1 ? 'erreur' : 'erreurs'}' : 'Au top';
    final Color rightBadgeBg = hasErrors
        ? (isDark ? const Color(0xFF431E0B) : const Color(0xFFFFEDD5))
        : (isDark ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7));
    final Color rightBadgeTextColor = hasErrors
        ? (isDark ? const Color(0xFFFDBA74) : const Color(0xFFC2410C))
        : (isDark ? const Color(0xFF34D399) : const Color(0xFF059669));

    final int reviewBatchCount =
        poolPhrases.length >= 10 ? 10 : poolPhrases.length;

    return _BentoCardShell(
      key: const Key('bento_repetitions_card'),
      isDark: isDark,
      gradientColors: cardGradient,
      borderColor: borderColor,
      shadowColor: shadowColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: stretchHeight ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: _BentoPill(
                    label: 'SRS SPIRALE',
                    backgroundColor: srsPillBg,
                    textColor: srsPillText,
                    icon: Icons.sync_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: _BentoPill(
                    label: rightBadgeText,
                    backgroundColor: rightBadgeBg,
                    textColor: rightBadgeTextColor,
                    icon: hasErrors ? null : Icons.check_circle_rounded,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _BentoTitleHeader(
            isDark: isDark,
            icon: hasErrors
                ? Icons.auto_fix_high_rounded
                : Icons.psychology_rounded,
            iconColor: hasErrors
                ? (isDark ? const Color(0xFFFCD34D) : const Color(0xFFD97706))
                : (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7)),
            iconBgColor: srsPillBg,
            iconBorderColor: hasErrors
                ? (isDark ? const Color(0xFFD97706) : const Color(0xFFFDE68A))
                : (isDark ? const Color(0xFF0369A1) : const Color(0xFFBAE6FD)),
            title: 'Répétitions & Ancrage',
            subtitle: hasErrors
                ? '$errorCount phrase${errorCount > 1 ? 's' : ''} à refaire maintenant'
                : 'Vivier Lots 1 à $currentLotNum (${poolPhrases.length} phrases)',
            subtitleColor: hasErrors
                ? (isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309))
                : null,
          ),
          if (stretchHeight) const Spacer() else const SizedBox(height: 14),
          SizedBox(
            height: 22,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    currentLotNum > 1 ? 'Lots L1–L$currentLotNum' : 'Lot L1',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  hasErrors
                      ? '$masteredCount/$activeStudied ok'
                      : '$studiedInPool/${poolPhrases.length} vues',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: hasErrors
                        ? (isDark
                            ? const Color(0xFFFCD34D)
                            : const Color(0xFFD97706))
                        : (isDark
                            ? const Color(0xFF38BDF8)
                            : const Color(0xFF0284C7)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          _RepetitionsHealthBar(
            isDark: isDark,
            studiedCount: studiedInPool,
            totalPool: poolPhrases.length,
            errorCount: errorCount,
          ),
          const SizedBox(height: 12),
          DuoButton(
            label: hasErrors
                ? 'Refaire les erreurs ($errorCount)'
                : 'Réviser ($reviewBatchCount)',
            height: 46,
            depth: 4,
            borderRadius: 14,
            variant: hasErrors
                ? DuoButtonVariant.accent
                : DuoButtonVariant.secondary,
            showGloss: true,
            icon: hasErrors ? Icons.replay_rounded : Icons.repeat_rounded,
            onPressed: onStartRepetitions,
          ),
        ],
      ),
    );
  }
}

/// Conteneur tactile 3D partagé pour les cartes Bento de l'accueil
class _BentoCardShell extends StatelessWidget {
  final bool isDark;
  final List<Color> gradientColors;
  final Color borderColor;
  final Color shadowColor;
  final Widget child;

  const _BentoCardShell({
    super.key,
    required this.isDark,
    required this.gradientColors,
    required this.borderColor,
    required this.shadowColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: isDark ? 0.25 : 0.4),
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
          BoxShadow(
            color: shadowColor.withValues(alpha: isDark ? 0.22 : 0.09),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _BentoPill extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const _BentoPill({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: textColor,
              letterSpacing: 0.3,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoTitleHeader extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final Color iconBorderColor;
  final String title;
  final String subtitle;
  final Color? subtitleColor;

  const _BentoTitleHeader({
    required this.isDark,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.iconBorderColor,
    required this.title,
    required this.subtitle,
    this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: iconBorderColor, width: 1.2),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: subtitleColor ??
                      (isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight),
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LotMiniChip extends StatelessWidget {
  final bool isDark;
  final int lotNum;
  final bool isDone;
  final bool isStarted;

  const _LotMiniChip({
    required this.isDark,
    required this.lotNum,
    required this.isDone,
    required this.isStarted,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color border;
    final Color textColor;

    if (isDone) {
      bg = isDark ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7);
      border = isDark ? const Color(0xFF059669) : const Color(0xFF86EFAC);
      textColor = isDark ? const Color(0xFF34D399) : const Color(0xFF15803D);
    } else if (isStarted) {
      bg = isDark ? const Color(0xFF1E1B4B) : const Color(0xFFEEF2FF);
      border = isDark ? const Color(0xFF4F46E5) : const Color(0xFFA5B4FC);
      textColor = isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4338CA);
    } else {
      bg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
      border = isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
      textColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    }

    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isDone) ...[
            Icon(Icons.check_rounded, size: 11, color: textColor),
            const SizedBox(width: 2),
          ],
          Text(
            'L$lotNum',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: textColor,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Segment de barre de progression sans LayoutBuilder (compatible IntrinsicHeight)
class _ProgressSegment extends StatelessWidget {
  final double fraction;
  final Color fillColor;
  final Color trackColor;

  const _ProgressSegment({
    required this.fraction,
    required this.fillColor,
    required this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = fraction.clamp(0.0, 1.0);
    final filledFlex = (clamped * 1000).round();
    final emptyFlex = 1000 - filledFlex;

    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: Container(
        height: 8,
        color: trackColor,
        child: filledFlex == 0
            ? const SizedBox.expand()
            : Row(
                children: [
                  Expanded(
                    flex: filledFlex,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      alignment: Alignment.topCenter,
                      child: Container(
                        height: 2.5,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                  if (emptyFlex > 0)
                    Expanded(flex: emptyFlex, child: const SizedBox.shrink()),
                ],
              ),
      ),
    );
  }
}

/// Barre de santé à 2 tons (maîtrisées en vert vs erreurs à corriger en ambre doux)
class _RepetitionsHealthBar extends StatelessWidget {
  final bool isDark;
  final int studiedCount;
  final int totalPool;
  final int errorCount;

  const _RepetitionsHealthBar({
    required this.isDark,
    required this.studiedCount,
    required this.totalPool,
    required this.errorCount,
  });

  @override
  Widget build(BuildContext context) {
    final trackColor =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0);
    if (errorCount > 0) {
      final denominator = studiedCount > errorCount ? studiedCount : errorCount;
      final rawErrorRatio = (errorCount / denominator).clamp(0.12, 1.0);
      final errorFlex = (rawErrorRatio * 1000).round().clamp(120, 1000);
      final masteredFlex = 1000 - errorFlex;

      return ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Container(
          height: 8,
          color: trackColor,
          child: Row(
            children: [
              if (masteredFlex > 0) ...[
                Expanded(
                  flex: masteredFlex,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                const SizedBox(width: 3),
              ],
              Expanded(
                flex: errorFlex,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final fraction = totalPool > 0 ? (studiedCount / totalPool) : 0.0;
    return _ProgressSegment(
      fraction: fraction,
      fillColor: studiedCount >= totalPool && totalPool > 0
          ? AppColors.primary
          : const Color(0xFF0284C7),
      trackColor: trackColor,
    );
  }
}
