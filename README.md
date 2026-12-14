# School Event RSVP App

A Flutter application for publishing school events and managing student RSVPs, backed by Firebase Realtime Database.

## Project Overview

School event details are often spread across posters and group chats, making it difficult for students to discover events and for organizers to estimate attendance. This app provides a central event list where students can browse and RSVP, while teachers manage event listings.

**Intended users:** Students who browse and RSVP to events, and teachers who create and manage events.

## Project Objectives

- Provide one place for students to find school events and RSVP.
- Allow teachers to create, edit, and delete event listings.
- Track RSVPs and show event attendee counts and lists.
- Demonstrate cloud-backed event CRUD using Firebase Realtime Database.

## Developer Information

| Field | Information |
|---|---|
| Student Name | Reyes, Derk E. |
| Course | CSIT284 - Platform-based Development (Mobile) |
| Section | G01 |

## Features

- ID sign-in with automatic role routing.
- Student dashboard with **All Events** and **My Events** tabs.
- RSVP and cancel RSVP, attendee counts, and attendee lists.
- Teacher dashboard to create, edit, and delete events.
- Event date/time selection and event detail view.
- Search events by title or location.
- Past events are marked as ended.
- Loading, empty, refresh, and error states.

The demo teacher ID is `11-2233-444`. This is a fixed ID check, not secure authentication.

## Technology Stack

- **Flutter** and **Dart**, using Material 3.
- **Firebase Realtime Database**, accessed via its JSON REST API.
- **http** for REST requests.
- **material_ui** and **cupertino_icons** Flutter packages.
- **ChangeNotifier** and **ListenableBuilder** for app state.
- **flutter_test** for widget tests with an in-memory fake event service.

## Installation and Setup Instructions

### Prerequisites

- Flutter SDK and a compatible Dart SDK (see the SDK constraint in `pubspec.yaml`).
- A web browser, Android device/emulator, or a supported desktop toolchain.
- A Firebase Realtime Database if you want to use shared cloud data.

### Get the source and dependencies

```powershell
git clone https://github.com/ZienZen/CAPSTONE-Reyes.git
cd CAPSTONE-Reyes
flutter pub get
```

### Configure Firebase Realtime Database

1. Create a Realtime Database in the Firebase console.
2. Set `kDatabaseUrl` in `lib/config.dart` to the database URL, without a trailing slash.
3. Optional: import `database/sample_data.json` from the Realtime Database Data tab to load sample events.
4. Configure database access rules for your environment. `database/rules.json` is intentionally open for this class demo and is **not safe for production or real student data**.

The app uses the REST API, so it does not require `google-services.json` or Firebase Authentication. Without a configured database, network-backed event operations will fail.

### Run the app

```powershell
flutter run                 # Select an available device
flutter run -d chrome       # Web in Chrome
flutter run -d edge         # Web in Microsoft Edge
```

For Windows desktop, install the Visual Studio C++ desktop development toolchain before running `flutter run -d windows`.

Run the widget tests with:

```powershell
flutter test
```

## Screenshots

The dashboard and form screenshots use sample event data rendered by the app.

### Student

![Student ID sign-in](screenshots/01_login.png)

![Student dashboard with an event and RSVP status](screenshots/02_student_dashboard.png)

### Teacher

![Teacher dashboard](screenshots/03_teacher_dashboard.png)

![Teacher create-event form](screenshots/04_teacher_add_event.png)

![Event attendee list showing RSVP records](screenshots/05_teacher_rsvp_attendees.png)

The attendee list shows RSVP records; the app does not currently record on-site attendance or check-ins.

## Application Architecture

### Software design

Full design documentation is in [docs/DESIGN.md](docs/DESIGN.md), including the system architecture diagram, use case diagram, class diagram, ERD, an RSVP sequence diagram, and the object-oriented principles and design patterns applied.

### Navigation flow

```text
ID sign-in
  ├─ Student ID -> Home (All Events / My Events) -> Event details
  └─ Teacher ID (11-2233-444) -> Teacher Dashboard -> Create/Edit form or Event details
```

### Database structure

```text
/events/{eventId}             -> { title, description, location, startsAt }
/rsvps/{eventId}/{studentId}  -> true
```

The app uses Firebase REST endpoints: `GET` to load event and RSVP data, `POST` to create events, `PATCH` to edit events, and `PUT`/`DELETE` to update RSVP state. Deleting an event also deletes its RSVPs.

### Source layout

```text
lib/
  main.dart                         App entry point, theme, and role routing
  config.dart                       Firebase Realtime Database URL
  models/event.dart                 SchoolEvent data model
  screens/
    student_id_screen.dart          ID sign-in
    home_screen.dart                Student event list and RSVP tabs
    teacher_dashboard.dart          Teacher event management dashboard
    event_detail_screen.dart        Event details and attendee list
    event_form_screen.dart          Create/edit event form
  services/
    event_service.dart              Firebase REST operations
    event_store.dart                Shared event and RSVP state
    student_session.dart            In-memory ID and demo role
  widgets/event_card.dart           Student event list card
  utils/format.dart                 Date/time formatting
assets/images/                      App logo
database/                            Example rules and sample data
screenshots/                         UI screenshots
test/widget_test.dart                Widget tests
```

`EventStore` holds event and RSVP data and notifies screens through `ListenableBuilder`. RSVP changes are applied optimistically and rolled back if saving fails.

## Known Limitations

- There is no real authentication. Any ID can enter as a student; only `11-2233-444` opens the demo teacher dashboard.
- The teacher ID check is client-side and does not protect the database. Database rules in the example are open read/write. Do not use this setup with real student data.
- Student mode cannot create, edit, or delete events.
- The attendee list reports RSVPs only; there is no on-site attendance or check-in logging.
- Data refreshes on pull-to-refresh and after local changes; updates from other users are not live.
- No push notifications.
- Platform verification is limited to the configured project and available development targets.

## Future Improvements

- Add Firebase Authentication and enforce teacher/student permissions with secure database rules.
- Add live database updates and event reminders.
- Add event categories, images, and a calendar view.
- Add QR-code check-in and attendance reporting.
