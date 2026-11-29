class Attendance {
  final int id;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final String status;
  final double workHours;
  final double overtimeHours;
  final String? locationName;

  Attendance({
    required this.id,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.status,
    required this.workHours,
    required this.overtimeHours,
    this.locationName,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['id'],
      date: DateTime.parse(json['date']),
      checkIn: json['check_in'] != null ? DateTime.parse(json['check_in']) : null,
      checkOut: json['check_out'] != null ? DateTime.parse(json['check_out']) : null,
      status: json['status'] ?? 'present',
      workHours: double.tryParse((json['work_hours'] ?? '0').toString()) ?? 0,
      overtimeHours: double.tryParse((json['overtime_hours'] ?? '0').toString()) ?? 0,
      locationName: json['location_name'],
    );
  }

  bool get isCheckedIn => checkIn != null;
  bool get isCheckedOut => checkOut != null;
}
