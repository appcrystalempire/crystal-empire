import 'package:flutter/material.dart';

import '../game/achievements.dart';
import '../game/artifacts.dart';
import '../game/format.dart';
import '../game/game_state.dart';
import '../i18n/strings.dart';

/// Mehr-Tab: Prestige, Erfolge, Statistiken, Einstellungen.
class MoreTab extends StatelessWidget {
  final GameState game;
  const MoreTab({super.key, required this.game});

  void _confirmPrestige(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.t('prestige.confirmTitle')),
        content: Text(L.tp('prestige.confirmBody', {
          'n': '${game.stardustOnPrestige}',
          'pct': '${game.stardustOnPrestige * 10}',
        })),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(L.t('common.cancel')),
          ),
          FilledButton(
            onPressed: () {
              game.prestige();
              Navigator.of(ctx).pop();
            },
            child: Text(L.t('prestige.button')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        final unlocked = game.achievementsUnlocked.length;
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // ---- Spieler-Level ----
            Card(
              color: const Color(0xFF1E1A33),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '🎖️ ${L.tp('level.title', {
                                'n': '${game.playerLevel}'
                              })}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          '${(game.levelProgress * 100).round()}%',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.5)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: game.levelProgress,
                        minHeight: 6,
                        backgroundColor: Colors.white.withOpacity(0.08),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      L.t('level.hint'),
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.45)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ---- Prestige ----
            Card(
              color: const Color(0xFF1E1A33),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      '✨ ${L.tp('prestige.stardust', {'n': '${game.stardust}'})}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    if (game.prestigeCount > 0)
                      Text(
                        L.tp('prestige.count', {'n': '${game.prestigeCount}'}),
                        style:
                            TextStyle(color: Colors.white.withOpacity(0.5)),
                      ),
                    const SizedBox(height: 8),
                    Text(L.tp('prestige.lifetime',
                        {'x': formatNumber(game.lifetimeCrystals)})),
                    const SizedBox(height: 4),
                    Text(
                      game.canPrestige
                          ? L.tp('prestige.now',
                              {'n': '${game.stardustOnPrestige}'})
                          : L.tp('prestige.nextAt',
                              {'x': formatNumber(_nextThreshold(game))}),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: game.canPrestige
                            ? () => _confirmPrestige(context)
                            : null,
                        child: Text('✨ ${L.t('prestige.button')}'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ---- Multiplikatoren ----
            Card(
              color: const Color(0xFF1E1A33),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(L.t('prestige.multipliers'),
                        style:
                            const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _row('✨ ${L.t('mult.stardust')}',
                        '+${((game.prestigeMultiplier - 1) * 100).round()}%'),
                    _row('🏆 ${L.t('mult.achievements')}',
                        '+${((game.achievementMultiplier - 1) * 100).round()}%'),
                    _row('⚡ ${L.t('mult.upgrades')}',
                        '×${game.upgradeGlobalMultiplier.toStringAsFixed(0)}'),
                    _row('🔬 ${L.t('mult.research')}',
                        '×${game.researchProdMultiplier.toStringAsFixed(2)}'),
                    _row('💠 ${L.t('mult.gems')}',
                        '×${game.gemProdMultiplier.toStringAsFixed(1)}'),
                    _row('🏺 ${L.t('mult.artifacts')}',
                        '+${((game.artifactMultiplier - 1) * 100).round()}%'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ---- Statistiken ----
            Card(
              color: const Color(0xFF1E1A33),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('📊 ${L.t('stats.title')}',
                        style:
                            const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _row(L.t('stats.taps'), formatNumber(game.totalTaps.toDouble())),
                    _row(L.t('stats.crystals'),
                        formatNumber(game.lifetimeCrystals)),
                    _row(L.t('stats.expeditions'),
                        '${game.expeditionsCompleted}'),
                    _row(L.t('stats.quests'), '${game.questsCompleted}'),
                    _row(L.t('stats.playtime'),
                        formatDuration(
                            Duration(seconds: game.secondsPlayed.round()))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ---- Einstellungen ----
            Card(
              color: const Color(0xFF1E1A33),
              child: ListTile(
                leading: const Text('🌐', style: TextStyle(fontSize: 24)),
                title: Text(L.t('settings.language')),
                trailing: DropdownButton<String>(
                  value: L.lang,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(value: 'de', child: Text('Deutsch')),
                  ],
                  onChanged: (v) => game.setLanguage(v),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---- Artefakt-Sammlung ----
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                L.tp('col.title', {
                  'a': '${game.artifactsOwned.length}',
                  'b': '${kArtifacts.length}',
                }),
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
              child: Text(
                L.t('col.info'),
                style: TextStyle(
                    fontSize: 12, color: Colors.white.withOpacity(0.55)),
              ),
            ),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (final art in kArtifacts)
                  Builder(builder: (context) {
                    final foundIt = game.artifactsOwned.contains(art.id);
                    final rarityColor = switch (art.rarity) {
                      1 => Colors.white54,
                      2 => Colors.lightBlueAccent,
                      3 => Colors.purpleAccent,
                      _ => Colors.amber,
                    };
                    return Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1A33),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: foundIt
                              ? rarityColor
                              : Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(foundIt ? art.emoji : '❓',
                              style: const TextStyle(fontSize: 26)),
                          const SizedBox(height: 4),
                          Text(
                            foundIt ? art.name : '???',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 9,
                                color: foundIt
                                    ? rarityColor
                                    : Colors.white.withOpacity(0.3)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (foundIt)
                            Text(
                              '+${art.bonusPct.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                  fontSize: 9, color: Colors.greenAccent),
                            ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
            const SizedBox(height: 16),

            // ---- Erfolge ----
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                L.tp('ach.title',
                    {'a': '$unlocked', 'b': '${kAchievements.length}'}),
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
              child: Text(
                L.t('ach.bonus'),
                style: TextStyle(
                    fontSize: 12, color: Colors.white.withOpacity(0.55)),
              ),
            ),
            for (final a in kAchievements) _achievementCard(a),
          ],
        );
      },
    );
  }

  Widget _achievementCard(AchievementDef a) {
    final done = game.achievementsUnlocked.contains(a.id);
    final prog = done ? 1.0 : a.progress(game);
    return Card(
      color: done ? const Color(0xFF243524) : const Color(0xFF1E1A33),
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        leading: Text(done ? a.emoji : '🔒',
            style: const TextStyle(fontSize: 24)),
        title: Text(a.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a.description,
                style: TextStyle(color: Colors.white.withOpacity(0.55))),
            if (!done) ...[
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: prog,
                  minHeight: 3,
                  backgroundColor: Colors.white.withOpacity(0.08),
                ),
              ),
            ],
          ],
        ),
        trailing: done
            ? const Icon(Icons.check_circle, color: Colors.greenAccent)
            : null,
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      );

  double _nextThreshold(GameState g) {
    final next = g.stardust + 1;
    return next * next * 1e7;
  }
}
