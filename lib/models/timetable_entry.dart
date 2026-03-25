import 'attendance_status.dart';

class TimetableEntry {
  TimetableEntry({
    required this.day,
    required this.slot,
    required this.subjectName,
    this.status = AttendanceStatus.clear,
  });

  final String day;
  final int slot;
  String subjectName;
  AttendanceStatus status;

  Map<String, dynamic> toJson() {
    return {
      'day': day,
      'slot': slot,
      'subjectName': subjectName,
      'status': status.name,
    };
  }

  factory TimetableEntry.fromJson(Map<String, dynamic> json) {
    return TimetableEntry(
      day: json['day'] as String? ?? '',
      slot: json['slot'] as int? ?? 0,
      subjectName: json['subjectName'] as String? ?? '',
      status: AttendanceStatus.values.byName(json['status'] as String? ?? 'clear'),
    );
  }
}
