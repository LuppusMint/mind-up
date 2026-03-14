import '../models/user.dart';

class AuthService {
  static User? _currentUser;

  static User? get currentUser => _currentUser;

  static bool get isLoggedIn => _currentUser != null;

  static User? login(String email, String password) {
    try {
      final user = dummyUsers.firstWhere(
        (u) => u.email == email && u.password == password,
      );
      _currentUser = user;
      return user;
    } catch (e) {
      return null;
    }
  }

  static User? signUp({
    required String fullName,
    required String email,
    required String password,
    required UserType userType,
    String? major,
  }) {
    // Verificar si el email ya existe
    final existingUser = dummyUsers.where((u) => u.email == email);
    if (existingUser.isNotEmpty) {
      return null;
    }

    final newUser = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fullName: fullName,
      email: email,
      password: password,
      userType: userType,
      major: major,
    );

    dummyUsers.add(newUser);
    _currentUser = newUser;
    return newUser;
  }

  static void logout() {
    _currentUser = null;
  }

  static String getUserTypeDisplayName(UserType type) {
    switch (type) {
      case UserType.student:
        return 'Student';
      case UserType.teacher:
        return 'Teacher';
    }
  }
}
