import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'mascot_widget.dart';

/// Cache et lecteur vidéo par feuille de sprites WebP à transparence alpha.
///
/// Permet d'afficher des animations issues de vidéos sans fond sur toutes
/// les plateformes (Flutter Web CanvasKit, mobile, desktop) avec un contrôle
/// exact de la lecture unique ou en boucle.
class TransparentSpriteVideo extends StatefulWidget {
  final String sheetAsset;
  final String fallbackAsset;
  final int cols;
  final int rows;
  final int frameCount;
  final Duration duration;
  final double width;
  final double height;
  final bool repeat;
  final bool showFallbackWhileLoading;
  final AnimationController? externalController;

  const TransparentSpriteVideo({
    super.key,
    required this.sheetAsset,
    required this.fallbackAsset,
    required this.cols,
    required this.rows,
    required this.frameCount,
    required this.duration,
    required this.width,
    required this.height,
    this.repeat = false,
    this.showFallbackWhileLoading = true,
    this.externalController,
  });

  @override
  State<TransparentSpriteVideo> createState() => _TransparentSpriteVideoState();
}

class _TransparentSpriteVideoState extends State<TransparentSpriteVideo>
    with SingleTickerProviderStateMixin {
  static final Map<String, ui.Image> _cachedSheets = {};
  static final Map<String, Future<ui.Image?>> _loadingFutures = {};

  AnimationController? _ownedController;
  ui.Image? _sheetImage;
  bool _loadFailed = false;

  AnimationController get _controller =>
      widget.externalController ?? _ownedController!;

  @override
  void initState() {
    super.initState();
    if (widget.externalController == null) {
      _ownedController = AnimationController(
        vsync: this,
        duration: widget.duration,
      );
    }

    if (!MascotWidget.enableAnimations) {
      _controller.value = widget.repeat ? 0.0 : 1.0;
      return;
    }

    _initAndStart();
  }

  Future<void> _initAndStart() async {
    final sheet = await _loadSheet(widget.sheetAsset);
    if (!mounted) return;

    if (sheet == null) {
      setState(() => _loadFailed = true);
      return;
    }

    setState(() => _sheetImage = sheet);

    if (widget.repeat) {
      unawaited(_controller.repeat());
    } else {
      unawaited(_controller.forward(from: 0.0));
    }
  }

  static Future<ui.Image?> _loadSheet(String assetPath) {
    final cached = _cachedSheets[assetPath];
    if (cached != null) return Future.value(cached);
    return _loadingFutures[assetPath] ??= _decodeSheet(assetPath);
  }

  static Future<ui.Image?> _decodeSheet(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      _cachedSheets[assetPath] = frame.image;
      return frame.image;
    } catch (_) {
      _loadingFutures.remove(assetPath);
      return null;
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: _buildVisual(),
    );
  }

  Widget _buildVisual() {
    if (!MascotWidget.enableAnimations || _loadFailed) {
      return Image.asset(
        widget.fallbackAsset,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }

    final sheet = _sheetImage;
    if (sheet == null) {
      return widget.showFallbackWhileLoading
          ? Image.asset(
              widget.fallbackAsset,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            )
          : const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final frameIndex =
            (_controller.value * (widget.frameCount - 1)).round().clamp(
              0,
              widget.frameCount - 1,
            );
        return CustomPaint(
          size: Size(widget.width, widget.height),
          painter: _SpriteSheetPainter(
            sheet: sheet,
            frameIndex: frameIndex,
            cols: widget.cols,
            rows: widget.rows,
          ),
        );
      },
    );
  }
}

class _SpriteSheetPainter extends CustomPainter {
  final ui.Image sheet;
  final int frameIndex;
  final int cols;
  final int rows;

  const _SpriteSheetPainter({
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

    // Légère marge intérieure pour éviter tout bavage inter-cellules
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
  bool shouldRepaint(_SpriteSheetPainter oldDelegate) {
    return oldDelegate.sheet != sheet || oldDelegate.frameIndex != frameIndex;
  }
}
