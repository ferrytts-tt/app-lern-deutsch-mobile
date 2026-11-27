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
  final List<String> extraSheetAssets;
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

  /// Nombre maximal de spritesheets RGBA gardées simultanément en cache LRU
  /// lorsqu'elles ne sont plus affichées.
  static const int maxCachedSheets = 6;

  const TransparentSpriteVideo({
    super.key,
    required this.sheetAsset,
    this.extraSheetAssets = const [],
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

  List<String> get _allSheets =>
      extraSheetAssets.isEmpty ? [sheetAsset] : [sheetAsset, ...extraSheetAssets];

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
  List<ui.Image>? _loadedSheets;
  List<String> _retainedAssets = const [];
  bool _loadFailed = false;
  bool _isCompleted = false;
  bool _precachedFinal = false;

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precachedFinal && !widget.repeat && MascotWidget.enableAnimations) {
      _precachedFinal = true;
      unawaited(
        precacheImage(AssetImage(widget.fallbackAsset), context)
            .catchError((_) {}),
      );
    }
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

    final sheetsChanged = oldWidget.sheetAsset != widget.sheetAsset ||
        !listEquals(oldWidget.extraSheetAssets, widget.extraSheetAssets);

    if (oldWidget.fallbackAsset != widget.fallbackAsset) {
      _precachedFinal = false;
    }

    if (sheetsChanged) {
      _releaseSheets();
      _loadedSheets = null;
      _loadFailed = false;
      _isCompleted = false;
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

    if (!widget.repeat &&
        _loadedSheets != null &&
        _activeController.status == AnimationStatus.completed &&
        !_isCompleted &&
        mounted) {
      // Passe sur la PNG HD sans perte et libère immédiatement la mémoire des planches.
      setState(() => _isCompleted = true);
      _releaseSheets();
    }
  }

  Future<void> _initAndStart() async {
    final requestedSheets = widget._allSheets;
    final decoded = await Future.wait(requestedSheets.map(_loadSheet));
    if (!mounted || !listEquals(widget._allSheets, requestedSheets)) return;

    if (decoded.any((img) => img == null)) {
      setState(() => _loadFailed = true);
      return;
    }

    final sheets = decoded.cast<ui.Image>();
    _retainSheets(requestedSheets);
    setState(() {
      _loadedSheets = sheets;
      _isCompleted = false;
    });

    if (widget.repeat) {
      unawaited(_activeController.repeat());
    } else {
      unawaited(_activeController.forward(from: 0.0));
    }
  }

  void _retainSheets(List<String> assets) {
    if (listEquals(_retainedAssets, assets)) return;
    _releaseSheets();
    _retainedAssets = List<String>.unmodifiable(assets);
    for (final path in assets) {
      _refCounts[path] = (_refCounts[path] ?? 0) + 1;
    }
  }

  void _releaseSheets() {
    if (_retainedAssets.isEmpty) return;
    final prev = _retainedAssets;
    _retainedAssets = const [];
    for (final path in prev) {
      final remaining = (_refCounts[path] ?? 1) - 1;
      if (remaining <= 0) {
        _refCounts.remove(path);
      } else {
        _refCounts[path] = remaining;
      }
    }
    _evictUnusedIfNeeded();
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
    _releaseSheets();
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
    if (!MascotWidget.enableAnimations || _loadFailed || _isCompleted) {
      return Image.asset(
        widget.fallbackAsset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }

    final sheets = _loadedSheets;
    if (sheets == null || sheets.isEmpty) {
      return widget.showFallbackWhileLoading
          ? Image.asset(
              widget.fallbackAsset,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            )
          : const SizedBox.shrink();
    }

    return RepaintBoundary(
      child: CustomPaint(
        size: Size(widget.width, widget.height),
        painter: _SpriteSheetPainter(
          sheets: sheets,
          frameNotifier: _frameNotifier,
          cols: widget.cols,
          rows: widget.rows,
        ),
      ),
    );
  }
}

class _SpriteSheetPainter extends CustomPainter {
  final List<ui.Image> sheets;
  final ValueListenable<int> frameNotifier;
  final int cols;
  final int rows;

  static final Paint _spritePaint = Paint()..filterQuality = FilterQuality.medium;

  _SpriteSheetPainter({
    required this.sheets,
    required this.frameNotifier,
    required this.cols,
    required this.rows,
  }) : super(repaint: frameNotifier);

  @override
  void paint(Canvas canvas, Size size) {
    final framesPerSheet = cols * rows;
    final frameIndex = frameNotifier.value;
    final sheetIdx = (frameIndex ~/ framesPerSheet).clamp(0, sheets.length - 1);
    final localIdx = frameIndex % framesPerSheet;
    final sheet = sheets[sheetIdx];

    final cellW = sheet.width / cols;
    final cellH = sheet.height / rows;
    final col = localIdx % cols;
    final row = localIdx ~/ cols;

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
    return !listEquals(oldDelegate.sheets, sheets) ||
        oldDelegate.frameNotifier != frameNotifier ||
        oldDelegate.cols != cols ||
        oldDelegate.rows != rows;
  }
}
