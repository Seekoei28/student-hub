# StudentHub

**A Student Management Portal built with Flutter and Supabase.**

StudentHub is a student-focused application designed to bring essential academic activities and student services together in one place. It provides tools for managing assignments, tracking academic progress, organising study activities and keeping up with campus-related information.

The project is built with Flutter and Dart, using Supabase for backend services and Provider for state management.

## Features

### Authentication and Student Profiles
- Student registration and login.
- Supabase authentication.
- Student profile management.
- Profile updates and password management.

### Academic Management
- **Module Registration:** Register and manage academic modules.
- **Assignments:** Create, edit and delete assignments, set due dates and track their status.
- **Academic Progress:** Track progress across registered modules.
- **Goals:** Create academic goals and monitor completion.
- **My Notes:** Create and manage study notes.

### Student Activities
- **Study Rooms:** Create study rooms and join or leave existing rooms.
- **Campus Events:** Browse upcoming campus events and manage event registrations.
- **Applications:** Manage student applications.
- **Noticeboard:** Access student announcements and information.
- **Notifications:** View notifications and manage their read status.

### Dashboard
- Overview of important academic information.
- Live assignment and module statistics.
- Upcoming event information.
- Academic progress overview.
- Navigation to the application's main features.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application framework |
| Dart | Primary programming language |
| Supabase | Backend services and PostgreSQL database |
| Supabase Auth | User authentication |
| Provider | State management |
| PostgreSQL | Relational database |
| Git and GitHub | Version control and project hosting |

## Architecture

StudentHub follows the **Model-View-ViewModel (MVVM)** architectural pattern.

The application uses Provider to connect ViewModels to the user interface.

- **Models:** Represent application data and handle data mapping.
- **Views:** Display screens and user interface components.
- **ViewModels:** Handle application logic, state management and communication with Supabase.
- **Widgets:** Contain reusable interface components.
- **Constants:** Store shared application values and styling.
- **Config:** Contains Supabase connection configuration.

### Project Structure

```text
lib/
├── config/
│   └── supabase_config.dart
│
├── constants/
│   └── app_colors.dart
│
├── models/
│
├── viewmodels/
│
├── views/
│
├── widgets/
│
└── main.dart
```

## Backend and Database

StudentHub uses Supabase as its backend.

The backend provides:
- User authentication.
- PostgreSQL database storage.
- Data persistence.
- User-specific data access through Row Level Security (RLS).
- Database operations for the application's main features.

Row Level Security policies help ensure that authenticated students can access and manage only the records they are permitted to access.

## Getting Started

### Prerequisites

Before running the project, install:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart SDK](https://dart.dev/get-dart) (included with Flutter)
- [Visual Studio Code](https://code.visualstudio.com/) or another compatible IDE
- A [Supabase](https://supabase.com/) account and project
- Git

### Installation

1. Clone the repository:

```bash
git clone https://github.com/Seekoei28/student-hub.git
```

2. Open the project directory:

```bash
cd student-hub
```

3. Install dependencies:

```bash
flutter pub get
```

### Supabase Configuration

StudentHub requires a Supabase project to run its backend features.

1. Create a project in Supabase.
2. Open your project's API settings.
3. Obtain your project URL and publishable key.
4. Open `lib/config/supabase_config.dart`.
5. Configure the existing `projectUrl` and `publishableKey` values with your own Supabase credentials.
6. Ensure the required database tables and Row Level Security policies are configured.

**Security note:** Never place your Supabase `service_role` key in the Flutter application or commit private credentials to GitHub. Use the publishable key with appropriately configured Row Level Security policies.

### Running the Application

To run StudentHub in Chrome:

```bash
flutter run -d chrome
```

To check the project for code analysis issues:

```bash
flutter analyze
```

## Development Status

StudentHub is an ongoing portfolio project.

The core application logic, Supabase integrations and main student management features have been implemented and tested. Further work will focus on improving the user interface, refining the user experience and expanding the project documentation.

## Future Improvements

- User interface redesign and visual refinements.
- Application screenshots and demonstrations.
- Additional usability improvements.
- Further testing and feature enhancements.

## Repository

[GitHub – StudentHub](https://github.com/Seekoei28/student-hub)

---

**Built with Flutter, Dart and Supabase.**