import 'employee.dart';

class Task {
  final int id;
  final String title;
  final String description;
  final String status;
  final String priority;
  final DateTime? scheduledAt;
  final DateTime? deadline;
  final int estimatedMinutes;
  final int actualMinutes;
  final String locationName;
  final String locationAddress;
  final double? latitude;
  final double? longitude;
  final String clientName;
  final String clientContact;
  final DateTime? completedAt;
  final Employee? assignedTo;
  final bool isRunning;
  final int elapsedSeconds;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.scheduledAt,
    this.deadline,
    required this.estimatedMinutes,
    required this.actualMinutes,
    required this.locationName,
    required this.locationAddress,
    this.latitude,
    this.longitude,
    required this.clientName,
    required this.clientContact,
    this.completedAt,
    this.assignedTo,
    required this.isRunning,
    required this.elapsedSeconds,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'todo',
      priority: json['priority'] ?? 'medium',
      scheduledAt: json['scheduled_at'] != null ? DateTime.parse(json['scheduled_at']) : null,
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
      estimatedMinutes: json['estimated_minutes'] ?? 0,
      actualMinutes: json['actual_minutes'] ?? 0,
      locationName: json['location_name'] ?? '',
      locationAddress: json['location_address'] ?? '',
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      clientName: json['client_name'] ?? '',
      clientContact: json['client_contact'] ?? '',
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
      assignedTo: json['assigned_to_data'] != null ? Employee.fromJson(json['assigned_to_data']) : null,
      isRunning: json['is_running'] ?? false,
      elapsedSeconds: json['elapsed_seconds'] ?? 0,
    );
  }

  String get statusArabic {
    return const {
      'todo': 'قيد الانتظار',
      'in_progress': 'قيد التنفيذ',
      'paused': 'متوقف مؤقتاً',
      'review': 'للمراجعة',
      'done': 'مكتمل',
      'cancelled': 'ملغي',
    }[status] ?? status;
  }

  String get priorityArabic {
    return const {
      'low': 'منخفض',
      'medium': 'متوسط',
      'high': 'عالي',
      'urgent': 'عاجل',
    }[priority] ?? priority;
  }
}
