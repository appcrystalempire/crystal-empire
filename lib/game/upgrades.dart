import '../i18n/strings.dart';

/// Einmalige Upgrades, kaufbar mit Kristallen. Gehen bei Prestige verloren.
enum UpgradeType { tap, global }

class UpgradeDef {
  final String id;
  final String emoji;
  final double cost;
  final double multiplier;
  final UpgradeType type;

  const UpgradeDef({
    required this.id,
    required this.emoji,
    required this.cost,
    required this.multiplier,
    required this.type,
  });

  String get name => L.t('u.$id');

  String get description => L.tp(
      type == UpgradeType.tap ? 'up.tapDesc' : 'up.prodDesc',
      {'n': multiplier.toStringAsFixed(0)});
}

const List<UpgradeDef> kUpgrades = [
  // ---- Tap-Upgrades ----
  UpgradeDef(id: 'tap1', emoji: '⛏️', cost: 500, multiplier: 2, type: UpgradeType.tap),
  UpgradeDef(id: 'tap2', emoji: '🧤', cost: 5000, multiplier: 2, type: UpgradeType.tap),
  UpgradeDef(id: 'tap3', emoji: '🔨', cost: 50000, multiplier: 2, type: UpgradeType.tap),
  UpgradeDef(id: 'tap4', emoji: '⚡', cost: 500000, multiplier: 2, type: UpgradeType.tap),
  UpgradeDef(id: 'tap5', emoji: '👊', cost: 5000000, multiplier: 3, type: UpgradeType.tap),
  UpgradeDef(id: 'tap6', emoji: '🖐️', cost: 500000000, multiplier: 3, type: UpgradeType.tap),

  // ---- Produktions-Upgrades ----
  UpgradeDef(id: 'prod1', emoji: '🛢️', cost: 10000, multiplier: 2, type: UpgradeType.global),
  UpgradeDef(id: 'prod2', emoji: '☕', cost: 250000, multiplier: 2, type: UpgradeType.global),
  UpgradeDef(id: 'prod3', emoji: '🤖', cost: 5000000, multiplier: 2, type: UpgradeType.global),
  UpgradeDef(id: 'prod4', emoji: '☢️', cost: 100000000, multiplier: 2, type: UpgradeType.global),
  UpgradeDef(id: 'prod5', emoji: '🦠', cost: 2000000000, multiplier: 3, type: UpgradeType.global),
  UpgradeDef(id: 'prod6', emoji: '⭐', cost: 50000000000, multiplier: 3, type: UpgradeType.global),
  UpgradeDef(id: 'prod7', emoji: '📝', cost: 2000000000000, multiplier: 4, type: UpgradeType.global),
];

/// Gem-Shop: dauerhafte Premium-Upgrades, kaufbar mit 💠 Gems.
/// Bleiben auch nach Prestige erhalten! (Gems kommen aus Erfolgen,
/// Quests, Events — und später aus In-App-Käufen.)
class GemItemDef {
  final String id;
  final String emoji;
  final int cost;
  final bool oneTime;

  const GemItemDef({
    required this.id,
    required this.emoji,
    required this.cost,
    this.oneTime = true,
  });

  String get name => L.t('gem.$id.name');
  String get description => L.t('gem.$id.desc');
}

const List<GemItemDef> kGemItems = [
  GemItemDef(id: 'prodboost', emoji: '💠', cost: 50),
  GemItemDef(id: 'critchance', emoji: '🎯', cost: 40),
  GemItemDef(id: 'offlinepro', emoji: '🌙', cost: 60),
  GemItemDef(id: 'boostplus', emoji: '🚀', cost: 30),
  GemItemDef(id: 'instantfrenzy', emoji: '🌟', cost: 10, oneTime: false),
];
