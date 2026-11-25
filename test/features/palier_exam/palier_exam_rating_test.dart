import 'package:flutter_test/flutter_test.dart';
import 'package:app_lern_deutsch_mobile/features/palier_exam/domain/palier_exam_rating.dart';

void main() {
  group('Barème officiel d\'examen sur 30 points (PalierExamRating)', () {
    test('0 à 19 points -> Nicht bestanden', () {
      for (final score in [0, 5, 10, 15, 18, 19]) {
        final r = PalierExamRating.fromScore(score);
        expect(r.rating, 'Nicht bestanden');
        expect(r.isPassed, false);
        expect(r.emoji, '❌');
      }
    });

    test('20 et 21 points -> Ausreichend (Seuil de réussite atteint)', () {
      for (final score in [20, 21]) {
        final r = PalierExamRating.fromScore(score);
        expect(r.rating, 'Ausreichend');
        expect(r.isPassed, true);
        expect(r.emoji, '🎯');
      }
    });

    test('22 à 24 points -> Befriedigend', () {
      for (final score in [22, 23, 24]) {
        final r = PalierExamRating.fromScore(score);
        expect(r.rating, 'Befriedigend');
        expect(r.isPassed, true);
        expect(r.emoji, '👍');
      }
    });

    test('25 et 26 points -> Gut', () {
      for (final score in [25, 26]) {
        final r = PalierExamRating.fromScore(score);
        expect(r.rating, 'Gut');
        expect(r.isPassed, true);
        expect(r.emoji, '⭐');
      }
    });

    test('27 à 30 points -> Sehr gut', () {
      for (final score in [27, 28, 29, 30]) {
        final r = PalierExamRating.fromScore(score);
        expect(r.rating, 'Sehr gut');
        expect(r.isPassed, true);
        expect(r.emoji, '🏆');
      }
    });
  });
}
