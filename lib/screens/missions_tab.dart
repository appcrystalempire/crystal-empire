import 'package:flutter/material.dart';

import '../game/expeditions.dart';
import '../game/format.dart';
import '../game/game_state.dart';
import '../i18n/strings.dart';
import '../services/ad_service.dart';

/// Missionen-Tab: Tägliche Belohnung, Quests, Expeditionen, Zeitsprung.
class MissionsTab extends StatelessWidget {
  final GameState game;
  final AdService ads;
  const MissionsTab({super.key, required this.game, required this.ads});

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _claimDailyWithAd(BuildContext context) async {
    final ok = await ads.showRewardedAd(context);
    if (ok && context.mounted) {
      game.registerAdWatch();
      final (gain, gemGain) = game.claimDaily(multiplier: 2);
      _snack(context,
          '🎁 +${formatNumber(gain)} 💎  +$gemGain 💠');
    }
  }

  Future<void> _timeWarp(BuildContext context) async {
    final ok = await ads.showRewardedAd(context);
    if (ok && context.mounted) {
      game.registerAdWatch();
      final gain = game.doTimeWarp();
      _snack(context, '⏩ +${formatNumber(gain)} 💎');
    }
  }

  Future<void> _speedUp(BuildContext context, ActiveExpedition a) async {
    final ok = await ads.showRewardedAd(context);
    if (ok && context.mounted) {
      game.registerAdWatch();
      game.speedUpExpedition(a);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            _dailyCard(context),
            const SizedBox(height: 8),
            _wheelCard(context),
            const SizedBox(height: 8),
            _questSection(context),
            const SizedBox(height: 8),
            _expeditionSection(context),
            const SizedBox(height: 8),
            _timeWarpCard(context),
          ],
        );
      },
    );
  }

  // ---- Tägliche Belohnung ----

  Widget _dailyCard(BuildContext context) {
    return Card(
      color: const Color(0xFF1E1A33),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('🎁', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(L.t('daily.title'),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(
                        game.dailyStreak > 0
                            ? L.tp('daily.streak',
                                {'n': '${game.dailyStreak}'})
                            : L.t('daily.hint'),
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.55)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (game.canClaimDaily) ...[
              Text(
                  '💎 ${formatNumber(game.dailyRewardAmount)}  +  💠 ${game.dailyGemReward}'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        final (gain, gemGain) = game.claimDaily();
                        _snack(context,
                            '🎁 +${formatNumber(gain)} 💎  +$gemGain 💠');
                      },
                      child: Text(L.t('daily.claim')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _claimDailyWithAd(context),
                      child: Text(L.t('daily.claim2x')),
                    ),
                  ),
                ],
              ),
            ] else
              Text(
                L.tp('daily.next',
                    {'t': formatDuration(game.dailyCooldownRemaining)}),
                style: TextStyle(color: Colors.white.withOpacity(0.55)),
              ),
          ],
        ),
      ),
    );
  }

  // ---- Glücksrad ----

  Future<void> _adSpin(BuildContext context) async {
    final ok = await ads.showRewardedAd(context);
    if (ok && context.mounted) {
      game.registerAdWatch();
      final msg = game.spinWheel(free: false);
      if (msg.isNotEmpty) _snack(context, msg);
    }
  }

  Widget _wheelCard(BuildContext context) {
    return Card(
      color: const Color(0xFF1E1A33),
      child: ListTile(
        leading: const Text('🎡', style: TextStyle(fontSize: 28)),
        title: Text(L.t('wheel.title'),
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          game.freeSpinAvailable
              ? L.t('wheel.free')
              : L.tp('wheel.freeIn',
                  {'t': formatDuration(game.freeSpinCooldown)}),
          style: TextStyle(color: Colors.white.withOpacity(0.55)),
        ),
        trailing: game.freeSpinAvailable
            ? FilledButton(
                onPressed: () {
                  final msg = game.spinWheel(free: true);
                  if (msg.isNotEmpty) _snack(context, msg);
                },
                child: Text(L.t('wheel.spin')),
              )
            : OutlinedButton(
                onPressed:
                    game.adSpinAvailable ? () => _adSpin(context) : null,
                child: Text(L.t('wheel.adSpin')),
              ),
      ),
    );
  }

  // ---- Quests ----

  Widget _questSection(BuildContext context) {
    return Card(
      color: const Color(0xFF1E1A33),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📜 ${L.t('quests.title')}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            for (final q in game.todaysQuests) ...[
              Builder(builder: (context) {
                final target = game.questTargets[q.id] ?? 1;
                final prog = (game.questProgress[q.id] ?? 0).clamp(0, target);
                final claimed = game.questClaimed.contains(q.id);
                final name = q.name(target, formatNumber(target));
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Text(q.emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: const TextStyle(fontSize: 13)),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: prog / target,
                                minHeight: 4,
                                backgroundColor:
                                    Colors.white.withOpacity(0.08),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      claimed
                          ? const Icon(Icons.check_circle,
                              color: Colors.greenAccent)
                          : game.questClaimable(q)
                              ? FilledButton(
                                  onPressed: () {
                                    game.claimQuest(q);
                                    _snack(context, '📜 +${q.gems} 💠');
                                  },
                                  child: Text('+${q.gems} 💠'),
                                )
                              : Text('+${q.gems} 💠',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color:
                                          Colors.white.withOpacity(0.4))),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  // ---- Expeditionen ----

  Widget _expeditionSection(BuildContext context) {
    return Card(
      color: const Color(0xFF1E1A33),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🗺️ ${L.t('exp.title')} '
              '(${game.activeExpeditions.length}/${game.expeditionSlots})',
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              L.t('exp.info'),
              style: TextStyle(
                  fontSize: 12, color: Colors.white.withOpacity(0.55)),
            ),
            const SizedBox(height: 8),

            // Laufende Expeditionen
            for (final a in List.of(game.activeExpeditions))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Text(a.def.emoji, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        a.done
                            ? '${a.def.name} — ${L.t('exp.done')}'
                            : '${a.def.name} — ${formatDuration(a.remaining)}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    if (a.done)
                      FilledButton(
                        onPressed: () {
                          final (gain, gemGain, artifactMsg) =
                              game.collectExpedition(a);
                          _snack(
                              context,
                              '🗺️ +${formatNumber(gain)} 💎'
                              '${gemGain > 0 ? '  +$gemGain 💠' : ''}');
                          if (artifactMsg != null) {
                            Future.delayed(
                                const Duration(milliseconds: 600), () {
                              if (context.mounted) {
                                _snack(context, artifactMsg);
                              }
                            });
                          }
                        },
                        child: Text(L.t('exp.collect')),
                      )
                    else
                      TextButton(
                        onPressed: () => _speedUp(context, a),
                        child: Text(L.t('exp.speedup')),
                      ),
                  ],
                ),
              ),

            // Neue Expedition starten
            if (game.canStartExpedition) ...[
              const Divider(height: 20),
              for (final def in kExpeditions)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text(def.emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(def.name,
                                style: const TextStyle(fontSize: 13)),
                            Text(
                              '${formatDuration(def.duration)} · '
                              '💎 + ${def.gemChancePct}% 💠',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white.withOpacity(0.5)),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => game.startExpedition(def),
                        child: Text(L.t('exp.start')),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  // ---- Zeitsprung ----

  Widget _timeWarpCard(BuildContext context) {
    return Card(
      color: const Color(0xFF1E1A33),
      child: ListTile(
        leading: const Text('⏩', style: TextStyle(fontSize: 28)),
        title: Text(L.t('warp.title'),
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          game.canTimeWarp
              ? L.tp('warp.desc', {'x': formatNumber(game.timeWarpAmount)})
              : game.baseProductionPerSecond <= 0
                  ? L.t('warp.needGen')
                  : L.tp('warp.cooldown', {
                      't': formatDuration(game.timeWarpCooldownRemaining)
                    }),
          style: TextStyle(color: Colors.white.withOpacity(0.55)),
        ),
        trailing: FilledButton(
          onPressed: game.canTimeWarp ? () => _timeWarp(context) : null,
          child: Text(L.t('warp.go')),
        ),
      ),
    );
  }
}
