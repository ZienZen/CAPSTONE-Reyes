import 'package:material_ui/material_ui.dart';
import '../services/student_session.dart';

/// Screen 1: enter an ID; the configured teacher ID opens the teacher dashboard.
class StudentIdScreen extends StatefulWidget {
  final void Function(String id, AppRole role) onSubmit;
  const StudentIdScreen({super.key, required this.onSubmit});

  @override
  State<StudentIdScreen> createState() => _StudentIdScreenState();
}

class _StudentIdScreenState extends State<StudentIdScreen> {
  final _controller = TextEditingController();
  String? _error;

  // Firebase keys can't contain . $ # [ ] /
  static final _valid = RegExp(r'^[A-Za-z0-9_-]+$');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _continue() {
    final id = _controller.text.trim();
    if (id.isEmpty) {
      setState(() => _error = 'Please enter your ID');
      return;
    }
    if (!_valid.hasMatch(id)) {
      setState(() => _error = 'Use only letters, numbers, - and _');
      return;
    }
    final role = id == kTeacherId ? AppRole.teacher : AppRole.student;
    widget.onSubmit(id, role);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [scheme.primary, scheme.primaryContainer],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 96,
                        height: 96,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.event,
                          size: 80,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'School Events',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Browse events and RSVP in seconds',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 28),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Welcome',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _controller,
                              decoration: InputDecoration(
                                labelText: 'ID',
                                prefixIcon: const Icon(Icons.badge_outlined),
                                errorText: _error,
                              ),
                              onSubmitted: (_) => _continue(),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _continue,
                              child: const Text('Continue'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
