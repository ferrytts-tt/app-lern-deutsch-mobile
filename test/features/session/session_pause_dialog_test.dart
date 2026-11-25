import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/mascot_widget.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/transparent_sprite_video.dart';
import 'package:app_lern_deutsch_mobile/features/session/presentation/widgets/session_progress_header.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    MascotWidget.enableAnimations = true;
  });

  testWidgets(
    'Le dialogue "Faire une pause ?" affiche la vidéo de mascotte endormie sans fond à la place de l\'image fixe',
    (tester) async {
      MascotWidget.enableAnimations = false;
      tester.view.physicalSize = const Size(440, 956);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SessionProgressHeader(
              progress: 0.1,
              current: 1,
              total: 10,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Faire une pause ?'), findsOneWidget);
      expect(find.byType(MascotWidget), findsNothing);

      final spriteFinder = find.byType(TransparentSpriteVideo);
      expect(spriteFinder, findsOneWidget);

      final sprite = tester.widget<TransparentSpriteVideo>(spriteFinder);
      expect(
        sprite.sheetAsset,
        'assets/animations/mascot_pause_sleep_sheet.webp',
      );
      expect(sprite.repeat, isTrue);
    },
  );
}
