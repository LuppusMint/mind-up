import '../database/database_helper.dart';
import '../models/user_model.dart';

class UserService {
  static final UserService instance = UserService._init();
  User? _currentUser;

  UserService._init();

  User? get currentUser => _currentUser;

  Future<User?> login(String email, String password) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (results.isNotEmpty) {
      _currentUser = User.fromMap(results.first);
      return _currentUser;
    }
    return null;
  }

  Future<User?> register({
    required String fullName,
    required String email,
    required String password,
    required UserType userType,
    String? major,
    String? year,
  }) async {
    final db = await DatabaseHelper.instance.database;

    // Verificar si el email ya existe
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (existing.isNotEmpty) {
      return null;
    }

    final now = DateTime.now();
    final user = User(
      fullName: fullName,
      email: email,
      password: password,
      userType: userType,
      major: major,
      year: year,
      createdAt: now,
      updatedAt: now,
    );

    final id = await db.insert('users', user.toMap());
    _currentUser = user.copyWith(id: id);
    return _currentUser;
  }

  Future<User?> getUserById(int id) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query('users', where: 'id = ?', whereArgs: [id]);

    if (results.isNotEmpty) {
      return User.fromMap(results.first);
    }
    return null;
  }

  Future<List<User>> getAllTutors() async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'users',
      where: 'user_type = ?',
      whereArgs: ['teacher'],
    );

    return results.map((map) => User.fromMap(map)).toList();
  }

  Future<bool> updateUser(User user) async {
    final db = await DatabaseHelper.instance.database;

    final updated = user.copyWith(updatedAt: DateTime.now());

    final count = await db.update(
      'users',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );

    if (count > 0 && _currentUser?.id == user.id) {
      _currentUser = updated;
    }

    return count > 0;
  }

  Future<bool> updateAvatar(int userId, String avatarPath) async {
    final db = await DatabaseHelper.instance.database;

    final count = await db.update(
      'users',
      {
        'avatar_path': avatarPath,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (count > 0 && _currentUser?.id == userId) {
      _currentUser = _currentUser?.copyWith(avatarPath: avatarPath);
    }

    return count > 0;
  }

  Future<bool> updateBio(int userId, String bio) async {
    final db = await DatabaseHelper.instance.database;

    final count = await db.update(
      'users',
      {'bio': bio, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (count > 0 && _currentUser?.id == userId) {
      _currentUser = _currentUser?.copyWith(bio: bio);
    }

    return count > 0;
  }

  Future<bool> applyAsTutor({
    required int userId,
    required List<String> subjects,
    String? transcriptPath,
    String? bio,
  }) async {
    final db = await DatabaseHelper.instance.database;

    try {
      // Actualizar el usuario a tipo teacher
      await db.update(
        'users',
        {
          'user_type': 'teacher',
          'bio': bio,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [userId],
      );

      // Crear aplicación de tutor
      await db.insert('tutor_applications', {
        'user_id': userId,
        'subjects': subjects.join(','),
        'transcript_path': transcriptPath,
        'bio': bio,
        'status': 'approved', // Para prototipo, auto-aprobar
        'created_at': DateTime.now().toIso8601String(),
      });

      // Crear disponibilidad por defecto
      await _createDefaultAvailability(userId);

      if (_currentUser?.id == userId) {
        _currentUser = _currentUser?.copyWith(
          userType: UserType.teacher,
          bio: bio,
        );
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> _createDefaultAvailability(int tutorId) async {
    final db = await DatabaseHelper.instance.database;
    final now = DateTime.now();

    // Crear slots por defecto de lunes a viernes
    for (int day = 1; day <= 5; day++) {
      await db.insert('availability', {
        'tutor_id': tutorId,
        'day_of_week': day,
        'time_slot': '09:00 AM - 12:00 PM',
        'is_active': 1,
        'created_at': now.toIso8601String(),
      });

      await db.insert('availability', {
        'tutor_id': tutorId,
        'day_of_week': day,
        'time_slot': '01:00 PM - 05:00 PM',
        'is_active': 1,
        'created_at': now.toIso8601String(),
      });
    }
  }

  void logout() {
    _currentUser = null;
  }
}
