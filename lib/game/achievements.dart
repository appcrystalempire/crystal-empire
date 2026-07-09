import 'dart:math';

import '../i18n/strings.dart';
import 'game_state.dart';

/// Erfolge: Jeder gibt dauerhaft +2% Produktion UND +2 💠 Gems.
class AchievementDef {
  final String id;
  final String emoji;
  final bool Function(GameState g) isMet;
  final double Function(GameState g) progress; // 0..1

  const AchievementDef({
    required this.id,
    required this.emoji,
    required this.isMet,
    required this.progress,
  });

  String get name => L.t('a.$id.name');
  String get description => L.t('a.$id.desc');
}

double _p(num current, num target) => min(1.0, current / target);

final List<AchievementDef> kAchievements = [
  // ---- Taps ----
  AchievementDef(id: 'tap100', emoji: '👆',
      isMet: (g) => g.totalTaps >= 100, progress: (g) => _p(g.totalTaps, 100)),
  AchievementDef(id: 'tap1k', emoji: '👏',
      isMet: (g) => g.totalTaps >= 1000, progress: (g) => _p(g.totalTaps, 1000)),
  AchievementDef(id: 'tap10k', emoji: '🦾',
      isMet: (g) => g.totalTaps >= 10000, progress: (g) => _p(g.totalTaps, 10000)),
  AchievementDef(id: 'tap100k', emoji: '🏆',
      isMet: (g) => g.totalTaps >= 100000, progress: (g) => _p(g.totalTaps, 100000)),

  // ---- Kristalle (gesamt) ----
  AchievementDef(id: 'c10k', emoji: '💎',
      isMet: (g) => g.lifetimeCrystals >= 1e4, progress: (g) => _p(g.lifetimeCrystals, 1e4)),
  AchievementDef(id: 'c1m', emoji: '💰',
      isMet: (g) => g.lifetimeCrystals >= 1e6, progress: (g) => _p(g.lifetimeCrystals, 1e6)),
  AchievementDef(id: 'c100m', emoji: '🎩',
      isMet: (g) => g.lifetimeCrystals >= 1e8, progress: (g) => _p(g.lifetimeCrystals, 1e8)),
  AchievementDef(id: 'c10b', emoji: '👑',
      isMet: (g) => g.lifetimeCrystals >= 1e10, progress: (g) => _p(g.lifetimeCrystals, 1e10)),
  AchievementDef(id: 'c1t', emoji: '🌠',
      isMet: (g) => g.lifetimeCrystals >= 1e12, progress: (g) => _p(g.lifetimeCrystals, 1e12)),
  AchievementDef(id: 'c100t', emoji: '♾️',
      isMet: (g) => g.lifetimeCrystals >= 1e14, progress: (g) => _p(g.lifetimeCrystals, 1e14)),

  // ---- Generatoren ----
  AchievementDef(id: 'g10', emoji: '👥',
      isMet: (g) => g.totalGenerators >= 10, progress: (g) => _p(g.totalGenerators, 10)),
  AchievementDef(id: 'g50', emoji: '🏗️',
      isMet: (g) => g.totalGenerators >= 50, progress: (g) => _p(g.totalGenerators, 50)),
  AchievementDef(id: 'g150', emoji: '🏰',
      isMet: (g) => g.totalGenerators >= 150, progress: (g) => _p(g.totalGenerators, 150)),
  AchievementDef(id: 'g400', emoji: '⚙️',
      isMet: (g) => g.totalGenerators >= 400, progress: (g) => _p(g.totalGenerators, 400)),

  // ---- Prestige & Meta ----
  AchievementDef(id: 'p1', emoji: '✨',
      isMet: (g) => g.prestigeCount >= 1, progress: (g) => _p(g.prestigeCount, 1)),
  AchievementDef(id: 'p5', emoji: '🔄',
      isMet: (g) => g.prestigeCount >= 5, progress: (g) => _p(g.prestigeCount, 5)),
  AchievementDef(id: 's10', emoji: '🌟',
      isMet: (g) => g.stardust >= 10, progress: (g) => _p(g.stardust, 10)),
  AchievementDef(id: 's50', emoji: '💫',
      isMet: (g) => g.stardust >= 50, progress: (g) => _p(g.stardust, 50)),

  // ---- Neue Systeme ----
  AchievementDef(id: 'lab3', emoji: '🔬',
      isMet: (g) => g.labLevel >= 3, progress: (g) => _p(g.labLevel, 3)),
  AchievementDef(id: 'research5', emoji: '🧪',
      isMet: (g) => g.researchDone.length >= 5, progress: (g) => _p(g.researchDone.length, 5)),
  AchievementDef(id: 'exp10', emoji: '🗺️',
      isMet: (g) => g.expeditionsCompleted >= 10, progress: (g) => _p(g.expeditionsCompleted, 10)),
  AchievementDef(id: 'quest20', emoji: '📜',
      isMet: (g) => g.questsCompleted >= 20, progress: (g) => _p(g.questsCompleted, 20)),
];
