import 'dart:ui';

import '../i18n/strings.dart';

/// Kristall-Skins: kosmetisch, kaufbar mit 💠 Gems.
/// Personalisierung + sinnvoller Gem-Sink (wichtig für spätere IAP).
class SkinDef {
  final String id;
  final int cost; // 0 = gratis
  final Color base;
  final Color deep;
  final Color light;

  const SkinDef({
    required this.id,
    required this.cost,
    required this.base,
    required this.deep,
    required this.light,
  });

  String get name => L.t('skin.$id');
}

const List<SkinDef> kSkins = [
  SkinDef(
    id: 'classic',
    cost: 0,
    base: Color(0xFF9C6BFF),
    deep: Color(0xFF5B2ECC),
    light: Color(0xFFD3BFFF),
  ),
  SkinDef(
    id: 'emerald',
    cost: 25,
    base: Color(0xFF3DDC84),
    deep: Color(0xFF0E8A4B),
    light: Color(0xFFB8F5D3),
  ),
  SkinDef(
    id: 'ruby',
    cost: 25,
    base: Color(0xFFFF5A7A),
    deep: Color(0xFFB01E3E),
    light: Color(0xFFFFC2CE),
  ),
  SkinDef(
    id: 'gold',
    cost: 50,
    base: Color(0xFFFFC93C),
    deep: Color(0xFFB8860B),
    light: Color(0xFFFFF3C4),
  ),
  SkinDef(
    id: 'ice',
    cost: 100,
    base: Color(0xFF5AD7FF),
    deep: Color(0xFF1273A6),
    light: Color(0xFFD1F4FF),
  ),
];

SkinDef skinById(String id) =>
    kSkins.firstWhere((s) => s.id == id, orElse: () => kSkins.first);
