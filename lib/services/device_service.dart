import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:network_info_plus/network_info_plus.dart';

/// Stable device ID + optional WiFi metadata for attendance punches.
class DeviceService {
  DeviceService._();
  static final DeviceService instance = DeviceService._();

  static const _deviceIdKey = 'attendance_device_id';
  final _storage = const FlutterSecureStorage();
  final _deviceInfo = DeviceInfoPlugin();
  final _networkInfo = NetworkInfo();

  String? _cachedDeviceId;

  Future<String> getDeviceId() async {
    if (_cachedDeviceId != null && _cachedDeviceId!.isNotEmpty) {
      return _cachedDeviceId!;
    }

    final stored = await _storage.read(key: _deviceIdKey);
    if (stored != null && stored.isNotEmpty) {
      _cachedDeviceId = stored;
      return stored;
    }

    final generated = await _resolveHardwareId();
    await _storage.write(key: _deviceIdKey, value: generated);
    _cachedDeviceId = generated;
    return generated;
  }

  Future<String> _resolveHardwareId() async {
    try {
      if (kIsWeb) {
        return 'web-${DateTime.now().millisecondsSinceEpoch}';
      }
      if (Platform.isAndroid) {
        final info = await _deviceInfo.androidInfo;
        final id = info.id.trim();
        if (id.isNotEmpty) return id;
      } else if (Platform.isIOS) {
        final info = await _deviceInfo.iosInfo;
        final id = (info.identifierForVendor ?? '').trim();
        if (id.isNotEmpty) return id;
      }
    } catch (_) {}
    return 'fallback-${DateTime.now().millisecondsSinceEpoch}';
  }

  /// WiFi is informational only — never throws / never blocks attendance.
  Future<({String? ssid, String? bssid})> getWifiInfo() async {
    try {
      final ssid = await _networkInfo.getWifiName();
      final bssid = await _networkInfo.getWifiBSSID();
      return (
        ssid: _cleanWifiValue(ssid),
        bssid: _cleanWifiValue(bssid),
      );
    } catch (_) {
      return (ssid: null, bssid: null);
    }
  }

  String? _cleanWifiValue(String? value) {
    if (value == null) return null;
    var cleaned = value.trim();
    if (cleaned.startsWith('"') && cleaned.endsWith('"') && cleaned.length >= 2) {
      cleaned = cleaned.substring(1, cleaned.length - 1);
    }
    if (cleaned.isEmpty || cleaned == '<unknown ssid>' || cleaned == '0x') {
      return null;
    }
    return cleaned;
  }
}
