import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../models/payslip.dart';
import '../providers/payroll_provider.dart';

class PayrollScreen extends StatefulWidget {
  const PayrollScreen({super.key});

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PayrollProvider>().loadMine();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pp = context.watch<PayrollProvider>();
    final fmt = NumberFormat('#,##0.00', 'en');

    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: AppBar(
        title: const Text('الرواتب'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: pp.isLoading
          ? const Center(child: CircularProgressIndicator())
          : pp.payslips.isEmpty
              ? const Center(child: Text('لا توجد قسائم رواتب بعد'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Latest summary card
                    _LatestCard(payslip: pp.payslips.first, fmt: fmt),
                    const SizedBox(height: 16),
                    const Text('السجل السابق',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    for (final p in pp.payslips.skip(1))
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.receipt_long, color: AppColors.primary),
                          title: Text(p.monthName, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text('صافي: ${fmt.format(p.netSalary)} ج.م',
                              style: const TextStyle(fontSize: 12)),
                          trailing: _statusChip(p.status),
                          onTap: () => _openDetail(context, p),
                        ),
                      ),
                  ],
                ),
    );
  }

  void _openDetail(BuildContext context, Payslip p) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _PayslipDetailScreen(payslip: p),
    ));
  }

  Widget _statusChip(String s) {
    final colors = switch (s) {
      'paid' => [AppColors.success, Colors.white],
      'approved' => [AppColors.primaryLight, AppColors.primaryDark],
      _ => [AppColors.warningLight, AppColors.warning],
    };
    final label = switch (s) {
      'paid' => 'مدفوع',
      'approved' => 'معتمد',
      'draft' => 'مسودة',
      _ => s,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors[0] as Color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: TextStyle(color: colors[1] as Color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}


class _LatestCard extends StatelessWidget {
  final Payslip payslip;
  final NumberFormat fmt;
  const _LatestCard({required this.payslip, required this.fmt});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('قسيمة الراتب', style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          Text(payslip.monthName,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          Text('صافي الراتب',
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          Text('${fmt.format(payslip.netSalary)} ج.م',
              style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
          const SizedBox(height: 20),
          Row(
            children: [
              _MiniStat('الأساسي', fmt.format(payslip.baseSalary)),
              const SizedBox(width: 12),
              _MiniStat('البدلات', '+${fmt.format(payslip.totalAllowances)}'),
              const SizedBox(width: 12),
              _MiniStat('الخصومات', '-${fmt.format(payslip.totalDeductions + payslip.tax + payslip.insurance)}'),
            ],
          ),
        ],
      ),
    );
  }
}


class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}


class _PayslipDetailScreen extends StatelessWidget {
  final Payslip payslip;
  const _PayslipDetailScreen({required this.payslip});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00', 'en');
    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: AppBar(
        title: Text(payslip.monthName),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _PayrollProvider_DetailCard(payslip: payslip, fmt: fmt),
        ],
      ),
    );
  }
}


// ignore: camel_case_types
class _PayrollProvider_DetailCard extends StatelessWidget {
  final Payslip payslip;
  final NumberFormat fmt;
  const _PayrollProvider_DetailCard({required this.payslip, required this.fmt});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _row('الراتب الأساسي', fmt.format(payslip.baseSalary)),
            const Divider(),
            ...payslip.lines.where((l) => l.type == 'allowance').map(
                  (l) => _row(l.name, '+${fmt.format(l.amount)}', color: AppColors.success),
                ),
            const Divider(),
            ...payslip.lines.where((l) => l.type == 'deduction').map(
                  (l) => _row(l.name, '-${fmt.format(l.amount)}', color: AppColors.danger),
                ),
            _row('الضريبة', '-${fmt.format(payslip.tax)}', color: AppColors.danger),
            _row('التأمين', '-${fmt.format(payslip.insurance)}', color: AppColors.danger),
            const Divider(thickness: 2),
            _row('الصافي', '${fmt.format(payslip.netSalary)} ج.م',
                color: AppColors.primaryDark, bold: true, size: 18),
          ],
        ),
      ),
    );
  }

Widget _row(
  String label,
  String value, {
  Color? color,
  bool bold = false,
  double size = 14,
}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: size, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
          Text(value,
              style: TextStyle(
                fontSize: size,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: color,
              )),
        ],
      ),
    );
  }
}
