import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/attendance_provider.dart';
import '../services/tracking_service.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _tracking = TrackingService();
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final att = context.watch<AttendanceProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الحضور')),
      body: ListView(
        children: [
          // Map placeholder
          Container(
            height: 220,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF93c5fd), Color(0xFF3b82f6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on, color: Colors.white, size: 48),
                  SizedBox(height: 8),
                  Text('موقعك الحالي', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  Text('جاري التحقق...', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ),

          // Status card
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _Row(label: 'الحالة', value: att.isCheckedIn ? '✅ حاضر' : '❌ لم يسجل بعد'),
                  const Divider(),
                  _Row(label: 'وقت الدخول', value: att.today?.checkIn != null
                      ? '${att.today!.checkIn!.hour.toString().padLeft(2, '0')}:${att.today!.checkIn!.minute.toString().padLeft(2, '0')}'
                      : '-'),
                  const Divider(),
                  _Row(label: 'وقت الخروج', value: att.today?.checkOut != null
                      ? '${att.today!.checkOut!.hour.toString().padLeft(2, '0')}:${att.today!.checkOut!.minute.toString().padLeft(2, '0')}'
                      : '-'),
                  const Divider(),
                  _Row(label: 'ساعات العمل', value: '${att.today?.workHours.toStringAsFixed(2) ?? '0.00'} ساعة'),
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
        ],
      ),
    );
  }

  Future<void> _checkIn() async {
    setState(() => _busy = true);
    try {
      final granted = await _tracking.requestPermissions();
      if (!granted) throw 'صلاحية الموقع مرفوضة';
      final pos = await _tracking.currentLocation();
      await context.read<AttendanceProvider>().checkIn(lat: pos.latitude, lng: pos.longitude);
      _show('✅ تم تسجيل الدخول بنجاح');
    } catch (e) {
      _show('❌ $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkOut() async {
    setState(() => _busy = true);
    try {
      final pos = await Geolocator.getCurrentPosition();
      await context.read<AttendanceProvider>().checkOut(lat: pos.latitude, lng: pos.longitude);
      _show('✅ تم تسجيل الخروج بنجاح');
    } catch (e) {
      _show('❌ $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
