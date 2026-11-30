import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../config/api.dart';
import 'api_client.dart';

/// Foreground location tracking while the app is open.
class TrackingService {
  final _api = ApiClient.instance;
  StreamSubscription<Position>? _subscription;
  final List<Map<String, dynamic>> _buffer = [];

  Future<bool> requestPermissions() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return false;
    return permission == LocationPermission.always
        || permission == LocationPermission.whileInUse;
  }

  /// Start streaming locations. Distance-based by default to save battery.
  Future<void> start({double distanceFilter = 50}) async {
    final ok = await requestPermissions();
    if (!ok) return;

    _subscription = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter.toInt(),
      ),
    ).listen((pos) {
      _buffer.add({
        'timestamp': DateTime.now().toIso8601String(),
        'latitude': pos.latitude,
        'longitude': pos.longitude,
        'accuracy': pos.accuracy,
        'speed': pos.speed,
        'altitude': pos.altitude,
        'bearing': pos.heading,
        'is_moving': pos.speed > 0.5,
      });
      // Flush every 10 readings or every 5 minutes (whichever first)
      if (_buffer.length >= 10) {
        flush();
      }
    });
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    await flush();
  }

  Future<void> flush() async {
    if (_buffer.isEmpty) return;
    final batch = List<Map<String, dynamic>>.from(_buffer);
    _buffer.clear();
    try {
      await _api.dio.post(ApiConfig.locationsBulk, data: {'logs': batch});
    } catch (_) {
      // Re-buffer on failure for retry on next flush
      _buffer.insertAll(0, batch);
    }
  }

  /// High-accuracy one-shot fix — full GPS precision for attendance / geofence.
  Future<Position> currentLocation() async {
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 0,
        timeLimit: Duration(seconds: 25),
      ),
    );
  }
}
