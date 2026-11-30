import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ambient_particles.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../core/widgets/arabic_text_view.dart';
import '../../../core/widgets/german_text_annotator.dart';
import '../../../core/widgets/transparent_sprite_video.dart';
import '../../../domain/models/phrase.dart';
import '../../../domain/models/topic.dart';
import '../../../domain/models/user_phrase.dart';
import '../../media/presentation/media_section_screen.dart';
import 'library_controller.dart';

/// Écran complet de la Bibliothèque & Vocabulaire thématique
/// Offre une navigation 3D sensorielle style Duolingo :
/// - Sélecteur supérieur : [📚 Vocabulaire Thématique] / [🎧 Dialogues & Écoute]
/// - Recherche multilingue instantanée (Allemand parlé, standard, arabe, français)
/// - Filtres de statut SRS tactiles 3D (Toutes, Nouvelles, En cours, Solides, Acquises, Difficiles)
/// - Grille des 20+ thèmes avec barres de progression bonbon 3D et déblocage doux
/// - Mascotte 3D interactive en lévitation avec bulle de conseils.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedTabIndex = 0; // 0 = Vocabulaire & Thèmes, 1 = Dialogues & Écoute
  String? _currentlyPlayingPhraseId;

  @override
  void dispose() {
    _searchController.dispose();
    TtsService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(libraryControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        body: SafeArea(
          child: Stack(
            children: [
              const Positioned.fill(
                child: AmbientParticles(particleCount: 16),
              ),
              Column(
                children: [
                  // 1. En-tête Duolingo avec sélecteur d'onglet [Vocabulaire / Écoute]
                  _buildTopHeader(isDark: isDark),

                  // 2. Contenu selon l'onglet sélectionné
                  Expanded(
                    child: _selectedTabIndex == 1
                        // Onglet Écoute & Dialogues (50 lots de dialogues parlés Conrad & Katja)
                        ? const MediaSectionScreen(isEmbeddedInTab: true)
                        // Onglet Bibliothèque de Vocabulaire Thématique
                        : _buildVocabularyContent(context: context, state: state, isDark: isDark),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// En-tête supérieur avec titre immersif et sélecteur d'onglets 3D
  Widget _buildTopHeader({required bool isDark}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mes Phrases',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '1000+ phrases indispensables B1 / B2',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white60 : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_stories_rounded, color: AppColors.primary, size: 16),
                    SizedBox(width: 5),
                    Text(
                      'Deutsch B1/B2',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Sélecteur d'onglets 3D [Vocabulaire par Thème / Dialogues & Écoute]
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildSegmentButton(
                    label: 'Vocabulaire par Thème',
                    icon: Icons.category_rounded,
                    isSelected: _selectedTabIndex == 0,
                    isDark: isDark,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _selectedTabIndex = 0);
                    },
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildSegmentButton(
                    label: 'Dialogues & Chansons',
                    icon: Icons.headphones_rounded,
                    isSelected: _selectedTabIndex == 1,
                    isDark: isDark,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _selectedTabIndex = 1);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Bouton individuel pour le sélecteur d'onglets
  Widget _buildSegmentButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.surfaceDark : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? Colors.white54 : const Color(0xFF64748B)),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected
                      ? (isDark ? Colors.white : const Color(0xFF0F172A))
                      : (isDark ? Colors.white54 : const Color(0xFF64748B)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Contenu complet du vocabulaire : Hero avec mascotte, barre de recherche, filtres et thèmes
  Widget _buildVocabularyContent({
    required BuildContext context,
    required LibraryState state,
    required bool isDark,
  }) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final bool isFiltering = state.searchQuery.isNotEmpty || state.selectedStatusFilter != 'all';
    final filteredPhrases = state.filteredPhrases;
    final topicStats = state.topicStatsList;

    return RefreshIndicator(
      onRefresh: () => ref.read(libraryControllerProvider.notifier).loadData(),
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Bannière Mascotte 3D avec bulle de conseils Duolingo
            _buildMascotBanner(isDark: isDark),

            const SizedBox(height: 16),

            // 2. Barre de recherche 3D multilingue
            _build3DSearchBar(isDark: isDark),

            const SizedBox(height: 14),

            // 3. Puces de filtres SRS tactiles 3D (Toutes, Nouvelles, En cours, Solides, Acquises, Difficiles)
            _buildStatusFilterChips(selectedFilter: state.selectedStatusFilter, isDark: isDark),

            const SizedBox(height: 20),

            // 4. Section de contenu : Phrases filtrées OU Grille de Thèmes
            if (isFiltering) ...[
              _buildFilteredPhrasesSection(
                context: context,
                phrases: filteredPhrases,
                userProgress: state.userProgress,
                isDark: isDark,
              ),
            ] else ...[
              _buildThemesSection(
                context: context,
                topicStats: topicStats,
                isDark: isDark,
              ),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  /// Bannière avec la vidéo mascotte 3D et bulle d'astuce sur le même fond #8BCFDF
  Widget _buildMascotBanner({required bool isDark}) {
    const videoBackgroundColor = Color(0xFF8BCFDF);
    return Container(
      key: const ValueKey('library_mascot_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: videoBackgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF5FB4CA),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5FB4CA).withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double videoWidth = constraints.maxWidth >= 420 ? 176.0 : 128.0;
          final double videoHeight = videoWidth * (256.0 / 406.0);
          return Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: TransparentSpriteVideo(
                  sheetAsset: 'assets/animations/mascot_library_hero_sheet.webp',
                  extraSheetAssets: const [
                    'assets/animations/mascot_library_hero_sheet_2.webp',
                    'assets/animations/mascot_library_hero_sheet_3.webp',
                  ],
                  fallbackAsset: 'assets/animations/mascot_library_hero_final.png',
                  cols: 4,
                  rows: 8,
                  frameCount: 96,
                  duration: const Duration(milliseconds: 8500),
                  width: videoWidth,
                  height: videoHeight,
                  repeat: false,
                  showFallbackWhileLoading: false,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.stars_rounded,
                            color: Color(0xFF065F46),
                            size: 14,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'ASTUCE DUO',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF065F46),
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Explore les 20+ thèmes pour cibler les situations réelles du quotidien et des examens B1/B2 !',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Barre de recherche 3D multilingue
  Widget _build3DSearchBar({required bool isDark}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          ref.read(libraryControllerProvider.notifier).setSearchQuery(val);
        },
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : const Color(0xFF0F172A),
        ),
        decoration: InputDecoration(
          hintText: 'Rechercher en allemand, arabe, français...',
          hintStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white38 : const Color(0xFF94A3B8),
          ),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 22),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(libraryControllerProvider.notifier).setSearchQuery('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  /// Puces de filtres SRS avec biseau et retours tactiles
  Widget _buildStatusFilterChips({
    required String selectedFilter,
    required bool isDark,
  }) {
    final filters = [
      {'id': 'all', 'label': 'Toutes', 'icon': Icons.public_rounded},
      {'id': 'new', 'label': 'Nouvelles (Niv. 0)', 'icon': Icons.fiber_new_rounded},
      {'id': 'in_progress', 'label': 'En cours (Niv. 1-3)', 'icon': Icons.trending_up_rounded},
      {'id': 'solid', 'label': 'Solides (Niv. 4-6)', 'icon': Icons.verified_rounded},
      {'id': 'mastered', 'label': 'Acquises (Niv. 7)', 'icon': Icons.star_rounded},
      {'id': 'difficult', 'label': 'Difficiles ⚠️', 'icon': Icons.warning_amber_rounded},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: filters.map((f) {
          final isSelected = selectedFilter == f['id'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                ref.read(libraryControllerProvider.notifier).setStatusFilter(f['id'] as String);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF059669)
                        : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                    width: 1.2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      f['icon'] as IconData,
                      size: 15,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white70 : const Color(0xFF475569)),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      f['label'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.white70 : const Color(0xFF475569)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Grille des 20+ thèmes pédagogiques
  Widget _buildThemesSection({
    required BuildContext context,
    required List<TopicStats> topicStats,
    required bool isDark,
  }) {
    final masteredTopicsCount = topicStats.where((s) => s.progressRatio >= 1.0).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.grid_view_rounded, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'Thèmes d\'apprentissage',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${topicStats.length} thèmes · $masteredTopicsCount validés',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Grille de cartes thématiques 3D
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: topicStats.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (ctx, index) {
            final stats = topicStats[index];
            return _buildTopicCard(context: context, stats: stats, isDark: isDark);
          },
        ),
      ],
    );
  }

  /// Carte 3D tactile d'un thème avec barre bonbon et déblocage doux
  Widget _buildTopicCard({
    required BuildContext context,
    required TopicStats stats,
    required bool isDark,
  }) {
    final topic = stats.topic;
    final isUnlocked = stats.isUnlocked;
    final progress = stats.progressRatio;
    final isMastered = progress >= 1.0 && stats.totalCount > 0;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        if (isUnlocked) {
          context.push('/library/topic/${topic.id}');
        } else {
          _showUnlockConfirmation(context, stats);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnlocked
                ? topic.themeColor.withValues(alpha: isDark ? 0.4 : 0.25)
                : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
            width: 1.5,
          ),
          boxShadow: [
            // Ombre biseautée 3D
            BoxShadow(
              color: isUnlocked
                  ? topic.themeColor.withValues(alpha: isDark ? 0.25 : 0.12)
                  : Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Médaillon d'icône avec reflet
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isUnlocked
                        ? topic.themeColor.withValues(alpha: 0.16)
                        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isUnlocked
                          ? topic.themeColor.withValues(alpha: 0.4)
                          : const Color(0xFF94A3B8).withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      isUnlocked ? topic.icon : Icons.lock_rounded,
                      color: isUnlocked ? topic.themeColor : const Color(0xFF94A3B8),
                      size: 26,
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                // Titres Allemand & Français
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              topic.germanTitle,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: isUnlocked
                                    ? (isDark ? Colors.white : const Color(0xFF0F172A))
                                    : (isDark ? Colors.white54 : const Color(0xFF64748B)),
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          if (isMastered)
                            const Icon(Icons.workspace_premium_rounded, color: Color(0xFFF59E0B), size: 22)
                          else if (!isUnlocked)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.lock_rounded, size: 11, color: Color(0xFF64748B)),
                                  SizedBox(width: 3),
                                  Text(
                                    'Verrouillé',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        topic.title,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white60 : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Flèche d'accès 3D
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: isUnlocked
                      ? topic.themeColor
                      : (isDark ? Colors.white24 : const Color(0xFFCBD5E1)),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Barre de progression 3D bonbon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${stats.learnedCount} / ${stats.totalCount} phrases travaillées',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white70 : const Color(0xFF64748B),
                  ),
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: isUnlocked ? topic.themeColor : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            AppProgressBar(
              value: progress,
              height: 8,
              fillColor: isUnlocked ? topic.themeColor : const Color(0xFF94A3B8),
            ),
          ],
        ),
      ),
    );
  }

  /// Boîte de dialogue de déblocage doux pour un thème
  void _showUnlockConfirmation(BuildContext context, TopicStats stats) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Row(
            children: [
              Icon(Icons.lock_open_rounded, color: stats.topic.themeColor),
              const SizedBox(width: 10),
              Expanded(child: Text(stats.topic.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            ],
          ),
          content: Text(
            'Ce thème se débloque naturellement en progressant dans les thèmes précédents.\n\nSouhaitez-vous le débloquer dès maintenant pour explorer ses phrases ?',
            style: const TextStyle(fontSize: 13.5, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Plus tard'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: stats.topic.themeColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                Navigator.of(ctx).pop();
                await ref.read(libraryControllerProvider.notifier).unlockTopic(stats.topic.id);
                if (context.mounted) {
                  context.push('/library/topic/${stats.topic.id}');
                }
              },
              child: const Text('Débloquer quand même'),
            ),
          ],
        );
      },
    );
  }

  /// Section de résultats filtrés
  Widget _buildFilteredPhrasesSection({
    required BuildContext context,
    required List<Phrase> phrases,
    required Map<String, UserPhrase> userProgress,
    required bool isDark,
  }) {
    if (phrases.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        alignment: Alignment.center,
        child: Column(
          children: [
            const Icon(Icons.search_off_rounded, size: 54, color: Color(0xFF94A3B8)),
            const SizedBox(height: 12),
            Text(
              'Aucune phrase trouvée',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Essaie avec d\'autres mots-clés ou réinitialise les filtres.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: isDark ? Colors.white54 : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Résultats (${phrases.length})',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            Text(
              'Appuie sur une phrase pour le détail',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white54 : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: phrases.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (ctx, index) {
            final phrase = phrases[index];
            final prog = userProgress[phrase.id];
            final topic = TopicInfo.getById(phrase.topic);
            final isPlaying = _currentlyPlayingPhraseId == phrase.id;

            return GestureDetector(
              onTap: () {
                context.push('/library/phrase/${phrase.id}');
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: topic.themeColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                phrase.cefr,
                                style: TextStyle(
                                  color: topic.themeColor,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Niv. ${prog?.level ?? 0}/7',
                                style: TextStyle(
                                  color: isDark ? Colors.white70 : const Color(0xFF475569),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Bouton d'écoute audio instantané
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(
                            isPlaying ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
                            color: isPlaying ? AppColors.secondary : AppColors.primary,
                            size: 22,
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

                    const SizedBox(height: 8),

                    // Allemand parlé
                    GermanTextView(
                      text: phrase.deParle,
                      textAlign: TextAlign.start,
                      baseStyle: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),

                    if (phrase.deStandard.isNotEmpty && phrase.deStandard != phrase.deParle) ...[
                      const SizedBox(height: 3),
                      Text(
                        '🇩🇪 ${phrase.deStandard}',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: isDark ? Colors.white54 : const Color(0xFF64748B),
                        ),
                      ),
                    ],

                    const SizedBox(height: 4),

                    if (phrase.ar != null && phrase.ar!.trim().isNotEmpty) ...[
                      ArabicTextView(text: phrase.ar!, fontSize: 13),
                      const SizedBox(height: 3),
                    ],

                    Text(
                      phrase.fr,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white70 : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
