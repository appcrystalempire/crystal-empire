import '../i18n/strings.dart';

/// Artefakte: Findbar auf Expeditionen. Jedes gibt einen dauerhaften
/// Produktionsbonus. Duplikate werden zu 💠 Gems.
/// Der Sammeltrieb ("nur noch 3 fehlen!") ist einer der stärksten
/// Retention-Mechanismen überhaupt.
class ArtifactDef {
  final String id;
  final String emoji;
  final int rarity; // 1=Common, 2=Rare, 3=Epic, 4=Legendary
  final double bonusPct; // +X% Produktion

  const ArtifactDef({
    required this.id,
    required this.emoji,
    required this.rarity,
    required this.bonusPct,
  });

  String get name => L.t('art.$id');
  String get rarityName => L.t('rar.$rarity');
  int get dupeGems => rarity * 3;
}

const List<ArtifactDef> kArtifacts = [
  // Common (+2%)
  ArtifactDef(id: 'coin', emoji: '🪙', rarity: 1, bonusPct: 2),
  ArtifactDef(id: 'fossil', emoji: '🦴', rarity: 1, bonusPct: 2),
  ArtifactDef(id: 'mask', emoji: '🎭', rarity: 1, bonusPct: 2),
  ArtifactDef(id: 'dice', emoji: '🎲', rarity: 1, bonusPct: 2),
  // Rare (+4%)
  ArtifactDef(id: 'idol', emoji: '🗿', rarity: 2, bonusPct: 4),
  ArtifactDef(id: 'amulet', emoji: '🧿', rarity: 2, bonusPct: 4),
  ArtifactDef(id: 'crown', emoji: '👑', rarity: 2, bonusPct: 4),
  ArtifactDef(id: 'quill', emoji: '🪶', rarity: 2, bonusPct: 4),
  // Epic (+8%)
  ArtifactDef(id: 'orb', emoji: '🔮', rarity: 3, bonusPct: 8),
  ArtifactDef(id: 'vase', emoji: '🏺', rarity: 3, bonusPct: 8),
  ArtifactDef(id: 'dragon', emoji: '🐉', rarity: 3, bonusPct: 8),
  // Legendary (+15%)
  ArtifactDef(id: 'trident', emoji: '🔱', rarity: 4, bonusPct: 15),
];
