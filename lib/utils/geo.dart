import 'package:geocoding/geocoding.dart';

/// Full GPS coordinate helpers — keep precision (no truncated place coords).
String formatCoord(double value, {int decimals = 15}) {
  var s = value.toStringAsFixed(decimals);
  // Trim only trailing zeros after the decimal, keep meaningful digits.
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = '${s}0';
  }
  return s;
}

/// Always send the full fixed precision the backend Decimal(20,15) expects.
String coordPayload(double value) => value.toStringAsFixed(15);

/// Resolve a human-readable address from coordinates (not a fixed typed string).
Future<String?> addressFromCoordinates(double latitude, double longitude) async {
  try {
    final places = await Geocoding().placemarkFromCoordinates(latitude, longitude);
    if (places.isEmpty) return null;
    final p = places.first;
    final parts = <String>[
      if ((p.street ?? '').trim().isNotEmpty) p.street!.trim(),
      if ((p.subLocality ?? '').trim().isNotEmpty) p.subLocality!.trim(),
      if ((p.locality ?? '').trim().isNotEmpty) p.locality!.trim(),
      if ((p.administrativeArea ?? '').trim().isNotEmpty) p.administrativeArea!.trim(),
      if ((p.country ?? '').trim().isNotEmpty) p.country!.trim(),
    ];
    if (parts.isEmpty) return null;
    // Keep unique consecutive parts only.
    final unique = <String>[];
    for (final part in parts) {
      if (unique.isEmpty || unique.last != part) unique.add(part);
    }
    return unique.join('، ');
  } catch (_) {
    return null;
  }
}
