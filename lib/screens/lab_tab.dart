import 'package:flutter/material.dart';

import '../game/format.dart';
import '../game/game_state.dart';
import '../game/research.dart';
import '../i18n/strings.dart';

/// Labor-Tab: Forschungspunkte generieren und Forschungsbaum freischalten.
class LabTab extends StatelessWidget {
  final GameState game;
  const LabTab({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        if (!game.labUnlocked) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔬', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text(
                    L.tp('lab.locked',
                        {'x': formatNumber(GameState.labUnlockAt)}),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withOpacity(0.6)),
                  ),
                ],
              ),
            ),
          );
        }

        final branches = ['prod', 'mining', 'time'];
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // Labor-Status
            Card(
              color: const Color(0xFF1E1A33),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('🔬', style: TextStyle(fontSize: 32)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                L.tp('lab.level', {'n': '${game.labLevel}'}),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16),
                              ),
                              Text(
                                game.labLevel > 0
                                    ? L.tp('lab.rate', {
                                        'x': labRatePerMinute(game.labLevel)
                                            .toStringAsFixed(0)
                                      })
                                    : L.t('lab.buyFirst'),
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withOpacity(0.55)),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '🔬 ${formatNumber(game.researchPoints)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed:
                            game.canUpgradeLab ? game.upgradeLab : null,
                        child: Text(
                            '${L.t('lab.upgrade')} — 💎 ${formatNumber(game.labCost)}'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Forschungszweige
            for (final branch in branches) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                child: Text(
                  L.t('lab.branch.$branch'),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              for (final r in kResearch.where((r) => r.branch == branch))
                _researchCard(context, r),
            ],
          ],
        );
      },
    );
  }

  Widget _researchCard(BuildContext context, ResearchDef r) {
    final done = game.researchDone.contains(r.id);
    final available = game.researchAvailable(r);
    final locked = !done && !available;

    return Card(
      color: done
          ? const Color(0xFF243524)
          : (locked ? const Color(0xFF17142A) : const Color(0xFF1E1A33)),
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: Text(locked ? '🔒' : r.emoji,
            style: const TextStyle(fontSize: 26)),
        title: Text(
          r.name,
          style: TextStyle(
              color: locked ? Colors.white.withOpacity(0.4) : null),
        ),
        subtitle: Text(
          locked && r.requires != null
              ? L.tp('lab.requires', {
                  'name': kResearch
                      .firstWhere((x) => x.id == r.requires)
                      .name
                })
              : r.description,
          style: TextStyle(color: Colors.white.withOpacity(0.5)),
        ),
        trailing: done
            ? const Icon(Icons.check_circle, color: Colors.greenAccent)
            : FilledButton(
                onPressed:
                    game.canResearch(r) ? () => game.doResearch(r) : null,
                child: Text('🔬 ${formatNumber(r.cost)}'),
              ),
      ),
    );
  }
}
