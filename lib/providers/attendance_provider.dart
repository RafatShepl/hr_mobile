import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../models/attendance.dart';
import '../models/work_location.dart';
import '../services/attendance_service.dart';
import '../services/tracking_service.dart';
import '../utils/geo.dart';

class AttendanceProvider extends ChangeNotifier {
  final _service = AttendanceService();
  final _tracking = TrackingService();

  Attendance? _today;
  bool _loading = false;
  String? _loadError;
  List<WorkLocation> _locations = [];
  GeofenceStatus _geofence = const GeofenceStatus(checking: true);
  Timer? _tickTimer;
  DateTime _now = DateTime.now();

  Attendance? get today => _today;
  bool get loading => _loading;
  String? get loadError => _loadError;
  bool get isCheckedIn => _today?.isCheckedIn ?? false;
  bool get isCheckedOut => _today?.isCheckedOut ?? false;
  GeofenceStatus get geofence => _geofence;

  /// Live elapsed hours while checked in; stored hours after check-out.
  double get workedHours {
    final att = _today;
    if (att == null) return 0;
    if (att.checkOut != null) return att.workHours;
    if (att.checkIn != null) {
      final seconds = _now.difference(att.checkIn!).inSeconds;
      if (seconds <= 0) return 0;
      return seconds / 3600.0;
    }
    return 0;
  }

  String get workedHoursLabel {
    final att = _today;
    if (att?.checkIn != null && att?.checkOut == null) {
      final total = _now.difference(att!.checkIn!).inSeconds.clamp(0, 86400 * 2);
      final h = total ~/ 3600;
      final m = (total % 3600) ~/ 60;
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    }
    return workedHours.toStringAsFixed(1);
  }

  String get workedHoursUnit {
    if (_today?.checkIn != null && _today?.checkOut == null) {
      return 'ساعة (جاري)';
    }
    return 'ساعة';
  }

  Future<void> loadToday() async {
    _loading = true;
    _loadError = null;
    notifyListeners();
    try {
      _today = await _service.today();
      _locations = await _service.workLocations();
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('No employee profile')) {
        _loadError = 'لا يوجد ملف موظف مرتبط بالحساب';
      } else {
        _loadError = 'تعذر تحميل بيانات الحضور';
      }
    }
    _loading = false;
    _syncTickTimer();
    notifyListeners();
    await refreshGeofence();
  }

  Future<void> refreshGeofence() async {
    _geofence = const GeofenceStatus(checking: true);
    notifyListeners();
    try {
      final granted = await _tracking.requestPermissions();
      if (!granted) {
        _geofence = const GeofenceStatus(error: 'صلاحية الموقع مرفوضة');
        notifyListeners();
        return;
      }
      if (_locations.isEmpty) {
        _locations = await _service.workLocations();
      }
      if (_locations.isEmpty) {
        _geofence = const GeofenceStatus(error: 'لا توجد مواقع عمل محددة');
        notifyListeners();
        return;
      }

      final pos = await _tracking.currentLocation();
      WorkLocation? nearest;
      double nearestDistance = double.infinity;
      WorkLocation? insideLoc;

      for (final loc in _locations) {
        final d = Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          loc.latitude,
          loc.longitude,
        );
        if (d < nearestDistance) {
          nearestDistance = d;
          nearest = loc;
        }
        if (d <= loc.radiusMeters) {
          if (insideLoc == null || d < Geolocator.distanceBetween(
                pos.latitude, pos.longitude, insideLoc.latitude, insideLoc.longitude)) {
            insideLoc = loc;
          }
        }
      }

      final place = insideLoc ?? nearest;
      // Company address is bound from location coordinates.
      // Prefer live reverse-geocode; fall back to backend-resolved address.
      String? resolvedAddress;
      if (place != null) {
        resolvedAddress = await addressFromCoordinates(place.latitude, place.longitude);
        if ((resolvedAddress == null || resolvedAddress.isEmpty) && place.address.isNotEmpty) {
          resolvedAddress = place.address;
        }
      }
      _geofence = GeofenceStatus(
        inside: insideLoc != null,
        locationName: place?.name,
        locationAddress: resolvedAddress,
        distanceMeters: insideLoc != null
            ? Geolocator.distanceBetween(
                pos.latitude, pos.longitude, insideLoc.latitude, insideLoc.longitude,
              )
            : (nearestDistance.isFinite ? nearestDistance : null),
        latitude: pos.latitude,
        longitude: pos.longitude,
        accuracyMeters: pos.accuracy.isFinite ? pos.accuracy : null,
      );
    } catch (_) {
      _geofence = const GeofenceStatus(error: 'تعذر تحديد الموقع');
    }
    notifyListeners();
  }

  Future<void> checkIn({
    required double lat,
    required double lng,
    required String deviceId,
    String? wifiSsid,
    String? wifiBssid,
    String? selfiePath,
  }) async {
    _today = await _service.checkIn(
      latitude: lat,
      longitude: lng,
      deviceId: deviceId,
      wifiSsid: wifiSsid,
      wifiBssid: wifiBssid,
      selfiePath: selfiePath,
    );
    _syncTickTimer();
    notifyListeners();
    await refreshGeofence();
  }

  Future<void> checkOut({
    required double lat,
    required double lng,
    required String deviceId,
    String? wifiSsid,
    String? wifiBssid,
    String? selfiePath,
  }) async {
    _today = await _service.checkOut(
      latitude: lat,
      longitude: lng,
      deviceId: deviceId,
      wifiSsid: wifiSsid,
      wifiBssid: wifiBssid,
      selfiePath: selfiePath,
    );
    _syncTickTimer();
    notifyListeners();
    await refreshGeofence();
  }

  void _syncTickTimer() {
    final needTick = isCheckedIn && !isCheckedOut;
    if (needTick && _tickTimer == null) {
      _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        _now = DateTime.now();
        notifyListeners();
      });
      _now = DateTime.now();
    } else if (!needTick && _tickTimer != null) {
      _tickTimer?.cancel();
      _tickTimer = null;
    } else {
      _now = DateTime.now();
    }
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    super.dispose();
  }
}
