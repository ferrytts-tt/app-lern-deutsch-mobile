import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/database/app_database.dart';

/// Écran Splash de démarrage immersif :
/// Affiche la vidéo / animation de bienvenue de la mascotte Hoppla (Waving & Blinking)
/// avec "Willkommen Hoppla !", la barre de chargement intégrée,
/// et redirige vers Onboarding (1er lancement) ou Accueil après initialisation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  double _progress = 0.0;
  String _statusText = 'Préparation des leçons...';
  bool _hasCompletedOnboarding = false;
  bool _hasNavigated = false;
  late final DateTime _startTime;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();

    _initializeApp();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    try {
      if (mounted) {
        setState(() {
          _progress = 0.25;
          _statusText = 'Préparation des phrases...';
        });
      }

      await AppDatabase.instance.importPhrasesFromJson();

      if (mounted) {
        setState(() {
          _progress = 0.75;
          _statusText = 'Chargement de votre profil...';
        });
      }

      final prefs = await SharedPreferences.getInstance();
      _hasCompletedOnboarding =
          prefs.getBool(AppConstants.prefHasCompletedOnboarding) ?? false;

      if (mounted) {
        setState(() {
          _progress = 1.0;
          _statusText = 'Willkommen bei Hoppla ! 🇩🇪';
        });
      }

      // Laisser l'animation complète de bienvenue (3.0s) se dérouler
      final elapsed = DateTime.now().difference(_startTime);
      const minDuration = Duration(milliseconds: 3200);
      if (elapsed < minDuration) {
        await Future.delayed(minDuration - elapsed);
      }

      _proceed();
    } catch (e) {
      if (mounted) {
        _proceed();
      }
    }
  }

  void _proceed() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;
    if (_hasCompletedOnboarding) {
      context.go('/home');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.tealBackground, AppColors.paleAqua],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              // 1. Bouton tactile "Passer ➔" en haut à droite
              Positioned(
                top: 12,
                right: 16,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _proceed,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Passer',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 2. Vidéo / Animation de la Mascotte Hoppla (Waving & Blinking)
              Center(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 420,
                      maxHeight: 740,
                    ),
                    child: AspectRatio(
                      aspectRatio: 360 / 640,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Animation WebP fluide (~3x plus légère que GIF)
                            Image.asset(
                              'assets/animations/mascot_welcome.webp',
                              fit: BoxFit.contain,
                              width: double.infinity,
                              height: double.infinity,
                              gaplessPlayback: true,
                            ),

                            // 3. Barre de progression intégrée sur le placeholder inférieur
                            Positioned(
                              bottom: 24,
                              left: 48,
                              right: 48,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    height: 12,
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.88),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.12),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: LinearProgressIndicator(
                                        value: _progress,
                                        backgroundColor: const Color(0xFFE2E8F0),
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                          AppColors.primary, // Jaune vif solaire
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _statusText,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black38,
                                          blurRadius: 6,
                                          offset: Offset(0, 1.5),
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
