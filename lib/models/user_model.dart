enum UserType { student, teacher }

class User {
  final int? id;
  final String fullName;
  final String email;
  final String password;
  final UserType userType;
  final String? major;
  final String? year;
  final String? avatarPath;
  final String? bio;
  final double hourlyRate;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    this.id,
    required this.fullName,
    required this.email,
    required this.password,
    required this.userType,
    this.major,
    this.year,
    this.avatarPath,
    this.bio,
    this.hourlyRate = 25.0,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isStudent => userType == UserType.student;
  bool get isTeacher => userType == UserType.teacher;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'password': password,
      'user_type': userType == UserType.student ? 'student' : 'teacher',
      'major': major,
      'year': year,
      'avatar_path': avatarPath,
      'bio': bio,
      'hourly_rate': hourlyRate,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      userType: map['user_type'] == 'student'
          ? UserType.student
          : UserType.teacher,
      major: map['major'] as String?,
      year: map['year'] as String?,
      avatarPath: map['avatar_path'] as String?,
      bio: map['bio'] as String?,
      hourlyRate: map['hourly_rate'] as double? ?? 25.0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  User copyWith({
    int? id,
    String? fullName,
    String? email,
    String? password,
    UserType? userType,
    String? major,
    String? year,
    String? avatarPath,
    String? bio,
    double? hourlyRate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      password: password ?? this.password,
      userType: userType ?? this.userType,
      major: major ?? this.major,
      year: year ?? this.year,
      avatarPath: avatarPath ?? this.avatarPath,
      bio: bio ?? this.bio,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
