import 'dart:math';

import '../i18n/strings.dart';

/// Definition aller kaufbaren Generatoren.
class GeneratorDef {
  final String id;
  final String emoji;
  final double baseCost;
  final double baseProduction; // Kristalle pro Sekunde

  const GeneratorDef({
    required this.id,
    required this.emoji,
    required this.baseCost,
    required this.baseProduction,
  });

  String get name => L.t('g.$id');

  double costAt(int owned) => baseCost * pow(1.15, owned).toDouble();
}

/// Meilensteine: Bei diesen Stückzahlen verdoppelt sich die Produktion.
const List<int> kMilestones = [10, 25, 50, 100, 200, 400];

double milestoneMultiplier(int owned) {
  int reached = 0;
  for (final m in kMilestones) {
    if (owned >= m) reached++;
  }
  return pow(2, reached).toDouble();
}

int? nextMilestone(int owned) {
  for (final m in kMilestones) {
    if (owned < m) return m;
  }
  return null;
}

const List<GeneratorDef> kGenerators = [
  GeneratorDef(id: 'miner', emoji: '⛏️', baseCost: 15, baseProduction: 0.5),
  GeneratorDef(id: 'drill', emoji: '🔩', baseCost: 100, baseProduction: 4),
  GeneratorDef(id: 'shaft', emoji: '🕳️', baseCost: 1100, baseProduction: 30),
  GeneratorDef(
      id: 'factory', emoji: '🏭', baseCost: 12000, baseProduction: 250),
  GeneratorDef(
      id: 'laser', emoji: '🔆', baseCost: 130000, baseProduction: 2000),
  GeneratorDef(
      id: 'quantum', emoji: '⚛️', baseCost: 1400000, baseProduction: 15000),
  GeneratorDef(
      id: 'station', emoji: '🛰️', baseCost: 20000000, baseProduction: 120000),
  GeneratorDef(
      id: 'portal', emoji: '🌀', baseCost: 330000000, baseProduction: 1000000),
  GeneratorDef(
      id: 'blackhole',
      emoji: '🌑',
      baseCost: 5100000000,
      baseProduction: 8000000),
  GeneratorDef(
      id: 'timemachine',
      emoji: '⏳',
      baseCost: 75000000000,
      baseProduction: 65000000),
  GeneratorDef(
      id: 'galaxy',
      emoji: '🌌',
      baseCost: 1000000000000,
      baseProduction: 500000000),
  GeneratorDef(
      id: 'multiverse',
      emoji: '♾️',
      baseCost: 14000000000000,
      baseProduction: 4000000000),
];
