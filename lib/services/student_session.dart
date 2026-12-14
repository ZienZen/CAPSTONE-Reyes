/// "Login" is just the student ID typed in. No passwords, no Firebase Auth.
/// Kept in memory only (no plugins), so it is forgotten when the app restarts.
enum AppRole { student, teacher }

const String kTeacherId = '11-2233-444';

class StudentSession {
  static String? _id;
  static AppRole _role = AppRole.student;

  static Future<String?> load() async => _id;

  static Future<AppRole> loadRole() async => _role;

  static Future<void> save(String id, {AppRole role = AppRole.student}) async {
    _id = id;
    _role = role;
  }

  static Future<void> clear() async {
    _id = null;
    _role = AppRole.student;
  }
}
