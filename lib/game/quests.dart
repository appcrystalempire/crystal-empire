import 'dart:math';

import '../i18n/strings.dart';
import 'game_state.dart';

/// Tägliche Quests: 3 pro Tag, belohnen 💠 Gems.
/// Strukturiert die Session und gibt jeden Tag neue Mini-Ziele.
enum QuestType { taps, buyGenerators, earnCrystals, watchAds, tapGolden, expedition }

class QuestDef {
  final String id;
  final QuestType type;
  final String emoji;
  final double target; // 0 => dynamisch (earnCrystals)
  final int gems;

  const QuestDef({
    required this.id,
    required this.type,
    required this.emoji,
    required this.target,
    required this.gems,
  });

  /// Dynamisches Ziel bei Zuweisung berechnen.
  double resolveTarget(GameState g) {
    if (type == QuestType.earnCrystals) {
      return max(5000.0, g.baseProductionPerSecond * 1800);
    }
    return target;
  }

  String name(double resolvedTarget, String formattedTarget) =>
      L.tp('q.$id', {'n': formattedTarget});
}

const List<QuestDef> kQuests = [
  QuestDef(id: 'taps', type: QuestType.taps, emoji: '👆', target: 300, gems: 4),
  QuestDef(id: 'buy', type: QuestType.buyGenerators, emoji: '🛒', target: 25, gems: 4),
  QuestDef(id: 'earn', type: QuestType.earnCrystals, emoji: '💎', target: 0, gems: 5),
  QuestDef(id: 'ads', type: QuestType.watchAds, emoji: '🎬', target: 2, gems: 5),
  QuestDef(id: 'golden', type: QuestType.tapGolden, emoji: '🌟', target: 1, gems: 5),
  QuestDef(id: 'exped', type: QuestType.expedition, emoji: '🗺️', target: 1, gems: 6),
];
