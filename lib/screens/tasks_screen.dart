import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import 'task_detail_screen.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المهام'),
        actions: [IconButton(icon: const Icon(Icons.search), onPressed: () {})],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<TaskProvider>().loadToday(),
        child: tasks.loading
            ? const Center(child: CircularProgressIndicator())
            : tasks.tasks.isEmpty
                ? const _Empty()
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Summary
                      Row(
                        children: [
                          Expanded(child: _SumCard(value: '${tasks.tasks.length}', label: 'الكل', color: AppColors.primary)),
                          const SizedBox(width: 8),
                          Expanded(child: _SumCard(value: '${tasks.inProgress.length}', label: 'تنفيذ', color: AppColors.warning)),
                          const SizedBox(width: 8),
                          Expanded(child: _SumCard(value: '${tasks.completed.length}', label: 'مكتمل', color: AppColors.success)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...tasks.tasks.map((t) => _TaskCard(task: t)),
                    ],
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SumCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _SumCard({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.gray500)),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final Task task;
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final isHigh = task.priority == 'urgent' || task.priority == 'high';
    final borderColor = isHigh
        ? AppColors.danger
        : task.priority == 'medium'
            ? AppColors.warning
            : AppColors.success;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: task.isRunning ? const Color(0xFFF0FDF4) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(right: BorderSide(color: borderColor, width: 4)),
      ),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => TaskDetailScreen(taskId: task.id),
        )),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(task.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: borderColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(task.priorityArabic, style: TextStyle(fontSize: 10, color: borderColor, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(task.description, style: const TextStyle(fontSize: 12, color: AppColors.gray500), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  if (task.locationName.isNotEmpty) ...[
                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.gray400),
                    const SizedBox(width: 4),
                    Text(task.locationName, style: const TextStyle(fontSize: 11, color: AppColors.gray500)),
                    const SizedBox(width: 12),
                  ],
                  const Icon(Icons.timer_outlined, size: 14, color: AppColors.gray400),
                  const SizedBox(width: 4),
                  Text('${task.estimatedMinutes}د', style: const TextStyle(fontSize: 11, color: AppColors.gray500)),
                ],
              ),
              if (task.isRunning) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(999)),
                  child: const Text('● شغال الآن', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [
        SizedBox(height: 100),
        Icon(Icons.task_alt, size: 80, color: AppColors.gray400),
        SizedBox(height: 12),
        Center(child: Text('لا توجد مهام لليوم', style: TextStyle(fontSize: 16, color: AppColors.gray500))),
      ],
    );
  }
}
