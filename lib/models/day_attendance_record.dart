import 'attendance_status.dart';

class DayAttendanceRecord {
  DayAttendanceRecord({
    required this.subjectName,
    required this.slot,
    required this.status,
  });

  final String subjectName;
  final int slot;
  final AttendanceStatus status;

  Map<String, dynamic> toJson() {
    return {
      'subjectName': subjectName,
      'slot': slot,
      'status': status.name,
    };
  }

  factory DayAttendanceRecord.fromJson(Map<String, dynamic> json) {
    return DayAttendanceRecord(
      subjectName: json['subjectName'] as String? ?? '',
      slot: json['slot'] as int? ?? 0,
      status: AttendanceStatus.values.byName(json['status'] as String? ?? 'clear'),
    );
  }
}
