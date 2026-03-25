# Ajack Attendance

A beginner-friendly Flutter app inspired by the screenshots you shared.

## What this app includes

- `Today` screen to mark attendance for today's classes
- `Timetable` screen with a weekly timetable grid
- `Calendar` screen with a simple attendance overview
- `Subjects` screen with subject-wise attendance cards
- Add subject dialog
- Attendance percentage and "can miss" calculation
- Clean dark theme close to the reference images

## Beginner-friendly decisions

- No third-party packages
- Simple `setState` state management
- Small, readable files
- Mock data included so the UI works immediately

## Run it

1. Install Flutter
2. Open this folder in your terminal
3. Run:

```bash
flutter pub get
flutter run
```

## Main files

- `lib/main.dart`
- `lib/data/app_data.dart`
- `lib/models/subject.dart`
- `lib/screens/home_page.dart`

## Functional requirements selected from the screenshots

1. Show overall attendance percentage and target percentage in the app bar
2. Let the user track attendance by subject
3. Let the user mark classes as attended, missed, off, or clear
4. Show a weekly timetable
5. Show a calendar-style summary for the month
6. Allow adding a new subject from the UI
7. Show how many lectures can still be missed while staying above target

## Not added yet

- Local database or shared preferences
- Notifications
- Editing timetable from UI
- Real backend sync

These can be added later once the basic version is working.
