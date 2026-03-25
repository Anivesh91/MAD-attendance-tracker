enum AttendanceStatus {
  clear,
  off,
  missed,
  attended,
}

extension AttendanceStatusText on AttendanceStatus {
  String get label {
    switch (this) {
      case AttendanceStatus.clear:
        return 'Clear';
      case AttendanceStatus.off:
        return 'Off';
      case AttendanceStatus.missed:
        return 'Miss';
      case AttendanceStatus.attended:
        return 'Att';
    }
  }
}
