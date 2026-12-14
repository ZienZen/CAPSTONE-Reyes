// CAPSTONE_REYES - School Event RSVP App
// Data: Firebase Realtime Database (REST). Events have full CRUD; students RSVP by ID.
// Flow: Student ID -> Home (All / My Events) -> Event detail -> Create / Edit event.

import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/student_id_screen.dart';
import 'screens/teacher_dashboard.dart';
import 'services/event_service.dart';
import 'services/event_store.dart';
import 'services/student_session.dart';

void main() => runApp(const EventApp());

class EventApp extends StatelessWidget {
  /// Pass a [service] to run the app against a fake (used by tests).
  final EventService? service;
  final String? initialStudentId;
  final AppRole initialRole;
  const EventApp({
    super.key,
    this.service,
    this.initialStudentId,
    this.initialRole = AppRole.student,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'School Events',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: _Root(
        service: service ?? EventService(),
        initialStudentId: initialStudentId,
        initialRole: initialRole,
      ),
    );
  }
}

ThemeData _buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF3F51B5));
  const radius = BorderRadius.all(Radius.circular(12));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFF5F6FA),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 0,
    ),
    cardTheme: const CardThemeData(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: radius),
      filled: true,
      fillColor: Colors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

class _Root extends StatefulWidget {
  final EventService service;
  final String? initialStudentId;
  final AppRole initialRole;
  const _Root({
    required this.service,
    this.initialStudentId,
    this.initialRole = AppRole.student,
  });

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  EventStore? _store;
  AppRole _role = AppRole.student;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    String? id = widget.initialStudentId;
    AppRole role = widget.initialRole;
    if (id == null) {
      try {
        id = await StudentSession.load();
        role = await StudentSession.loadRole();
      } catch (_) {
        id = null;
      }
    }
    if (id != null) {
      role = id == kTeacherId ? AppRole.teacher : AppRole.student;
    }
    if (!mounted) return;
    setState(() {
      _role = role;
      _store = id == null ? null : EventStore(widget.service, id, role: role);
      _loading = false;
    });
  }

  Future<void> _signIn(String id, AppRole role) async {
    role = id == kTeacherId ? AppRole.teacher : AppRole.student;
    try {
      await StudentSession.save(id, role: role);
    } catch (_) {}
    setState(() {
      _role = role;
      _store = EventStore(widget.service, id, role: role);
    });
  }

  Future<void> _signOut() async {
    try {
      await StudentSession.clear();
    } catch (_) {}
    setState(() => _store = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final store = _store;
    if (store == null) {
      return StudentIdScreen(onSubmit: _signIn);
    }
    if (_role == AppRole.teacher) {
      return TeacherDashboard(key: ValueKey(store.studentId), store: store, onSignOut: _signOut);
    }
    return HomeScreen(key: ValueKey(store.studentId), store: store, onSignOut: _signOut);
  }
}
