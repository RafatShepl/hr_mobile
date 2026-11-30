import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../models/leave.dart';
import '../providers/leave_provider.dart';

class LeavesScreen extends StatefulWidget {
  const LeavesScreen({super.key});

  @override
  State<LeavesScreen> createState() => _LeavesScreenState();
}

class _LeavesScreenState extends State<LeavesScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LeaveProvider>().loadAll();
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LeaveProvider>();

    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: AppBar(
        title: const Text('الإجازات'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tab,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'الرصيد'),
            Tab(text: 'طلباتي'),
          ],
        ),
      ),
      body: lp.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tab,
              children: [
                _BalancesTab(balances: lp.balances),
                _RequestsTab(requests: lp.requests, onCancel: lp.cancel),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => _showNewRequestSheet(context),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('طلب إجازة', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  void _showNewRequestSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _NewLeaveRequestSheet(),
    );
  }
}

class _BalancesTab extends StatelessWidget {
  final List<LeaveBalance> balances;
  const _BalancesTab({required this.balances});

  @override
  Widget build(BuildContext context) {
    if (balances.isEmpty) {
      return const Center(child: Text('لا توجد أرصدة متاحة'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: balances.length,
      itemBuilder: (_, i) {
        final b = balances[i];
        final pct = b.totalDays > 0 ? (b.usedDays / b.totalDays).clamp(0.0, 1.0) : 0.0;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(b.leaveTypeName,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text('${b.remainingDays.toStringAsFixed(1)} يوم',
                          style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 8,
                    backgroundColor: AppColors.gray200,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('مستخدم: ${b.usedDays.toStringAsFixed(1)}',
                        style: const TextStyle(color: AppColors.gray500, fontSize: 12)),
                    Text('الإجمالي: ${b.totalDays.toStringAsFixed(0)}',
                        style: const TextStyle(color: AppColors.gray500, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RequestsTab extends StatelessWidget {
  final List<LeaveRequest> requests;
  final Future<bool> Function(int) onCancel;

  const _RequestsTab({required this.requests, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return const Center(child: Text('لا توجد طلبات'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (_, i) {
        final r = requests[i];
        final df = DateFormat('yyyy-MM-dd');
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _statusColor(r.status).withValues(alpha: 0.15),
              child: Icon(_statusIcon(r.status), color: _statusColor(r.status)),
            ),
            title: Text(r.leaveTypeName, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
              [
                '${df.format(r.startDate)} → ${df.format(r.endDate)} (${r.days.toStringAsFixed(0)} يوم)',
                if (r.reason.isNotEmpty) 'السبب: ${r.reason}',
                if (r.isRejected && (r.rejectionReason?.isNotEmpty ?? false))
                  'ملاحظات: ${r.rejectionReason}',
              ].join('\n'),
              style: const TextStyle(fontSize: 12),
            ),
            isThreeLine: true,
            trailing: r.isPending
                ? IconButton(
                    icon: const Icon(Icons.cancel_outlined, color: AppColors.danger),
                    onPressed: () => onCancel(r.id),
                  )
                : Text(_statusLabel(r.status),
                    style: TextStyle(color: _statusColor(r.status), fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        );
      },
    );
  }

  Color _statusColor(String s) => switch (s) {
        'approved' => AppColors.success,
        'rejected' => AppColors.danger,
        'cancelled' => AppColors.gray500,
        _ => AppColors.warning,
      };

  IconData _statusIcon(String s) => switch (s) {
        'approved' => Icons.check_circle,
        'rejected' => Icons.cancel,
        'cancelled' => Icons.block,
        _ => Icons.access_time,
      };

  String _statusLabel(String s) => switch (s) {
        'approved' => 'موافق',
        'rejected' => 'مرفوض',
        'cancelled' => 'ملغي',
        _ => 'قيد المراجعة',
      };
}

class _NewLeaveRequestSheet extends StatefulWidget {
  const _NewLeaveRequestSheet();

  @override
  State<_NewLeaveRequestSheet> createState() => _NewLeaveRequestSheetState();
}

class _NewLeaveRequestSheetState extends State<_NewLeaveRequestSheet> {
  LeaveType? _type;
  DateTime? _start;
  DateTime? _end;
  final _reason = TextEditingController();
  String? _attachmentPath;
  String? _attachmentName;
  bool _submitting = false;

  int? get _daysCount {
    if (_start == null || _end == null) return null;
    if (_end!.isBefore(_start!)) return null;
    return _end!.difference(_start!).inDays + 1;
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LeaveProvider>();
    final df = DateFormat('yyyy-MM-dd');
    final needsAttachment = _type?.requiresAttachment == true;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('طلب إجازة جديد',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
              'الحقول المطلوبة: نوع الإجازة، من، إلى، السبب'
              ' — والمرفق إن كان النوع يتطلبه',
              style: TextStyle(fontSize: 12, color: AppColors.gray500),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<LeaveType>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'نوع الإجازة *',
                border: OutlineInputBorder(),
              ),
              items: lp.types
                  .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(
                          t.requiresAttachment ? '${t.name} (يتطلب مرفق)' : t.name,
                        ),
                      ))
                  .toList(),
              onChanged: (v) => setState(() {
                _type = v;
                if (v?.requiresAttachment != true) {
                  _attachmentPath = null;
                  _attachmentName = null;
                }
              }),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pick(true),
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(_start != null ? df.format(_start!) : 'من *'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pick(false),
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(_end != null ? df.format(_end!) : 'إلى *'),
                  ),
                ),
              ],
            ),
            if (_daysCount != null) ...[
              const SizedBox(height: 8),
              Text(
                'عدد الأيام: $_daysCount',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryDark),
              ),
            ],
            const SizedBox(height: 12),

            TextField(
              controller: _reason,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'السبب *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _pickAttachment,
              icon: Icon(
                needsAttachment ? Icons.attach_file : Icons.attach_file_outlined,
              ),
              label: Text(
                _attachmentName ??
                    (needsAttachment ? 'المرفق * (مطلوب)' : 'المرفق (اختياري)'),
              ),
            ),
            const SizedBox(height: 20),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('إرسال الطلب', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pick(bool isStart) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _start = picked;
        } else {
          _end = picked;
        }
      });
    }
  }

  Future<void> _pickAttachment() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return;
    setState(() {
      _attachmentPath = file.path;
      _attachmentName = file.name;
    });
  }

  Future<void> _submit() async {
    if (_type == null || _start == null || _end == null || _reason.text.trim().isEmpty) {
      _toast('يرجى تعبئة الحقول المطلوبة: النوع، من، إلى، السبب');
      return;
    }
    if (_end!.isBefore(_start!)) {
      _toast('تاريخ النهاية يجب أن يكون بعد أو يساوي تاريخ البداية');
      return;
    }
    if (_type!.requiresAttachment && (_attachmentPath == null || _attachmentPath!.isEmpty)) {
      _toast('هذا النوع يتطلب مرفقاً');
      return;
    }

    setState(() => _submitting = true);
    final provider = context.read<LeaveProvider>();
    final ok = await provider.submit(
      leaveTypeId: _type!.id,
      startDate: _start!,
      endDate: _end!,
      reason: _reason.text.trim(),
      attachmentPath: _attachmentPath,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.pop(context);
      _toast('تم إرسال الطلب بنجاح');
    } else {
      _toast(_friendlyError(provider.error) ?? 'فشل الإرسال — تحقق من البيانات');
    }
  }

  String? _friendlyError(String? raw) {
    if (raw == null) return null;
    // Prefer API detail / field errors from DioException string if present.
    if (raw.contains('end_date')) return 'تاريخ النهاية غير صالح';
    if (raw.contains('attachment')) return 'المرفق مطلوب لهذا النوع';
    if (raw.contains('leave_type')) return 'نوع الإجازة مطلوب';
    if (raw.contains('reason')) return 'السبب مطلوب';
    if (raw.contains('No employee profile')) return 'لا يوجد ملف موظف مرتبط بالحساب';
    return raw.length > 120 ? '${raw.substring(0, 120)}…' : raw;
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
