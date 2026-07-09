import 'package:flutter/material.dart';

import '../game/format.dart';
import '../game/game_state.dart';
import '../i18n/strings.dart';
import '../services/ad_service.dart';
import 'lab_tab.dart';
import 'mine_tab.dart';
import 'missions_tab.dart';
import 'more_tab.dart';
import 'shop_tab.dart';

class HomeScreen extends StatefulWidget {
  final GameState game;
  const HomeScreen({super.key, required this.game});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final AdService _ads = AdService();

  @override
  void initState() {
    super.initState();
    _ads.init();
    widget.game.onAchievement = (a) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(L.tp('msg.achievement', {'name': '${a.emoji} ${a.name}'})),
          backgroundColor: const Color(0xFF2E5C2E),
        ),
      );
    };
    widget.game.onLevelUp = (level, gemReward) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(L.tp(
              'msg.levelUp', {'n': '$level', 'g': '$gemReward'})),
          backgroundColor: const Color(0xFF3D2E5C),
        ),
      );
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.game.pendingOfflineEarnings > 0) {
        _showOfflineDialog();
      } else if (!widget.game.tutorialShown) {
        _showTutorial();
      }
    });
  }

  void _showTutorial() {
    widget.game.markTutorialShown();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.t('tut.title')),
        content: Text(L.t('tut.body')),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(L.t('tut.go')),
          ),
        ],
      ),
    );
  }

  void _showOfflineDialog() {
    final g = widget.game;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(L.t('offline.title')),
        content: Text(L.tp('offline.body', {
          'time': formatDuration(g.pendingOfflineTime),
          'x': formatNumber(g.pendingOfflineEarnings),
        })),
        actions: [
          TextButton(
            onPressed: () {
              g.collectOfflineEarnings();
              Navigator.of(ctx).pop();
            },
            child: Text(L.t('offline.collect')),
          ),
          FilledButton(
            onPressed: () async {
              final ok = await _ads.showRewardedAd(ctx);
              if (ok) {
                g.registerAdWatch();
                g.collectOfflineEarnings(multiplier: 2);
              } else {
                g.collectOfflineEarnings();
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(L.t('offline.collect2x')),
          ),
        ],
      ),
    );
  }

  Future<void> _onBoostPressed() async {
    final ok = await _ads.showRewardedAd(context);
    if (ok) {
      widget.game.registerAdWatch();
      widget.game.activateBoost();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L.t('msg.boostActivated'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    return ListenableBuilder(
      listenable: g,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '💎 ${formatNumber(g.crystals)}   💠 ${g.gems}',
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${formatNumber(g.productionPerSecond)}/s'
                  '  ·  🎖️${g.playerLevel}'
                  '${g.stardust > 0 ? '  ·  ✨${g.stardust}' : ''}'
                  '${g.frenzyActive ? '  ·  🌟×7 ${g.frenzyRemaining.inSeconds}s' : ''}',
                  style: TextStyle(
                      fontSize: 12,
                      color: g.frenzyActive
                          ? Colors.amber
                          : Colors.white.withOpacity(0.6)),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: g.boostActive
                    ? Center(
                        child: Text(
                          '🚀 ${formatDuration(g.boostRemaining)}',
                          style: const TextStyle(
                              color: Colors.amber,
                              fontWeight: FontWeight.bold),
                        ),
                      )
                    : TextButton.icon(
                        onPressed: _onBoostPressed,
                        icon: const Text('🎬'),
                        label: Text(L.t('hud.boost')),
                      ),
              ),
            ],
          ),
          body: IndexedStack(
            index: _tab,
            children: [
              MineTab(game: g),
              ShopTab(game: g),
              LabTab(game: g),
              MissionsTab(game: g, ads: _ads),
              MoreTab(game: g),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.diamond_outlined),
                  label: L.t('tab.mine')),
              NavigationDestination(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: L.t('tab.shop')),
              NavigationDestination(
                  icon: Badge(
                    isLabelVisible: g.labBadge,
                    child: const Icon(Icons.science_outlined),
                  ),
                  label: L.t('tab.lab')),
              NavigationDestination(
                  icon: Badge(
                    isLabelVisible: g.missionsBadge,
                    child: const Icon(Icons.map_outlined),
                  ),
                  label: L.t('tab.missions')),
              NavigationDestination(
                  icon: const Icon(Icons.menu),
                  label: L.t('tab.more')),
            ],
          ),
        );
      },
    );
  }
}
