import 'package:flutter/material.dart';

import '../i18n/strings.dart';

/// Werbe-Service (Rewarded Ads über Google AdMob).
///
/// AKTUELLER ZUSTAND: Platzhalter-Modus — Belohnung nach Bestätigungs-
/// Dialog, damit du ohne AdMob-Konto testen kannst.
///
/// ECHTE WERBUNG AKTIVIEREN (README Schritt 7):
/// 1. AdMob-Konto: https://admob.google.com -> App-ID + Rewarded-Ad-Unit-ID
/// 2. pubspec.yaml: `google_mobile_ads` einkommentieren, `flutter pub get`
/// 3. App-ID in AndroidManifest.xml bzw. Info.plist eintragen
/// 4. Unten den Platzhalter durch den auskommentierten AdMob-Code ersetzen.
class AdService {
  Future<void> init() async {
    // Mit AdMob:
    // await MobileAds.instance.initialize();
    // _loadRewardedAd();
  }

  /// Zeigt eine Rewarded Ad. Gibt true zurück, wenn der Nutzer die
  /// Belohnung verdient hat (Ad komplett angesehen).
  Future<bool> showRewardedAd(BuildContext context) async {
    // ---------- PLATZHALTER (zum Testen ohne AdMob) ----------
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.t('ads.title')),
        content: Text(L.t('ads.body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(L.t('ads.no')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(L.t('ads.yes')),
          ),
        ],
      ),
    );
    return result ?? false;
    // ---------- ENDE PLATZHALTER ----------

    // ---------- ECHTER ADMOB-CODE (einkommentieren nach Setup) ----------
    // if (_rewardedAd == null) return false;
    // final completer = Completer<bool>();
    // _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
    //   onAdDismissedFullScreenContent: (ad) {
    //     ad.dispose();
    //     _loadRewardedAd();
    //     if (!completer.isCompleted) completer.complete(false);
    //   },
    // );
    // _rewardedAd!.show(onUserEarnedReward: (ad, reward) {
    //   if (!completer.isCompleted) completer.complete(true);
    // });
    // _rewardedAd = null;
    // return completer.future;
  }

  // RewardedAd? _rewardedAd;
  //
  // void _loadRewardedAd() {
  //   RewardedAd.load(
  //     // Test-ID von Google. Vor Release durch DEINE Ad-Unit-ID ersetzen!
  //     adUnitId: 'ca-app-pub-3940256099942544/5224354917',
  //     request: const AdRequest(),
  //     rewardedAdLoadCallback: RewardedAdLoadCallback(
  //       onAdLoaded: (ad) => _rewardedAd = ad,
  //       onAdFailedToLoad: (err) => _rewardedAd = null,
  //     ),
  //   );
  // }
}
