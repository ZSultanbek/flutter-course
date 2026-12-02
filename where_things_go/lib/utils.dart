/// "Leanne Graham" → "LG".
String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}

/// -37.3159, 81.1496 → "37.32° S, 81.15° E".
String formatCoords(double lat, double lng) {
  final ns = lat < 0 ? 'S' : 'N';
  final ew = lng < 0 ? 'W' : 'E';
  return '${lat.abs().toStringAsFixed(2)}° $ns, '
      '${lng.abs().toStringAsFixed(2)}° $ew';
}
