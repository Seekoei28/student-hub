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

## Database Documentation

StudentHub uses a PostgreSQL relational database hosted on Supabase. The database stores student profiles, academic information, assignments, study activities, campus events and other application data.

The database currently contains 17 public tables.

### Database Tables

The tables are organised into the following functional groups.

#### 1. Student Profiles and Academic Management

| Table | Purpose | Important Columns |
|---|---|---|
| `profiles` | Stores student profile information. | `id`, `full_name`, `email`, `student_number`, `course`, `year_of_study`, `account_type` |
| `student_modules` | Stores modules registered by students. | `id`, `user_id`, `module_name`, `module_code` |
| `module_progress` | Tracks academic progress for individual modules. | `id`, `user_id`, `module_name`, `progress` |
| `assignments` | Stores student assignments and their progress. | `id`, `user_id`, `title`, `module_code`, `due_date`, `status` |
| `goals` | Stores academic and personal study goals. | `id`, `user_id`, `title`, `category`, `deadline`, `progress`, `is_completed` |
| `notes` | Stores student study notes. | `id`, `user_id`, `title`, `content`, `category` |
| `completed_tasks` | Records completed student tasks. | `id`, `user_id`, `title`, `description`, `completed_at` |

#### 2. Study Management

| Table | Purpose | Important Columns |
|---|---|---|
| `study_rooms` | Stores study rooms created by students. | `id`, `name`, `subject`, `description`, `capacity`, `created_by` |
| `study_room_members` | Tracks students who join study rooms. | `id`, `room_id`, `user_id`, `joined_at` |
| `study_sessions` | Stores individual study session records. | `id`, `user_id`, `subject`, `session_date`, `duration_minutes` |
| `study_streaks` | Tracks current and longest study streaks. | `id`, `user_id`, `current_streak`, `longest_streak`, `last_study_date` |

#### 3. Campus Activities and Communication

| Table | Purpose | Important Columns |
|---|---|---|
| `events` | Stores campus events and their details. | `id`, `title`, `description`, `location`, `event_date`, `category` |
| `event_registrations` | Records student registrations for campus events. | `id`, `event_id`, `user_id`, `registered_at` |
| `notices` | Stores campus announcements and notices. | `id`, `title`, `description`, `category`, `created_by` |
| `notifications` | Stores notifications for individual students. | `id`, `user_id`, `title`, `message`, `notification_type`, `is_read` |

#### 4. Applications and Opportunities

| Table | Purpose | Important Columns |
|---|---|---|
| `assistant_opportunities` | Stores available student assistant opportunities. | `id`, `title`, `department`, `requirements`, `positions_available`, `application_deadline` |
| `student_applications` | Stores student applications for available opportunities. | `id`, `user_id`, `opportunity_id`, `motivation`, `status`, `applied_at` |

### Database Relationships

The database audit identified the following explicit foreign-key relationships between public tables:

| Related Table | Foreign Key | References |
|---|---|---|
| `event_registrations` | `event_id` | `events.id` |
| `student_applications` | `opportunity_id` | `assistant_opportunities.id` |
| `study_room_members` | `room_id` | `study_rooms.id` |

These relationships connect registrations to events, applications to opportunities, and study room memberships to their corresponding rooms.

Other tables also contain user identifiers and are associated with authenticated student accounts through application logic and security policies.

### Row Level Security (RLS)

StudentHub uses Supabase Row Level Security to control access to database records.

RLS is enabled on all 17 public tables.

The security policies include:

- **Student-specific access:** Students can view and manage their own assignments, goals, notes, notifications and other personal records.
- **Authenticated access:** Authenticated users can view shared information such as campus events, notices and available opportunities.
- **Study room access:** Students can create and manage their own study rooms, join rooms and leave rooms.
- **Administrative access:** Administrative policies control the management of opportunities, notices and student applications.
- **Profile protection:** Students can view and update their own profile records.

Some administrative policies use the database function `is_admin()` to verify administrative permissions.

These policies help enforce access restrictions at the database level rather than relying only on the application's user interface.

### Database Design Notes

- UUID values are used as identifiers for most database records.
- Timestamps record when applicable records are created or updated.
- PostgreSQL constraints help maintain data integrity.
- Default values are used for selected fields, including creation timestamps and status values.
- User-specific records use authenticated user identifiers for access control.

**Note:** This documentation reflects the database structure observed during the December 2026 database audit. The schema may change as StudentHub continues to develop.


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