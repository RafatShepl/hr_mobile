class LeaveType {
  final int id;
  final String name;
  final int annualQuota;
  final bool requiresApproval;
  final bool requiresAttachment;
  final String? color;

  LeaveType({
    required this.id,
    required this.name,
    required this.annualQuota,
    this.requiresApproval = true,
    this.requiresAttachment = false,
    this.color,
  });

  factory LeaveType.fromJson(Map<String, dynamic> j) => LeaveType(
        id: j['id'] as int,
        name: j['name'] ?? '',
        annualQuota: j['annual_quota'] ?? 0,
        requiresApproval: j['requires_approval'] ?? true,
        requiresAttachment: j['requires_attachment'] ?? false,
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

  factory LeaveBalance.fromJson(Map<String, dynamic> j) {
    final typeData = j['leave_type_data'];
    final typeName = typeData is Map
        ? (typeData['name'] ?? '').toString()
        : (j['leave_type_name'] ?? '').toString();
    final allocated = (j['allocated'] as num?)?.toDouble()
        ?? (j['total_days'] as num?)?.toDouble()
        ?? 0;
    final used = (j['used'] as num?)?.toDouble()
        ?? (j['used_days'] as num?)?.toDouble()
        ?? 0;
    final remaining = (j['remaining'] as num?)?.toDouble()
        ?? (j['remaining_days'] as num?)?.toDouble()
        ?? (allocated - used);
    return LeaveBalance(
      leaveTypeId: j['leave_type'] ?? j['leave_type_id'] ?? 0,
      leaveTypeName: typeName,
      totalDays: allocated,
      usedDays: used,
      remainingDays: remaining,
      year: j['year'] ?? DateTime.now().year,
    );
  }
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

  factory LeaveRequest.fromJson(Map<String, dynamic> j) {
    final typeData = j['leave_type_data'];
    final typeName = typeData is Map
        ? (typeData['name'] ?? '').toString()
        : (j['leave_type_name'] ?? '').toString();
    final days = (j['days_count'] as num?)?.toDouble()
        ?? (j['days'] as num?)?.toDouble()
        ?? 0;
    return LeaveRequest(
      id: j['id'] as int,
      leaveTypeId: j['leave_type'] ?? 0,
      leaveTypeName: typeName,
      startDate: DateTime.parse(j['start_date']),
      endDate: DateTime.parse(j['end_date']),
      days: days,
      status: j['status'] ?? 'pending',
      reason: j['reason'] ?? '',
      rejectionReason: j['review_notes'] ?? j['rejection_reason'],
      createdAt: DateTime.parse(j['created_at']),
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
}
