import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../core/widgets/arabic_text_view.dart';
import '../../../core/widgets/duo_button.dart';
import '../../../core/widgets/german_text_annotator.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../domain/models/topic.dart';
import '../../../domain/models/user_phrase.dart';
import 'library_controller.dart';

/// Écran moderne 3D listant les phrases d'un thème spécifique style Duolingo.
class TopicPhrasesScreen extends ConsumerStatefulWidget {
  final String topicId;

  const TopicPhrasesScreen({
    super.key,
    required this.topicId,
  });

  @override
  ConsumerState<TopicPhrasesScreen> createState() => _TopicPhrasesScreenState();
}

class _TopicPhrasesScreenState extends ConsumerState<TopicPhrasesScreen> {
  String? _currentlyPlayingPhraseId;

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(libraryControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topic = TopicInfo.getById(widget.topicId);

    final topicPhrases = state.allPhrases.where((p) => p.topic == widget.topicId).toList();
    final learnedCount = topicPhrases.where((p) {
      final prog = state.userProgress[p.id];
      return prog != null && (prog.level > 0 || prog.reps > 0);
    }).length;
    final masteredCount = topicPhrases.where((p) {
      final prog = state.userProgress[p.id];
      return prog != null && prog.level >= 6;
    }).length;

    final progressRatio = topicPhrases.isNotEmpty ? learnedCount / topicPhrases.length : 0.0;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => context.pop(),
          ),
          title: Text(
            topic.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1.0),
            child: Container(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
              height: 1.0,
            ),
          ),
        ),
        body: topicPhrases.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(topic.icon, size: 48, color: const Color(0xFF94A3B8)),
                    const SizedBox(height: 12),
                    Text(
                      'Aucune phrase pour ce thème pour le moment.',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white70 : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                children: [
                  // 1. Bannière de présentation 3D du thème
                  _buildTopicHeaderCard(
                    topic: topic,
                    totalCount: topicPhrases.length,
                    learnedCount: learnedCount,
                    masteredCount: masteredCount,
                    progressRatio: progressRatio,
                    phraseIds: topicPhrases.map((p) => p.id).toList(),
                    isDark: isDark,
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Phrases du thème (${topicPhrases.length})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        '$masteredCount maîtrisée(s)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: topic.themeColor,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 2. Liste des phrases 3D tactiles
                  ...topicPhrases.map((phrase) {
                    final progress = state.userProgress[phrase.id];
                    final badgeStatus = _mapToBadgeStatus(progress?.status);
                    final isPlaying = _currentlyPlayingPhraseId == phrase.id;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _buildPhraseCard(
                        phrase: phrase,
                        progress: progress,
                        badgeStatus: badgeStatus,
                        topic: topic,
                        isPlaying: isPlaying,
                        isDark: isDark,
                      ),
                    );
                  }),

                  const SizedBox(height: 32),
                ],
              ),
      ),
    );
  }

  /// Carte d'en-tête du thème avec stats et bouton d'action d'entraînement
  Widget _buildTopicHeaderCard({
    required TopicInfo topic,
    required int totalCount,
    required int learnedCount,
    required int masteredCount,
    required double progressRatio,
    required List<String> phraseIds,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: topic.themeColor.withValues(alpha: isDark ? 0.35 : 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: topic.themeColor.withValues(alpha: isDark ? 0.25 : 0.1),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: topic.themeColor.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(color: topic.themeColor.withValues(alpha: 0.4), width: 1.5),
                ),
                child: Center(
                  child: Icon(topic.icon, color: topic.themeColor, size: 28),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.germanTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      topic.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Barre bonbon 3D
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$learnedCount / $totalCount phrases prêtes',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                ),
              ),
              Text(
                '${(progressRatio * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: topic.themeColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppProgressBar(
            value: progressRatio,
            height: 9,
            fillColor: topic.themeColor,
          ),

          const SizedBox(height: 16),

          // Bouton d'entraînement sur le thème
          DuoButton(
            label: 'S\'ENTRAÎNER SUR CE THÈME 🚀',
            icon: Icons.play_arrow_rounded,
            variant: DuoButtonVariant.primary,
            showGloss: true,
            height: 48,
            onPressed: () {
              if (phraseIds.isNotEmpty) {
                context.push('/session', extra: phraseIds);
              }
            },
          ),
        ],
      ),
    );
  }

  /// Carte 3D tactile d'une phrase avec écoute TTS et marquage connu
  Widget _buildPhraseCard({
    required dynamic phrase,
    required UserPhrase? progress,
    required PhraseStatus badgeStatus,
    required TopicInfo topic,
    required bool isPlaying,
    required bool isDark,
  }) {
    final level = progress?.level ?? 0;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        context.push('/library/phrase/${phrase.id}');
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ligne de badges et actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: topic.themeColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        phrase.cefr,
                        style: TextStyle(
                          color: topic.themeColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Text(
                        'Niv. $level/7',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : const Color(0xFF475569),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    StatusBadge(status: badgeStatus),
                  ],
                ),

                // Écoute audio vocale
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    isPlaying ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
                    color: isPlaying ? AppColors.secondary : AppColors.primary,
                    size: 24,
                  ),
                  onPressed: () async {
                    if (isPlaying) {
                      await TtsService.instance.stop();
                      if (mounted) setState(() => _currentlyPlayingPhraseId = null);
                    } else {
                      await TtsService.instance.stop();
                      if (mounted) setState(() => _currentlyPlayingPhraseId = phrase.id);
                      await TtsService.instance.speak(
                        phrase.de,
                        phraseId: phrase.id,
                        onDone: () {
                          if (mounted) setState(() => _currentlyPlayingPhraseId = null);
                        },
                      );
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Allemand parlé
            GermanTextView(
              text: phrase.deParle,
              textAlign: TextAlign.start,
              baseStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                height: 1.3,
              ),
            ),

            // Allemand standard
            if (phrase.deStandard.isNotEmpty && phrase.deStandard != phrase.deParle) ...[
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🇩🇪 ', style: TextStyle(fontSize: 12)),
                  Expanded(
                    child: Text(
                      phrase.deStandard,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontStyle: FontStyle.italic,
                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 6),

            // Arabe
            if (phrase.ar != null && phrase.ar!.trim().isNotEmpty) ...[
              ArabicTextView(text: phrase.ar!, fontSize: 13.5),
              const SizedBox(height: 4),
            ],

            // Français
            Text(
              phrase.fr,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white70 : const Color(0xFF475569),
              ),
            ),

            const SizedBox(height: 10),

            // Bouton "Trop facile 🚀" si pas encore acquise
            if (level < 4) ...[
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.rocket_launch_rounded, size: 14, color: AppColors.primary),
                  label: const Text(
                    'Trop facile (sauter à 7j)',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  onPressed: () async {
                    HapticFeedback.lightImpact();
                    await ref.read(libraryControllerProvider.notifier).markPhraseAsKnown(phrase.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Phrase marquée comme connue (Niveau 4, 7 jours) !'),
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  PhraseStatus _mapToBadgeStatus(UserPhraseStatus? status) {
    switch (status) {
      case UserPhraseStatus.enCours:
      case UserPhraseStatus.fragile:
      case UserPhraseStatus.assezSolide:
      case UserPhraseStatus.solide:
      case UserPhraseStatus.tresSolide:
        return PhraseStatus.enCours;
      case UserPhraseStatus.maitrisee:
        return PhraseStatus.maitrisee;
      case UserPhraseStatus.aSurveiller:
        return PhraseStatus.aSurveiller;
      case UserPhraseStatus.nouvelle:
      default:
        return PhraseStatus.nouvelle;
    }
  }
}
