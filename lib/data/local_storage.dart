import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/attendance_status.dart';
import '../models/day_attendance_record.dart';
import '../models/subject.dart';
import '../models/timetable_entry.dart';

class AppLocalStorage {
  static const _subjectsKey = 'subjects';
  static const _timetableKey = 'timetable';
  static const _monthStatusKey = 'month_status';
  static const _monthHistoryKey = 'month_history';

  static Future<AppSnapshot?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final subjectsRaw = preferences.getString(_subjectsKey);
    final timetableRaw = preferences.getString(_timetableKey);
    final monthStatusRaw = preferences.getString(_monthStatusKey);
    final monthHistoryRaw = preferences.getString(_monthHistoryKey);

    if (subjectsRaw == null ||
        timetableRaw == null ||
        monthStatusRaw == null ||
        monthHistoryRaw == null) {
      return null;
    }

    final subjectsJson = (jsonDecode(subjectsRaw) as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    final timetableJson = (jsonDecode(timetableRaw) as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    final monthStatusJson = Map<String, dynamic>.from(
      jsonDecode(monthStatusRaw) as Map,
    );
    final monthHistoryJson = Map<String, dynamic>.from(
      jsonDecode(monthHistoryRaw) as Map,
    );

    return AppSnapshot(
      subjects: subjectsJson.map(Subject.fromJson).toList(),
      timetable: timetableJson.map(TimetableEntry.fromJson).toList(),
      monthStatus: {
        for (final entry in monthStatusJson.entries)
          int.parse(entry.key): AttendanceStatus.values.byName(entry.value as String),
      },
      monthHistory: {
        for (final entry in monthHistoryJson.entries)
          int.parse(entry.key): (entry.value as List<dynamic>)
              .map((item) => Map<String, dynamic>.from(item as Map))
              .map(DayAttendanceRecord.fromJson)
              .toList(),
      },
    );
  }

  static Future<void> save({
    required List<Subject> subjects,
    required List<TimetableEntry> timetable,
    required Map<int, AttendanceStatus> monthStatus,
    required Map<int, List<DayAttendanceRecord>> monthHistory,
  }) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(
      _subjectsKey,
      jsonEncode(subjects.map((subject) => subject.toJson()).toList()),
    );
    await preferences.setString(
      _timetableKey,
      jsonEncode(timetable.map((entry) => entry.toJson()).toList()),
    );
    await preferences.setString(
      _monthStatusKey,
      jsonEncode({
        for (final entry in monthStatus.entries) '${entry.key}': entry.value.name,
      }),
    );
    await preferences.setString(
      _monthHistoryKey,
      jsonEncode({
        for (final entry in monthHistory.entries)
          '${entry.key}': entry.value.map((record) => record.toJson()).toList(),
      }),
    );
  }
}

class AppSnapshot {
  const AppSnapshot({
    required this.subjects,
    required this.timetable,
    required this.monthStatus,
    required this.monthHistory,
  });

  final List<Subject> subjects;
  final List<TimetableEntry> timetable;
  final Map<int, AttendanceStatus> monthStatus;
  final Map<int, List<DayAttendanceRecord>> monthHistory;
}
