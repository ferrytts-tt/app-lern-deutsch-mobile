import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Boîte / Case d'affichage pour les vidéos ou animations de la mascotte.
/// Conçue pour épouser exactement la couleur d'arrière-plan de la vidéo
/// (par défaut Teal Background #49CBD0 ou toute autre couleur de la palette),
/// garantissant une fusion parfaite à 100 % sans aucune coupure ni démarcation visuelle.
class MascotBox extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final double? width;
  final double? height;
  final double maxWidth;
  final double maxHeight;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool showShadow;
  final Border? border;

  const MascotBox({
    super.key,
    required this.child,
    this.backgroundColor = AppColors.tealBackground,
    this.width,
    this.height,
    this.maxWidth = 360,
    this.maxHeight = 260,
    this.borderRadius,
    this.padding,
    this.margin,
    this.showShadow = true,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius ?? BorderRadius.circular(24);

    return Container(
      width: width,
      height: height,
      margin: margin,
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: effectiveRadius,
        border: border ??
            Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.5,
            ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: backgroundColor.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: effectiveRadius,
        child: Container(
          color: backgroundColor,
          padding: padding ?? const EdgeInsets.all(8),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}
