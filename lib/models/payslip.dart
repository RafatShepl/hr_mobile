class Payslip {
  final int id;
  final int year;
  final int month;
  final double baseSalary;
  final double totalAllowances;
  final double totalDeductions;
  final double tax;
  final double insurance;
  final double netSalary;
  final String status;
  final DateTime? paidAt;
  final List<SalaryLine> lines;

  Payslip({
    required this.id,
    required this.year,
    required this.month,
    required this.baseSalary,
    required this.totalAllowances,
    required this.totalDeductions,
    required this.tax,
    required this.insurance,
    required this.netSalary,
    required this.status,
    this.paidAt,
    this.lines = const [],
  });

  factory Payslip.fromJson(Map<String, dynamic> j) => Payslip(
        id: j['id'] as int,
        year: j['year'] ?? 0,
        month: j['month'] ?? 0,
        baseSalary: (j['base_salary'] as num?)?.toDouble() ?? 0,
        totalAllowances: (j['total_allowances'] as num?)?.toDouble() ?? 0,
        totalDeductions: (j['total_deductions'] as num?)?.toDouble() ?? 0,
        tax: (j['tax_amount'] as num?)?.toDouble() ?? 0,
        insurance: (j['insurance_amount'] as num?)?.toDouble() ?? 0,
        netSalary: (j['net_salary'] as num?)?.toDouble() ?? 0,
        status: j['status'] ?? 'draft',
        paidAt: j['paid_at'] != null ? DateTime.tryParse(j['paid_at']) : null,
        lines: (j['lines'] as List?)
                ?.map((l) => SalaryLine.fromJson(l as Map<String, dynamic>))
                .toList() ??
            const [],
      );

  String get monthName {
    const ar = [
      '', 'يناير', 'فبراير', 'مارس', 'إبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    return month >= 1 && month <= 12 ? '${ar[month]} $year' : '$month/$year';
  }
}


class SalaryLine {
  final String name;
  final String type; // allowance | deduction | tax | insurance
  final double amount;

  SalaryLine({required this.name, required this.type, required this.amount});

  factory SalaryLine.fromJson(Map<String, dynamic> j) => SalaryLine(
        name: j['name'] ?? '',
        type: j['type'] ?? 'allowance',
        amount: (j['amount'] as num?)?.toDouble() ?? 0,
      );
}
