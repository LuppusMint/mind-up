enum SessionStatus { pending, confirmed, completed, cancelled }

class Session {
  final int? id;
  final int studentId;
  final int tutorId;
  final String subject;
  final String? topic;
  final DateTime sessionDate;
  final String startTime;
  final String endTime;
  final int durationMinutes;
  final String? location;
  final bool isVirtual;
  final SessionStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Session({
    this.id,
    required this.studentId,
    required this.tutorId,
    required this.subject,
    this.topic,
    required this.sessionDate,
    required this.startTime,
    required this.endTime,
    this.durationMinutes = 60,
    this.location,
    this.isVirtual = false,
    this.status = SessionStatus.pending,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'tutor_id': tutorId,
      'subject': subject,
      'topic': topic,
      'session_date': sessionDate.toIso8601String(),
      'start_time': startTime,
      'end_time': endTime,
      'duration_minutes': durationMinutes,
      'location': location,
      'is_virtual': isVirtual ? 1 : 0,
      'status': status.name,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      tutorId: map['tutor_id'] as int,
      subject: map['subject'] as String,
      topic: map['topic'] as String?,
      sessionDate: DateTime.parse(map['session_date'] as String),
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      durationMinutes: map['duration_minutes'] as int? ?? 60,
      location: map['location'] as String?,
      isVirtual: map['is_virtual'] == 1,
      status: SessionStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => SessionStatus.pending,
      ),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  String get formattedDate {
    final now = DateTime.now();
    final session = DateTime(
      sessionDate.year,
      sessionDate.month,
      sessionDate.day,
    );
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    if (session == today) return 'Today';
    if (session == tomorrow) return 'Tomorrow';

    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${days[sessionDate.weekday - 1]}, ${months[sessionDate.month - 1]} ${sessionDate.day}th';
  }

  String get timeRange => '$startTime - $endTime';
}
