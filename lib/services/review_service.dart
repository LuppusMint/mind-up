import '../database/database_helper.dart';

class Review {
  final int? id;
  final int sessionId;
  final int studentId;
  final int tutorId;
  final double rating;
  final String? comment;
  final DateTime createdAt;

  Review({
    this.id,
    required this.sessionId,
    required this.studentId,
    required this.tutorId,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'student_id': studentId,
      'tutor_id': tutorId,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'] as int?,
      sessionId: map['session_id'] as int,
      studentId: map['student_id'] as int,
      tutorId: map['tutor_id'] as int,
      rating: map['rating'] as double,
      comment: map['comment'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class ReviewService {
  static final ReviewService instance = ReviewService._init();

  ReviewService._init();

  Future<int> createReview(Review review) async {
    final db = await DatabaseHelper.instance.database;
    return await db.insert('reviews', review.toMap());
  }

  Future<List<Review>> getReviewsByTutor(int tutorId) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'reviews',
      where: 'tutor_id = ?',
      whereArgs: [tutorId],
      orderBy: 'created_at DESC',
    );

    return results.map((map) => Review.fromMap(map)).toList();
  }

  Future<Review?> getReviewBySession(int sessionId) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'reviews',
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );

    if (results.isNotEmpty) {
      return Review.fromMap(results.first);
    }
    return null;
  }

  Future<Map<String, dynamic>> getTutorRatingStats(int tutorId) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.rawQuery(
      '''
      SELECT 
        AVG(rating) as average_rating,
        COUNT(*) as review_count
      FROM reviews
      WHERE tutor_id = ?
    ''',
      [tutorId],
    );

    final result = results.first;
    return {
      'averageRating': result['average_rating'] as double? ?? 0.0,
      'reviewCount': result['review_count'] as int? ?? 0,
    };
  }

  Future<bool> updateReview(
    int reviewId,
    double rating,
    String? comment,
  ) async {
    final db = await DatabaseHelper.instance.database;

    final count = await db.update(
      'reviews',
      {
        'rating': rating,
        'comment': comment,
        'created_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [reviewId],
    );

    return count > 0;
  }

  Future<bool> deleteReview(int reviewId) async {
    final db = await DatabaseHelper.instance.database;

    final count = await db.delete(
      'reviews',
      where: 'id = ?',
      whereArgs: [reviewId],
    );

    return count > 0;
  }
}
