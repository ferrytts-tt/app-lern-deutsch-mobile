import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/flying_rewards_overlay.dart';
import '../../../../core/widgets/mascot_widget.dart';

/// Mascotte lectrice animée devant le Lot 2, sans aucun fond :
/// - Affiche la vidéo de la mascotte qui marche et lit avec ses lunettes
///   sur fond 100 % transparent (aucun rectangle ni couleur de fond vidéo).
/// - Démarre la marche à la frame 0 dès le chargement complet du sprite WebP.
/// - Ne se répète jamais (lecture unique de 84 frames à 24 fps = 3,5 s).
/// - À la fin de l'animation, reste figée calmement à sa place devant le Lot 2.
/// - Un tap fait jaillir des étoiles dorées et rejoue l'entrée si souhaité.
class Lot2MascotReadingWidget extends StatefulWidget {
  final double width;
  final double height;
  final bool showSpeechBubble;
  final String speechText;

  const Lot2MascotReadingWidget({
    super.key,
    this.width = 168,
    this.height = 106,
    this.showSpeechBubble = true,
    this.speechText = 'Lot 2 · Lecture 📖',
  });

  @override
  State<Lot2MascotReadingWidget> createState() =>
      _Lot2MascotReadingWidgetState();
}

class _Lot2MascotReadingWidgetState extends State<Lot2MascotReadingWidget>
    with SingleTickerProviderStateMixin {
  static const int _frameCount = 84;
  static const int _cols = 8;
  static const int _rows = 11;
  static const String _sheetAsset =
      'assets/animations/mascot_reading_lot2_sheet.webp';
  static const String _finalAsset =
      'assets/animations/mascot_reading_lot2_final.png';

  static ui.Image? _cachedSheet;
  static Future<ui.Image?>? _loadingFuture;

  late final AnimationController _controller;
  ui.Image? _sheetImage;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );

    if (!MascotWidget.enableAnimations) {
      _controller.value = 1.0;
      return;
    }

    _initAndPlayOnce();
  }

  Future<void> _initAndPlayOnce() async {
    final sheet = await _loadSpriteSheet();
    if (!mounted) return;

    if (sheet == null) {
      setState(() => _loadFailed = true);
      return;
    }

    setState(() {
      _sheetImage = sheet;
    });
    // Joue une seule fois de frame 0 -> 83 puis s'arrête définitivement sur place
    unawaited(_controller.forward(from: 0.0));
  }

  static Future<ui.Image?> _loadSpriteSheet() {
    if (_cachedSheet != null) {
      return Future.value(_cachedSheet);
    }
    return _loadingFuture ??= _decodeSpriteSheet();
  }

  static Future<ui.Image?> _decodeSpriteSheet() async {
    try {
      final data = await rootBundle.load(_sheetAsset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      _cachedSheet = frame.image;
      return _cachedSheet;
    } catch (_) {
      _loadingFuture = null;
      return null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    final box = context.findRenderObject() as RenderBox?;
    final pos = box?.localToGlobal(Offset.zero) ?? const Offset(150, 300);
    FlyingRewards.spawn(
      context: context,
      from: pos + Offset(widget.width * 0.65, widget.height * 0.5),
      to: const Offset(310, 48),
      count: 5,
      color: AppColors.goldenStar,
      icon: Icons.auto_awesome_rounded,
    );

    if (_sheetImage != null &&
        MascotWidget.enableAnimations &&
        _controller.isCompleted) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.translucent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (widget.showSpeechBubble) ...[
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.lavenderBlue.withValues(alpha: 0.5),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.lavenderBlue.withValues(alpha: 0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_stories_rounded,
                      size: 12,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.speechText,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 2),
          ],
          SizedBox(
            width: widget.width,
            height: widget.height,
            child: _buildMascotVisual(),
          ),
        ],
      ),
    );
  }

  Widget _buildMascotVisual() {
    if (!MascotWidget.enableAnimations || _loadFailed) {
      return Image.asset(
        _finalAsset,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }

    final sheet = _sheetImage;
    if (sheet == null) {
      // Garde l'espace transparent jusqu'à ce que la frame 0 soit prête à marcher
      return const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final frameIndex =
            (_controller.value * (_frameCount - 1)).round().clamp(
              0,
              _frameCount - 1,
            );
        return CustomPaint(
          size: Size(widget.width, widget.height),
          painter: _SpriteFramePainter(
            sheet: sheet,
            frameIndex: frameIndex,
            cols: _cols,
            rows: _rows,
          ),
        );
      },
    );
  }
}

class _SpriteFramePainter extends CustomPainter {
  final ui.Image sheet;
  final int frameIndex;
  final int cols;
  final int rows;

  const _SpriteFramePainter({
    required this.sheet,
    required this.frameIndex,
    required this.cols,
    required this.rows,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = sheet.width / cols;
    final cellH = sheet.height / rows;
    final col = frameIndex % cols;
    final row = frameIndex ~/ cols;

    // Légère marge intérieure de 0,25 px pour éviter tout bavage inter-cellules
    final src = Rect.fromLTWH(
      col * cellW + 0.25,
      row * cellH + 0.25,
      cellW - 0.5,
      cellH - 0.5,
    );

    final fitted = applyBoxFit(BoxFit.contain, Size(cellW, cellH), size);
    final dst = Alignment.center.inscribe(fitted.destination, Offset.zero & size);

    final paint = Paint()..filterQuality = FilterQuality.high;
    canvas.drawImageRect(sheet, src, dst, paint);
  }

  @override
  bool shouldRepaint(_SpriteFramePainter oldDelegate) {
    return oldDelegate.sheet != sheet || oldDelegate.frameIndex != frameIndex;
  }
}
