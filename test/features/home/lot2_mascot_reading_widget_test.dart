import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/mascot_widget.dart';
import 'package:app_lern_deutsch_mobile/domain/models/phrase.dart';
import 'package:app_lern_deutsch_mobile/features/home/presentation/widgets/duo_winding_path.dart';
import 'package:app_lern_deutsch_mobile/features/home/presentation/widgets/lot2_mascot_reading_widget.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    MascotWidget.enableAnimations = true;
  });

  List<Phrase> buildPhrases(int count) {
    return List.generate(
      count,
      (i) => Phrase(
        id: 'p$i',
        theme: 'smalltalk',
        topic: 'salutations',
        deStandard: 'Hallo $i',
        deParle: 'Hallo $i',
        de: 'Hallo $i',
        fr: 'Salut $i',
      ),
    );
  }

  testWidgets(
    'DuoWindingPath affiche la mascotte lectrice transparente uniquement devant le Lot 2 et rien devant le Lot 1',
    (tester) async {
      MascotWidget.enableAnimations = false;
      tester.view.physicalSize = const Size(440, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DuoWindingPath(
                totalBatches: 4,
                currentBatchIndex: 0,
                maxUnlockedBatch: 0,
                allPhrases: buildPhrases(40),
                userProgress: const {},
                isPalierExamPassed: (_) => false,
                isPalierReadyForExam: (_) => false,
                onSelectLot: (_) {},
                onStartLot: (_) {},
                onOpenExam: (_) {},
                onClaimChest: () {},
                isChestClaimedToday: false,
                isDark: false,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Lot 1 et Lot 2 présents sans aucune erreur de débordement
      expect(find.text('Lot 1'), findsOneWidget);
      expect(find.text('Lot 2'), findsOneWidget);

      // Rien devant le Lot 1
      expect(find.textContaining('Prêt pour le Lot 1'), findsNothing);
      expect(find.byType(MascotWidget), findsNothing);

      // Mascotte lectrice uniquement devant le Lot 2, sans conteneur coloré de fond
      expect(find.byType(Lot2MascotReadingWidget), findsOneWidget);
      expect(find.text('Lot 2 · Lecture 📖'), findsOneWidget);
      expect(find.text('Komm, mach hin!'), findsNothing);

      final containerWithAquaBg = find.descendant(
        of: find.byType(Lot2MascotReadingWidget),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).color ==
                  const Color(0xFFB8E6E2),
        ),
      );
      expect(containerWithAquaBg, findsNothing);

      // Clic sur la mascotte arrêtée -> déclenche l'écriture allemande « Komm, mach hin! »
      await tester.tap(find.byType(Lot2MascotReadingWidget));
      await tester.pumpAndSettle();

      expect(find.text('Komm, mach hin!'), findsOneWidget);
    },
  );

  testWidgets(
    'DuoWindingPath masque la mascotte du Lot 2 une fois les Lots 1-3 et l\'Examen du Palier 1 terminés',
    (tester) async {
      MascotWidget.enableAnimations = false;
      tester.view.physicalSize = const Size(440, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DuoWindingPath(
                totalBatches: 6,
                currentBatchIndex: 3,
                maxUnlockedBatch: 3,
                allPhrases: buildPhrases(60),
                userProgress: const {},
                isPalierExamPassed: (p) => p == 1,
                isPalierReadyForExam: (p) => p == 1,
                onSelectLot: (_) {},
                onStartLot: (_) {},
                onOpenExam: (_) {},
                onClaimChest: () {},
                isChestClaimedToday: false,
                isDark: false,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Lot 2'), findsOneWidget);
      expect(find.text('Lot 4'), findsOneWidget);
      expect(find.byType(Lot2MascotReadingWidget), findsNothing);
      expect(find.text('Lot 2 · Lecture 📖'), findsNothing);
    },
  );
}
