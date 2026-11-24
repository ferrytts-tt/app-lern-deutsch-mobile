import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_lern_deutsch_mobile/core/services/tts_service.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/duo_streak_widget.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/mascot_widget.dart';
import 'package:app_lern_deutsch_mobile/data/database/app_database.dart';
import 'package:app_lern_deutsch_mobile/domain/models/phrase.dart';
import 'package:app_lern_deutsch_mobile/domain/models/user_phrase.dart';
import 'package:app_lern_deutsch_mobile/features/home/presentation/home_screen.dart';
import 'package:app_lern_deutsch_mobile/features/home/presentation/widgets/home_bento_action_hub.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase appDb;
  late List<Phrase> testPhrases;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    MascotWidget.enableAnimations = false;
    DuoStreakWidget.enableAnimations = false;
    TtsService.instance.onSpeakForTesting =
        (text, {bool slow = false, double? rate}) {};

    AppDatabase.useInMemoryStore = true;
    appDb = AppDatabase.forTesting();
    AppDatabase.setInstanceForTesting(appDb);

    testPhrases = List.generate(
      30,
      (i) => Phrase(
        id: 'p$i',
        theme: 'smalltalk',
        topic: 'salutations',
        deStandard: 'Phrase $i',
        deParle: 'Phrase $i',
        de: 'Phrase $i',
        fr: 'Phrase $i',
      ),
    );

    for (final phrase in testPhrases) {
      await appDb.savePhrase(phrase);
    }
  });

  tearDown(() async {
    MascotWidget.enableAnimations = true;
    DuoStreakWidget.enableAnimations = true;
    AppDatabase.useInMemoryStore = false;
    AppDatabase.setInstanceForTesting(null);
  });

  testWidgets(
    'Bento Examen & Erreurs: alignement égal en 2 colonnes, pluriels corrects, sans Hoppla Rätsel',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      SharedPreferences.setMockInitialValues({
        'palier_exam_1_passed': false,
        'raetsel_unlocked': true,
      });

      for (int i = 0; i < 10; i++) {
        await appDb.saveProgression(
          UserPhrase(
            userId: 'default_user',
            phraseId: 'p$i',
            level: 1,
            reps: 1,
            lastResult: i == 0 ? false : true,
            lapses: i == 0 ? 1 : 0,
            consecutiveErrors: i == 0 ? 1 : 0,
            dueAt: DateTime.now().add(const Duration(days: 1)),
          ),
        );
      }

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: HomeScreen()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);

      // Hoppla Rätsel ne doit pas apparaître sur la page d'accueil même si débloqué
      expect(find.text('HOPPLA RÄTSEL'), findsNothing);
      expect(find.textContaining('Jouer au Niveau'), findsNothing);

      // Carte Examen (verrouillé 10/30) et Carte Erreurs (singulier "1 erreur")
      expect(find.text('Grand Examen (30 Q)'), findsOneWidget);
      expect(find.text('VERROUILLÉ (10/30)'), findsOneWidget);
      expect(find.text('1 erreur'), findsOneWidget);
      expect(find.text('REFAIRE LES ERREURS (1)'), findsOneWidget);

      // Les deux cartes Bento doivent être côte à côte, de même hauteur et avec boutons alignés
      final palierRect =
          tester.getRect(find.byKey(const Key('bento_palier_exam_card')));
      final srsRect =
          tester.getRect(find.byKey(const Key('bento_repetitions_card')));
      expect(palierRect.right, lessThan(srsRect.left));
      expect(palierRect.height, closeTo(srsRect.height, 0.5));

      final examButtonRect = tester.getRect(find.text('VERROUILLÉ (10/30)'));
      final errorsButtonRect =
          tester.getRect(find.text('REFAIRE LES ERREURS (1)'));
      expect(examButtonRect.center.dy, closeTo(errorsButtonRect.center.dy, 0.5));
    },
  );

  testWidgets(
    'HomeBentoActionHub: responsive empilé (<440px) et 2 colonnes (>=440px) sans overflow en clair & sombre',
    (tester) async {
      final progress = <String, UserPhrase>{
        for (int i = 0; i < 30; i++)
          'p$i': UserPhrase(
            userId: 'default_user',
            phraseId: 'p$i',
            level: 1,
            reps: 1,
            lastResult: i < 2 ? false : true,
            lapses: i < 2 ? 1 : 0,
            consecutiveErrors: i < 2 ? 1 : 0,
            dueAt: DateTime.now().add(const Duration(days: 1)),
          ),
      };

      // 1. Mobile étroit (320px) en mode clair : empilement vertical sans overflow
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: 320,
                  child: HomeBentoActionHub(
                    isDark: false,
                    currentBatchIndex: 2,
                    maxUnlockedBatch: 2,
                    allPhrases: testPhrases,
                    userProgress: progress,
                    isExamPassed: false,
                    lastExamScore: 16,
                    isPalierReadyForExam: true,
                    onOpenExam: () {},
                    onLockedExamTap: () {},
                    onStartRepetitions: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Refaire l\'examen'), findsOneWidget);
      expect(find.text('REFAIRE L\'EXAMEN'), findsOneWidget);
      expect(find.text('2 erreurs'), findsOneWidget);
      expect(find.text('REFAIRE LES ERREURS (2)'), findsOneWidget);

      final narrowExamRect =
          tester.getRect(find.byKey(const Key('bento_palier_exam_card')));
      final narrowSrsRect =
          tester.getRect(find.byKey(const Key('bento_repetitions_card')));
      expect(narrowExamRect.bottom, lessThan(narrowSrsRect.top));

      // 2. Breakpoint exact 440px en mode sombre : 2 colonnes côte à côte, hauteurs identiques
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: 440,
                  child: HomeBentoActionHub(
                    isDark: true,
                    currentBatchIndex: 2,
                    maxUnlockedBatch: 2,
                    allPhrases: testPhrases,
                    userProgress: progress,
                    isExamPassed: false,
                    lastExamScore: 16,
                    isPalierReadyForExam: true,
                    onOpenExam: () {},
                    onLockedExamTap: () {},
                    onStartRepetitions: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      final wideExamRect =
          tester.getRect(find.byKey(const Key('bento_palier_exam_card')));
      final wideSrsRect =
          tester.getRect(find.byKey(const Key('bento_repetitions_card')));
      expect(wideExamRect.right, lessThan(wideSrsRect.left));
      expect(wideExamRect.height, closeTo(wideSrsRect.height, 0.5));
    },
  );

  testWidgets(
    'Bento Examen validé + 0 erreur: affiche Examen validé et Au top',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      SharedPreferences.setMockInitialValues({
        'palier_exam_1_passed': true,
        'palier_exam_1_score': 26,
      });

      for (int i = 0; i < 30; i++) {
        await appDb.saveProgression(
          UserPhrase(
            userId: 'default_user',
            phraseId: 'p$i',
            level: 2,
            reps: 2,
            lastResult: true,
            dueAt: DateTime.now().add(const Duration(days: 3)),
          ),
        );
      }

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: HomeScreen()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text('Examen validé'), findsOneWidget);
      expect(find.text('26/30'), findsOneWidget);
      expect(find.text('REFAIRE L\'EXAMEN'), findsOneWidget);
      expect(find.text('Au top'), findsOneWidget);
      expect(find.text('RÉVISER (10)'), findsOneWidget);
    },
  );
}
