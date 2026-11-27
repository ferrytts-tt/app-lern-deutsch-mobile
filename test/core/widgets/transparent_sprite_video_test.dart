import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/mascot_widget.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/transparent_sprite_video.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    MascotWidget.enableAnimations = true;
    TransparentSpriteVideo.clearCacheForTest();
  });

  test('TransparentSpriteVideo limite le cache GPU aux 3 dernières spritesheets (LRU)', () async {
    TransparentSpriteVideo.clearCacheForTest();

    const sheets = [
      'assets/animations/mascot_master_xp_sheet.webp',
      'assets/animations/mascot_reading_lot2_sheet.webp',
      'assets/animations/mascot_audio_dance_sheet.webp',
      'assets/animations/mascot_summary_sheet.webp',
    ];

    for (final s in sheets) {
      await TransparentSpriteVideo.warmUp(s);
    }

    expect(
      TransparentSpriteVideo.cachedSheetCount,
      TransparentSpriteVideo.maxCachedSheets,
    );
  });

  testWidgets('TransparentSpriteVideo déduplique les frames et ne détruit pas une feuille affichée', (tester) async {
    TransparentSpriteVideo.clearCacheForTest();
    MascotWidget.enableAnimations = true;

    final ctrl = AnimationController(
      vsync: tester,
      duration: const Duration(milliseconds: 8000),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: TransparentSpriteVideo(
              sheetAsset: 'assets/animations/mascot_master_xp_sheet.webp',
              fallbackAsset: 'assets/animations/mascot_master_xp_final.png',
              cols: 12,
              rows: 8,
              frameCount: 96,
              duration: const Duration(milliseconds: 8000),
              width: 192,
              height: 160,
              repeat: false,
              externalController: ctrl,
            ),
          ),
        ),
      ),
    );

    // Laisser _loadSheet décoder la spritesheet
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
    await tester.pump();

    expect(find.byType(CustomPaint), findsWidgets);

    // Précharger 3 autres feuilles pendant que mascot_master_xp est encore montée :
    // le LRU doit évincer les feuilles non montées tout en protégeant mascot_master_xp.
    await tester.runAsync(() async {
      await TransparentSpriteVideo.warmUp('assets/animations/mascot_reading_lot2_sheet.webp');
      await TransparentSpriteVideo.warmUp('assets/animations/mascot_audio_dance_sheet.webp');
      await TransparentSpriteVideo.warmUp('assets/animations/mascot_summary_sheet.webp');
    });
    expect(
      TransparentSpriteVideo.cachedSheetCount,
      TransparentSpriteVideo.maxCachedSheets,
    );
    expect(
      TransparentSpriteVideo.isSheetCached('assets/animations/mascot_master_xp_sheet.webp'),
      isTrue,
    );
    expect(
      TransparentSpriteVideo.isSheetCached('assets/animations/mascot_reading_lot2_sheet.webp'),
      isFalse,
    );

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox.shrink())));
    ctrl.dispose();
    expect(
      TransparentSpriteVideo.cachedSheetCount,
      TransparentSpriteVideo.maxCachedSheets,
    );
  });
}
