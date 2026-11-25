import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_lern_deutsch_mobile/features/palier_exam/presentation/palier_exam_screen.dart';
import 'package:app_lern_deutsch_mobile/features/palier_exam/domain/palier_exam_rating.dart';
import 'package:app_lern_deutsch_mobile/domain/models/phrase.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'palier_1_unlocked': true,
      'total_xp': 50,
      'total_gems': 10,
    });
  });

  final mockPhrases = List.generate(
    30,
    (i) => Phrase(
      id: 'p_${i + 1}',
      de: 'Deutsch Satz ${i + 1}',
      fr: 'Phrase française ${i + 1}',
      ar: 'جملة ${i + 1}',
      theme: 'test',
    ),
  );

  testWidgets('Barème officiel allemand : vérification des paliers de note', (tester) async {
    // 1. Nicht bestanden (< 20)
    final r19 = PalierExamRating.fromScore(19);
    expect(r19.rating, 'Nicht bestanden');
    expect(r19.isPassed, false);

    // 2. Ausreichend (20-21)
    final r20 = PalierExamRating.fromScore(20);
    expect(r20.rating, 'Ausreichend');
    expect(r20.isPassed, true);

    final r21 = PalierExamRating.fromScore(21);
    expect(r21.rating, 'Ausreichend');
    expect(r21.isPassed, true);

    // 3. Befriedigend (22-24)
    final r22 = PalierExamRating.fromScore(22);
    expect(r22.rating, 'Befriedigend');
    expect(r22.isPassed, true);

    final r24 = PalierExamRating.fromScore(24);
    expect(r24.rating, 'Befriedigend');
    expect(r24.isPassed, true);

    // 4. Gut (25-26)
    final r25 = PalierExamRating.fromScore(25);
    expect(r25.rating, 'Gut');
    expect(r25.isPassed, true);

    final r26 = PalierExamRating.fromScore(26);
    expect(r26.rating, 'Gut');
    expect(r26.isPassed, true);

    // 5. Sehr gut (27-30)
    final r27 = PalierExamRating.fromScore(27);
    expect(r27.rating, 'Sehr gut');
    expect(r27.isPassed, true);

    final r30 = PalierExamRating.fromScore(30);
    expect(r30.rating, 'Sehr gut');
    expect(r30.isPassed, true);
  });
}
