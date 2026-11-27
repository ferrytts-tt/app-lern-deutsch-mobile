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

  test('TransparentSpriteVideo limite le cache GPU selon maxCachedSheets (LRU)', () async {
    TransparentSpriteVideo.clearCacheForTest();

    const sheets = [
      'assets/animations/mascot_master_xp_sheet.webp',
      'assets/animations/mascot_master_xp_sheet_2.webp',
      'assets/animations/mascot_master_xp_sheet_3.webp',
      'assets/animations/mascot_reading_lot2_sheet.webp',
      'assets/animations/mascot_reading_lot2_sheet_2.webp',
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
    expect(
      TransparentSpriteVideo.isSheetCached('assets/animations/mascot_master_xp_sheet.webp'),
      isFalse,
    );
    expect(
      TransparentSpriteVideo.isSheetCached('assets/animations/mascot_summary_sheet.webp'),
      isTrue,
    );
  });

  testWidgets('TransparentSpriteVideo multi-planches HD protège les feuilles actives et bascule sur PNG final', (tester) async {
    TransparentSpriteVideo.clearCacheForTest();
    MascotWidget.enableAnimations = true;

    final ctrl = AnimationController(
      vsync: tester,
      duration: const Duration(milliseconds: 7300),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: TransparentSpriteVideo(
              sheetAsset: 'assets/animations/mascot_master_xp_sheet.webp',
              extraSheetAssets: const [
                'assets/animations/mascot_master_xp_sheet_2.webp',
                'assets/animations/mascot_master_xp_sheet_3.webp',
              ],
              fallbackAsset: 'assets/animations/mascot_master_xp_final.png',
              cols: 4,
              rows: 8,
              frameCount: 96,
              duration: const Duration(milliseconds: 7300),
              width: 192,
              height: 160,
              repeat: false,
              externalController: ctrl,
            ),
          ),
        ),
      ),
    );

    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();

    expect(find.byType(CustomPaint), findsWidgets);

    // Précharger 4 autres feuilles pendant que les 3 planches master_xp sont montées :
    // les 3 planches actives restent protégées par refCount > 0 (maxCachedSheets = 6).
    await tester.runAsync(() async {
      await TransparentSpriteVideo.warmUp('assets/animations/mascot_reading_lot2_sheet.webp');
      await TransparentSpriteVideo.warmUp('assets/animations/mascot_audio_dance_sheet.webp');
      await TransparentSpriteVideo.warmUp('assets/animations/mascot_summary_sheet.webp');
      await TransparentSpriteVideo.warmUp('assets/animations/mascot_pause_sleep_sheet.webp');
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
      TransparentSpriteVideo.isSheetCached('assets/animations/mascot_master_xp_sheet_3.webp'),
      isTrue,
    );

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox.shrink())));
    ctrl.dispose();
    expect(
      TransparentSpriteVideo.cachedSheetCount,
      lessThanOrEqualTo(TransparentSpriteVideo.maxCachedSheets),
    );
  });
}
