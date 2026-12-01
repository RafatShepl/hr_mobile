import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/auth_provider.dart';

class PersonalDataScreen extends StatefulWidget {
  const PersonalDataScreen({super.key});

  @override
  State<PersonalDataScreen> createState() => _PersonalDataScreenState();
}

class _PersonalDataScreenState extends State<PersonalDataScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _firstName = TextEditingController(text: user?.firstName ?? '');
    _lastName = TextEditingController(text: user?.lastName ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
    _email = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  String _workTypeLabel(Object? value) {
    return switch (value?.toString()) {
      'office' => 'مكتبي',
      'field' => 'ميداني',
      'hybrid' => 'مختلط',
      _ => value?.toString() ?? '-',
    };
  }

  String _statusLabel(Object? value) {
    return switch (value?.toString()) {
      'active' => 'نشط',
      'on_leave' => 'في إجازة',
      'suspended' => 'موقوف',
      'terminated' => 'منتهي العمل',
      _ => value?.toString() ?? '-',
    };
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final auth = context.read<AuthProvider>();
    final ok = await auth.updateProfile(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'تم حفظ البيانات' : (auth.error ?? 'فشل الحفظ')),
        backgroundColor: ok ? AppColors.success : AppColors.danger,
      ),
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final emp = context.watch<AuthProvider>().employee;

    return Scaffold(
      appBar: AppBar(title: const Text('بياناتي الشخصية')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (emp != null) ...[
              _ReadOnlyCard(
                rows: [
                  ('الرقم الوظيفي', '${emp['employee_id'] ?? '-'}'),
                  ('القسم', '${emp['department_name'] ?? '-'}'),
                  ('المسمى', '${emp['position_title'] ?? '-'}'),
                  ('نوع العمل', _workTypeLabel(emp['work_type'])),
                  ('الحالة', _statusLabel(emp['status'])),
                ],
              ),
              const SizedBox(height: 16),
            ] else ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFfef2f2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFfecaca)),
                ),
                child: const Text(
                  'لا يوجد ملف موظف مرتبط بالحساب. يمكنك تحديث بيانات الاتصال فقط.',
                  style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
            TextFormField(
              controller: _firstName,
              decoration: const InputDecoration(labelText: 'الاسم الأول'),
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lastName,
              decoration: const InputDecoration(labelText: 'اسم العائلة'),
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(labelText: 'رقم الهاتف'),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'مطلوب';
                if (!v.contains('@')) return 'بريد غير صالح';
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('حفظ التغييرات'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadOnlyCard extends StatelessWidget {
  final List<(String, String)> rows;
  const _ReadOnlyCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gray200),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(rows[i].$1, style: const TextStyle(color: AppColors.gray500, fontSize: 13)),
                ),
                Text(rows[i].$2, style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
