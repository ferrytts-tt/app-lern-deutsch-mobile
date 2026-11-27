import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'mascot_widget.dart';

/// Cache et lecteur vidéo par feuille de sprites WebP à transparence alpha.
///
/// Permet d'afficher des animations issues de vidéos sans fond sur toutes
/// les plateformes (Flutter Web CanvasKit, mobile, desktop) avec un contrôle
/// exact de la lecture unique ou en boucle, cache LRU borné et déduplication
/// des repaints au rythme réel des frames vidéo.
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

  /// Nombre maximal de spritesheets RGBA (~10-15 Mo VRAM chacune) gardées
  /// simultanément en cache lorsqu'elles ne sont plus affichées.
  static const int maxCachedSheets = 3;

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

  /// Précharge une spritesheet en arrière-plan pour éviter toute micro-saccade
  /// à l'ouverture d'un bandeau (ex. FeedbackSheet).
  static Future<void> warmUp(String assetPath) =>
      _TransparentSpriteVideoState._loadSheet(assetPath);

  @visibleForTesting
  static int get cachedSheetCount =>
      _TransparentSpriteVideoState._cachedSheets.length;

  @visibleForTesting
  static bool isSheetCached(String assetPath) =>
      _TransparentSpriteVideoState._cachedSheets.containsKey(assetPath);

  @visibleForTesting
  static void clearCacheForTest() {
    for (final img in _TransparentSpriteVideoState._cachedSheets.values) {
      img.dispose();
    }
    _TransparentSpriteVideoState._cachedSheets.clear();
    _TransparentSpriteVideoState._loadingFutures.clear();
    _TransparentSpriteVideoState._refCounts.clear();
  }

  @override
  State<TransparentSpriteVideo> createState() => _TransparentSpriteVideoState();
}

class _TransparentSpriteVideoState extends State<TransparentSpriteVideo>
    with SingleTickerProviderStateMixin {
  static final Map<String, ui.Image> _cachedSheets = {};
  static final Map<String, Future<ui.Image?>> _loadingFutures = {};
  static final Map<String, int> _refCounts = {};

  AnimationController? _ownedController;
  late AnimationController _activeController;
  final ValueNotifier<int> _frameNotifier = ValueNotifier<int>(0);
  ui.Image? _sheetImage;
  String? _retainedAsset;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    if (widget.externalController == null) {
      _ownedController = AnimationController(
        vsync: this,
        duration: widget.duration,
      );
    }
    _activeController = widget.externalController ?? _ownedController!;
    _activeController.addListener(_onControllerTick);

    if (!MascotWidget.enableAnimations) {
      _activeController.value = widget.repeat ? 0.0 : 1.0;
      _onControllerTick();
      return;
    }

    _initAndStart();
  }

  @override
  void didUpdateWidget(covariant TransparentSpriteVideo oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.externalController != widget.externalController) {
      _activeController.removeListener(_onControllerTick);
      if (oldWidget.externalController == null &&
          widget.externalController != null) {
        _ownedController?.dispose();
        _ownedController = null;
      } else if (oldWidget.externalController != null &&
          widget.externalController == null) {
        _ownedController = AnimationController(
          vsync: this,
          duration: widget.duration,
        );
      }
      _activeController = widget.externalController ?? _ownedController!;
      _activeController.addListener(_onControllerTick);
    } else if (oldWidget.duration != widget.duration &&
        _ownedController != null) {
      _ownedController!.duration = widget.duration;
    }

    if (oldWidget.sheetAsset != widget.sheetAsset) {
      _releaseSheet();
      _sheetImage = null;
      _loadFailed = false;
      _frameNotifier.value = 0;
      if (MascotWidget.enableAnimations) {
        _initAndStart();
      }
    } else {
      _onControllerTick();
    }
  }

  void _onControllerTick() {
    final maxIdx = widget.frameCount - 1;
    if (maxIdx <= 0) return;
    final nextFrame = (_activeController.value * maxIdx).round().clamp(0, maxIdx);
    if (nextFrame != _frameNotifier.value) {
      _frameNotifier.value = nextFrame;
    }
  }

  Future<void> _initAndStart() async {
    final requestedAsset = widget.sheetAsset;
    final sheet = await _loadSheet(requestedAsset);
    if (!mounted || widget.sheetAsset != requestedAsset) return;

    if (sheet == null) {
      setState(() => _loadFailed = true);
      return;
    }

    _retainSheet(requestedAsset);
    setState(() => _sheetImage = sheet);

    if (widget.repeat) {
      unawaited(_activeController.repeat());
    } else {
      unawaited(_activeController.forward(from: 0.0));
    }
  }

  void _retainSheet(String assetPath) {
    if (_retainedAsset == assetPath) return;
    _releaseSheet();
    _retainedAsset = assetPath;
    _refCounts[assetPath] = (_refCounts[assetPath] ?? 0) + 1;
  }

  void _releaseSheet() {
    final assetPath = _retainedAsset;
    if (assetPath == null) return;
    _retainedAsset = null;
    final remaining = (_refCounts[assetPath] ?? 1) - 1;
    if (remaining <= 0) {
      _refCounts.remove(assetPath);
      _evictUnusedIfNeeded();
    } else {
      _refCounts[assetPath] = remaining;
    }
  }

  static Future<ui.Image?> _loadSheet(String assetPath) {
    final cached = _cachedSheets[assetPath];
    if (cached != null) {
      // Met à jour la récence LRU sans réallouer la texture.
      _cachedSheets.remove(assetPath);
      _cachedSheets[assetPath] = cached;
      return Future.value(cached);
    }
    return _loadingFutures[assetPath] ??= _decodeSheet(assetPath);
  }

  static Future<ui.Image?> _decodeSheet(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      codec.dispose();
      _cachedSheets.remove(assetPath);
      _cachedSheets[assetPath] = frame.image;
      _evictUnusedIfNeeded(protectKey: assetPath);
      return frame.image;
    } catch (_) {
      return null;
    } finally {
      _loadingFutures.remove(assetPath);
    }
  }

  static void _evictUnusedIfNeeded({String? protectKey}) {
    if (_cachedSheets.length <= TransparentSpriteVideo.maxCachedSheets) return;
    final keys = _cachedSheets.keys.toList();
    for (final key in keys) {
      if (_cachedSheets.length <= TransparentSpriteVideo.maxCachedSheets) break;
      if (key == protectKey) continue;
      if ((_refCounts[key] ?? 0) > 0) continue;
      final evicted = _cachedSheets.remove(key);
      evicted?.dispose();
    }
  }

  @override
  void dispose() {
    _activeController.removeListener(_onControllerTick);
    _ownedController?.dispose();
    _frameNotifier.dispose();
    _releaseSheet();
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

    return RepaintBoundary(
      child: CustomPaint(
        size: Size(widget.width, widget.height),
        painter: _SpriteSheetPainter(
          sheet: sheet,
          frameNotifier: _frameNotifier,
          cols: widget.cols,
          rows: widget.rows,
        ),
      ),
    );
  }
}

class _SpriteSheetPainter extends CustomPainter {
  final ui.Image sheet;
  final ValueListenable<int> frameNotifier;
  final int cols;
  final int rows;

  static final Paint _spritePaint = Paint()..filterQuality = FilterQuality.medium;

  _SpriteSheetPainter({
    required this.sheet,
    required this.frameNotifier,
    required this.cols,
    required this.rows,
  }) : super(repaint: frameNotifier);

  @override
  void paint(Canvas canvas, Size size) {
    final frameIndex = frameNotifier.value;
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

    canvas.drawImageRect(sheet, src, dst, _spritePaint);
  }

  @override
  bool shouldRepaint(_SpriteSheetPainter oldDelegate) {
    return oldDelegate.sheet != sheet ||
        oldDelegate.frameNotifier != frameNotifier ||
        oldDelegate.cols != cols ||
        oldDelegate.rows != rows;
  }
}
