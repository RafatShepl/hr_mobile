import 'package:intl/intl.dart';

/// Attendance / UI time helpers — always convert API timestamps to local clock.
final _time12 = DateFormat('h:mm a'); // e.g. 3:43 PM
final _dateTime12 = DateFormat('yyyy-MM-dd h:mm a');

DateTime? parseApiDateTime(dynamic value) {
  if (value == null) return null;
  final raw = value.toString();
  if (raw.isEmpty) return null;
  return DateTime.parse(raw).toLocal();
}

String fmtTime12(DateTime? dt) {
  if (dt == null) return '-';
  return _time12.format(dt.toLocal());
}

String fmtDateTime12(DateTime? dt) {
  if (dt == null) return '-';
  return _dateTime12.format(dt.toLocal());
}
