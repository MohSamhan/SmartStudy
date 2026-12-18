# SmartStudy – Student Study Planner

SmartStudy is a Flutter-based Android application designed to help students organise their academic activities, manage study tasks and monitor their learning progress.

## Features

- **Dashboard:** View study summaries, weekly progress and upcoming assignments.
- **Subject Management:** Add, update, delete and search subjects.
- **Study Planner:** Create, update and delete study tasks.
- **Assignment Management:** Manage academic assignments.
- **Notes Management:** Create and manage study notes.
- **Student Profile:** View and manage student information.
- **Offline Functionality:** Store study information locally using SQLite.
- **Online Synchronization:** Synchronize study tasks with Firebase Cloud Firestore.
- **REST API Integration:** Perform GET, POST, PUT and DELETE requests and handle HTTP response codes.

## Technologies Used

- Flutter
- Dart
- SQLite
- Firebase Cloud Firestore
- REST API
- Git and GitHub

## Third-Party Packages

- `sqflite`
- `path`
- `firebase_core`
- `cloud_firestore`
- `connectivity_plus`
- `http`
- `image_picker`
- `shared_preferences`

## Project Structure

```text
lib/
├── main.dart
├── api_service.dart
├── api_test_screen.dart
├── assignment_management_screen.dart
├── database_helper.dart
├── firestore_service.dart
├── notes_screen.dart
├── profile_screen.dart
├── study_planner_screen.dart
├── subject_data.dart
├── subject_management_screen.dart
├── welcome_screen.dart
└── widgets/
    └── study_summary_card.dart
```

## Installation and Setup

1. Clone the repository:

```bash
git clone https://github.com/MohSamhan/SmartStudy.git
```

2. Open the project folder:

```bash
cd SmartStudy
```

3. Install the required dependencies:

```bash
flutter pub get
```

4. Configure Firebase for your own Firebase project if necessary.

5. Run the application on an Android device:

```bash
flutter run
```

## Developer

**GitHub:** [MohSamhan](https://github.com/MohSamhan)

**Repository:** https://github.com/MohSamhan/SmartStudy

## Project Information

Developed as part of the BSc (Hons) Computing Science – Software Engineering (Top-Up) programme.

**Module:** CI6330 – Mobile Application Development

**Project:** SmartStudy – Student Study Planner
