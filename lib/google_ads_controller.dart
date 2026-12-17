
import 'package:flutter/material.dart';
import 'package:get/get.dart';
class GoogleAdsController extends GetxController {
  void navigateWithAd({Widget? nextPage, VoidCallback? onAction}) {
    if (nextPage != null) {
      Get.to(nextPage);
    } else {
      onAction?.call();
    }
  }
}

// class GoogleAdsController extends GetxController {
//   // Change this value to false when generating signed apk to upload on store.

//   static const int navigationFrequency = 3;
//   static const int maxFailedLoadAttempts = 3;

//   InterstitialAd? _interstitialAd;
//   bool _isLoading = false;
//   int _failedAttempts = 0;
//   int _navigationCount = 0;

//   final AdRequest _request = const AdRequest();

//   @override
//   void onClose() {
//     _interstitialAd?.dispose();
//     super.onClose();
//   }

//   /// 🎯 Ad Unit ID
//   String get interstitialAdUnitId {
//     if (isTestMode) {
//       return Platform.isAndroid
//           ? 'ca-app-pub-3940256099942544/1033173712'
//           : 'ca-app-pub-3940256099942544/4411468910';
//     } else {
//       return Platform.isAndroid
//           ? 'ca-app-pub-4630063238239050/9960110480'
//           : 'ca-app-pub-xxxxxxxx/interstitial_ios';
//     }
//   }

//   /// ✅ Load Interstitial Ad
//   void loadInterstitialAd() {
//     if (_isLoading || _interstitialAd != null) return;

//     _isLoading = true;

//     InterstitialAd.load(
//       adUnitId: interstitialAdUnitId,
//       request: _request,
//       adLoadCallback: InterstitialAdLoadCallback(
//         onAdLoaded: (ad) {
//           _interstitialAd = ad;
//           _failedAttempts = 0;
//           _isLoading = false;
//           debugPrint('================== InterstitialAd loaded ==========');
//         },
//         onAdFailedToLoad: (error) {
//           _interstitialAd = null;
//           _isLoading = false;
//           _failedAttempts++;

//           debugPrint('InterstitialAd failed to load: $error');

//           if (_failedAttempts < maxFailedLoadAttempts) {
//             Future.delayed(const Duration(seconds: 3), () {
//               loadInterstitialAd();
//             });
//           }
//         },
//       ),
//     );
//   }

//   /// 🧠 CENTRALIZED NAVIGATION
//   void navigateWithAd({Widget? nextPage, VoidCallback? onAction}) {
//     _navigationCount++;

//     /// Load Ads
//     if (_navigationCount == 2 && _interstitialAd == null) {
//       loadInterstitialAd();
//     }

//     if (_navigationCount >= navigationFrequency && _interstitialAd != null) {
//       _navigationCount = 0;
//       _showInterstitial(nextPage: nextPage, onAction: onAction);
//     } else {
//       if (nextPage != null) {
//         Get.to(nextPage);
//       } else {
//         onAction?.call();
//       }
//     }
//   }

//   /// 📺 SHOW INTERSTITIAL
//   void _showInterstitial({Widget? nextPage, VoidCallback? onAction}) {
//     final ad = _interstitialAd;
//     _interstitialAd = null;

//     if (ad == null) {
//       if (nextPage != null) {
//         Get.to(nextPage);
//       } else {
//         onAction?.call();
//       }
//       return;
//     }

//     ad.fullScreenContentCallback = FullScreenContentCallback(
//       onAdDismissedFullScreenContent: (ad) {
//         ad.dispose();
//         if (nextPage != null) {
//           Get.to(nextPage);
//         } else {
//           onAction?.call();
//         }
//       },
//       onAdFailedToShowFullScreenContent: (ad, error) {
//         ad.dispose();
//         if (nextPage != null) {
//           Get.to(nextPage);
//         } else {
//           onAction?.call();
//         }
//       },
//     );

//     ad.show();
//   }
// }
