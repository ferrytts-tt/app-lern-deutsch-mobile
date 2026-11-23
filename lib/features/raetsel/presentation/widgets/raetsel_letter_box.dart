import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Case individuelle d'une lettre dans Hoppla Rätsel (format Crostic).
/// Tuile 3D tactile style Scrabble / Duolingo avec relief physique,
/// surbrillance synchronisée et animation d'enfoncement au tap.
class RaetselLetterBox extends StatelessWidget {
  final String char; // Lettre saisie ou vide
  final int? letterNumber; // Numéro attribué (ex: 7)
  final bool isSelected; // Est-ce la case active en cours de frappe
  final bool isSharedHighlighted; // Partage le même numéro que la case active
  final bool isLocked; // Mot résolu et verrouillé en vert
  final VoidCallback? onTap;
  final double width;
  final double height;
  final bool isDark;

  const RaetselLetterBox({
    super.key,
    required this.char,
    required this.letterNumber,
    this.isSelected = false,
    this.isSharedHighlighted = false,
    this.isLocked = false,
    this.onTap,
    this.width = 32,
    this.height = 44,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    // Calcul des couleurs selon l'état
    final Color bgColor;
    final Color borderColor;
    final Color shadowColor;
    final Color textColor;
    final Color numberColor;

    if (isLocked) {
      // Verrouillé en vert Duolingo (mot trouvé !)
      bgColor = const Color(0xFF58CC02);
      borderColor = const Color(0xFF46A302);
      shadowColor = const Color(0xFF337701);
      textColor = Colors.white;
      numberColor = Colors.white.withValues(alpha: 0.85);
    } else if (isSelected) {
      // Case active en cours de saisie
      bgColor = isDark ? const Color(0xFF133E2B) : const Color(0xFFD7FFB8);
      borderColor = const Color(0xFF58CC02);
      shadowColor = const Color(0xFF46A302);
      textColor = isDark ? Colors.white : const Color(0xFF15803D);
      numberColor = const Color(0xFF58CC02);
    } else if (isSharedHighlighted) {
      // Même numéro que la case sélectionnée (surbrillance jaune ambrée)
      bgColor = isDark ? const Color(0xFF3B280E) : const Color(0xFFFEF3C7);
      borderColor = const Color(0xFFF59E0B);
      shadowColor = const Color(0xFFB45309);
      textColor = isDark ? Colors.white : const Color(0xFF92400E);
      numberColor = const Color(0xFFD97706);
    } else {
      // État normal
      bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
      borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
      shadowColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1);
      textColor = isDark ? Colors.white : const Color(0xFF0F172A);
      numberColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    }

    final depth = isSelected ? 1.5 : 3.0;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap?.call();
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        width: width,
        height: height,
        margin: EdgeInsets.only(
          left: 1.5,
          right: 1.5,
          top: isSelected ? depth : 1.5,
          bottom: isSelected ? 1.5 : depth,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2.0 : (isSharedHighlighted ? 1.6 : 1.2),
          ),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              offset: Offset(0, isSelected ? 1.0 : depth),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Lettre
            Expanded(
              child: Center(
                child: Text(
                  char.toUpperCase(),
                  style: TextStyle(
                    fontSize: width > 34 ? 17 : 14.5,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),

            // Numéro Crostic d'association
            if (letterNumber != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 2.5),
                child: Text(
                  '$letterNumber',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: numberColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
