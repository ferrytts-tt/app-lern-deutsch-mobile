import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_lern_deutsch_mobile/core/theme/app_colors.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/mascot_widget.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/transparent_sprite_video.dart';
import 'package:app_lern_deutsch_mobile/data/database/app_database.dart';
import 'package:app_lern_deutsch_mobile/domain/models/media_content.dart';
import 'package:app_lern_deutsch_mobile/domain/models/phrase.dart';
import 'package:app_lern_deutsch_mobile/features/media/presentation/media_section_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    MascotWidget.enableAnimations = false;
    AppDatabase.useInMemoryStore = true;
  });

  tearDown(() {
    MascotWidget.enableAnimations = true;
    AppDatabase.instance.clearInMemoryStore();
    AppDatabase.useInMemoryStore = false;
  });

  testWidgets(
    'MediaSectionScreen affiche la mascotte dansante agrandie sans fond dans la carte Héro',
    (tester) async {
      const testManifest = MediaManifest(
        version: 1,
        updatedAt: '2026-11-26',
        contents: [],
      );

      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = AppDatabase.instance;
      await db.savePhrase(
        const Phrase(
          id: 'phrase_001',
          de: 'Hallo!',
          ar: 'أهلاً',
          fr: 'Salut !',
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: MediaSectionScreen(initialManifest: testManifest),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Immersion Audio & Musique'), findsOneWidget);
      expect(find.byType(MascotWidget), findsNothing);

      final heroCardFinder = find.byKey(const ValueKey('media_hero_intro_card'));
      expect(heroCardFinder, findsOneWidget);
      final heroDecoration = tester.widget<Container>(heroCardFinder).decoration as BoxDecoration;
      expect(heroDecoration.color, AppColors.lavenderBlue);

      final sprite = tester.widget<TransparentSpriteVideo>(
        find.byType(TransparentSpriteVideo),
      );
      expect(sprite.sheetAsset, 'assets/animations/mascot_audio_dance_sheet.webp');
      expect(sprite.extraSheetAssets, const [
        'assets/animations/mascot_audio_dance_sheet_2.webp',
        'assets/animations/mascot_audio_dance_sheet_3.webp',
      ]);
      expect(sprite.fallbackAsset, 'assets/animations/mascot_audio_dance_final.png');
      expect(sprite.cols, 4);
      expect(sprite.rows, 8);
      expect(sprite.frameCount, 96);
      expect(sprite.repeat, isTrue);
      expect(sprite.width, 136.0);
      expect(sprite.height, 136.0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'MediaHeroIntroHeader s\'adapte sur mobile compact sans débordement',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: MediaHeroIntroHeader(isDark: false),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));

      final sprite = tester.widget<TransparentSpriteVideo>(
        find.byType(TransparentSpriteVideo),
      );
      expect(sprite.width, 110.0);
      expect(sprite.height, 110.0);
      expect(find.text('Immersion Audio & Musique'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
