import 'package:flutter/material.dart';

/// Palette de couleurs officielle de l'application Hoppla !
/// Inspirée directement du personnage mascotte et de son univers 3D :
/// - Teal Background : #49CBD0
/// - Creature Yellow : #FFDC44
/// - Playful Pink : #FF4A8E
/// - Sunset Orange : #FF5E48
/// - Golden Star : #FFAF1B
/// - Bubblegum Pink : #FF9EC2
/// - Lavender-Blue : #8893EB
/// - Pale Aqua : #A1E6EC
class AppColors {
  AppColors._();

  // ── Palette Officielle Mascotte ──────────────────────────────────────────
  static const Color tealBackground = Color(0xFF49CBD0); // Fond Teal #49CBD0
  static const Color creatureYellow = Color(0xFFFFDC44); // Jaune Mascotte #FFDC44
  static const Color playfulPink = Color(0xFFFF4A8E);    // Rose Bonbon #FF4A8E
  static const Color sunsetOrange = Color(0xFFFF5E48);   // Orange Solaire #FF5E48
  static const Color goldenStar = Color(0xFFFFAF1B);     // Étoile Dorée #FFAF1B
  static const Color bubblegumPink = Color(0xFFFF9EC2);  // Rose Pâle #FF9EC2
  static const Color lavenderBlue = Color(0xFF8893EB);   // Bleu Lavande #8893EB
  static const Color lavenderBlueDark = Color(0xFF4F59BE); // Bleu Lavande Foncé #4F59BE
  static const Color paleAqua = Color(0xFFA1E6EC);       // Aqua Pastel #A1E6EC

  // ── Rôles d'interface (Thème Lumineux & Joyeux) ──────────────────────────
  // Creature Yellow : Action principale, boutons énergiques 3D
  static const Color primary = creatureYellow;
  static const Color primaryDark = Color(0xFFE5B800);
  static const Color primaryLight = Color(0xFFFFF7CC);

  // Playful Pink : Action secondaire, dynamisme, bannières
  static const Color secondary = playfulPink;
  static const Color secondaryDark = Color(0xFFD81B60);
  static const Color secondaryLight = bubblegumPink;

  // Sunset Orange : Flamme streak, paliers, énergie
  static const Color accent = sunsetOrange;
  static const Color accentDark = Color(0xFFE03820);
  static const Color accentLight = Color(0xFFFFE5E0);

  // ── Surfaces & Arrière-plans (Mode Sombre retiré : tout est clair et pastel) ──
  static const Color backgroundLight = Color(0xFFF2FBFB); // Voile doux Aqua / Ciel
  static const Color surfaceLight = Color(0xFFFFFFFF);    // Cartes blanches pures
  static const Color textPrimaryLight = Color(0xFF0F172A); // Texte lisible très sombre
  static const Color textSecondaryLight = Color(0xFF475569); // Texte secondaire
  static const Color borderLight = Color(0xFFCCEFEB);    // Bordures subtiles aqua

  // Le mode sombre est supprimé : ces valeurs renvoient au thème clair harmonieux
  static const Color backgroundDark = backgroundLight;
  static const Color surfaceDark = surfaceLight;
  static const Color textPrimaryDark = textPrimaryLight;
  static const Color textSecondaryDark = textSecondaryLight;
  static const Color borderDark = borderLight;

  // ── Erreur Douce (bienveillante) ──────────────────────────────────────────
  static const Color gentleError = Color(0xFFFF7A59);
  static const Color gentleErrorBackground = Color(0xFFFFF1EE);
  static const Color gentleErrorBackgroundDark = Color(0xFFFFF1EE);

  // ── Grammaire & Genres (Articles allemands) ───────────────────────────────
  static const Color articleDer = Color(0xFF2F80ED); // Masculin : Bleu
  static const Color articleDie = Color(0xFFE0A800); // Féminin : Jaune / Or
  static const Color articleDas = Color(0xFF2FA866); // Neutre : Vert menthe

  // Verbes allemands
  static const Color verbColor = sunsetOrange;
  static const Color verbColorDark = sunsetOrange;
  static const Color verbColorLight = Color(0xFFE65100);

  // Typographie & surfaces Arabes
  static const Color arabicPrimaryLight = Color(0xFF0E7490);
  static const Color arabicPrimaryDark = Color(0xFF0E7490);
  static const Color arabicCardBgLight = Color(0xFFF0FDFA);
  static const Color arabicCardBgDark = Color(0xFFF0FDFA);
  static const Color arabicCardBorderLight = Color(0xFF99F6E4);
  static const Color arabicCardBorderDark = Color(0xFF99F6E4);
}
