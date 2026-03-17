import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  BannerAd? bannerAd;
  InterstitialAd? interstitialAd;
  bool _isBannerLoaded = false;
  bool _isInterstitialLoaded = false;

  bool get isBannerLoaded => _isBannerLoaded;

  // Test reklam ID'leri — yayınlamadan önce gerçek ID'lerle değiştir
  static const _bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const _interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  Future<void> init() async {
    await MobileAds.instance.initialize();
  }

  // --- Banner Reklam ---

  void loadBanner({required Function() onLoaded}) {
    bannerAd = BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          _isBannerLoaded = true;
          onLoaded();
        },
        onAdFailedToLoad: (ad, error) {
          _isBannerLoaded = false;
          ad.dispose();
        },
      ),
    )..load();
  }

  // --- Interstitial Reklam (quiz bitişinde) ---

  void loadInterstitial() {
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          interstitialAd = ad;
          _isInterstitialLoaded = true;
        },
        onAdFailedToLoad: (_) {
          _isInterstitialLoaded = false;
        },
      ),
    );
  }

  void showInterstitial() {
    if (_isInterstitialLoaded && interstitialAd != null) {
      interstitialAd!.show();
      interstitialAd = null;
      _isInterstitialLoaded = false;
      // Bir sonraki gösterim için hemen yükle
      loadInterstitial();
    }
  }

  void dispose() {
    bannerAd?.dispose();
    interstitialAd?.dispose();
  }
}