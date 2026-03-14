import 'dart:convert';

class Tutor {
  final int? id;
  final int userId;
  final String fullName;
  final String email;
  final String degree;
  final String year;
  final double rating;
  final int reviewCount;
  final List<String> subjects;
  final String? bio;
  final double hourlyRate;
  final String? imagePlaceholder;
  final String? avatarPath;
  final DateTime? createdAt;

  Tutor({
    this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.degree,
    required this.year,
    this.rating = 0.0,
    this.reviewCount = 0,
    required this.subjects,
    this.bio,
    this.hourlyRate = 25.0,
    this.imagePlaceholder,
    this.avatarPath,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'full_name': fullName,
      'email': email,
      'degree': degree,
      'year': year,
      'rating': rating,
      'review_count': reviewCount,
      'subjects': jsonEncode(subjects),
      'bio': bio,
      'hourly_rate': hourlyRate,
      'image_placeholder': imagePlaceholder,
      'avatar_path': avatarPath,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory Tutor.fromMap(Map<String, dynamic> map) {
    return Tutor(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      degree: map['degree'] as String,
      year: map['year'] as String,
      rating: map['rating'] as double? ?? 0.0,
      reviewCount: map['review_count'] as int? ?? 0,
      subjects: map['subjects'] != null
          ? List<String>.from(jsonDecode(map['subjects'] as String))
          : [],
      bio: map['bio'] as String?,
      hourlyRate: map['hourly_rate'] as double? ?? 25.0,
      imagePlaceholder: map['image_placeholder'] as String?,
      avatarPath: map['avatar_path'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
    );
  }
}
