import 'package:flutter/material.dart';

/// Barème officiel en allemand pour les résultats d'examen sur 30 points.
///
/// Répartition exacte sans chevauchement :
/// - 0–19 points  : Nicht bestanden (Échec / Moins de 20/30)
/// - 20–21 points : Ausreichend (Suffisant / Validé)
/// - 22–24 points : Befriedigend (Satisfaisant)
/// - 25–26 points : Gut (Bien)
/// - 27–30 points : Sehr gut (Très bien)
class PalierExamRating {
  final String rating;
  final String sublabel;
  final String description;
  final Color primaryColor;
  final Color badgeBackgroundColor;
  final Color badgeTextColor;
  final String emoji;
  final bool isPassed;

  const PalierExamRating({
    required this.rating,
    required this.sublabel,
    required this.description,
    required this.primaryColor,
    required this.badgeBackgroundColor,
    required this.badgeTextColor,
    required this.emoji,
    required this.isPassed,
  });

  /// Calcule l'avis et la mention officielle selon le score sur 30
  static PalierExamRating fromScore(int score) {
    if (score >= 27) {
      return const PalierExamRating(
        rating: 'Sehr gut',
        sublabel: 'Excellente maîtrise',
        description:
            'Félicitations pour ce résultat exceptionnel ! Tu as validé le palier avec brio. Le lot suivant est officiellement débloqué !',
        primaryColor: Color(0xFF10B981), // Émeraude vif
        badgeBackgroundColor: Color(0xFFD1FAE5),
        badgeTextColor: Color(0xFF065F46),
        emoji: '🏆',
        isPassed: true,
      );
    } else if (score >= 25) {
      return const PalierExamRating(
        rating: 'Gut',
        sublabel: 'Très bon niveau',
        description:
            'Bravo ! Tu as démontré une très bonne maîtrise des phrases. Le lot suivant est officiellement débloqué !',
        primaryColor: Color(0xFF16A34A), // Vert dynamique
        badgeBackgroundColor: Color(0xFFDCFCE7),
        badgeTextColor: Color(0xFF166534),
        emoji: '⭐',
        isPassed: true,
      );
    } else if (score >= 22) {
      return const PalierExamRating(
        rating: 'Befriedigend',
        sublabel: 'Satisfaisant',
        description:
            'Bon travail ! Les acquis grammaticaux et le vocabulaire sont bien consolidés. Le lot suivant est officiellement débloqué !',
        primaryColor: Color(0xFF2563EB), // Bleu royal
        badgeBackgroundColor: Color(0xFFDBEAFE),
        badgeTextColor: Color(0xFF1E40AF),
        emoji: '👍',
        isPassed: true,
      );
    } else if (score >= 20) {
      return const PalierExamRating(
        rating: 'Ausreichend',
        sublabel: 'Suffisant · Validé',
        description:
            'Palier approuvé ! Tu as atteint le seuil requis de 20/30. Le lot suivant est officiellement débloqué !',
        primaryColor: Color(0xFFD97706), // Ambre doré / Orange
        badgeBackgroundColor: Color(0xFFFEF3C7),
        badgeTextColor: Color(0xFF92400E),
        emoji: '🎯',
        isPassed: true,
      );
    } else {
      return const PalierExamRating(
        rating: 'Nicht bestanden',
        sublabel: 'Non validé',
        description:
            'Il te faut au moins 20/30 pour débloquer le palier suivant. Revois les phrases à réviser et retente ta chance !',
        primaryColor: Color(0xFFEF4444), // Rouge alerte doux
        badgeBackgroundColor: Color(0xFFFEE2E2),
        badgeTextColor: Color(0xFF991B1B),
        emoji: '❌',
        isPassed: false,
      );
    }
  }
}
