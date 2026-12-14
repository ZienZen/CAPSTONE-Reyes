# Software Design

Design documentation for the **School Event RSVP App**. The diagrams use Mermaid, which GitHub renders automatically.

## 1. System Architecture

The app has three layers. Screens never talk to Firebase directly: they read and change data through `EventStore`, which uses `EventService` to call the Firebase Realtime Database REST API.

```mermaid
flowchart LR
  subgraph UI["Presentation layer (screens and widgets)"]
    A["StudentIdScreen"]
    B["HomeScreen (student)"]
    C["TeacherDashboard"]
    D["EventDetailScreen"]
    E["EventFormScreen"]
    F["EventCard"]
  end
  subgraph ST["State layer"]
    G["EventStore (ChangeNotifier)"]
    H["StudentSession (ID and role)"]
  end
  subgraph DT["Data layer"]
    I["EventService (REST client)"]
    J["SchoolEvent (model)"]
  end
  K[("Firebase Realtime Database")]
  A --> H
  B --> G
  C --> G
  D --> G
  E --> G
  B --> F
  G --> I
  I --> J
  I -- "HTTPS JSON (GET / POST / PATCH / PUT / DELETE)" --> K
```

## 2. Use Case Diagram

```mermaid
flowchart LR
  S(["Student"])
  T(["Teacher"])
  subgraph APP["School Event RSVP App"]
    U1(["Sign in with ID"])
    U2(["Browse and search events"])
    U3(["View event details"])
    U4(["RSVP or cancel RSVP"])
    U5(["View My Events"])
    U6(["Create event"])
    U7(["Edit event"])
    U8(["Delete event"])
    U9(["View attendee list"])
  end
  S --> U1
  S --> U2
  S --> U3
  S --> U4
  S --> U5
  T --> U1
  T --> U2
  T --> U3
  T --> U6
  T --> U7
  T --> U8
  T --> U9
```

A teacher is identified by a fixed demo ID (`11-2233-444`). Any other ID signs in as a student. This is a demo role check, not real authentication.

## 3. Class Diagram

```mermaid
classDiagram
  class ChangeNotifier
  class SchoolEvent {
    +String id
    +String title
    +String description
    +String location
    +DateTime startsAt
    +fromJson()
    +toJson()
  }
  class EventService {
    +fetchEvents()
    +fetchRsvps()
    +createEvent()
    +updateEvent()
    +deleteEvent()
    +setRsvp()
    +seedSamples()
  }
  class DbException {
    +String message
  }
  class EventStore {
    +String studentId
    +AppRole role
    +List events
    +Map rsvps
    +bool loading
    +String error
    +load()
    +add()
    +update()
    +remove()
    +toggleRsvp()
    +isGoing()
    +count()
    +attendees()
  }
  class StudentSession {
    +load()
    +loadRole()
    +save()
    +clear()
  }
  class AppRole {
    <<enumeration>>
    student
    teacher
  }
  class StudentIdScreen
  class HomeScreen
  class TeacherDashboard
  class EventDetailScreen
  class EventFormScreen
  class EventCard

  EventStore --|> ChangeNotifier
  EventStore --> EventService : uses
  EventStore o-- SchoolEvent : holds many
  EventStore --> AppRole
  EventService ..> SchoolEvent : creates
  EventService ..> DbException : throws
  StudentSession --> AppRole
  StudentIdScreen ..> StudentSession
  HomeScreen --> EventStore
  TeacherDashboard --> EventStore
  EventDetailScreen --> EventStore
  EventFormScreen --> EventStore
  HomeScreen ..> EventCard
  HomeScreen ..> EventDetailScreen : opens
  TeacherDashboard ..> EventFormScreen : opens
  TeacherDashboard ..> EventDetailScreen : opens
```

## 4. Entity Relationship Diagram (database)

Firebase Realtime Database stores a JSON tree, so this is the logical model. Students are not stored as their own records: a student appears only as a key under an event's RSVPs.

```mermaid
erDiagram
  EVENT ||--o{ RSVP : "has"
  STUDENT ||--o{ RSVP : "makes"
  EVENT {
    string eventId PK
    string title
    string description
    string location
    string startsAt
  }
  RSVP {
    string eventId FK
    string studentId FK
    boolean going
  }
  STUDENT {
    string studentId "not stored separately"
  }
```

Stored JSON paths:

```text
/events/{eventId}             -> { title, description, location, startsAt }
/rsvps/{eventId}/{studentId}  -> true
```

Deleting an event also deletes `/rsvps/{eventId}`.

## 5. Sequence: RSVP to an event

```mermaid
sequenceDiagram
  actor Student
  participant Screen as HomeScreen
  participant Store as EventStore
  participant Service as EventService
  participant DB as Firebase RTDB
  Student->>Screen: Tap RSVP
  Screen->>Store: toggleRsvp(eventId)
  Store->>Store: update local state, notifyListeners()
  Store->>Service: setRsvp(eventId, studentId, true)
  Service->>DB: PUT /rsvps/{eventId}/{studentId}.json
  alt saved
    DB-->>Service: 200 OK
  else failed
    Service-->>Store: DbException
    Store->>Store: roll back local state
    Store-->>Screen: error shown in a snackbar
  end
```

## 6. Object-oriented principles and design patterns

| Concept | Where it appears |
|---------|------------------|
| **Encapsulation** | `EventService` hides every URL, HTTP verb and JSON detail; screens never see them. |
| **Separation of concerns** | Screens draw UI, `EventStore` holds app state, `EventService` talks to the database, `SchoolEvent` models the data. |
| **Single responsibility** | `format.dart` only formats dates, `StudentSession` only tracks the signed-in ID and role. |
| **Observer pattern** | `EventStore` extends `ChangeNotifier`, and screens rebuild through `ListenableBuilder` when it notifies. |
| **Dependency injection** | `EventApp` and `EventStore` receive an `EventService`, so the widget tests inject an in-memory fake instead of the real network. |
| **Inheritance and polymorphism** | `FakeEventService` extends `EventService` and overrides its methods for tests. |
| **Factory constructor** | `SchoolEvent.fromJson` builds a model from database JSON. |
| **Optimistic update** | RSVP changes appear instantly and roll back if the save fails. |
| **Error handling** | `DbException` carries friendly messages (permission denied, no connection) shown in the UI. |
