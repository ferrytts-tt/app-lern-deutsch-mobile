import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_lern_deutsch_mobile/core/services/tts_service.dart';
import 'package:app_lern_deutsch_mobile/core/theme/app_colors.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/duo_streak_widget.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/mascot_widget.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/transparent_sprite_video.dart';
import 'package:app_lern_deutsch_mobile/data/database/app_database.dart';
import 'package:app_lern_deutsch_mobile/domain/models/phrase.dart';
import 'package:app_lern_deutsch_mobile/features/home/presentation/home_screen.dart';
import 'package:app_lern_deutsch_mobile/features/home/presentation/widgets/duo_winding_path.dart';
import 'package:app_lern_deutsch_mobile/features/home/presentation/widgets/lot2_mascot_reading_widget.dart';
import 'package:app_lern_deutsch_mobile/features/home/presentation/widgets/palier2_mascot_garden_widget.dart';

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

      // Mascotte lectrice uniquement devant le Lot 2, sans conteneur coloré de fond, agrandie
      final lot2MascotFinder = find.byType(Lot2MascotReadingWidget);
      expect(lot2MascotFinder, findsOneWidget);
      expect(tester.widget<Lot2MascotReadingWidget>(lot2MascotFinder).width, greaterThanOrEqualTo(220.0));
      final lot2Sprite = tester.widget<TransparentSpriteVideo>(
        find.descendant(
          of: lot2MascotFinder,
          matching: find.byType(TransparentSpriteVideo),
        ),
      );
      expect(lot2Sprite.cols, 4);
      expect(lot2Sprite.rows, 8);
      expect(lot2Sprite.frameCount, 96);
      expect(lot2Sprite.duration, const Duration(milliseconds: 7000));
      expect(lot2Sprite.repeat, isFalse);
      expect(find.text('Lot 2 · Lecture 📖'), findsNothing);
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
      expect(find.text('Lot 5'), findsOneWidget);
      expect(find.byType(Lot2MascotReadingWidget), findsNothing);
      expect(find.text('Lot 2 · Lecture 📖'), findsNothing);

      // Palier 2 actif -> la mascotte jardinière du Palier 2 est visible à droite du Lot 5, sans boucle
      final gardenFinder = find.byType(Palier2MascotGardenWidget);
      expect(gardenFinder, findsOneWidget);
      final gardenWidget = tester.widget<Palier2MascotGardenWidget>(gardenFinder);
      expect(gardenWidget.width, 250.0);
      expect(gardenWidget.height, 156.0);
      final gardenSprite = tester.widget<TransparentSpriteVideo>(
        find.descendant(
          of: gardenFinder,
          matching: find.byType(TransparentSpriteVideo),
        ),
      );
      expect(gardenSprite.repeat, isFalse);
      expect(gardenSprite.showFallbackWhileLoading, isFalse);
      final lot5Rect = tester.getRect(find.text('Lot 5'));
      final gardenRect = tester.getRect(gardenFinder);
      expect(gardenRect.left, greaterThan(lot5Rect.right));
    },
  );

  testWidgets(
    'DuoWindingPath masque la mascotte du Palier 2 avant la fin des Lots 1-3 et de l\'Examen P1',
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
                currentBatchIndex: 2,
                maxUnlockedBatch: 2,
                allPhrases: buildPhrases(60),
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

      expect(find.text('Lot 3'), findsOneWidget);
      expect(find.text('Lot 5'), findsOneWidget);
      expect(find.byType(Lot2MascotReadingWidget), findsOneWidget);
      expect(find.byType(Palier2MascotGardenWidget), findsNothing);
    },
  );

  testWidgets(
    'DuoWindingPath masque la mascotte du Palier 2 une fois l\'Examen du Palier 2 validé',
    (tester) async {
      MascotWidget.enableAnimations = false;
      tester.view.physicalSize = const Size(600, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DuoWindingPath(
                totalBatches: 7,
                currentBatchIndex: 6,
                maxUnlockedBatch: 6,
                allPhrases: buildPhrases(70),
                userProgress: const {},
                isPalierExamPassed: (p) => p <= 2,
                isPalierReadyForExam: (p) => p <= 2,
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

      expect(find.text('Lot 5'), findsOneWidget);
      expect(find.byType(Lot2MascotReadingWidget), findsNothing);
      expect(find.byType(Palier2MascotGardenWidget), findsNothing);
    },
  );

  testWidgets(
    'HomeScreen applique le fond de la vidéo Lot 2 (#8699CC)',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      MascotWidget.enableAnimations = false;
      DuoStreakWidget.enableAnimations = false;
      TtsService.instance.onSpeakForTesting = (text, {bool slow = false, double? rate}) {};

      AppDatabase.useInMemoryStore = true;
      final appDb = AppDatabase.forTesting();
      AppDatabase.setInstanceForTesting(appDb);
      for (int i = 0; i < 15; i++) {
        await appDb.savePhrase(
          Phrase(
            id: 'hp$i',
            theme: 'smalltalk',
            topic: 'salutations',
            deStandard: 'Hallo $i',
            deParle: 'Hallo $i',
            de: 'Hallo $i',
            fr: 'Salut $i',
          ),
        );
      }

      addTearDown(() {
        MascotWidget.enableAnimations = true;
        DuoStreakWidget.enableAnimations = true;
        AppDatabase.useInMemoryStore = false;
        AppDatabase.setInstanceForTesting(null);
      });

      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      // État de chargement initial sur le fond vidéo (#8699CC)
      final loadingScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(loadingScaffold.backgroundColor, const Color(0xFF8699CC));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final loadedScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(loadedScaffold.backgroundColor, const Color(0xFF8699CC));
      expect(find.text('Hoppla !'), findsOneWidget);

      // Ouvre le coffre du jour -> vérifie la vidéo HD et tout l'arrière-plan Teal (#49CBD0)
      final chestFinder = find.text('🎁').first;
      await tester.ensureVisible(chestFinder);
      await tester.tap(chestFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final dialogFinder = find.byKey(const ValueKey('daily_chest_reward_dialog'));
      expect(dialogFinder, findsOneWidget);
      expect(find.text('🎁 Coffre du jour ouvert !'), findsOneWidget);
      expect(
        find.descendant(of: dialogFinder, matching: find.byType(MascotWidget)),
        findsNothing,
      );

      final sprite = tester.widget<TransparentSpriteVideo>(
        find.descendant(
          of: dialogFinder,
          matching: find.byType(TransparentSpriteVideo),
        ),
      );
      expect(sprite.sheetAsset, 'assets/animations/mascot_chest_reward_sheet.webp');
      expect(sprite.extraSheetAssets, const [
        'assets/animations/mascot_chest_reward_sheet_2.webp',
        'assets/animations/mascot_chest_reward_sheet_3.webp',
      ]);
      expect(sprite.fallbackAsset, 'assets/animations/mascot_chest_reward_final.png');
      expect(sprite.cols, 4);
      expect(sprite.rows, 8);
      expect(sprite.frameCount, 96);

      final tealContainer = find.descendant(
        of: dialogFinder,
        matching: find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).color == AppColors.tealBackground,
        ),
      );
      expect(tealContainer, findsOneWidget);
    },
  );
}
