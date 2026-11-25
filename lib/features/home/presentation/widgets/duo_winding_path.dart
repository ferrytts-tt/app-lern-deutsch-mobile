import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_progress_bar.dart';
import '../../../../core/widgets/duo_button.dart';
import '../../../../core/widgets/flying_rewards_overlay.dart';
import '../../../../core/widgets/mascot_widget.dart';
import 'lot2_mascot_reading_widget.dart';
import '../../../../domain/models/phrase.dart';
import '../../../../domain/models/user_phrase.dart';

/// Sentier d'Aventure Sinueux (Iconic Winding Path Duolingo)
/// Affiche les lots d'apprentissage sous forme de plots 3D en zigzag vertical,
/// reliés par un tracé sinueux, avec la mascotte écureuil 3D à côté du lot actif,
/// des coffres au trésor mystères et des bannières de palier.
class DuoWindingPath extends StatelessWidget {
  final int totalBatches;
  final int currentBatchIndex;
  final int maxUnlockedBatch;
  final List<Phrase> allPhrases;
  final Map<String, UserPhrase> userProgress;
  final bool Function(int palierIndex) isPalierExamPassed;
  final bool Function(int palierIndex) isPalierReadyForExam;
  final ValueChanged<int> onSelectLot;
  final ValueChanged<int> onStartLot;
  final ValueChanged<int>? onAutoPlay;
  final ValueChanged<int>? onMasterXp;
  final ValueChanged<int> onOpenExam;
  final VoidCallback onClaimChest;
  final bool isChestClaimedToday;
  final bool isDark;

  const DuoWindingPath({
    super.key,
    required this.totalBatches,
    required this.currentBatchIndex,
    required this.maxUnlockedBatch,
    required this.allPhrases,
    required this.userProgress,
    required this.isPalierExamPassed,
    required this.isPalierReadyForExam,
    required this.onSelectLot,
    required this.onStartLot,
    this.onAutoPlay,
    this.onMasterXp,
    required this.onOpenExam,
    required this.onClaimChest,
    required this.isChestClaimedToday,
    required this.isDark,
  });

  /// Calcule le décalage horizontal relatif (-1.0 à +1.0) pour chaque lot
  double _getHorizontalOffset(int lotIndex) {
    // Séquence sinusoïdale fluide : Centre -> Droite -> Centre-Droit -> Centre -> Gauche -> Centre-Gauche -> ...
    const pattern = [0.0, 0.52, 0.28, -0.28, -0.52, 0.0];
    return pattern[lotIndex % pattern.length];
  }

  /// Palette de couleur dynamique selon le palier (palette officielle du personnage)
  List<Color> _getPalierColors(int palierIndex) {
    const palierPalettes = [
      [AppColors.playfulPink, Color(0xFFD81B60)], // Palier 1 : Playful Pink #FF4A8E
      [AppColors.sunsetOrange, Color(0xFFE03820)], // Palier 2 : Sunset Orange #FF5E48
      [AppColors.lavenderBlue, Color(0xFF6B75D7)], // Palier 3 : Lavender-Blue #8893EB
      [AppColors.tealBackground, Color(0xFF2C9E9F)], // Palier 4 : Teal Background #49CBD0
      [AppColors.goldenStar, Color(0xFFD98E00)], // Palier 5 : Golden Star #FFAF1B
      [AppColors.bubblegumPink, Color(0xFFE0789E)], // Palier 6 : Bubblegum Pink #FF9EC2
    ];
    return palierPalettes[(palierIndex - 1) % palierPalettes.length];
  }

  int _getCompletedCountForBatch(int batchIndex) {
    final start = batchIndex * 10;
    final end = (start + 10).clamp(0, allPhrases.length);
    if (start >= allPhrases.length) return 0;
    final batchPhrases = allPhrases.sublist(start, end);
    return batchPhrases.where((p) {
      final prog = userProgress[p.id];
      return prog != null && (prog.level > 0 || prog.reps > 0);
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    if (totalBatches == 0) return const SizedBox.shrink();

    // Regrouper par paliers de 3 lots (Lot 1-3 = Palier 1, Lot 4-6 = Palier 2, etc.)
    final totalPaliers = ((totalBatches - 1) ~/ 3) + 1;

    return Column(
      children: List.generate(totalPaliers, (pIndex) {
        final palierNum = pIndex + 1;
        final startLot = pIndex * 3;
        final endLot = math.min(startLot + 3, totalBatches);
        final palierColors = _getPalierColors(palierNum);

        final bool examPassed = isPalierExamPassed(palierNum);
        final bool examReady = isPalierReadyForExam(palierNum);
        final bool isPalierUnlocked = (pIndex == 0) || isPalierExamPassed(pIndex);

        return _buildPalierSection(
          context: context,
          palierNum: palierNum,
          startLot: startLot,
          endLot: endLot,
          palierColors: palierColors,
          examPassed: examPassed,
          examReady: examReady,
          isPalierUnlocked: isPalierUnlocked,
        );
      }),
    );
  }

  Widget _buildPalierSection({
    required BuildContext context,
    required int palierNum,
    required int startLot,
    required int endLot,
    required List<Color> palierColors,
    required bool examPassed,
    required bool examReady,
    required bool isPalierUnlocked,
  }) {
    // Noms inspirants des paliers d'apprentissage
    final palierTitles = [
      'Premiers Pas & Salutations',
      'Vie Quotidienne & Déplacements',
      'Travail, Hôpital & Métiers',
      'Conversations Courantes & Avis',
      'Grammaire Avancée & Nuances',
      'Maîtrise Complète B1/B2',
    ];
    final title = palierNum <= palierTitles.length
        ? palierTitles[palierNum - 1]
        : 'Palier Avancé $palierNum';

    final palierStart = (palierNum - 1) * 30;
    final palierEnd = (palierNum * 30).clamp(0, allPhrases.length);
    final palierPhrases = (palierStart < allPhrases.length)
        ? allPhrases.sublist(palierStart, palierEnd)
        : <Phrase>[];
    final phrasesMastered = palierPhrases.where((p) {
      final prog = userProgress[p.id];
      return prog != null && (prog.level > 0 || prog.reps > 0);
    }).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          // 1. Grande Bannière de Palier (Style Duolingo Section Header)
          _buildPalierHeaderBanner(
            palierNum: palierNum,
            title: title,
            phrasesMastered: phrasesMastered,
            totalPalierPhrases: palierPhrases.length,
            palierColors: palierColors,
            isUnlocked: isPalierUnlocked,
          ),

          const SizedBox(height: 18),

          // 2. Sentier Sinueux de ce Palier
          ...List.generate(endLot - startLot, (i) {
            final lotIndex = startLot + i;
            final isCurrent = lotIndex == currentBatchIndex;
            final isUnlocked = lotIndex <= maxUnlockedBatch;
            final completedCount = _getCompletedCountForBatch(lotIndex);
            final hOffset = _getHorizontalOffset(lotIndex);

            return Column(
              children: [
                _buildPathNodeRow(
                  context: context,
                  lotIndex: lotIndex,
                  isCurrent: isCurrent,
                  isUnlocked: isUnlocked,
                  completedCount: completedCount,
                  horizontalOffset: hOffset,
                  palierColors: palierColors,
                ),
                // Petit connecteur vertical doux entre les plots
                _buildPathConnector(
                  isUnlocked: (lotIndex + 1) <= maxUnlockedBatch,
                  fromOffset: hOffset,
                  toOffset: (i + 1 < endLot - startLot)
                      ? _getHorizontalOffset(lotIndex + 1)
                      : 0.0,
                ),
              ],
            );
          }),

          // 3. Jalon Spécial : Coffre ou Grand Examen de Palier
          _buildPalierMilestone(
            context: context,
            palierNum: palierNum,
            examPassed: examPassed,
            examReady: examReady,
            isPalierUnlocked: isPalierUnlocked,
            palierPhrases: palierPhrases,
          ),
        ],
      ),
    );
  }

  /// Bannière d'en-tête de Palier avec gradient immersif
  Widget _buildPalierHeaderBanner({
    required int palierNum,
    required String title,
    required int phrasesMastered,
    required int totalPalierPhrases,
    required List<Color> palierColors,
    required bool isUnlocked,
  }) {
    final bgGradient = isUnlocked
        ? LinearGradient(
            colors: isDark
                ? [palierColors[0].withValues(alpha: 0.85), palierColors[1]]
                : palierColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : LinearGradient(
            colors: isDark
                ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
                : const [Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
          );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: bgGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: isUnlocked
            ? [
                BoxShadow(
                  color: palierColors[1].withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: isUnlocked ? 0.25 : 0.4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'PALIER $palierNum',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: isUnlocked ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF334155)),
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$phrasesMastered / $totalPalierPhrases phrases',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isUnlocked ? Colors.white.withValues(alpha: 0.9) : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: isUnlocked ? Colors.white : (isDark ? Colors.white60 : const Color(0xFF475569)),
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isUnlocked ? Icons.flag_rounded : Icons.lock_rounded,
            color: isUnlocked ? Colors.white : const Color(0xFF94A3B8),
            size: 26,
          ),
        ],
      ),
    );
  }

  /// Rangée avec un plot 3D, décalé horizontalement pour former la sinusoïde Duolingo,
  /// et la mascotte 3D positionnée à côté du plot actif !
  Widget _buildPathNodeRow({
    required BuildContext context,
    required int lotIndex,
    required bool isCurrent,
    required bool isUnlocked,
    required int completedCount,
    required double horizontalOffset,
    required List<Color> palierColors,
  }) {
    final lotNum = lotIndex + 1;
    final isMastered = completedCount >= 10;

    // Calcul de l'alignement pour le décalage horizontal sinusoïdal
    // horizontalOffset est entre -0.55 et +0.55
    final alignment = Alignment(horizontalOffset, 0);

    return Container(
      height: (isCurrent || lotNum == 2) ? 135 : 106,
      alignment: alignment,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Mascotte Lectrice devant le Lot 2 (animation 1 fois puis reste en place)
          if (lotNum == 2)
            Positioned(
              left: horizontalOffset <= 0 ? 94 : null,
              right: horizontalOffset > 0 ? 96 : null,
              top: -8,
              child: const Lot2MascotReadingWidget(
                width: 145,
                height: 105,
                showSpeechBubble: true,
                speechText: 'Lot 2 · Lecture 📖',
              ),
            )
          // Mascotte 3D + Bulle de dialogue si c'est le lot actif
          else if (isCurrent)
            Positioned(
              left: horizontalOffset <= 0 ? 94 : null,
              right: horizontalOffset > 0 ? 94 : null,
              top: 0,
              child: _buildMascotWithSpeechBubble(context, lotNum),
            ),

          // Plot 3D tactile du niveau
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              if (isUnlocked) {
                onSelectLot(lotIndex);
                _showLotSheet(context, lotIndex);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Lot $lotNum verrouillé 🔒. Termine d\'abord le lot précédent.'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            child: _buildTactileNodeButton(
              lotNum: lotNum,
              isCurrent: isCurrent,
              isUnlocked: isUnlocked,
              isMastered: isMastered,
              completedCount: completedCount,
              palierColors: palierColors,
            ),
          ),
        ],
      ),
    );
  }

  /// Bouton tactile 3D style Duolingo Stepping Stone
  Widget _buildTactileNodeButton({
    required int lotNum,
    required bool isCurrent,
    required bool isUnlocked,
    required bool isMastered,
    required int completedCount,
    required List<Color> palierColors,
  }) {
    final double size = isCurrent ? 80 : 72;
    final double depth = isCurrent ? 7.0 : 6.0;

    final Color topColor;
    final Color bottomColor;
    final IconData icon;

    if (!isUnlocked) {
      topColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
      bottomColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1);
      icon = Icons.lock_rounded;
    } else if (isMastered) {
      topColor = AppColors.tealBackground;
      bottomColor = const Color(0xFF2C9E9F);
      icon = Icons.star_rounded;
    } else if (isCurrent) {
      topColor = palierColors[0];
      bottomColor = Color.lerp(palierColors[1], Colors.black, 0.35)!;
      icon = Icons.play_arrow_rounded;
    } else {
      topColor = palierColors[0].withValues(alpha: 0.9);
      bottomColor = Color.lerp(palierColors[1], Colors.black, 0.3)!;
      icon = Icons.check_rounded;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Anneau de progression externe pour le lot actif
            if (isCurrent && isUnlocked)
              SizedBox(
                width: size + 16,
                height: size + 16,
                child: CircularProgressIndicator(
                  value: (completedCount / 10).clamp(0.05, 1.0),
                  strokeWidth: 4.5,
                  backgroundColor: palierColors[0].withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(palierColors[0]),
                ),
              ),

            // Base 3D (Ombre de profondeur)
            Container(
              width: size,
              height: size + depth,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bottomColor,
              ),
            ),

            // Surface supérieure du bouton 3D
            Positioned(
              top: 0,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [topColor, Color.lerp(topColor, bottomColor, 0.35)!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: isUnlocked ? 0.35 : 0.1),
                    width: 1.5,
                  ),
                  boxShadow: isUnlocked
                      ? [
                          BoxShadow(
                            color: topColor.withValues(alpha: 0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Reflet brillant haut de bouton
                    if (isUnlocked)
                      Positioned(
                        top: 4,
                        left: 14,
                        right: 14,
                        height: 18,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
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

                    // Icône ou numéro du Lot
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icon,
                          size: isCurrent ? 32 : 26,
                          color: isUnlocked ? Colors.white : const Color(0xFF94A3B8),
                        ),
                        if (isUnlocked && !isMastered)
                          Text(
                            '$completedCount/10',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        // Étiquette "Lot X"
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isCurrent
                  ? palierColors[0]
                  : (isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
              width: isCurrent ? 1.4 : 1.0,
            ),
          ),
          child: Text(
            'Lot $lotNum',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: isCurrent
                  ? (isDark ? palierColors[0] : palierColors[1])
                  : (isDark ? Colors.white70 : const Color(0xFF334155)),
            ),
          ),
        ),
      ],
    );
  }

  /// Mascotte 3D vivante Candy Crush & Duolingo avec bulle de dialogue interactive
  Widget _buildMascotWithSpeechBubble(BuildContext context, int activeLotNum) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Bulle de dialogue interactive avec rebond
        GestureDetector(
          onTap: () {
            HapticFeedback.mediumImpact();
            final box = context.findRenderObject() as RenderBox?;
            final pos = box?.localToGlobal(Offset.zero) ?? const Offset(150, 300);
            FlyingRewards.spawn(
              context: context,
              from: pos + const Offset(50, 50),
              to: const Offset(310, 48),
              count: 6,
              color: const Color(0xFFFFD700),
              icon: Icons.star_rounded,
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.tealBackground.withValues(alpha: 0.6),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.rocket_launch_rounded, size: 13, color: AppColors.primary),
                const SizedBox(width: 5),
                Text(
                  'Prêt pour le Lot $activeLotNum ?',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),

        // Mascotte Écureuil 3D vivante avec Jelly Physics, Candy Shimmer & Réactions au tap
        MascotWidget(
          size: 92,
          mood: MascotMood.happy,
          onTap: () {
            final box = context.findRenderObject() as RenderBox?;
            final pos = box?.localToGlobal(Offset.zero) ?? const Offset(150, 300);
            FlyingRewards.spawn(
              context: context,
              from: pos + const Offset(100, 150),
              to: const Offset(310, 48),
              count: 6,
              color: const Color(0xFFFFD700),
              icon: Icons.star_rounded,
            );
          },
        ),
      ],
    );
  }

  /// Tracé connecteur vertical doux entre 2 nœuds
  Widget _buildPathConnector({
    required bool isUnlocked,
    required double fromOffset,
    required double toOffset,
  }) {
    return SizedBox(
      height: 24,
      width: double.infinity,
      child: CustomPaint(
        painter: _WindingTrailPainter(
          fromFraction: (fromOffset + 1.0) / 2.0,
          toFraction: (toOffset + 1.0) / 2.0,
          color: isUnlocked
              ? (isDark ? AppColors.tealBackground : AppColors.paleAqua)
              : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
        ),
      ),
    );
  }

  /// Jalon spécial de fin de palier : Grand Examen ou Coffre au Trésor
  Widget _buildPalierMilestone({
    required BuildContext context,
    required int palierNum,
    required bool examPassed,
    required bool examReady,
    required bool isPalierUnlocked,
    required List<Phrase> palierPhrases,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 14, bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 1. Coffre Bonus du Palier (Toujours présent)
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              if (!isChestClaimedToday) {
                onClaimChest();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🎁 Coffre du jour déjà ouvert ! Reviens demain à minuit.'),
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isChestClaimedToday ? const Color(0xFF94A3B8) : const Color(0xFFF59E0B),
                  width: 2.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF59E0B).withValues(alpha: isChestClaimedToday ? 0.1 : 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                isChestClaimedToday ? '📦' : '🎁',
                style: const TextStyle(fontSize: 26),
              ),
            ),
          ),

          const SizedBox(width: 18),

          // 2. Grand Examen de Fin de Palier (Jalon majeur)
          GestureDetector(
            onTap: () => onOpenExam(palierNum),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: examPassed
                      ? const [AppColors.tealBackground, Color(0xFF2C9E9F)]
                      : (examReady
                          ? const [AppColors.goldenStar, Color(0xFFD98E00)]
                          : (isDark ? const [Color(0xFF334155), Color(0xFF1E293B)] : const [Color(0xFFF1F5F9), Color(0xFFE2E8F0)])),
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: examReady
                    ? [
                        BoxShadow(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    examPassed
                        ? Icons.workspace_premium_rounded
                        : (examReady ? Icons.school_rounded : Icons.lock_rounded),
                    color: (examPassed || examReady) ? Colors.white : const Color(0xFF94A3B8),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    examPassed
                        ? 'Examen P$palierNum validé 🏆'
                        : (examReady ? 'Passer l\'Examen P$palierNum 🎓' : 'Examen P$palierNum 🔒'),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: (examPassed || examReady) ? Colors.white : (isDark ? Colors.white60 : const Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom Sheet style Duolingo au toucher d'un plot
  void _showLotSheet(BuildContext context, int lotIndex) {
    final lotNum = lotIndex + 1;
    final startPhrase = lotIndex * 10 + 1;
    final endPhrase = (lotIndex * 10 + 10).clamp(1, allPhrases.length);
    final completedCount = _getCompletedCountForBatch(lotIndex);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF131B26) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Poignée de glissement
              Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 16),

              // En-tête Lot
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.explore_rounded, color: AppColors.primary, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LOT $lotNum',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          'Phrases $startPhrase à $endPhrase',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$completedCount/10 prêtes',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),

              // Progression du lot
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progression du lot',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white70 : const Color(0xFF64748B),
                    ),
                  ),
                  Text(
                    '$completedCount / 10 maîtrisées',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              AppProgressBar(
                value: (completedCount / 10).clamp(0.0, 1.0),
                height: 10,
              ),

              const SizedBox(height: 20),

              // Bouton 3D vert principal de démarrage
              DuoButton(
                label: 'COMMENCER LA SÉANCE',
                icon: Icons.play_arrow_rounded,
                variant: DuoButtonVariant.primary,
                showGloss: true,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onStartLot(lotIndex);
                },
              ),

              const SizedBox(height: 10),

              // Modes complémentaires d'entraînement
              Row(
                children: [
                  Expanded(
                    child: DuoButton(
                      label: 'Écoute auto',
                      icon: Icons.headphones_rounded,
                      variant: DuoButtonVariant.secondary,
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        onAutoPlay?.call(lotIndex);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DuoButton(
                      label: 'Master XP',
                      icon: Icons.bolt_rounded,
                      variant: DuoButtonVariant.secondary,
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        onMasterXp?.call(lotIndex);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Dessinateur du chemin sinueux reliant les plots
class _WindingTrailPainter extends CustomPainter {
  final double fromFraction;
  final double toFraction;
  final Color color;

  _WindingTrailPainter({
    required this.fromFraction,
    required this.toFraction,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;

    final startX = size.width * fromFraction;
    final endX = size.width * toFraction;

    final path = Path();
    path.moveTo(startX, 0);
    path.cubicTo(
      startX,
      size.height * 0.5,
      endX,
      size.height * 0.5,
      endX,
      size.height,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WindingTrailPainter oldDelegate) {
    return oldDelegate.fromFraction != fromFraction ||
        oldDelegate.toFraction != toFraction ||
        oldDelegate.color != color;
  }
}
