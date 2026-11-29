import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/api.dart';
import '../config/theme.dart';
import '../models/document.dart';
import '../providers/document_provider.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DocumentProvider>().loadMine();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dp = context.watch<DocumentProvider>();
    final df = DateFormat('yyyy-MM-dd');

    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: AppBar(
        title: const Text('المستندات'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: dp.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => dp.loadMine(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (dp.expiringSoon.isNotEmpty)
                    _alertBanner(
                      '${dp.expiringSoon.length} مستند سينتهي خلال 30 يوم',
                      AppColors.warning,
                      Icons.access_time,
                    ),
                  if (dp.expired.isNotEmpty)
                    _alertBanner(
                      '${dp.expired.length} مستند منتهي الصلاحية',
                      AppColors.danger,
                      Icons.error,
                    ),
                  const SizedBox(height: 8),
                  if (dp.documents.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: Text('لا توجد مستندات')),
                    ),
                  for (final d in dp.documents)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: d.isExpired
                              ? AppColors.dangerLight
                              : (d.isExpiringSoon ? AppColors.warningLight : AppColors.primaryLight),
                          child: Icon(
                            Icons.description,
                            color: d.isExpired
                                ? AppColors.danger
                                : (d.isExpiringSoon ? AppColors.warning : AppColors.primary),
                          ),
                        ),
                        title: Text(d.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          [
                            if (d.categoryName != null) d.categoryName!,
                            if (d.expiresAt != null) 'ينتهي: ${df.format(DateTime.parse(d.expiresAt!))}',
                          ].join(' • '),
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: d.fileUrl != null
                            ? IconButton(
                                icon: const Icon(Icons.open_in_new, color: AppColors.primary),
                                onPressed: () => _open(d),
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Future<void> _open(DocumentItem d) async {
    if (d.fileUrl == null) return;
    final url = d.fileUrl!.startsWith('http')
        ? d.fileUrl!
        : '${ApiConfig.baseUrl}${d.fileUrl!}';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _alertBanner(String text, Color color, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}
