import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/attendance_provider.dart';
import '../services/device_service.dart';
import '../services/tracking_service.dart';
import '../utils/date_format.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _tracking = TrackingService();
  final _device = DeviceService.instance;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final att = context.read<AttendanceProvider>();
      att.loadToday();
    });
  }

  @override
  Widget build(BuildContext context) {
    final att = context.watch<AttendanceProvider>();
    final geo = att.geofence;
    final inside = geo.inside == true;
    final outside = geo.inside == false;

    final gradientColors = inside
        ? const [Color(0xFF6ee7b7), Color(0xFF059669)]
        : outside
            ? const [Color(0xFFfca5a5), Color(0xFFdc2626)]
            : const [Color(0xFF93c5fd), Color(0xFF3b82f6)];

    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الحضور')),
      body: RefreshIndicator(
        onRefresh: () async {
          await att.loadToday();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            // Location / geofence status — full coords, no truncation
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    inside
                        ? Icons.verified_user
                        : outside
                            ? Icons.location_off
                            : Icons.location_on,
                    color: Colors.white,
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'موقعك الحالي',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    geo.subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  if (geo.locationAddress != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      geo.locationAddress!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                  if (geo.currentCoordsLabel != null) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'إحداثياتك',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                    SelectableText(
                      geo.currentCoordsLabel!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                      ),
                    ),
                    if (geo.accuracyMeters != null)
                      Text(
                        'دقة GPS: ±${geo.accuracyMeters!.round()} م',
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                  ],
                  if (geo.placeCoordsLabel != null) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'موقع الشركة (كامل)',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                    SelectableText(
                      geo.placeCoordsLabel!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                  if (geo.checking)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      ),
                    )
                  else
                    TextButton.icon(
                      onPressed: att.refreshGeofence,
                      icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
                      label: const Text('تحديث الموقع', style: TextStyle(color: Colors.white)),
                    ),
                ],
              ),
            ),

            // Status card
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _Row(
                      label: 'الحالة',
                      value: att.isCheckedIn
                          ? (att.isCheckedOut ? '✅ تم الانصراف' : '✅ حاضر')
                          : '❌ لم يسجل بعد',
                    ),
                    const Divider(),
                    _Row(
                      label: 'الموقع',
                      value: inside
                          ? 'داخل الشركة'
                          : outside
                              ? 'خارج الشركة'
                              : '—',
                    ),
                    if (geo.currentCoordsLabel != null) ...[
                      const Divider(),
                      _Row(label: 'إحداثياتك', value: geo.currentCoordsLabel!),
                    ],
                    if (geo.placeCoordsLabel != null) ...[
                      const Divider(),
                      _Row(label: 'موقع الشركة', value: geo.placeCoordsLabel!),
                    ],
                    const Divider(),
                    _Row(label: 'وقت الدخول', value: fmtTime12(att.today?.checkIn)),
                    const Divider(),
                    _Row(label: 'وقت الخروج', value: fmtTime12(att.today?.checkOut)),
                    const Divider(),
                    _Row(
                      label: 'ساعات العمل',
                      value: att.isCheckedIn && !att.isCheckedOut
                          ? '${att.workedHoursLabel} ${att.workedHoursUnit}'
                          : '${att.workedHours.toStringAsFixed(2)} ساعة',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Action buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.login),
                      label: const Text('تسجيل دخول', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      onPressed: !att.isCheckedIn && !_busy ? _checkIn : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text('تسجيل خروج', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.danger,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      onPressed: att.isCheckedIn && !att.isCheckedOut && !_busy ? _checkOut : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<({double lat, double lng, String deviceId, String? ssid, String? bssid})> _collectPunchContext() async {
    final granted = await _tracking.requestPermissions();
    if (!granted) throw 'صلاحية الموقع مرفوضة';
    final pos = await _tracking.currentLocation();
    final deviceId = await _device.getDeviceId();
    final wifi = await _device.getWifiInfo();
    return (
      lat: pos.latitude,
      lng: pos.longitude,
      deviceId: deviceId,
      ssid: wifi.ssid,
      bssid: wifi.bssid,
    );
  }

  Future<void> _checkIn() async {
    setState(() => _busy = true);
    try {
      final ctx = await _collectPunchContext();
      if (!mounted) return;
      await context.read<AttendanceProvider>().checkIn(
        lat: ctx.lat,
        lng: ctx.lng,
        deviceId: ctx.deviceId,
        wifiSsid: ctx.ssid,
        wifiBssid: ctx.bssid,
      );
      if (!mounted) return;
      _show('✅ تم تسجيل الدخول بنجاح');
    } catch (e) {
      if (mounted) _show('❌ ${_errorMessage(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkOut() async {
    setState(() => _busy = true);
    try {
      final ctx = await _collectPunchContext();
      if (!mounted) return;
      await context.read<AttendanceProvider>().checkOut(
        lat: ctx.lat,
        lng: ctx.lng,
        deviceId: ctx.deviceId,
        wifiSsid: ctx.ssid,
        wifiBssid: ctx.bssid,
      );
      if (!mounted) return;
      _show('✅ تم تسجيل الخروج بنجاح');
    } catch (e) {
      if (mounted) _show('❌ ${_errorMessage(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _errorMessage(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['detail'] != null) {
        return data['detail'].toString();
      }
      if (data is Map && data['device_id'] != null) {
        return 'معرف الجهاز مطلوب';
      }
      return e.message ?? e.toString();
    }
    return e.toString();
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.gray500)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
