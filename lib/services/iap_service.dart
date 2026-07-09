/// In-App-Käufe (Platzhalter).
///
/// Die 💠 Gem-Währung ist bereits voll ins Spiel integriert (Gem-Shop,
/// Quests, Erfolge). Für IAP musst du nur noch Gem-Pakete verkaufen:
///
///   'gems_small'   -> +50 Gems   (Consumable, ~1,99€)
///   'gems_medium'  -> +150 Gems  (Consumable, ~4,99€)
///   'gems_large'   -> +400 Gems  (Consumable, ~9,99€)
///   'starter_pack' -> +100 Gems + permanenter 2x-Boost (Non-Consumable, ~4,99€)
///   'remove_ads'   -> Alle Werbe-Belohnungen ohne Werbung (Non-Consumable, ~5,99€)
///
/// AKTIVIEREN (siehe README Schritt 8):
/// 1. In pubspec.yaml `in_app_purchase` einkommentieren, `flutter pub get`
/// 2. Produkte in den Store-Konsolen anlegen (IDs wie oben)
/// 3. Diesen Service nach dem offiziellen Beispiel implementieren:
///    https://pub.dev/packages/in_app_purchase
///    Bei erfolgreichem Kauf: `gameState.gems += anzahl; gameState.save();`
///
/// WICHTIG: Käufe müssen wiederherstellbar sein (restorePurchases),
/// sonst lehnt Apple die App ab.
class IapService {
  static const productIds = {
    'gems_small',
    'gems_medium',
    'gems_large',
    'starter_pack',
    'remove_ads',
  };

  bool adsRemoved = false;

  Future<void> init() async {
    // final available = await InAppPurchase.instance.isAvailable();
    // ... siehe pub.dev-Beispiel
  }
}
