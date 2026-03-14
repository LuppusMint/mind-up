enum UserType { student, teacher }

class User {
  final String id;
  final String fullName;
  final String email;
  final String password;
  final UserType userType;
  final String? major;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
    required this.userType,
    this.major,
  });

  bool get isStudent => userType == UserType.student;
  bool get isTeacher => userType == UserType.teacher;
}

// Usuarios de prueba
final List<User> dummyUsers = [
  User(
    id: '1',
    fullName: 'Estudiante Demo',
    email: 'estudiante@test.com',
    password: 'estudiante123',
    userType: UserType.student,
    major: 'Computer Science',
  ),
  User(
    id: '2',
    fullName: 'Maestro Demo',
    email: 'maestro@test.com',
    password: 'maestro123',
    userType: UserType.teacher,
    major: 'Mathematics',
  ),
];
