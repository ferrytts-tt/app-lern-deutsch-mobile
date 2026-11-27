import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/mascot_widget.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/transparent_sprite_video.dart';
import 'package:app_lern_deutsch_mobile/features/session/presentation/widgets/session_summary_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    MascotWidget.enableAnimations = true;
  });

  testWidgets(
    'SessionSummaryCard affiche la vidéo transparente agrandie de la mascotte sans fond (écran large & mobile compact)',
    (tester) async {
      MascotWidget.enableAnimations = false;

      // 1. Format large (desktop / tablette >= 420px) : 210x210
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SessionSummaryCard(
              reviewedCount: 0,
              newCount: 10,
              elapsedMinutes: 4,
              successRate: 100,
              streakDays: 2,
              selectedFeedback: null,
              onSelectFeedback: (_) {},
              onFinish: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Séance terminée ! 🎉'), findsOneWidget);
      expect(find.byType(MascotWidget), findsNothing);

      final spriteLarge = tester.widget<TransparentSpriteVideo>(
        find.byType(TransparentSpriteVideo),
      );
      expect(spriteLarge.sheetAsset, 'assets/animations/mascot_summary_sheet.webp');
      expect(spriteLarge.extraSheetAssets, const [
        'assets/animations/mascot_summary_sheet_2.webp',
        'assets/animations/mascot_summary_sheet_3.webp',
        'assets/animations/mascot_summary_sheet_4.webp',
      ]);
      expect(spriteLarge.fallbackAsset, 'assets/animations/mascot_summary_final.png');
      expect(spriteLarge.cols, 4);
      expect(spriteLarge.rows, 6);
      expect(spriteLarge.frameCount, 96);
      expect(spriteLarge.repeat, isTrue);
      expect(spriteLarge.width, 210.0);
      expect(spriteLarge.height, 210.0);
      expect(tester.takeException(), isNull);

      // 2. Mobile compact (360px) : 176x176 sans débordement
      tester.view.physicalSize = const Size(360, 900);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final spriteCompact = tester.widget<TransparentSpriteVideo>(
        find.byType(TransparentSpriteVideo),
      );
      expect(spriteCompact.width, 176.0);
      expect(spriteCompact.height, 176.0);
      expect(tester.takeException(), isNull);
    },
  );
}
