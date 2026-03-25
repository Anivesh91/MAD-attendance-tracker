class Subject {
  Subject({
    required this.name,
    required this.attended,
    required this.missed,
    required this.off,
  });

  final String name;
  int attended;
  int missed;
  int off;

  int get totalLectures => attended + missed;

  double attendancePercent() {
    if (totalLectures == 0) {
      return 0;
    }
    return (attended / totalLectures) * 100;
  }

  int canMissCount(double targetPercent) {
    if (totalLectures == 0) {
      return 0;
    }

    int allowedMisses = 0;
    while (true) {
      final nextTotal = totalLectures + allowedMisses;
      final nextPercent = (attended / nextTotal) * 100;
      if (nextPercent < targetPercent) {
        break;
      }
      allowedMisses++;
    }
    return allowedMisses - 1;
  }

  Subject copyWith({
    String? name,
    int? attended,
    int? missed,
    int? off,
  }) {
    return Subject(
      name: name ?? this.name,
      attended: attended ?? this.attended,
      missed: missed ?? this.missed,
      off: off ?? this.off,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'attended': attended,
      'missed': missed,
      'off': off,
    };
  }

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      name: json['name'] as String? ?? '',
      attended: json['attended'] as int? ?? 0,
      missed: json['missed'] as int? ?? 0,
      off: json['off'] as int? ?? 0,
    );
  }
}
