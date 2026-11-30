import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/notification_provider.dart';
import '../utils/date_format.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotificationProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('الإشعارات')),
      body: RefreshIndicator(
        onRefresh: () => context.read<NotificationProvider>().load(),
        child: notes.loading && notes.items.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : notes.items.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Icon(Icons.notifications_none, size: 72, color: AppColors.gray400),
                      SizedBox(height: 12),
                      Center(child: Text('لا توجد إشعارات', style: TextStyle(color: AppColors.gray500))),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: notes.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final n = notes.items[i];
                      return Material(
                        color: n.isRead ? Colors.white : AppColors.primaryLight.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: n.isRead ? null : () => context.read<NotificationProvider>().markRead(n.id),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.notifications, color: AppColors.primary, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        n.title,
                                        style: TextStyle(fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700),
                                      ),
                                      if (n.body.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(n.body, style: const TextStyle(fontSize: 13, color: AppColors.gray500)),
                                      ],
                                      const SizedBox(height: 6),
                                      Text(
                                        fmtDateTime12(n.createdAt),
                                        style: const TextStyle(fontSize: 11, color: AppColors.gray400),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
