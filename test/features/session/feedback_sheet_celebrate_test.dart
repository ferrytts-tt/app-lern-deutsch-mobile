import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/mascot_widget.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/transparent_sprite_video.dart';
import 'package:app_lern_deutsch_mobile/domain/models/phrase.dart';
import 'package:app_lern_deutsch_mobile/features/session/presentation/widgets/exercises/feedback_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    MascotWidget.enableAnimations = true;
  });

  const samplePhrase = Phrase(
    id: 'test_ohren',
    theme: 'Travail & Bureau',
    deStandard: 'Ich habe heute echt viel um die Ohren.',
    deParle: 'Ich hab heute echt viel um die Ohren.',
    fr: 'J\'en ai par-dessus la tête aujourd\'hui.',
    ar: 'عندي اليوم أشغال كثيرة جداً',
  );

  testWidgets(
    'FeedbackSheet affiche la vidéo transparente agrandie sans fond lors d\'une bonne réponse (écran large & mobile compact)',
    (tester) async {
      MascotWidget.enableAnimations = false;

      // 1. Test format large (>= 420px) : taille 136x136
      tester.view.physicalSize = const Size(520, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: FeedbackSheet(
                isSuccess: true,
                phrase: samplePhrase,
                onContinue: () {},
                onPlayAudio: () {},
                onClose: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Excellent ! ✨'), findsOneWidget);
      expect(find.byType(MascotWidget), findsNothing);

      final spriteLarge = tester.widget<TransparentSpriteVideo>(
        find.byType(TransparentSpriteVideo),
      );
      expect(
        spriteLarge.sheetAsset,
        'assets/animations/mascot_celebrate_sheet.webp',
      );
      expect(spriteLarge.width, 136.0);
      expect(spriteLarge.height, 136.0);

      // 2. Test mobile compact (360px) sans débordement : taille 114x114
      tester.view.physicalSize = const Size(360, 800);
      await tester.pumpAndSettle();

      final spriteCompact = tester.widget<TransparentSpriteVideo>(
        find.byType(TransparentSpriteVideo),
      );
      expect(spriteCompact.width, 114.0);
      expect(spriteCompact.height, 114.0);
    },
  );

  testWidgets(
    'FeedbackSheet affiche la vidéo transparente agrandie sans fond lors d\'une mauvaise réponse',
    (tester) async {
      MascotWidget.enableAnimations = false;
      tester.view.physicalSize = const Size(520, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: FeedbackSheet(
                isSuccess: false,
                phrase: samplePhrase,
                onContinue: () {},
                onPlayAudio: () {},
                onClose: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bonne réponse :'), findsOneWidget);
      expect(find.byType(MascotWidget), findsNothing);

      final sadSprite = tester.widget<TransparentSpriteVideo>(
        find.byType(TransparentSpriteVideo),
      );
      expect(sadSprite.sheetAsset, 'assets/animations/mascot_sad_sheet.webp');
      expect(sadSprite.repeat, isTrue);
      expect(sadSprite.width, 136.0);
      expect(sadSprite.height, 136.0);
    },
  );
}
