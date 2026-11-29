class LeaveType {
  final int id;
  final String name;
  final int annualQuota;
  final bool requiresApproval;
  final String? icon;
  final String? color;

  LeaveType({
    required this.id,
    required this.name,
    required this.annualQuota,
    this.requiresApproval = true,
    this.icon,
    this.color,
  });

  factory LeaveType.fromJson(Map<String, dynamic> j) => LeaveType(
        id: j['id'] as int,
        name: j['name'] ?? '',
        annualQuota: j['annual_quota'] ?? 0,
        requiresApproval: j['requires_approval'] ?? true,
        icon: j['icon'],
        color: j['color'],
      );
}


class LeaveBalance {
  final int leaveTypeId;
  final String leaveTypeName;
  final double totalDays;
  final double usedDays;
  final double remainingDays;
  final int year;

  LeaveBalance({
    required this.leaveTypeId,
    required this.leaveTypeName,
    required this.totalDays,
    required this.usedDays,
    required this.remainingDays,
    required this.year,
  });

  factory LeaveBalance.fromJson(Map<String, dynamic> j) => LeaveBalance(
        leaveTypeId: j['leave_type'] ?? j['leave_type_id'] ?? 0,
        leaveTypeName: j['leave_type_name'] ?? '',
        totalDays: (j['total_days'] as num?)?.toDouble() ?? 0,
        usedDays: (j['used_days'] as num?)?.toDouble() ?? 0,
        remainingDays: (j['remaining_days'] as num?)?.toDouble() ?? 0,
        year: j['year'] ?? DateTime.now().year,
      );
}


class LeaveRequest {
  final int id;
  final int leaveTypeId;
  final String leaveTypeName;
  final DateTime startDate;
  final DateTime endDate;
  final double days;
  final String status; // pending, approved, rejected, cancelled
  final String reason;
  final String? rejectionReason;
  final DateTime createdAt;

  LeaveRequest({
    required this.id,
    required this.leaveTypeId,
    required this.leaveTypeName,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.status,
    required this.reason,
    this.rejectionReason,
    required this.createdAt,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> j) => LeaveRequest(
        id: j['id'] as int,
        leaveTypeId: j['leave_type'] ?? 0,
        leaveTypeName: j['leave_type_name'] ?? '',
        startDate: DateTime.parse(j['start_date']),
        endDate: DateTime.parse(j['end_date']),
        days: (j['days'] as num?)?.toDouble() ?? 0,
        status: j['status'] ?? 'pending',
        reason: j['reason'] ?? '',
        rejectionReason: j['rejection_reason'],
        createdAt: DateTime.parse(j['created_at']),
      );

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
}
