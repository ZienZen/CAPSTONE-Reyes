# School Event RSVP App

A Flutter app where students browse school events and RSVP while teachers manage events, backed by **Firebase Realtime Database**.

## Project Overview
Schools announce events through posters and group chats, so students miss them and organizers
cannot tell how many people are coming. This app puts every event in one place. Students sign in
with their student ID, see upcoming events, and RSVP with one tap. Teachers use the Teacher
Dashboard to add, edit, and delete events, and to view attendee counts.

**Intended users:** students (to find events and RSVP) and student organizers (to manage events).

## Project Objectives
- Give students one place to find school events and RSVP.
- Let organizers create, edit and delete events and see who is attending.
- Show a real, working use of cloud data storage with full CRUD (Create, Read, Update, Delete).

## Developer Information
| | |
|---|---|
| **Student Name** | `<your full name>` |
| **Course** | CSIT284 - Platform-based Development (Mobile) |
| **Section** | `<your section>` |

## Features
- ID sign-in with automatic role routing
- Teacher dashboard for event management
- **All Events** and **My Events** tabs
- RSVP / cancel RSVP with live attendee counts
- Event details with attendee list
- Create, edit and delete events from the Teacher Dashboard (date and time pickers)
- Search events by title or location
- Past events are marked "Ended"
- Pull-to-refresh, loading, empty and error states (for example "Permission denied" or no internet)

## Technology Stack
- Flutter (Material 3) and Dart
- Firebase Realtime Database, accessed through its REST API
- `http` package for network calls
- `ChangeNotifier` / `ListenableBuilder` for state management (no extra state package)

## Installation and Setup Instructions
1. Clone the repository
   ```
   git clone https://github.com/ZienZen/-CSIT284-REYES.git
   cd -CSIT284-REYES
   ```
2. Install packages
   ```
   flutter pub get
   ```
3. Set up the database (Firebase console > Realtime Database)
   - Create a Realtime Database and copy its URL into `lib/config.dart` (`kDatabaseUrl`).
   - Open the **Rules** tab and publish the rules in `database/rules.json`
     (open read/write, fine for a class project).
   - Optional: import `database/sample_data.json` (Data tab > menu > Import JSON), or just
     tap **Load sample events** inside the app.
   - No `google-services.json` or Firebase login is needed because the app uses the REST API.
4. Run the app
   ```
   flutter run                 # connected Android device or emulator
   flutter run -d chrome       # web
   ```
5. Run the tests
   ```
   flutter test
   ```

## Screenshots
Add your own screenshots to the `screenshots/` folder using these file names:

| Screen | File |
|--------|------|
| Student ID (login) | ![Student ID](screenshots/01_student_id.png) |
| Home - All Events | ![Home](screenshots/02_home.png) |
| Event details | ![Details](screenshots/03_details.png) |
| Create / edit event | ![Form](screenshots/04_form.png) |
| My Events | ![My Events](screenshots/05_my_events.png) |

## Application Architecture

**Navigation flow**
```
Student ID  ->  Home (All Events / My Events)  ->  Event Details
Teacher ID ->  Teacher Dashboard -> Event Form (create / edit) -> Event Details
```

**Database structure**
```
/events/{eventId}            -> { title, description, location, startsAt }
/rsvps/{eventId}/{studentId} -> true
```

| Operation | Where in the app | Database call |
|-----------|------------------|---------------|
| Create | New event form, "Load sample events" | `POST /events.json` |
| Read | Home screen | `GET /events.json`, `GET /rsvps.json` |
| Update | Edit form, RSVP toggle | `PATCH /events/{id}.json`, `PUT` / `DELETE /rsvps/{id}/{student}.json` |
| Delete | Event details | `DELETE /events/{id}.json` and `/rsvps/{id}.json` |

**Project structure**
```
lib/
  main.dart                       app entry, theme, sign-in routing
  config.dart                     Realtime Database URL
  models/event.dart               SchoolEvent model
  services/event_service.dart     REST calls (CRUD)
  services/event_store.dart       shared state (ChangeNotifier)
  services/student_session.dart   current student ID
  screens/                        student_id, home, event_detail, event_form
  widgets/event_card.dart         event list card
  utils/format.dart               date and time formatting
assets/images/                    app logo
database/                         rules.json, sample_data.json
test/widget_test.dart             widget tests using a fake service
```

**State management:** `EventStore` holds the events, RSVPs and signed-in student. Screens listen to
it with `ListenableBuilder`. RSVP changes appear instantly and are rolled back if saving fails.

## Known Limitations
- No real authentication: any ID can sign in as a student, and only `11-2233-444` opens the demo teacher dashboard.
- Database rules are open, so anyone with the URL can read and write. Do not use this for real data.
- Student mode cannot create, edit, or delete events; automatic teacher-ID routing is a demo-only UI, not server authentication.
- Data refreshes on pull-to-refresh and after your own changes, not live from other users.
- No push notifications.
- Tested on Chrome and Android; not tested on iOS.

## Future Improvements
- Firebase Authentication with student and organizer roles, and stricter database rules
- Live updates using Realtime Database listeners
- Reminder notifications before an event
- Event categories, images and a calendar view
- QR-code check-in for attendance tracking
