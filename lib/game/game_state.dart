import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../i18n/strings.dart';
import 'achievements.dart';
import 'artifacts.dart';
import 'expeditions.dart';
import 'format.dart';
import 'generators.dart';
import 'quests.dart';
import 'research.dart';
import 'skins.dart';
import 'upgrades.dart';

/// Zentraler Spielzustand von Crystal Empire.
class GameState extends ChangeNotifier {
  // ---- Währungen ----
  double crystals = 0; // 💎
  int gems = 0; // 💠
  double researchPoints = 0; // 🔬

  double lifetimeCrystals = 0;
  Map<String, int> owned = {};
  int stardust = 0;
  int totalTaps = 0;
  int prestigeCount = 0;
  int expeditionsCompleted = 0;
  int questsCompleted = 0;
  double secondsPlayed = 0;
  Set<String> upgradesBought = {};
  Set<String> gemItemsBought = {}; // bleiben nach Prestige!
  Set<String> achievementsUnlocked = {};

  // ---- Spieler-Level (XP = lifetime crystals) ----
  int playerLevel = 0;

  // ---- Combo (aktives Tippen) ----
  int comboCount = 0;
  DateTime? _lastTapAt;

  // ---- Artefakte & Skins (bleiben nach Prestige!) ----
  Set<String> artifactsOwned = {};
  Set<String> skinsOwned = {'classic'};
  String selectedSkin = 'classic';

  // ---- Labor & Forschung (bleiben nach Prestige!) ----
  int labLevel = 0;
  Set<String> researchDone = {};
  static const double labUnlockAt = 50000;

  // ---- Boost / Frenzy ----
  DateTime? boostUntil;
  DateTime? frenzyUntil;
  static const Duration frenzyDuration = Duration(seconds: 30);

  // ---- Tägliche Belohnung ----
  DateTime? lastDailyClaim;
  int dailyStreak = 0;

  // ---- Glücksrad ----
  DateTime? lastFreeSpinAt;
  DateTime? lastAdSpinAt;
  static const Duration freeSpinInterval = Duration(hours: 12);
  static const Duration adSpinInterval = Duration(hours: 2);

  // ---- Zeitsprung ----
  DateTime? timeWarpReadyAt;
  static const Duration timeWarpCooldown = Duration(minutes: 30);
  static const Duration timeWarpGain = Duration(hours: 2);

  // ---- Golden Crystal ----
  bool goldenVisible = false;
  double goldenX = 0.5, goldenY = 0.3;
  DateTime? _goldenExpiresAt;
  DateTime? _nextGoldenAt;

  // ---- Expeditionen ----
  List<ActiveExpedition> activeExpeditions = [];

  // ---- Quests ----
  int questDay = -1;
  List<String> questIds = [];
  Map<String, double> questProgress = {};
  Map<String, double> questTargets = {};
  Set<String> questClaimed = {};

  // ---- Offline ----
  double pendingOfflineEarnings = 0;
  Duration pendingOfflineTime = Duration.zero;

  // ---- Sonstiges ----
  String? langOverride;
  bool tutorialShown = false;

  void Function(AchievementDef a)? onAchievement;
  void Function(int level, int gemReward)? onLevelUp;

  Timer? _ticker;
  Timer? _autosave;
  DateTime _lastTick = DateTime.now();
  int _tickCount = 0;
  final Random _rng = Random();

  // ------------------------------------------------------------ Abfragen

  bool get boostActive =>
      boostUntil != null && DateTime.now().isBefore(boostUntil!);
  bool get frenzyActive =>
      frenzyUntil != null && DateTime.now().isBefore(frenzyUntil!);
  Duration get boostRemaining =>
      boostActive ? boostUntil!.difference(DateTime.now()) : Duration.zero;
  Duration get frenzyRemaining =>
      frenzyActive ? frenzyUntil!.difference(DateTime.now()) : Duration.zero;

  int get totalGenerators => owned.values.fold(0, (s, n) => s + n);

  bool get labUnlocked => labLevel > 0 || lifetimeCrystals >= labUnlockAt;

  Duration get boostDuration {
    int minutes = 2;
    if (researchDone.contains('boost')) minutes += 1;
    if (gemItemsBought.contains('boostplus')) minutes += 2;
    return Duration(minutes: minutes);
  }

  double get offlineRate {
    double r = 0.5;
    if (researchDone.contains('offline')) r = 0.7;
    if (gemItemsBought.contains('offlinepro')) r = 0.75;
    return r;
  }

  Duration get maxOfflineTime => gemItemsBought.contains('offlinepro')
      ? const Duration(hours: 24)
      : const Duration(hours: 8);

  double get critChance {
    double c = 0;
    if (researchDone.contains('crit')) c += 0.05;
    if (gemItemsBought.contains('critchance')) c += 0.10;
    return c;
  }

  int get expeditionSlots => researchDone.contains('expedition') ? 2 : 1;

  // ---- Combo: schnelles Tippen -> bis zu ×3 ----
  double get comboMultiplier => 1 + min(comboCount, 100) * 0.02;

  // ---- Spieler-Level: Stufe n ab 100 * 3^n Kristallen (gesamt) ----
  static int levelForLifetime(double lt) {
    int lvl = 0;
    double need = 100;
    while (lt >= need && lvl < 60) {
      lvl++;
      need *= 3;
    }
    return lvl;
  }

  double get levelProgress {
    final lower = playerLevel == 0
        ? 0.0
        : 100 * pow(3, playerLevel - 1).toDouble();
    final upper = 100 * pow(3, playerLevel).toDouble();
    return ((lifetimeCrystals - lower) / (upper - lower)).clamp(0.0, 1.0);
  }

  double get prestigeMultiplier => 1 + stardust * 0.1;
  double get achievementMultiplier => 1 + achievementsUnlocked.length * 0.02;

  double get artifactMultiplier {
    double pct = 0;
    for (final a in kArtifacts) {
      if (artifactsOwned.contains(a.id)) pct += a.bonusPct;
    }
    return 1 + pct / 100;
  }

  double get researchProdMultiplier {
    double m = 1;
    if (researchDone.contains('prod1')) m *= 1.25;
    if (researchDone.contains('prod2')) m *= 1.5;
    if (researchDone.contains('prod3')) m *= 2.0;
    return m;
  }

  double get gemProdMultiplier =>
      gemItemsBought.contains('prodboost') ? 1.5 : 1.0;

  double get upgradeGlobalMultiplier {
    double m = 1;
    for (final u in kUpgrades) {
      if (u.type == UpgradeType.global && upgradesBought.contains(u.id)) {
        m *= u.multiplier;
      }
    }
    return m;
  }

  double get upgradeTapMultiplier {
    double m = 1;
    for (final u in kUpgrades) {
      if (u.type == UpgradeType.tap && upgradesBought.contains(u.id)) {
        m *= u.multiplier;
      }
    }
    return m;
  }

  double get eventMultiplier =>
      (boostActive ? 2.0 : 1.0) * (frenzyActive ? 7.0 : 1.0);

  double generatorProduction(GeneratorDef g) {
    final n = owned[g.id] ?? 0;
    return g.baseProduction * n * milestoneMultiplier(n);
  }

  double get globalMultiplier =>
      prestigeMultiplier *
      achievementMultiplier *
      upgradeGlobalMultiplier *
      researchProdMultiplier *
      gemProdMultiplier *
      artifactMultiplier;

  double get baseProductionPerSecond {
    double total = 0;
    for (final g in kGenerators) {
      total += generatorProduction(g);
    }
    return total * globalMultiplier;
  }

  double get productionPerSecond => baseProductionPerSecond * eventMultiplier;

  double get tapCoefficient => researchDone.contains('tap2') ? 0.06 : 0.04;

  double get tapPower =>
      (1 + baseProductionPerSecond * tapCoefficient) *
      upgradeTapMultiplier *
      (researchDone.contains('tap1') ? 1.5 : 1.0) *
      prestigeMultiplier *
      achievementMultiplier *
      artifactMultiplier *
      comboMultiplier *
      eventMultiplier;

  int get stardustOnPrestige {
    final earned = sqrt(lifetimeCrystals / 1e7).floor();
    return max(0, earned - stardust);
  }

  bool get canPrestige => stardustOnPrestige > 0;

  // ---- Badges für die Tab-Leiste ----
  bool get missionsBadge =>
      canClaimDaily ||
      freeSpinAvailable ||
      todaysQuests.any(questClaimable) ||
      activeExpeditions.any((a) => a.done);

  bool get labBadge => labUnlocked && kResearch.any(canResearch);

  // ---------------------------------------------------------------- Aktionen

  /// Gibt (Ertrag, warKritisch) zurück.
  (double, bool) tap() {
    final now = DateTime.now();
    if (_lastTapAt != null &&
        now.difference(_lastTapAt!) <= const Duration(milliseconds: 1200)) {
      comboCount++;
    } else {
      comboCount = 1;
    }
    _lastTapAt = now;

    var gain = tapPower;
    final crit = _rng.nextDouble() < critChance;
    if (crit) gain *= 10;
    crystals += gain;
    lifetimeCrystals += gain;
    totalTaps++;
    _questAdd(QuestType.taps, 1);
    _questAdd(QuestType.earnCrystals, gain);
    notifyListeners();
    return (gain, crit);
  }

  double costOf(GeneratorDef g) => g.costAt(owned[g.id] ?? 0);

  double costOfN(GeneratorDef g, int n) {
    final o = owned[g.id] ?? 0;
    final first = g.baseCost * pow(1.15, o).toDouble();
    return first * (pow(1.15, n).toDouble() - 1) / 0.15;
  }

  bool canAffordN(GeneratorDef g, int n) => crystals >= costOfN(g, n);

  void buyN(GeneratorDef g, int n) {
    final cost = costOfN(g, n);
    if (crystals < cost) return;
    crystals -= cost;
    owned[g.id] = (owned[g.id] ?? 0) + n;
    _questAdd(QuestType.buyGenerators, n.toDouble());
    notifyListeners();
  }

  bool upgradeVisible(UpgradeDef u) =>
      upgradesBought.contains(u.id) || lifetimeCrystals >= u.cost * 0.25;

  bool canBuyUpgrade(UpgradeDef u) =>
      !upgradesBought.contains(u.id) && crystals >= u.cost;

  void buyUpgrade(UpgradeDef u) {
    if (!canBuyUpgrade(u)) return;
    crystals -= u.cost;
    upgradesBought.add(u.id);
    notifyListeners();
  }

  // ---- Gem-Shop ----

  bool canBuyGemItem(GemItemDef item) =>
      gems >= item.cost &&
      (!item.oneTime || !gemItemsBought.contains(item.id));

  void buyGemItem(GemItemDef item) {
    if (!canBuyGemItem(item)) return;
    gems -= item.cost;
    if (item.oneTime) {
      gemItemsBought.add(item.id);
    } else if (item.id == 'instantfrenzy') {
      frenzyUntil = DateTime.now().add(const Duration(seconds: 60));
    }
    notifyListeners();
    save();
  }

  // ---- Skins ----

  bool canBuySkin(SkinDef s) =>
      !skinsOwned.contains(s.id) && gems >= s.cost;

  void buySkin(SkinDef s) {
    if (!canBuySkin(s)) return;
    gems -= s.cost;
    skinsOwned.add(s.id);
    selectedSkin = s.id;
    notifyListeners();
    save();
  }

  void selectSkin(String id) {
    if (!skinsOwned.contains(id)) return;
    selectedSkin = id;
    notifyListeners();
    save();
  }

  SkinDef get skin => skinById(selectedSkin);

  // ---- Labor & Forschung ----

  double get labCost => labUpgradeCost(labLevel);
  bool get canUpgradeLab => labUnlocked && crystals >= labCost;

  void upgradeLab() {
    if (!canUpgradeLab) return;
    crystals -= labCost;
    labLevel++;
    notifyListeners();
    save();
  }

  bool researchAvailable(ResearchDef r) =>
      !researchDone.contains(r.id) &&
      (r.requires == null || researchDone.contains(r.requires));

  bool canResearch(ResearchDef r) =>
      researchAvailable(r) && researchPoints >= r.cost;

  void doResearch(ResearchDef r) {
    if (!canResearch(r)) return;
    researchPoints -= r.cost;
    researchDone.add(r.id);
    notifyListeners();
    save();
  }

  // ---- Boost / Golden ----

  void activateBoost() {
    final now = DateTime.now();
    final base = boostActive ? boostUntil! : now;
    boostUntil = base.add(boostDuration);
    notifyListeners();
  }

  String tapGolden() {
    goldenVisible = false;
    _scheduleNextGolden();
    _questAdd(QuestType.tapGolden, 1);
    final roll = _rng.nextInt(100);
    if (roll < 20) {
      final g = 3 + _rng.nextInt(5);
      gems += g;
      notifyListeners();
      return L.tp('msg.goldenGems', {'n': '$g'});
    } else if (roll < 60 && baseProductionPerSecond > 0) {
      frenzyUntil = DateTime.now().add(frenzyDuration);
      notifyListeners();
      return L.t('msg.frenzy');
    } else {
      final gain = max(500.0, baseProductionPerSecond * 600);
      crystals += gain;
      lifetimeCrystals += gain;
      _questAdd(QuestType.earnCrystals, gain);
      notifyListeners();
      return L.tp('msg.lucky', {'x': formatNumber(gain)});
    }
  }

  void registerAdWatch() {
    _questAdd(QuestType.watchAds, 1);
  }

  // ---- Glücksrad ----

  bool get freeSpinAvailable =>
      lastFreeSpinAt == null ||
      DateTime.now().difference(lastFreeSpinAt!) >= freeSpinInterval;

  Duration get freeSpinCooldown => freeSpinAvailable
      ? Duration.zero
      : lastFreeSpinAt!.add(freeSpinInterval).difference(DateTime.now());

  bool get adSpinAvailable =>
      lastAdSpinAt == null ||
      DateTime.now().difference(lastAdSpinAt!) >= adSpinInterval;

  /// Dreht das Rad und gibt die lokalisierte Ergebnis-Nachricht zurück.
  String spinWheel({required bool free}) {
    if (free) {
      if (!freeSpinAvailable) return '';
      lastFreeSpinAt = DateTime.now();
    } else {
      if (!adSpinAvailable) return '';
      lastAdSpinAt = DateTime.now();
    }
    final roll = _rng.nextInt(100);
    String msg;
    if (roll < 40) {
      final gain = max(300.0, baseProductionPerSecond * 1800);
      crystals += gain;
      lifetimeCrystals += gain;
      _questAdd(QuestType.earnCrystals, gain);
      msg = L.tp('wheel.crystals', {'x': formatNumber(gain)});
    } else if (roll < 65) {
      final g = 3 + _rng.nextInt(6);
      gems += g;
      msg = L.tp('wheel.gems', {'n': '$g'});
    } else if (roll < 80) {
      activateBoost();
      msg = L.t('wheel.boost');
    } else if (roll < 90) {
      frenzyUntil = DateTime.now().add(frenzyDuration);
      msg = L.t('wheel.frenzy');
    } else {
      final gain = max(1000.0, baseProductionPerSecond * 7200);
      crystals += gain;
      lifetimeCrystals += gain;
      _questAdd(QuestType.earnCrystals, gain);
      msg = L.tp('wheel.jackpot', {'x': formatNumber(gain)});
    }
    notifyListeners();
    save();
    return msg;
  }

  // ---- Expeditionen ----

  bool get canStartExpedition => activeExpeditions.length < expeditionSlots;

  void startExpedition(ExpeditionDef def) {
    if (!canStartExpedition) return;
    activeExpeditions.add(ActiveExpedition(
      defId: def.id,
      endsAt: DateTime.now().add(def.duration),
    ));
    notifyListeners();
    save();
  }

  /// Gibt (Kristalle, Gems, Artefakt-Nachricht oder null) zurück.
  (double, int, String?) collectExpedition(ActiveExpedition a) {
    if (!a.done) return (0, 0, null);
    activeExpeditions.remove(a);
    expeditionsCompleted++;
    final def = a.def;
    final gain =
        max(def.minReward, baseProductionPerSecond * def.prodHours * 3600);
    crystals += gain;
    lifetimeCrystals += gain;
    int gemGain = 0;
    if (_rng.nextInt(100) < def.gemChancePct) {
      gemGain = def.gems;
      gems += gemGain;
    }

    // Artefakt-Drop: Höhle 15%, Ruinen 30%, Abgrund 60%
    String? artifactMsg;
    final dropPct = switch (def.id) {
      'cave' => 15,
      'ruins' => 30,
      _ => 60,
    };
    if (_rng.nextInt(100) < dropPct) {
      final artifact = _rollArtifact(def.id);
      if (artifactsOwned.contains(artifact.id)) {
        gems += artifact.dupeGems;
        artifactMsg = L.tp('msg.artifactDupe', {
          'name': '${artifact.emoji} ${artifact.name}',
          'n': '${artifact.dupeGems}',
        });
      } else {
        artifactsOwned.add(artifact.id);
        artifactMsg = L.tp('msg.artifact', {
          'name': '${artifact.emoji} ${artifact.name}',
          'pct': artifact.bonusPct.toStringAsFixed(0),
        });
      }
    }

    _questAdd(QuestType.expedition, 1);
    _questAdd(QuestType.earnCrystals, gain);
    notifyListeners();
    save();
    return (gain, gemGain, artifactMsg);
  }

  ArtifactDef _rollArtifact(String expId) {
    // Bessere Expedition -> höhere Chance auf seltene Artefakte.
    final weights = switch (expId) {
      'cave' => [70, 25, 5, 0],
      'ruins' => [45, 35, 17, 3],
      _ => [20, 35, 33, 12],
    };
    final roll = _rng.nextInt(100);
    int rarity = 1;
    int acc = 0;
    for (int i = 0; i < 4; i++) {
      acc += weights[i];
      if (roll < acc) {
        rarity = i + 1;
        break;
      }
    }
    final candidates =
        kArtifacts.where((a) => a.rarity == rarity).toList();
    return candidates[_rng.nextInt(candidates.length)];
  }

  void speedUpExpedition(ActiveExpedition a) {
    final rem = a.remaining;
    a.endsAt =
        DateTime.now().add(Duration(milliseconds: rem.inMilliseconds ~/ 2));
    notifyListeners();
    save();
  }

  // ---- Quests ----

  static int _todayNumber() =>
      DateTime.now().difference(DateTime(2026, 1, 1)).inDays;

  void _ensureQuests() {
    final today = _todayNumber();
    if (questDay == today && questIds.length == 3) return;
    questDay = today;
    final rng = Random(today);
    final pool = List.of(kQuests)..shuffle(rng);
    final picked = pool.take(3).toList();
    questIds = picked.map((q) => q.id).toList();
    questProgress = {};
    questClaimed = {};
    questTargets = {
      for (final q in picked) q.id: q.resolveTarget(this),
    };
  }

  void _questAdd(QuestType type, double amount) {
    for (final id in questIds) {
      if (questClaimed.contains(id)) continue;
      final def = kQuests.firstWhere((q) => q.id == id);
      if (def.type == type) {
        questProgress[id] = (questProgress[id] ?? 0) + amount;
      }
    }
  }

  List<QuestDef> get todaysQuests =>
      questIds.map((id) => kQuests.firstWhere((q) => q.id == id)).toList();

  bool questDone(QuestDef q) =>
      (questProgress[q.id] ?? 0) >= (questTargets[q.id] ?? double.infinity);

  bool questClaimable(QuestDef q) =>
      questDone(q) && !questClaimed.contains(q.id);

  void claimQuest(QuestDef q) {
    if (!questClaimable(q)) return;
    questClaimed.add(q.id);
    questsCompleted++;
    gems += q.gems;
    notifyListeners();
    save();
  }

  // ---- Tägliche Belohnung ----

  bool get canClaimDaily =>
      lastDailyClaim == null ||
      DateTime.now().difference(lastDailyClaim!) >= const Duration(hours: 20);

  Duration get dailyCooldownRemaining {
    if (canClaimDaily) return Duration.zero;
    return lastDailyClaim!
        .add(const Duration(hours: 20))
        .difference(DateTime.now());
  }

  int get dailyStreakAfterClaim {
    if (lastDailyClaim == null) return 1;
    final since = DateTime.now().difference(lastDailyClaim!);
    return since <= const Duration(hours: 48) ? dailyStreak + 1 : 1;
  }

  double get dailyRewardAmount {
    final base = max(500.0, baseProductionPerSecond * 1800);
    return base * min(dailyStreakAfterClaim, 7);
  }

  int get dailyGemReward => min(dailyStreakAfterClaim, 7);

  (double, int) claimDaily({double multiplier = 1}) {
    if (!canClaimDaily) return (0, 0);
    final gain = dailyRewardAmount * multiplier;
    final gemGain = dailyGemReward;
    dailyStreak = dailyStreakAfterClaim;
    lastDailyClaim = DateTime.now();
    crystals += gain;
    lifetimeCrystals += gain;
    gems += gemGain;
    _questAdd(QuestType.earnCrystals, gain);
    notifyListeners();
    save();
    return (gain, gemGain);
  }

  // ---- Zeitsprung ----

  bool get canTimeWarp =>
      baseProductionPerSecond > 0 &&
      (timeWarpReadyAt == null || DateTime.now().isAfter(timeWarpReadyAt!));

  Duration get timeWarpCooldownRemaining => canTimeWarp
      ? Duration.zero
      : timeWarpReadyAt!.difference(DateTime.now());

  double get timeWarpAmount =>
      baseProductionPerSecond * timeWarpGain.inSeconds;

  double doTimeWarp() {
    if (!canTimeWarp) return 0;
    final gain = timeWarpAmount;
    crystals += gain;
    lifetimeCrystals += gain;
    timeWarpReadyAt = DateTime.now().add(timeWarpCooldown);
    _questAdd(QuestType.earnCrystals, gain);
    notifyListeners();
    save();
    return gain;
  }

  // ---- Prestige ----

  void prestige() {
    if (!canPrestige) return;
    stardust += stardustOnPrestige;
    prestigeCount++;
    crystals = 0;
    owned = {};
    upgradesBought = {};
    boostUntil = null;
    frenzyUntil = null;
    comboCount = 0;
    // BLEIBEN: gems, gemItems, Skins, Artefakte, Labor, Forschung,
    // Erfolge, Level, Sternenstaub, Quests, Expeditionen.
    notifyListeners();
    save();
  }

  // ---- Offline ----

  void collectOfflineEarnings({double multiplier = 1}) {
    final gain = pendingOfflineEarnings * multiplier;
    crystals += gain;
    lifetimeCrystals += gain;
    _questAdd(QuestType.earnCrystals, gain);
    pendingOfflineEarnings = 0;
    pendingOfflineTime = Duration.zero;
    notifyListeners();
  }

  // ---- Sprache / Tutorial ----

  void setLanguage(String? code) {
    langOverride = code;
    L.lang = code ?? L.systemLang;
    notifyListeners();
    save();
  }

  void markTutorialShown() {
    tutorialShown = true;
    save();
  }

  // ------------------------------------------------------------------- Loop

  void startLoop() {
    _lastTick = DateTime.now();
    _scheduleNextGolden(first: true);
    _ensureQuests();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final now = DateTime.now();
      final dt = now.difference(_lastTick).inMilliseconds / 1000.0;
      _lastTick = now;
      if (dt > 0 && dt < 60) {
        secondsPlayed += dt;
        final gain = productionPerSecond * dt;
        if (gain > 0) {
          crystals += gain;
          lifetimeCrystals += gain;
          _questAdd(QuestType.earnCrystals, gain);
        }
        if (labLevel > 0) {
          researchPoints += labRatePerMinute(labLevel) / 60 * dt;
        }
      }
      // Combo-Verfall
      if (comboCount > 0 &&
          _lastTapAt != null &&
          now.difference(_lastTapAt!) >
              const Duration(milliseconds: 1500)) {
        comboCount = 0;
      }
      _updateGolden(now);
      _tickCount++;
      if (_tickCount % 20 == 0) {
        _checkAchievements();
        _checkLevelUp();
        _ensureQuests();
      }
      notifyListeners();
    });
    _autosave?.cancel();
    _autosave = Timer.periodic(const Duration(seconds: 10), (_) => save());
  }

  void _scheduleNextGolden({bool first = false}) {
    // Erster Spawn schnell (Wow-Moment!), danach alle 2-5 Minuten.
    var wait = first ? 30 + _rng.nextInt(60) : 120 + _rng.nextInt(180);
    if (researchDone.contains('golden')) wait = (wait * 0.7).round();
    _nextGoldenAt = DateTime.now().add(Duration(seconds: wait));
  }

  void _updateGolden(DateTime now) {
    if (goldenVisible) {
      if (_goldenExpiresAt != null && now.isAfter(_goldenExpiresAt!)) {
        goldenVisible = false;
        _scheduleNextGolden();
      }
    } else if (_nextGoldenAt != null &&
        now.isAfter(_nextGoldenAt!) &&
        totalGenerators > 0) {
      goldenVisible = true;
      goldenX = 0.1 + _rng.nextDouble() * 0.8;
      goldenY = 0.1 + _rng.nextDouble() * 0.5;
      _goldenExpiresAt = now.add(const Duration(seconds: 20));
    }
  }

  void _checkAchievements() {
    for (final a in kAchievements) {
      if (!achievementsUnlocked.contains(a.id) && a.isMet(this)) {
        achievementsUnlocked.add(a.id);
        gems += 2;
        onAchievement?.call(a);
      }
    }
  }

  void _checkLevelUp() {
    final newLevel = levelForLifetime(lifetimeCrystals);
    if (newLevel > playerLevel) {
      final gemReward = (newLevel - playerLevel) * 3;
      playerLevel = newLevel;
      gems += gemReward;
      onLevelUp?.call(newLevel, gemReward);
    }
  }

  void stopLoop() {
    _ticker?.cancel();
    _autosave?.cancel();
  }

  // ------------------------------------------------------------ Speichern

  static const _saveKey = 'crystal_empire_save_v1';

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _saveKey,
      jsonEncode({
        'crystals': crystals,
        'gems': gems,
        'rp': researchPoints,
        'lifetime': lifetimeCrystals,
        'owned': owned,
        'stardust': stardust,
        'taps': totalTaps,
        'prestigeCount': prestigeCount,
        'expDone': expeditionsCompleted,
        'questsDone': questsCompleted,
        'playtime': secondsPlayed,
        'playerLevel': playerLevel,
        'upgrades': upgradesBought.toList(),
        'gemItems': gemItemsBought.toList(),
        'achievements': achievementsUnlocked.toList(),
        'artifacts': artifactsOwned.toList(),
        'skins': skinsOwned.toList(),
        'selectedSkin': selectedSkin,
        'labLevel': labLevel,
        'research': researchDone.toList(),
        'dailyStreak': dailyStreak,
        'lastDaily': lastDailyClaim?.millisecondsSinceEpoch,
        'lastFreeSpin': lastFreeSpinAt?.millisecondsSinceEpoch,
        'lastAdSpin': lastAdSpinAt?.millisecondsSinceEpoch,
        'warpReady': timeWarpReadyAt?.millisecondsSinceEpoch,
        'boostUntil': boostUntil?.millisecondsSinceEpoch,
        'expeditions': activeExpeditions.map((e) => e.toJson()).toList(),
        'questDay': questDay,
        'questIds': questIds,
        'questProgress': questProgress,
        'questTargets': questTargets,
        'questClaimed': questClaimed.toList(),
        'lang': langOverride,
        'tutorialShown': tutorialShown,
        'savedAt': DateTime.now().millisecondsSinceEpoch,
      }),
    );
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_saveKey);
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      crystals = (data['crystals'] as num?)?.toDouble() ?? 0;
      gems = (data['gems'] as num?)?.toInt() ?? 0;
      researchPoints = (data['rp'] as num?)?.toDouble() ?? 0;
      lifetimeCrystals = (data['lifetime'] as num?)?.toDouble() ?? 0;
      owned = (data['owned'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, (v as num).toInt()));
      stardust = (data['stardust'] as num?)?.toInt() ?? 0;
      totalTaps = (data['taps'] as num?)?.toInt() ?? 0;
      prestigeCount = (data['prestigeCount'] as num?)?.toInt() ?? 0;
      expeditionsCompleted = (data['expDone'] as num?)?.toInt() ?? 0;
      questsCompleted = (data['questsDone'] as num?)?.toInt() ?? 0;
      secondsPlayed = (data['playtime'] as num?)?.toDouble() ?? 0;
      playerLevel = (data['playerLevel'] as num?)?.toInt() ?? 0;
      upgradesBought =
          ((data['upgrades'] as List?) ?? []).map((e) => e.toString()).toSet();
      gemItemsBought =
          ((data['gemItems'] as List?) ?? []).map((e) => e.toString()).toSet();
      achievementsUnlocked = ((data['achievements'] as List?) ?? [])
          .map((e) => e.toString())
          .toSet();
      artifactsOwned =
          ((data['artifacts'] as List?) ?? []).map((e) => e.toString()).toSet();
      skinsOwned =
          ((data['skins'] as List?) ?? ['classic']).map((e) => e.toString()).toSet();
      if (skinsOwned.isEmpty) skinsOwned = {'classic'};
      selectedSkin = (data['selectedSkin'] as String?) ?? 'classic';
      labLevel = (data['labLevel'] as num?)?.toInt() ?? 0;
      researchDone =
          ((data['research'] as List?) ?? []).map((e) => e.toString()).toSet();
      dailyStreak = (data['dailyStreak'] as num?)?.toInt() ?? 0;
      lastDailyClaim = _readTime(data['lastDaily']);
      lastFreeSpinAt = _readTime(data['lastFreeSpin']);
      lastAdSpinAt = _readTime(data['lastAdSpin']);
      timeWarpReadyAt = _readTime(data['warpReady']);
      final boost = _readTime(data['boostUntil']);
      if (boost != null && boost.isAfter(DateTime.now())) boostUntil = boost;
      activeExpeditions = ((data['expeditions'] as List?) ?? [])
          .map((e) => ActiveExpedition.fromJson(e as Map<String, dynamic>))
          .toList();
      questDay = (data['questDay'] as num?)?.toInt() ?? -1;
      questIds =
          ((data['questIds'] as List?) ?? []).map((e) => e.toString()).toList();
      questProgress = (data['questProgress'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, (v as num).toDouble()));
      questTargets = (data['questTargets'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, (v as num).toDouble()));
      questClaimed = ((data['questClaimed'] as List?) ?? [])
          .map((e) => e.toString())
          .toSet();
      langOverride = data['lang'] as String?;
      if (langOverride != null) L.lang = langOverride!;
      tutorialShown = (data['tutorialShown'] as bool?) ?? false;

      final savedAt = _readTime(data['savedAt']);
      if (savedAt != null) {
        var away = DateTime.now().difference(savedAt);
        if (away > maxOfflineTime) away = maxOfflineTime;
        if (away.inSeconds > 30) {
          if (baseProductionPerSecond > 0) {
            pendingOfflineEarnings =
                baseProductionPerSecond * away.inSeconds * offlineRate;
            pendingOfflineTime = away;
          }
          if (labLevel > 0) {
            researchPoints +=
                labRatePerMinute(labLevel) / 60 * away.inSeconds * 0.5;
          }
        }
      }
      _ensureQuests();
    } catch (_) {
      // Beschädigter Spielstand: ignorieren statt crashen.
    }
    notifyListeners();
  }

  static DateTime? _readTime(dynamic ms) => ms is num
      ? DateTime.fromMillisecondsSinceEpoch(ms.toInt())
      : null;

  @override
  void dispose() {
    stopLoop();
    super.dispose();
  }
}
