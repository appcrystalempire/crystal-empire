import 'package:flutter/material.dart';

import '../game/format.dart';
import '../game/game_state.dart';
import '../game/generators.dart';
import '../game/skins.dart';
import '../game/upgrades.dart';
import '../i18n/strings.dart';

/// Shop-Tab: Generatoren, Upgrades und Gem-Shop.
class ShopTab extends StatefulWidget {
  final GameState game;
  const ShopTab({super.key, required this.game});

  @override
  State<ShopTab> createState() => _ShopTabState();
}

class _ShopTabState extends State<ShopTab> {
  int _section = 0; // 0=Generatoren, 1=Upgrades, 2=Gems
  int _buyAmount = 1;

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    return ListenableBuilder(
      listenable: g,
      builder: (context, _) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 0, label: Text(L.t('shop.generators'))),
                  ButtonSegment(value: 1, label: Text(L.t('shop.upgrades'))),
                  ButtonSegment(value: 2, label: Text('💠 ${g.gems}')),
                ],
                selected: {_section},
                onSelectionChanged: (s) => setState(() => _section = s.first),
              ),
            ),
            if (_section == 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 1, label: Text('×1')),
                        ButtonSegment(value: 10, label: Text('×10')),
                      ],
                      selected: {_buyAmount},
                      onSelectionChanged: (s) =>
                          setState(() => _buyAmount = s.first),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: switch (_section) {
                0 => _buildGenerators(g),
                1 => _buildUpgrades(g),
                _ => _buildGemShop(g),
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildGenerators(GameState g) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: kGenerators.length,
      itemBuilder: (context, i) {
        final gen = kGenerators[i];
        final count = g.owned[gen.id] ?? 0;
        final cost = g.costOfN(gen, _buyAmount);
        final affordable = g.canAffordN(gen, _buyAmount);

        final prevOwned =
            i == 0 || (g.owned[kGenerators[i - 1].id] ?? 0) > 0;
        final visible = count > 0 ||
            prevOwned ||
            g.lifetimeCrystals >= gen.baseCost * 0.5;
        if (!visible) {
          return const ListTile(
            leading: Text('❓', style: TextStyle(fontSize: 28)),
            title: Text('???'),
          );
        }

        final next = nextMilestone(count);
        return Card(
          color: const Color(0xFF1E1A33),
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            child: Row(
              children: [
                Text(gen.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${gen.name}  ×$count',
                          style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        count > 0
                            ? L.tp('shop.total', {
                                'x': formatNumber(g.generatorProduction(gen) *
                                    g.globalMultiplier)
                              })
                            : L.tp('shop.each',
                                {'x': formatNumber(gen.baseProduction)}),
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.55)),
                      ),
                      if (next != null && count > 0) ...[
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: count / next,
                            minHeight: 4,
                            backgroundColor: Colors.white.withOpacity(0.08),
                          ),
                        ),
                        Text(
                          L.tp('shop.milestone', {'n': '$next'}),
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.amber.withOpacity(0.8)),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed:
                      affordable ? () => g.buyN(gen, _buyAmount) : null,
                  child: Text('💎 ${formatNumber(cost)}'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUpgrades(GameState g) {
    final visible = kUpgrades.where(g.upgradeVisible).toList();
    if (visible.isEmpty) {
      return Center(
        child: Text(
          L.t('shop.upgradesSoon'),
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withOpacity(0.5)),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: visible.length,
      itemBuilder: (context, i) {
        final u = visible[i];
        final bought = g.upgradesBought.contains(u.id);
        return Card(
          color: const Color(0xFF1E1A33),
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Text(u.emoji, style: const TextStyle(fontSize: 28)),
            title: Text(u.name),
            subtitle: Text(
              u.description,
              style: TextStyle(color: Colors.white.withOpacity(0.55)),
            ),
            trailing: bought
                ? const Icon(Icons.check_circle, color: Colors.greenAccent)
                : FilledButton(
                    onPressed:
                        g.canBuyUpgrade(u) ? () => g.buyUpgrade(u) : null,
                    child: Text('💎 ${formatNumber(u.cost)}'),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildGemShop(GameState g) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(
          color: const Color(0xFF2A2440),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              L.t('shop.gemInfo'),
              style: TextStyle(
                  fontSize: 13, color: Colors.white.withOpacity(0.7)),
            ),
          ),
        ),
        const SizedBox(height: 4),
        for (final item in kGemItems)
          Card(
            color: const Color(0xFF1E1A33),
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading:
                  Text(item.emoji, style: const TextStyle(fontSize: 28)),
              title: Text(item.name),
              subtitle: Text(
                item.description,
                style: TextStyle(color: Colors.white.withOpacity(0.55)),
              ),
              trailing: (item.oneTime && g.gemItemsBought.contains(item.id))
                  ? const Icon(Icons.check_circle, color: Colors.greenAccent)
                  : FilledButton(
                      onPressed: g.canBuyGemItem(item)
                          ? () => g.buyGemItem(item)
                          : null,
                      child: Text('💠 ${item.cost}'),
                    ),
            ),
          ),

        // ---- Kristall-Skins ----
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            L.t('skins.title'),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
        const SizedBox(height: 8),
        for (final s in kSkins)
          Card(
            color: const Color(0xFF1E1A33),
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                      colors: [s.light, s.base, s.deep],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
              ),
              title: Text(s.name),
              trailing: g.selectedSkin == s.id
                  ? Text(L.t('skins.active'),
                      style: const TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold))
                  : g.skinsOwned.contains(s.id)
                      ? OutlinedButton(
                          onPressed: () => g.selectSkin(s.id),
                          child: Text(L.t('skins.select')),
                        )
                      : FilledButton(
                          onPressed:
                              g.canBuySkin(s) ? () => g.buySkin(s) : null,
                          child: Text('💠 ${s.cost}'),
                        ),
            ),
          ),
      ],
    );
  }
}
