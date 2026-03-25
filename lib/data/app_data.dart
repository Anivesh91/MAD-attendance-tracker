import '../models/attendance_status.dart';
import '../models/day_attendance_record.dart';
import '../models/subject.dart';
import '../models/timetable_entry.dart';

class AppData {
  static const double targetPercent = 75;

  static List<Subject> subjects = [
    Subject(name: 'M-4', attended: 17, missed: 0, off: 4),
    Subject(name: 'DSA', attended: 9, missed: 1, off: 0),
    Subject(name: 'Discrete Structures', attended: 13, missed: 1, off: 1),
    Subject(name: 'Agile', attended: 14, missed: 1, off: 1),
    Subject(name: 'DSA Lab', attended: 5, missed: 0, off: 0),
    Subject(name: 'Digital Communication', attended: 12, missed: 1, off: 3),
    Subject(name: 'Values, Humanities, Ethics', attended: 6, missed: 1, off: 2),
    Subject(name: 'Mobile App Dev.', attended: 8, missed: 0, off: 1),
  ];

  static List<TimetableEntry> timetable = [
    TimetableEntry(day: 'Mon', slot: 1, subjectName: 'M-4'),
    TimetableEntry(day: 'Mon', slot: 2, subjectName: 'Digital Communication Lab'),
    TimetableEntry(day: 'Mon', slot: 3, subjectName: 'Agile'),
    TimetableEntry(day: 'Mon', slot: 4, subjectName: 'Mobile App Dev.'),
    TimetableEntry(day: 'Mon', slot: 5, subjectName: 'Discrete Structures'),
    TimetableEntry(day: 'Tue', slot: 1, subjectName: 'Discrete Structures'),
    TimetableEntry(day: 'Tue', slot: 2, subjectName: 'Digital Communication'),
    TimetableEntry(day: 'Tue', slot: 3, subjectName: 'Agile'),
    TimetableEntry(day: 'Tue', slot: 4, subjectName: 'DSA'),
    TimetableEntry(day: 'Tue', slot: 5, subjectName: 'M-4'),
    TimetableEntry(day: 'Wed', slot: 1, subjectName: 'Values, Humanities, Ethics'),
    TimetableEntry(day: 'Wed', slot: 2, subjectName: 'Agile'),
    TimetableEntry(day: 'Wed', slot: 3, subjectName: 'DSA Lab'),
    TimetableEntry(day: 'Wed', slot: 4, subjectName: 'Mobile App Dev.'),
    TimetableEntry(day: 'Wed', slot: 5, subjectName: 'M-4'),
    TimetableEntry(day: 'Thu', slot: 1, subjectName: 'Mobile App Dev.'),
    TimetableEntry(day: 'Thu', slot: 2, subjectName: 'Discrete Structures'),
    TimetableEntry(day: 'Thu', slot: 3, subjectName: 'Digital Communication'),
    TimetableEntry(day: 'Fri', slot: 1, subjectName: 'Values, Humanities, Ethics'),
    TimetableEntry(day: 'Fri', slot: 2, subjectName: 'DSA'),
    TimetableEntry(day: 'Fri', slot: 3, subjectName: 'Digital Communication'),
    TimetableEntry(day: 'Fri', slot: 4, subjectName: 'M-4'),
    TimetableEntry(day: 'Fri', slot: 5, subjectName: 'Mobile App Dev.'),
  ];

  static final Map<int, AttendanceStatus> monthStatus = {
    1: AttendanceStatus.off,
    7: AttendanceStatus.off,
    8: AttendanceStatus.off,
    14: AttendanceStatus.off,
    15: AttendanceStatus.off,
    20: AttendanceStatus.attended,
    21: AttendanceStatus.off,
    22: AttendanceStatus.off,
    28: AttendanceStatus.off,
    29: AttendanceStatus.off,
  };

  static final Map<int, List<DayAttendanceRecord>> monthHistory = {
    1: [
      DayAttendanceRecord(subjectName: 'M-4', slot: 1, status: AttendanceStatus.off),
      DayAttendanceRecord(subjectName: 'Agile', slot: 3, status: AttendanceStatus.off),
    ],
    20: [
      DayAttendanceRecord(subjectName: 'DSA', slot: 2, status: AttendanceStatus.attended),
      DayAttendanceRecord(subjectName: 'Mobile App Dev.', slot: 4, status: AttendanceStatus.attended),
      DayAttendanceRecord(subjectName: 'Discrete Structures', slot: 5, status: AttendanceStatus.missed),
    ],
    21: [
      DayAttendanceRecord(
        subjectName: 'Values, Humanities, Ethics',
        slot: 1,
        status: AttendanceStatus.off,
      ),
    ],
    28: [
      DayAttendanceRecord(subjectName: 'Digital Communication', slot: 2, status: AttendanceStatus.off),
      DayAttendanceRecord(subjectName: 'DSA Lab', slot: 3, status: AttendanceStatus.off),
    ],
  };
}
