import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/progression_update_notifier.dart';
import '../../core/theme/app_colors.dart';
import '../../data/database/app_database.dart';
import '../raetsel/domain/raetsel_manager.dart';
import '../raetsel/presentation/widgets/raetsel_locked_dialog.dart';

/// Échafaudage principal avec la barre de navigation style Duolingo / Candy Crush :
/// 5 onglets avec pilule active en expansion et icônes dégradées chatoyantes :
/// [Accueil 🏠, Écoute 🎧, Rätsel 🧩🔒, Progrès 📈✨, Réglages 🎛️].
class MainScaffold extends StatefulWidget {
  static bool enableAnimations = true;
  final StatefulNavigationShell navigationShell;

  const MainScaffold({
    super.key,
    required this.navigationShell,
  });

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> with SingleTickerProviderStateMixin {
  final RaetselManager _raetselManager = RaetselManager.instance;
  final AppDatabase _db = AppDatabase.instance;

  bool _isRaetselUnlocked = false;
  int _palier1LearnedCount = 0;
  AnimationController? _pulseController;

  @override
  void initState() {
    super.initState();
    if (MainScaffold.enableAnimations) {
      _pulseController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200),
      )..repeat(reverse: true);
    }

    _checkRaetselStatus();
    _raetselManager.unlockNotifier.addListener(_onUnlockNotifierChanged);
  }

  @override
  void dispose() {
    _raetselManager.unlockNotifier.removeListener(_onUnlockNotifierChanged);
    _pulseController?.dispose();
    super.dispose();
  }

  void _onUnlockNotifierChanged() {
    _checkRaetselStatus();
  }

  Future<void> _checkRaetselStatus() async {
    final unlocked = await _raetselManager.isUnlocked();
    final count = await _raetselManager.getPalier1LearnedCount(_db);
    final justUnlocked = await _raetselManager.checkAndClearJustUnlocked();

    if (mounted) {
      setState(() {
        _isRaetselUnlocked = unlocked;
        _palier1LearnedCount = count;
      });

      if (justUnlocked) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primaryDark,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            content: const Row(
              children: [
                Icon(Icons.extension_rounded, color: Colors.white),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '🎉 Hoppla Rätsel débloqué ! Mots croisés disponibles !',
                    style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
  }

  void _onTap(int index) {
    if (index == 0) {
      ProgressionUpdateNotifier.instance.notifyProgressionChanged();
    }
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  void _onRaetselTap() {
    if (_isRaetselUnlocked) {
      _onTap(2);
    } else {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      RaetselLockedDialog.show(
        context,
        learnedCount: _palier1LearnedCount,
        isDark: isDark,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentIndex = widget.navigationShell.currentIndex;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        body: widget.navigationShell,
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0F172A).withValues(alpha: 0.96)
                : Colors.white.withValues(alpha: 0.98),
            border: Border(
              top: BorderSide(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                width: 1.5,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.3)
                    : const Color(0xFF6366F1).withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // 1. Accueil (Pilule verte pastel avec maison 3D)
                  _PillNavBarItem(
                    label: 'Accueil',
                    isSelected: currentIndex == 0,
                    activeBgColor: isDark
                        ? const Color(0xFF064E3B).withValues(alpha: 0.5)
                        : const Color(0xFFD4F7E7),
                    activeBorderColor: isDark
                        ? const Color(0xFF059669)
                        : const Color(0xFFA7F3D0),
                    activeTextColor: isDark
                        ? const Color(0xFF34D399)
                        : const Color(0xFF065F46),
                    icon: Icons.cottage_rounded,
                    gradientColors: const [Color(0xFF10B981), Color(0xFF059669)],
                    onTap: () => _onTap(0),
                  ),

                  // 2. Écoute (Casque audio avec dégradé bleu/violet/rose chatoyant)
                  _PillNavBarItem(
                    label: 'Écoute',
                    isSelected: currentIndex == 1,
                    activeBgColor: isDark
                        ? const Color(0xFF2E1065).withValues(alpha: 0.5)
                        : const Color(0xFFEDE9FE),
                    activeBorderColor: isDark
                        ? const Color(0xFF7C3AED)
                        : const Color(0xFFDDD6FE),
                    activeTextColor: isDark
                        ? const Color(0xFFA78BFA)
                        : const Color(0xFF5B21B6),
                    icon: Icons.headphones_rounded,
                    gradientColors: const [
                      Color(0xFF3B82F6),
                      Color(0xFF8B5CF6),
                      Color(0xFFEC4899),
                    ],
                    onTap: () => _onTap(1),
                  ),

                  // 3. Rätsel (Mots croisés avec pièce de puzzle dégradée & cadenas d'or)
                  _RaetselPillNavBarItem(
                    isUnlocked: _isRaetselUnlocked,
                    isSelected: currentIndex == 2,
                    pulseController: _pulseController,
                    onTap: _onRaetselTap,
                  ),

                  // 4. Progrès (Courbe analytique montante avec étoile scintillante)
                  _ProgressPillNavBarItem(
                    isSelected: currentIndex == 3,
                    onTap: () => _onTap(3),
                  ),

                  // 5. Réglages (Sliders égaliseur lavande/violet)
                  _PillNavBarItem(
                    label: 'Réglages',
                    isSelected: currentIndex == 4,
                    activeBgColor: isDark
                        ? const Color(0xFF1E1B4B).withValues(alpha: 0.5)
                        : const Color(0xFFF3E8FF),
                    activeBorderColor: isDark
                        ? const Color(0xFF6366F1)
                        : const Color(0xFFE9D5FF),
                    activeTextColor: isDark
                        ? const Color(0xFFC4B5FD)
                        : const Color(0xFF581C87),
                    icon: Icons.tune_rounded,
                    gradientColors: const [Color(0xFF818CF8), Color(0xFF6366F1)],
                    onTap: () => _onTap(4),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Élément de barre de navigation expansible en pilule pastel style Duolingo
class _PillNavBarItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color activeBgColor;
  final Color activeBorderColor;
  final Color activeTextColor;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _PillNavBarItem({
    required this.label,
    required this.isSelected,
    required this.activeBgColor,
    required this.activeBorderColor,
    required this.activeTextColor,
    required this.icon,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: isSelected
              ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8)
              : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? activeBgColor : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            border: isSelected
                ? Border.all(color: activeBorderColor, width: 1.2)
                : null,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: gradientColors.first.withValues(alpha: 0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _GradientIcon(
                icon: icon,
                colors: gradientColors,
                size: isSelected ? 24 : 26,
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                    color: activeTextColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Élément spécial pour l'onglet Hoppla Rätsel (Pièce de puzzle dégradée avec cadenas d'or)
class _RaetselPillNavBarItem extends StatelessWidget {
  final bool isUnlocked;
  final bool isSelected;
  final AnimationController? pulseController;
  final VoidCallback onTap;

  const _RaetselPillNavBarItem({
    required this.isUnlocked,
    required this.isSelected,
    required this.pulseController,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Couleurs dégradées de la pièce de puzzle
    final puzzleGradients = const [
      Color(0xFF8B5CF6),
      Color(0xFFD946EF),
      Color(0xFFEC4899),
    ];

    if (!isUnlocked) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                _GradientIcon(
                  icon: Icons.extension_rounded,
                  colors: puzzleGradients,
                  size: 26,
                ),
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 3,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      size: 11,
                      color: Color(0xFFF59E0B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Débloqué : utilise la pilule rose/magenta pastel
    return _PillNavBarItem(
      label: 'Rätsel',
      isSelected: isSelected,
      activeBgColor: isDark
          ? const Color(0xFF831843).withValues(alpha: 0.45)
          : const Color(0xFFFCE7F3),
      activeBorderColor: isDark
          ? const Color(0xFFDB2777)
          : const Color(0xFFFBCFE8),
      activeTextColor: isDark
          ? const Color(0xFFF472B6)
          : const Color(0xFF831843),
      icon: Icons.extension_rounded,
      gradientColors: puzzleGradients,
      onTap: onTap,
    );
  }
}

/// Élément spécial pour l'onglet Progrès : Courbe montante avec étincelle d'or/rose
class _ProgressPillNavBarItem extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const _ProgressPillNavBarItem({
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chartGradients = const [
      Color(0xFF06B6D4),
      Color(0xFF3B82F6),
      Color(0xFF8B5CF6),
    ];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: isSelected
              ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8)
              : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark
                    ? const Color(0xFF0C4A6E).withValues(alpha: 0.45)
                    : const Color(0xFFE0F2FE))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            border: isSelected
                ? Border.all(
                    color: isDark ? const Color(0xFF0284C7) : const Color(0xFFBAE6FD),
                    width: 1.2,
                  )
                : null,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF0284C7).withValues(alpha: 0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  _GradientIcon(
                    icon: Icons.auto_graph_rounded,
                    colors: chartGradients,
                    size: isSelected ? 24 : 26,
                  ),
                  Positioned(
                    top: -3,
                    right: -4,
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFF59E0B), Color(0xFFEC4899)],
                      ).createShader(bounds),
                      blendMode: BlendMode.srcIn,
                      child: const Icon(
                        Icons.star_rounded,
                        size: 11,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                Text(
                  'Progrès',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                    color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0369A1),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Affiche une icône avec un dégradé vectoriel chatoyant (ShaderMask)
class _GradientIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final List<Color> colors;

  const _GradientIcon({
    required this.icon,
    required this.colors,
    this.size = 26,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ).createShader(bounds),
      blendMode: BlendMode.srcIn,
      child: Icon(
        icon,
        size: size,
        color: Colors.white,
      ),
    );
  }
}
