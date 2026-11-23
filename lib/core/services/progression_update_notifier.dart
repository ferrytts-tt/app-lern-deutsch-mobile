import 'package:flutter/foundation.dart';

/// Notificateur central réactif qui prévient l'Accueil et les autres écrans
/// dès qu'une séance est achevée, qu'un examen de palier est réussi,
/// ou qu'un statut d'abonnement / achat premium est validé.
class ProgressionUpdateNotifier extends ChangeNotifier {
  static final ProgressionUpdateNotifier instance = ProgressionUpdateNotifier._();
  ProgressionUpdateNotifier._();

  /// Émet un signal de mise à jour immédiate
  void notifyProgressionChanged() {
    notifyListeners();
  }
}
