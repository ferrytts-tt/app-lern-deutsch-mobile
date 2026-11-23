import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Carte standardisée Deutsch Fast / Hoppla avec coins généreux (22-26px),
/// bordures pastel / iridescentes optionnelles et ombres douces ambiantes.
class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final double borderWidth;
  final Gradient? borderGradient;
  final Gradient? backgroundGradient;
  final List<BoxShadow>? customShadow;

  const CustomCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 22,
    this.borderWidth = 1.2,
    this.borderGradient,
    this.backgroundGradient,
    this.customShadow,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = backgroundColor ??
        (isDark ? AppColors.surfaceDark : AppColors.surfaceLight);
    final border = borderColor ??
        (isDark ? AppColors.borderDark : AppColors.borderLight);

    final defaultShadow = [
      if (!isDark)
        BoxShadow(
          color: const Color(0xFF64748B).withValues(alpha: 0.08),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
    ];

    Widget cardContent;

    if (borderGradient != null) {
      cardContent = Container(
        decoration: BoxDecoration(
          gradient: borderGradient,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: customShadow ?? defaultShadow,
        ),
        padding: EdgeInsets.all(borderWidth),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: backgroundGradient == null ? bg : null,
            gradient: backgroundGradient,
            borderRadius: BorderRadius.circular(borderRadius - borderWidth),
          ),
          child: child,
        ),
      );
    } else {
      cardContent = Container(
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundGradient == null ? bg : null,
          gradient: backgroundGradient,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: border, width: borderWidth),
          boxShadow: customShadow ?? defaultShadow,
        ),
        child: child,
      );
    }

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}
