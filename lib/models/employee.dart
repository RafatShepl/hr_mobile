class Employee {
  final int id;
  final String employeeId;
  final String fullName;
  final String? departmentName;
  final String? positionTitle;
  final String workType;
  final String status;
  final String? avatarUrl;

  Employee({
    required this.id,
    required this.employeeId,
    required this.fullName,
    this.departmentName,
    this.positionTitle,
    required this.workType,
    required this.status,
    this.avatarUrl,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      employeeId: json['employee_id'] ?? '',
      fullName: json['full_name'] ?? '',
      departmentName: json['department_name'],
      positionTitle: json['position_title'],
      workType: json['work_type'] ?? 'office',
      status: json['status'] ?? 'active',
      avatarUrl: json['avatar_url'],
    );
  }

  bool get isField => workType == 'field';
}
