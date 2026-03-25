import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/local_storage.dart';
import '../models/attendance_status.dart';
import '../models/day_attendance_record.dart';
import '../models/subject.dart';
import '../models/timetable_entry.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 0;
  late List<Subject> subjects;
  late List<TimetableEntry> timetable;
  late Map<int, AttendanceStatus> monthStatus;
  late Map<int, List<DayAttendanceRecord>> monthHistory;
  late int selectedCalendarDay;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    subjects = AppData.subjects.map((subject) => subject.copyWith()).toList();
    timetable = AppData.timetable
        .map(
          (entry) => TimetableEntry(
            day: entry.day,
            slot: entry.slot,
            subjectName: entry.subjectName,
            status: entry.status,
          ),
        )
        .toList();
    monthStatus = Map<int, AttendanceStatus>.from(AppData.monthStatus);
    monthHistory = {
      for (final item in AppData.monthHistory.entries)
        item.key: item.value
            .map(
              (record) => DayAttendanceRecord(
                subjectName: record.subjectName,
                slot: record.slot,
                status: record.status,
              ),
            )
            .toList(),
    };
    selectedCalendarDay = DateTime.now().day;
    _syncTodayHistory();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final snapshot = await AppLocalStorage.load();
    if (!mounted) {
      return;
    }

    if (snapshot != null) {
      setState(() {
        subjects = snapshot.subjects;
        timetable = snapshot.timetable;
        monthStatus = snapshot.monthStatus;
        monthHistory = snapshot.monthHistory;
        selectedCalendarDay = DateTime.now().day;
        _syncTodayHistory();
        isLoading = false;
      });
      return;
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _persistData() {
    return AppLocalStorage.save(
      subjects: subjects,
      timetable: timetable,
      monthStatus: monthStatus,
      monthHistory: monthHistory,
    );
  }

  double get overallPercent {
    final attended = subjects.fold<int>(0, (sum, subject) => sum + subject.attended);
    final total = subjects.fold<int>(0, (sum, subject) => sum + subject.totalLectures);
    if (total == 0) {
      return 0;
    }
    return (attended / total) * 100;
  }

  Subject get totalSubject {
    final attended = subjects.fold<int>(0, (sum, subject) => sum + subject.attended);
    final missed = subjects.fold<int>(0, (sum, subject) => sum + subject.missed);
    final off = subjects.fold<int>(0, (sum, subject) => sum + subject.off);
    return Subject(name: 'Overall', attended: attended, missed: missed, off: off);
  }

  List<TimetableEntry> get todayEntries {
    final todayName = _weekdayName(DateTime.now().weekday);
    final entries = timetable.where((entry) => entry.day == todayName).toList();
    entries.sort((a, b) => a.slot.compareTo(b.slot));
    return entries;
  }

  Subject findSubject(String name) {
    return subjects.firstWhere(
      (subject) => subject.name == name,
      orElse: () => Subject(name: name, attended: 0, missed: 0, off: 0),
    );
  }

  void updateEntryStatus(TimetableEntry entry, AttendanceStatus status) {
    setState(() {
      final previousStatus = entry.status;
      if (previousStatus == status) {
        return;
      }

      final subjectIndex = subjects.indexWhere((subject) => subject.name == entry.subjectName);
      if (subjectIndex == -1) {
        entry.status = status;
        _syncTodayHistory();
        return;
      }

      final subject = subjects[subjectIndex];
      _removeStatusEffect(subject, previousStatus);
      _applyStatusEffect(subject, status);
      entry.status = status;
      _syncTodayHistory();
    });
    _persistData();
  }

  void _syncTodayHistory() {
    final today = DateTime.now().day;
    final records = todayEntries
        .where((entry) => entry.status != AttendanceStatus.clear)
        .map(
          (entry) => DayAttendanceRecord(
            subjectName: entry.subjectName,
            slot: entry.slot,
            status: entry.status,
          ),
        )
        .toList();

    if (records.isEmpty) {
      monthHistory.remove(today);
    } else {
      monthHistory[today] = records;
    }

    final status = _dayStatusFromRecords(records);
    if (status == AttendanceStatus.clear) {
      monthStatus.remove(today);
    } else {
      monthStatus[today] = status;
    }
  }

  void _removeStatusEffect(Subject subject, AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.clear:
        break;
      case AttendanceStatus.off:
        subject.off = subject.off > 0 ? subject.off - 1 : 0;
        break;
      case AttendanceStatus.missed:
        subject.missed = subject.missed > 0 ? subject.missed - 1 : 0;
        break;
      case AttendanceStatus.attended:
        subject.attended = subject.attended > 0 ? subject.attended - 1 : 0;
        break;
    }
  }

  void _applyStatusEffect(Subject subject, AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.clear:
        break;
      case AttendanceStatus.off:
        subject.off++;
        break;
      case AttendanceStatus.missed:
        subject.missed++;
        break;
      case AttendanceStatus.attended:
        subject.attended++;
        break;
    }
  }

  Future<void> showAddSubjectDialog() async {
    final nameController = TextEditingController();
    final attendedController = TextEditingController(text: '0');
    final missedController = TextEditingController(text: '0');
    final offController = TextEditingController(text: '0');

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF3B3B3B),
          title: const Text('Add Subject'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Subject'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: attendedController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Attended'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: missedController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Missed'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: offController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Off'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) {
                  return;
                }
                if (subjects.any((subject) => subject.name == name)) {
                  return;
                }

                setState(() {
                  subjects.add(
                    Subject(
                      name: name,
                      attended: int.tryParse(attendedController.text) ?? 0,
                      missed: int.tryParse(missedController.text) ?? 0,
                      off: int.tryParse(offController.text) ?? 0,
                    ),
                  );
                });
                _persistData();
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> showEditTimetableDialog(TimetableEntry? entry, String day, int slot) async {
    final controller = TextEditingController(text: entry?.subjectName ?? '');

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF20282A),
          title: Text('Edit $day Slot $slot'),
          content: SizedBox(
            width: 460,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        labelText: 'Subject name',
                        hintText: 'Leave empty to clear this slot',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: subjects.map((subject) {
                        return ActionChip(
                          label: Text(subject.name),
                          onPressed: () {
                            controller.text = subject.name;
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  final text = controller.text.trim();
                  if (entry != null) {
                    final subjectChanged = text != entry.subjectName;
                    if (subjectChanged && entry.status != AttendanceStatus.clear) {
                      final previousSubject = subjects.firstWhere(
                        (subject) => subject.name == entry.subjectName,
                        orElse: () => Subject(name: entry.subjectName, attended: 0, missed: 0, off: 0),
                      );
                      if (subjects.contains(previousSubject)) {
                        _removeStatusEffect(previousSubject, entry.status);
                      }
                      entry.status = AttendanceStatus.clear;
                    }
                    entry.subjectName = text;
                    if (text.isEmpty) {
                      timetable.remove(entry);
                    }
                  } else if (text.isNotEmpty) {
                    timetable.add(TimetableEntry(day: day, slot: slot, subjectName: text));
                  }
                  _syncTodayHistory();
                });
                _persistData();
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteSubject(Subject subject) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF20282A),
          title: const Text('Delete subject?'),
          content: Text(
            'Remove ${subject.name} from subjects, timetable, and saved attendance history?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      subjects.remove(subject);
      timetable.removeWhere((entry) => entry.subjectName == subject.name);
      for (final day in monthHistory.keys.toList()) {
        final filteredRecords = monthHistory[day]!
            .where((record) => record.subjectName != subject.name)
            .toList();
        if (filteredRecords.isEmpty) {
          monthHistory.remove(day);
          monthStatus.remove(day);
        } else {
          monthHistory[day] = filteredRecords;
          monthStatus[day] = _dayStatusFromRecords(filteredRecords);
        }
      }
      _syncTodayHistory();
    });
    await _persistData();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final pages = [
      TodayScreen(
        entries: todayEntries,
        findSubject: findSubject,
        onStatusChanged: updateEntryStatus,
      ),
      TimetableScreen(
        timetable: timetable,
        onEditEntry: showEditTimetableDialog,
      ),
      CalendarScreen(
        monthStatus: monthStatus,
        monthHistory: monthHistory,
        selectedDay: selectedCalendarDay,
        onDaySelected: (day) {
          setState(() {
            selectedCalendarDay = day;
          });
        },
      ),
      SubjectsScreen(
        totalSubject: totalSubject,
        subjects: subjects,
        onAddPressed: showAddSubjectDialog,
        onDeletePressed: deleteSubject,
      ),
    ];

    final titles = ['Today', 'Timetable', 'Calendar', 'Subjects'];
    final subtitles = [
      _formatHeaderDate(DateTime.now()),
      'Tap any cell to edit your weekly schedule',
      'Tap a date to inspect what happened',
      'Attendance and leave margin by subject',
    ];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 86,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              titles[selectedTab],
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 22),
            ),
            const SizedBox(height: 4),
            Text(
              subtitles[selectedTab],
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF152224),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white24),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${overallPercent.toStringAsFixed(1)}%',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Target ${AppData.targetPercent.toStringAsFixed(0)}%',
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (selectedTab == 3)
            IconButton(
              onPressed: showAddSubjectDialog,
              icon: const Icon(Icons.add),
              tooltip: 'Add subject',
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: pages[selectedTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (value) {
          setState(() {
            selectedTab = value;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Today'),
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: 'Timetable'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Calendar'),
          NavigationDestination(icon: Icon(Icons.subject_outlined), label: 'Subjects'),
        ],
      ),
    );
  }
}

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.entries,
    required this.findSubject,
    required this.onStatusChanged,
  });

  final List<TimetableEntry> entries;
  final Subject Function(String subjectName) findSubject;
  final void Function(TimetableEntry entry, AttendanceStatus status) onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          color: const Color(0xFF00695C),
          child: Wrap(
            spacing: 18,
            runSpacing: 12,
            children: AttendanceStatus.values.map((status) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _StatusButton(
                    icon: _statusIcon(status),
                    status: status,
                    selected: false,
                    onTap: null,
                    compact: true,
                  ),
                  const SizedBox(width: 6),
                  Text(status.label),
                ],
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? const Center(
                  child: Text(
                    'No classes scheduled for today.\nAdd them from the timetable tab.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final subject = findSubject(entry.subjectName);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _SubjectCard(
                        subject: subject,
                        title: entry.subjectName,
                        subtitle: 'Slot ${entry.slot}',
                        showCounts: false,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: AttendanceStatus.values.map((status) {
                            return Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: _StatusButton(
                                icon: _statusIcon(status),
                                status: status,
                                selected: entry.status == status,
                                onTap: () => onStatusChanged(entry, status),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class TimetableScreen extends StatelessWidget {
  const TimetableScreen({
    super.key,
    required this.timetable,
    required this.onEditEntry,
  });

  final List<TimetableEntry> timetable;
  final Future<void> Function(TimetableEntry? entry, String day, int slot) onEditEntry;

  @override
  Widget build(BuildContext context) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const slots = [1, 2, 3, 4, 5, 6];

    return Scrollbar(
      thumbVisibility: true,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          12,
          12,
          12,
          12 + MediaQuery.of(context).padding.bottom + 96,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: 860,
            child: Column(
              children: [
                Row(
                  children: days
                      .map((day) => Expanded(child: _TableCell(text: day, isHeader: true)))
                      .toList(),
                ),
                ...slots.map((slot) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: days.map((day) {
                      final entry = _firstWhereOrNull(
                        timetable,
                        (item) => item.day == day && item.slot == slot,
                      );
                      return Expanded(
                        child: _TableCell(
                          text: entry?.subjectName ?? '',
                          subtitle: 'Slot $slot',
                          onTap: () => onEditEntry(entry, day, slot),
                        ),
                      );
                    }).toList(),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({
    super.key,
    required this.monthStatus,
    required this.monthHistory,
    required this.selectedDay,
    required this.onDaySelected,
  });

  final Map<int, AttendanceStatus> monthStatus;
  final Map<int, List<DayAttendanceRecord>> monthHistory;
  final int selectedDay;
  final ValueChanged<int> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final firstWeekdayOffset = DateTime(now.year, now.month, 1).weekday - 1;
    final selectedRecords = monthHistory[selectedDay] ?? const <DayAttendanceRecord>[];
    final stats = _buildMonthStats(daysInMonth, monthStatus, monthHistory);
    final cells = <Widget>[];

    for (int index = 0; index < firstWeekdayOffset; index++) {
      cells.add(const SizedBox());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final status = monthStatus[day] ?? AttendanceStatus.clear;
      cells.add(
        _CalendarDay(
          day: day,
          status: status,
          isToday: day == now.day,
          isSelected: day == selectedDay,
          onTap: () => onDaySelected(day),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Text(
            _formatMonthYear(now),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
              .map((day) => Text(day, style: TextStyle(color: Colors.white70)))
              .toList(),
        ),
        const SizedBox(height: 18),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 7,
          childAspectRatio: 0.85,
          children: cells,
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Month Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                _StatsRow(
                  values: [
                    stats.clearDays.toString(),
                    stats.offDays.toString(),
                    stats.missedDays.toString(),
                    stats.attendedDays.toString(),
                    stats.mixedDays.toString(),
                  ],
                  labels: const ['Not marked', 'Off', 'Missed', 'Attended', 'Mixed'],
                  colors: const [
                    Colors.grey,
                    Color(0xFFFFB74D),
                    Color(0xFFEF9A9A),
                    Color(0xFF81C784),
                    Color(0xFFF48FB1),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Details for ${_formatSelectedDate(now, selectedDay)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                if (selectedRecords.isEmpty)
                  const Text(
                    'No attendance activity recorded for this date.',
                    style: TextStyle(color: Colors.white70),
                  )
                else
                  ...selectedRecords.map((record) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 56,
                            child: Text(
                              'S${record.slot}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(child: Text(record.subjectName)),
                          _StatusPill(status: record.status),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({
    super.key,
    required this.totalSubject,
    required this.subjects,
    required this.onAddPressed,
    required this.onDeletePressed,
  });

  final Subject totalSubject;
  final List<Subject> subjects;
  final VoidCallback onAddPressed;
  final ValueChanged<Subject> onDeletePressed;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SubjectCard(subject: totalSubject, title: totalSubject.name),
        const SizedBox(height: 12),
        ...subjects.map((subject) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SubjectCard(
              subject: subject,
              title: subject.name,
              action: IconButton(
                onPressed: () => onDeletePressed(subject),
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete subject',
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onAddPressed,
          icon: const Icon(Icons.add),
          label: const Text('Add Subject'),
        ),
      ],
    );
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({
    required this.subject,
    required this.title,
    this.subtitle,
    this.showCounts = true,
    this.trailing,
    this.action,
  });

  final Subject subject;
  final String title;
  final String? subtitle;
  final bool showCounts;
  final Widget? trailing;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final missCount = subject.canMissCount(AppData.targetPercent);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PercentCircle(
              percent: subject.attendancePercent(),
              targetPercent: AppData.targetPercent,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (action != null) action!,
                    ],
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!, style: const TextStyle(color: Colors.white60)),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    'Can miss $missCount more lecture${missCount == 1 ? '' : 's'}',
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  if (showCounts) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Att: ${subject.attended}   Miss: ${subject.missed}   Off: ${subject.off}   Tot: ${subject.totalLectures}',
                      style: const TextStyle(color: Colors.white60),
                    ),
                  ],
                  if (trailing != null) ...[
                    const SizedBox(height: 16),
                    const Divider(color: Color(0xFF314244)),
                    const SizedBox(height: 8),
                    Align(alignment: Alignment.centerRight, child: trailing!),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PercentCircle extends StatelessWidget {
  const _PercentCircle({
    required this.percent,
    required this.targetPercent,
  });

  final double percent;
  final double targetPercent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF1B2A27),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${percent.toStringAsFixed(percent == 100 ? 0 : 1)}%',
            style: const TextStyle(
              color: Color(0xFFB9F6CA),
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Target ${targetPercent.toStringAsFixed(0)}%',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.icon,
    required this.status,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final IconData icon;
  final AttendanceStatus status;
  final bool selected;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: compact ? 28 : 40,
        height: compact ? 28 : 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? _statusColor(status).withOpacity(0.25) : Colors.white10,
          border: Border.all(
            color: selected ? _statusColor(status) : Colors.white24,
            width: 1.5,
          ),
        ),
        child: Icon(icon, size: compact ? 16 : 20, color: _statusColor(status)),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  const _TableCell({
    required this.text,
    this.subtitle,
    this.isHeader = false,
    this.onTap,
  });

  final String text;
  final String? subtitle;
  final bool isHeader;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      constraints: BoxConstraints(
        minHeight: isHeader ? 48 : 112,
      ),
      margin: const EdgeInsets.all(0.5),
      padding: const EdgeInsets.all(10),
      color: isHeader ? const Color(0xFF00695C) : const Color(0xFF171C1D),
      alignment: isHeader ? Alignment.center : Alignment.topLeft,
      child: isHeader
          ? Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtitle ?? '',
                  style: const TextStyle(fontSize: 12, color: Colors.white54),
                ),
                const SizedBox(height: 8),
                Text(
                  text.isEmpty ? 'Tap to add' : text,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: text.isEmpty ? Colors.white38 : Colors.white,
                    fontWeight: text.isEmpty ? FontWeight.w400 : FontWeight.w500,
                  ),
                ),
              ],
            ),
    );

    if (isHeader) {
      return child;
    }

    return InkWell(onTap: onTap, child: child);
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.day,
    required this.status,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final int day;
  final AttendanceStatus status;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFF48FB1)
                : isToday
                    ? const Color(0xFF79D7C8)
                    : Colors.white10,
            width: isSelected ? 2.5 : 1.2,
          ),
          color: isSelected ? const Color(0x22F48FB1) : const Color(0xFF14191A),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$day', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _statusColor(status),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final AttendanceStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _statusColor(status).withOpacity(0.2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: _statusColor(status),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.values,
    required this.labels,
    required this.colors,
  });

  final List<String> values;
  final List<String> labels;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: List.generate(values.length, (index) {
        return SizedBox(
          width: 100,
          child: Column(
            children: [
              Text(
                values[index],
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors[index],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                labels[index],
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _MonthStats {
  const _MonthStats({
    required this.clearDays,
    required this.offDays,
    required this.missedDays,
    required this.attendedDays,
    required this.mixedDays,
  });

  final int clearDays;
  final int offDays;
  final int missedDays;
  final int attendedDays;
  final int mixedDays;
}

_MonthStats _buildMonthStats(
  int daysInMonth,
  Map<int, AttendanceStatus> monthStatus,
  Map<int, List<DayAttendanceRecord>> monthHistory,
) {
  int clearDays = 0;
  int offDays = 0;
  int missedDays = 0;
  int attendedDays = 0;
  int mixedDays = 0;

  for (int day = 1; day <= daysInMonth; day++) {
    final records = monthHistory[day] ?? const <DayAttendanceRecord>[];
    final status = records.isEmpty
        ? (monthStatus[day] ?? AttendanceStatus.clear)
        : _dayStatusFromRecords(records);

    switch (status) {
      case AttendanceStatus.clear:
        clearDays++;
        break;
      case AttendanceStatus.off:
        offDays++;
        break;
      case AttendanceStatus.missed:
        missedDays++;
        break;
      case AttendanceStatus.attended:
        if (_isMixedDay(records)) {
          mixedDays++;
        } else {
          attendedDays++;
        }
        break;
    }
  }

  return _MonthStats(
    clearDays: clearDays,
    offDays: offDays,
    missedDays: missedDays,
    attendedDays: attendedDays,
    mixedDays: mixedDays,
  );
}

AttendanceStatus _dayStatusFromRecords(List<DayAttendanceRecord> records) {
  if (records.isEmpty) {
    return AttendanceStatus.clear;
  }

  final statuses = records
      .where((record) => record.status != AttendanceStatus.clear)
      .map((record) => record.status)
      .toSet();

  if (statuses.isEmpty) {
    return AttendanceStatus.clear;
  }

  if (statuses.length == 1) {
    return statuses.first;
  }

  return AttendanceStatus.attended;
}

bool _isMixedDay(List<DayAttendanceRecord> records) {
  final statuses = records
      .where((record) => record.status != AttendanceStatus.clear)
      .map((record) => record.status)
      .toSet();
  return statuses.length > 1;
}

IconData _statusIcon(AttendanceStatus status) {
  switch (status) {
    case AttendanceStatus.clear:
      return Icons.block;
    case AttendanceStatus.off:
      return Icons.remove;
    case AttendanceStatus.missed:
      return Icons.close;
    case AttendanceStatus.attended:
      return Icons.check;
  }
}

Color _statusColor(AttendanceStatus status) {
  switch (status) {
    case AttendanceStatus.clear:
      return Colors.grey;
    case AttendanceStatus.off:
      return const Color(0xFFFFB74D);
    case AttendanceStatus.missed:
      return const Color(0xFFEF9A9A);
    case AttendanceStatus.attended:
      return const Color(0xFF81C784);
  }
}

T? _firstWhereOrNull<T>(List<T> items, bool Function(T item) test) {
  for (final item in items) {
    if (test(item)) {
      return item;
    }
  }
  return null;
}

String _weekdayName(int weekday) {
  const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return names[weekday - 1];
}

String _formatHeaderDate(DateTime date) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
}

String _formatMonthYear(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${months[date.month - 1]} ${date.year}';
}

String _formatSelectedDate(DateTime now, int day) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '$day ${months[now.month - 1]} ${now.year}';
}
