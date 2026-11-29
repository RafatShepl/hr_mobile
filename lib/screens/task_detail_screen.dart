import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../services/task_service.dart';

class TaskDetailScreen extends StatefulWidget {
  final int taskId;
  const TaskDetailScreen({super.key, required this.taskId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final _service = TaskService();
  Task? _task;
  Timer? _ticker;
  int _displayedSeconds = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final t = await _service.get(widget.taskId);
    if (!mounted) return;
    setState(() {
      _task = t;
      _displayedSeconds = t.elapsedSeconds;
    });
    _setupTicker();
  }

  void _setupTicker() {
    _ticker?.cancel();
    if (_task?.isRunning == true) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _displayedSeconds++);
      });
    }
  }

  String _formatDuration(int seconds) {
    final h = (seconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (_task == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final task = _task!;
    final estimatedSeconds = task.estimatedMinutes * 60;
    final progress = estimatedSeconds > 0 ? (_displayedSeconds / estimatedSeconds).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      backgroundColor: AppColors.gray50,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.success,
            foregroundColor: Colors.white,
            expandedHeight: 160,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.success, Color(0xFF059669)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 60, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text('🔥 ${task.priorityArabic}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 8),
                    Text(task.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),

          SliverList(
            delegate: SliverChildListDelegate([
              // Timer card
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12)],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: task.isRunning ? AppColors.successLight : AppColors.gray100,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          task.isRunning ? '● المهمة شغالة' : task.statusArabic,
                          style: TextStyle(
                            color: task.isRunning ? const Color(0xFF047857) : AppColors.gray700,
                            fontSize: 11, fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _formatDuration(_displayedSeconds),
                        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800, fontFeatures: [FontFeature.tabularFigures()]),
                      ),
                      const Text('الوقت المنقضي', style: TextStyle(color: AppColors.gray500, fontSize: 12)),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: AppColors.gray100,
                          color: AppColors.success,
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${(progress * 100).round()}% من الوقت المخطط (${task.estimatedMinutes}د)',
                        style: const TextStyle(fontSize: 11, color: AppColors.gray500),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (!task.isRunning && task.status != 'done')
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('بدء'),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                onPressed: _busy ? null : _start,
                              ),
                            ),
                          if (task.isRunning) ...[
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.pause),
                                label: const Text('إيقاف'),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning),
                                onPressed: _busy ? null : _pause,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.check),
                                label: const Text('إنهاء'),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                                onPressed: _busy ? null : _complete,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Details
              if (task.description.isNotEmpty)
                _Section(title: '📋 التفاصيل', child: Text(task.description, style: const TextStyle(height: 1.6))),

              if (task.locationName.isNotEmpty || task.clientName.isNotEmpty)
                _Section(
                  title: '📍 الموقع والعميل',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (task.locationName.isNotEmpty) _InfoRow(icon: Icons.location_on, label: 'العنوان', value: task.locationAddress.isNotEmpty ? task.locationAddress : task.locationName),
                      if (task.clientName.isNotEmpty) _InfoRow(icon: Icons.person, label: 'العميل', value: task.clientName),
                      if (task.clientContact.isNotEmpty) _InfoRow(icon: Icons.phone, label: 'الهاتف', value: task.clientContact),
                    ],
                  ),
                ),

              const SizedBox(height: 40),
            ]),
          ),
        ],
      ),
    );
  }

  Future<Position?> _safeLocation() async {
    try { return await Geolocator.getCurrentPosition(); } catch (_) { return null; }
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    try {
      final pos = await _safeLocation();
      await context.read<TaskProvider>().startTask(_task!.id, lat: pos?.latitude, lng: pos?.longitude);
      await _load();
    } finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _pause() async {
    setState(() => _busy = true);
    try {
      final pos = await _safeLocation();
      await context.read<TaskProvider>().pauseTask(_task!.id, lat: pos?.latitude, lng: pos?.longitude);
      _ticker?.cancel();
      await _load();
    } finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _complete() async {
    setState(() => _busy = true);
    try {
      await context.read<TaskProvider>().completeTask(_task!.id);
      _ticker?.cancel();
      if (mounted) Navigator.pop(context);
    } finally { if (mounted) setState(() => _busy = false); }
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: AppColors.gray500)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
