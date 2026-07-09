/// Formatiert große Zahlen kompakt: 1,5K / 2,3M / 4,7B usw.
String formatNumber(double value) {
  if (value < 0) return '-${formatNumber(-value)}';
  const suffixes = ['', 'K', 'M', 'B', 'T', 'Qa', 'Qi', 'Sx', 'Sp'];
  int tier = 0;
  while (value >= 1000 && tier < suffixes.length - 1) {
    value /= 1000;
    tier++;
  }
  String s;
  if (tier == 0) {
    s = value.floor().toString();
  } else if (value >= 100) {
    s = value.toStringAsFixed(0);
  } else {
    s = value.toStringAsFixed(1).replaceAll('.', ',');
  }
  return '$s${suffixes[tier]}';
}

/// Formatiert eine Dauer wie "2h 15m" oder "45s".
String formatDuration(Duration d) {
  if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes % 60}m';
  if (d.inMinutes > 0) return '${d.inMinutes}m ${d.inSeconds % 60}s';
  return '${d.inSeconds}s';
}
