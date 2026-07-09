import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/format.dart';
import '../game/game_state.dart';
import '../game/skins.dart';
import '../i18n/strings.dart';

/// Haupt-Tab: gezeichneter Kristall, Partikel, Krit-Taps, Golden Crystal.
class MineTab extends StatefulWidget {
  final GameState game;
  const MineTab({super.key, required this.game});

  @override
  State<MineTab> createState() => _MineTabState();
}

class _MineTabState extends State<MineTab> with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _particles;
  late final AnimationController _goldenBounce;
  final List<_FloatingText> _floats = [];
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.92,
      upperBound: 1.0,
      value: 1.0,
    );
    _particles = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
    _goldenBounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      lowerBound: 0.85,
      upperBound: 1.15,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    _particles.dispose();
    _goldenBounce.dispose();
    super.dispose();
  }

  void _onTap(TapDownDetails details) {
    final (gain, crit) = widget.game.tap();
    HapticFeedback.lightImpact();
    if (crit) HapticFeedback.heavyImpact();
    _pulse.reverse().then((_) => _pulse.forward());

    final float = _FloatingText(
      text: crit ? '💥 +${formatNumber(gain)}' : '+${formatNumber(gain)}',
      crit: crit,
      x: details.localPosition.dx + _rng.nextDouble() * 40 - 20,
      y: details.localPosition.dy,
    );
    setState(() => _floats.add(float));
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _floats.remove(float));
    });
  }

  void _onGoldenTap() {
    final msg = widget.game.tapGolden();
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFF8A6D00)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    return LayoutBuilder(builder: (context, constraints) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _onTap,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _particles,
                  builder: (context, _) => CustomPaint(
                    painter: _ParticlePainter(_particles.value),
                  ),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: _pulse,
                    child: ListenableBuilder(
                      listenable: g,
                      builder: (context, _) => CustomPaint(
                        size: const Size(200, 220),
                        painter: _CrystalPainter(
                          glowStrength: g.frenzyActive
                              ? 1.0
                              : (g.boostActive ? 0.7 : 0.4),
                          golden: g.frenzyActive,
                          skin: g.skin,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    L.t('mine.tapHint'),
                    style: TextStyle(color: Colors.white.withOpacity(0.5)),
                  ),
                  const SizedBox(height: 4),
                  ListenableBuilder(
                    listenable: g,
                    builder: (context, _) => Column(
                      children: [
                        Text(
                          L.tp('mine.perTap',
                              {'x': formatNumber(g.tapPower)}),
                          style: TextStyle(
                              color: g.skin.base,
                              fontWeight: FontWeight.bold),
                        ),
                        if (g.comboCount > 1)
                          Text(
                            '🔥 ${L.tp('mine.combo', {
                                  'x': g.comboMultiplier.toStringAsFixed(2),
                                  'n': '${g.comboCount}',
                                })}',
                            style: const TextStyle(
                                fontSize: 13,
                                color: Colors.orangeAccent,
                                fontWeight: FontWeight.bold),
                          ),
                        if (g.critChance > 0)
                          Text(
                            L.tp('mine.crit',
                                {'n': '${(g.critChance * 100).round()}'}),
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.amber.withOpacity(0.8)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ListenableBuilder(
              listenable: g,
              builder: (context, _) {
                if (!g.goldenVisible) return const SizedBox.shrink();
                return Positioned(
                  left: g.goldenX * (constraints.maxWidth - 70),
                  top: g.goldenY * (constraints.maxHeight - 160) + 20,
                  child: GestureDetector(
                    onTapDown: (_) => _onGoldenTap(),
                    child: ScaleTransition(
                      scale: _goldenBounce,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.amber.withOpacity(0.6),
                              blurRadius: 24,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child:
                            const Text('🌟', style: TextStyle(fontSize: 48)),
                      ),
                    ),
                  ),
                );
              },
            ),
            for (final f in _floats)
              _FloatingTextWidget(key: ValueKey(f), data: f),
          ],
        ),
      );
    });
  }
}

// ---------------------------------------------------------- Kristall-Grafik

class _CrystalPainter extends CustomPainter {
  final double glowStrength;
  final bool golden;
  final SkinDef skin;
  _CrystalPainter(
      {required this.glowStrength, required this.golden, required this.skin});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bei Frenzy leuchtet der Kristall golden, sonst im gewählten Skin.
    final baseColor = golden ? const Color(0xFFFFC93C) : skin.base;
    final deepColor = golden ? const Color(0xFFB8860B) : skin.deep;
    final lightColor = golden ? const Color(0xFFFFF3C4) : skin.light;

    final gem = Path()
      ..moveTo(w * 0.35, h * 0.08)
      ..lineTo(w * 0.65, h * 0.08)
      ..lineTo(w * 0.94, h * 0.38)
      ..lineTo(w * 0.50, h * 0.96)
      ..lineTo(w * 0.06, h * 0.38)
      ..close();

    canvas.drawPath(
      gem,
      Paint()
        ..color = baseColor.withOpacity(glowStrength * 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );

    canvas.drawPath(
      gem,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [lightColor, baseColor, deepColor],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    final facet = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawLine(
        Offset(w * 0.06, h * 0.38), Offset(w * 0.94, h * 0.38), facet);
    canvas.drawLine(
        Offset(w * 0.35, h * 0.08), Offset(w * 0.50, h * 0.96), facet);
    canvas.drawLine(
        Offset(w * 0.65, h * 0.08), Offset(w * 0.50, h * 0.96), facet);
    canvas.drawLine(
        Offset(w * 0.35, h * 0.08), Offset(w * 0.06, h * 0.38), facet);
    canvas.drawLine(
        Offset(w * 0.65, h * 0.08), Offset(w * 0.94, h * 0.38), facet);

    final shine = Path()
      ..moveTo(w * 0.38, h * 0.12)
      ..lineTo(w * 0.48, h * 0.12)
      ..lineTo(w * 0.22, h * 0.34)
      ..lineTo(w * 0.14, h * 0.30)
      ..close();
    canvas.drawPath(shine, Paint()..color = Colors.white.withOpacity(0.45));

    _sparkle(canvas, Offset(w * 0.70, h * 0.22), 5,
        Colors.white.withOpacity(0.9));
    _sparkle(canvas, Offset(w * 0.30, h * 0.55), 3.5,
        Colors.white.withOpacity(0.7));
  }

  void _sparkle(Canvas canvas, Offset c, double r, Color color) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c - Offset(r, 0), c + Offset(r, 0), p);
    canvas.drawLine(c - Offset(0, r), c + Offset(0, r), p);
  }

  @override
  bool shouldRepaint(covariant _CrystalPainter old) =>
      old.glowStrength != glowStrength ||
      old.golden != golden ||
      old.skin.id != skin.id;
}

// ------------------------------------------------------ Partikel-Hintergrund

class _ParticlePainter extends CustomPainter {
  final double t;
  _ParticlePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (int i = 0; i < 26; i++) {
      final seed = (i * 0.6180339887) % 1.0;
      final x = ((seed * 13.7) % 1.0) * size.width;
      final speed = 0.35 + seed * 0.65;
      final y = size.height * (1.15 - ((t * speed * 4 + seed) % 1.15));
      final s = 3.0 + seed * 6.0;
      paint.color = const Color(0xFF9C6BFF).withOpacity(0.05 + seed * 0.13);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(pi / 4);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: s, height: s),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) => old.t != t;
}

// ----------------------------------------------------------- Schwebende +X

class _FloatingText {
  final String text;
  final bool crit;
  final double x;
  final double y;
  _FloatingText(
      {required this.text,
      required this.crit,
      required this.x,
      required this.y});
}

class _FloatingTextWidget extends StatefulWidget {
  final _FloatingText data;
  const _FloatingTextWidget({super.key, required this.data});

  @override
  State<_FloatingTextWidget> createState() => _FloatingTextWidgetState();
}

class _FloatingTextWidgetState extends State<_FloatingTextWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Positioned(
        left: widget.data.x,
        top: widget.data.y - _c.value * 80,
        child: Opacity(
          opacity: 1 - _c.value,
          child: Text(
            widget.data.text,
            style: TextStyle(
              fontSize: widget.data.crit ? 26 : 20,
              fontWeight: FontWeight.bold,
              color: widget.data.crit ? Colors.orangeAccent : Colors.amber,
            ),
          ),
        ),
      ),
    );
  }
}
