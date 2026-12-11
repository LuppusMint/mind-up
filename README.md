# Mind-Up (Find a Tutor)

Cross-platform **Flutter & Dart** peer-tutoring marketplace prototype built with local **SQLite** relational persistence (`sqflite` on mobile and `sqflite_common_ffi` on Linux, macOS, and Windows desktop).

---

## Architecture & Module Layout

The codebase contains `36` Dart files under `lib/` organized into layered modules:

```text
lib/
├── main.dart                     # Platform SQLite/FFI initialization & MaterialApp ("Find a Tutor")
├── database/
│   └── database_helper.dart      # Singleton SQLite schema (v1 -> v2 migration, foreign keys)
├── models/                       # 5 domain models: user, user_model, tutor_model, availability_model, session_model
├── services/                     # 6 data-access & auth services (auth, user, availability, session, review, message)
├── screens/                      # 19 screens covering Student, Tutor, Booking, Availability, Reviews, and Chat
├── widgets/                      # 3 reusable UI cards & chips (featured_tutor_card, tutor_list_item, subject_chip)
└── themes/
    └── app_theme.dart            # Centralized Material theme configuration
```

---

## Relational SQLite Schema (`tutoring_app.db`, Version 2)

`DatabaseHelper` manages six normalized tables with cascading foreign-key integrity (`ON DELETE CASCADE`) and an explicit schema migration from version `1` to `2`:

| Table | Responsibility | Key Relations |
| :--- | :--- | :--- |
| `users` | Student and tutor profiles (`user_type`, bio, avatar path, hourly rate) | Primary entity (`id`, unique `email`) |
| `tutor_applications` | Subject declarations, transcript paths, and approval status | `user_id -> users(id)` |
| `availability` | Recurring day-of-week slots and dated time windows | `tutor_id -> users(id)` |
| `sessions` | Scheduled in-person or virtual bookings, duration, and status | `student_id, tutor_id -> users(id)` |
| `reviews` | Session ratings (`REAL`) and written feedback | `session_id -> sessions(id)`, `student_id, tutor_id -> users(id)` |
| `messages` | Session-scoped direct messaging with read receipts (added in v2) | `session_id -> sessions(id)`, `sender_id, receiver_id -> users(id)` |

---

## Key Workflows Implemented

- **Authentication & Role Separation:** Registration, sign-in, and role-specific navigation between Student (`student_main_screen.dart`, `explore_screen.dart`, `find_tutor_screen.dart`) and Tutor (`teacher_main_screen.dart`, `teacher_dashboard_screen.dart`, `apply_as_tutor_screen.dart`) experiences.
- **Availability & Session Booking:** Tutors manage weekly/date-based time slots (`availability_screen.dart`); students inspect tutor profiles (`tutor_detail_screen.dart`), book sessions (`book_session_screen.dart`), track upcoming bookings (`my_sessions_screen.dart`, `teacher_sessions_screen.dart`), and leave post-session ratings (`rate_tutor_screen.dart`).
- **Session Messaging:** Threaded local chat list (`chat_list_screen.dart`) and conversation view (`chat_screen.dart`) backed by the v2 `messages` table.

---

## Scope Note & Local Execution

This repository is an offline/local-first **application engineering prototype** backed by device-local SQLite storage (`tutoring_app.db`); it uses local persistence rather than a remote cloud backend.

```bash
git clone https://github.com/LuppusMint/mind-up.git
cd mind-up
flutter pub get
flutter run
```
