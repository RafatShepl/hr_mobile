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
