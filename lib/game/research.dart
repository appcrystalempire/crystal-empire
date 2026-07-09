import '../i18n/strings.dart';

/// Forschungsbaum: 3 Zweige (Produktion, Bergbau, Zeit).
/// Forschung kostet 🔬 Forschungspunkte (aus dem Labor) und
/// bleibt nach Prestige DAUERHAFT erhalten -> Langzeit-Progression.
class ResearchDef {
  final String id;
  final String emoji;
  final double cost; // Forschungspunkte
  final String? requires; // ID der Voraussetzung
  final String branch; // 'prod' | 'mining' | 'time'

  const ResearchDef({
    required this.id,
    required this.emoji,
    required this.cost,
    required this.branch,
    this.requires,
  });

  String get name => L.t('r.$id.name');
  String get description => L.t('r.$id.desc');
}

const List<ResearchDef> kResearch = [
  // ---- Zweig: Produktion ----
  ResearchDef(id: 'prod1', emoji: '⚙️', cost: 50, branch: 'prod'),
  ResearchDef(id: 'prod2', emoji: '🔧', cost: 400, branch: 'prod', requires: 'prod1'),
  ResearchDef(id: 'prod3', emoji: '🏗️', cost: 3000, branch: 'prod', requires: 'prod2'),

  // ---- Zweig: Bergbau (Tap) ----
  ResearchDef(id: 'tap1', emoji: '💪', cost: 40, branch: 'mining'),
  ResearchDef(id: 'crit', emoji: '🎯', cost: 300, branch: 'mining', requires: 'tap1'),
  ResearchDef(id: 'tap2', emoji: '🔗', cost: 2000, branch: 'mining', requires: 'crit'),

  // ---- Zweig: Zeit ----
  ResearchDef(id: 'offline', emoji: '🌙', cost: 60, branch: 'time'),
  ResearchDef(id: 'golden', emoji: '🌟', cost: 500, branch: 'time', requires: 'offline'),
  ResearchDef(id: 'boost', emoji: '🚀', cost: 1500, branch: 'time', requires: 'golden'),
  ResearchDef(id: 'expedition', emoji: '🗺️', cost: 2500, branch: 'time', requires: 'boost'),
];

/// Kosten für Labor-Stufe [level+1] (Stufe 1 = 50K Kristalle).
double labUpgradeCost(int level) {
  double c = 50000;
  for (int i = 0; i < level; i++) {
    c *= 10;
  }
  return c;
}

/// Forschungspunkte pro Minute bei Labor-Stufe [level].
double labRatePerMinute(int level) => (level * level).toDouble();
