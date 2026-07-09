import '../i18n/strings.dart';

/// Expeditionen: Schicke dein Team los, kassiere später die Beute.
/// Klassischer "Appointment"-Mechanismus -> Spieler kommen wieder.
class ExpeditionDef {
  final String id;
  final String emoji;
  final Duration duration;
  final double prodHours; // Belohnung = Produktion/s * prodHours * 3600
  final double minReward; // Mindest-Belohnung bei niedriger Produktion
  final int gemChancePct; // Chance auf Gems in %
  final int gems;

  const ExpeditionDef({
    required this.id,
    required this.emoji,
    required this.duration,
    required this.prodHours,
    required this.minReward,
    required this.gemChancePct,
    required this.gems,
  });

  String get name => L.t('exp.$id.name');
}

const List<ExpeditionDef> kExpeditions = [
  ExpeditionDef(
    id: 'cave',
    emoji: '🕯️',
    duration: Duration(minutes: 15),
    prodHours: 0.4,
    minReward: 1000,
    gemChancePct: 30,
    gems: 2,
  ),
  ExpeditionDef(
    id: 'ruins',
    emoji: '🏛️',
    duration: Duration(hours: 2),
    prodHours: 3.5,
    minReward: 20000,
    gemChancePct: 60,
    gems: 4,
  ),
  ExpeditionDef(
    id: 'abyss',
    emoji: '🌋',
    duration: Duration(hours: 8),
    prodHours: 14,
    minReward: 200000,
    gemChancePct: 100,
    gems: 8,
  ),
];

/// Eine laufende Expedition.
class ActiveExpedition {
  final String defId;
  DateTime endsAt;

  ActiveExpedition({required this.defId, required this.endsAt});

  ExpeditionDef get def => kExpeditions.firstWhere((e) => e.id == defId);
  bool get done => DateTime.now().isAfter(endsAt);
  Duration get remaining =>
      done ? Duration.zero : endsAt.difference(DateTime.now());

  Map<String, dynamic> toJson() =>
      {'defId': defId, 'endsAt': endsAt.millisecondsSinceEpoch};

  static ActiveExpedition fromJson(Map<String, dynamic> j) => ActiveExpedition(
        defId: j['defId'] as String,
        endsAt:
            DateTime.fromMillisecondsSinceEpoch((j['endsAt'] as num).toInt()),
      );
}
