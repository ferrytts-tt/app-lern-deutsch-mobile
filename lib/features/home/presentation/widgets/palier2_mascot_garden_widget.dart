import 'package:flutter/material.dart';
import '../../../../core/widgets/transparent_sprite_video.dart';

/// Mascotte jardinière du Palier 2 (Lots 4, 5 et 6) placée à droite du Lot 5 :
/// - Vidéo transparente sans arrière-plan (plante fanée arrosée par Hoppla puis floraison).
/// - Lecture unique (sans boucle) dès le déblocage du Palier 2 après l'Examen P1,
///   puis reste posée calmement tant que le Palier 2 n'est pas validé.
class Palier2MascotGardenWidget extends StatelessWidget {
  final double width;
  final double height;

  const Palier2MascotGardenWidget({
    super.key,
    this.width = 250,
    this.height = 156,
  });

  @override
  Widget build(BuildContext context) {
    return TransparentSpriteVideo(
      sheetAsset: 'assets/animations/mascot_palier2_garden_sheet.webp',
      extraSheetAssets: const [
        'assets/animations/mascot_palier2_garden_sheet_2.webp',
        'assets/animations/mascot_palier2_garden_sheet_3.webp',
      ],
      fallbackAsset: 'assets/animations/mascot_palier2_garden_final.png',
      cols: 4,
      rows: 8,
      frameCount: 96,
      duration: const Duration(milliseconds: 8000),
      width: width,
      height: height,
      repeat: false,
      showFallbackWhileLoading: false,
    );
  }
}
