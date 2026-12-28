import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Service centralisé pour la gestion des publicités Google AdMob (Bannière & Interstitiel).
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  static const String androidBannerAdUnitId =
      'ca-app-pub-9569876027889822/2260650339';
  static const String androidInterstitialAdUnitId =
      'ca-app-pub-9569876027889822/6296310296';

  bool _initialized = false;
  InterstitialAd? _interstitialAd;
  DateTime? _lastInterstitialShownAt;

  bool get isSupported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> initialize() async {
    if (!isSupported || _initialized) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      loadInterstitial();
    } catch (e) {
      debugPrint('[AdService] Erreur initialisation AdMob: $e');
    }
  }

  void loadInterstitial() {
    if (!isSupported || !_initialized) return;
    InterstitialAd.load(
      adUnitId: androidInterstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              loadInterstitial();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _interstitialAd = null;
              loadInterstitial();
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('[AdService] Échec chargement interstitiel: $error');
          _interstitialAd = null;
        },
      ),
    );
  }

  /// Affiche une annonce interstitielle si prête (sauf si [force] est vrai, respecte un délai de 2 min).
  Future<void> showInterstitialIfReady({bool force = false}) async {
    if (!isSupported || _interstitialAd == null) return;
    final now = DateTime.now();
    if (!force &&
        _lastInterstitialShownAt != null &&
        now.difference(_lastInterstitialShownAt!).inSeconds < 120) {
      return;
    }
    _lastInterstitialShownAt = now;
    await _interstitialAd?.show();
  }
}
