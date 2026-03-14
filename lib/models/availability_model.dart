class Availability {
  final int? id;
  final int tutorId;
  final int dayOfWeek; // 1=Monday, 7=Sunday
  final DateTime? date;
  final String timeSlot;
  final bool isActive;
  final DateTime createdAt;

  Availability({
    this.id,
    required this.tutorId,
    required this.dayOfWeek,
    this.date,
    required this.timeSlot,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tutor_id': tutorId,
      'day_of_week': dayOfWeek,
      'date': date?.toIso8601String(),
      'time_slot': timeSlot,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Availability.fromMap(Map<String, dynamic> map) {
    return Availability(
      id: map['id'] as int?,
      tutorId: map['tutor_id'] as int,
      dayOfWeek: map['day_of_week'] as int,
      date: map['date'] != null ? DateTime.parse(map['date'] as String) : null,
      timeSlot: map['time_slot'] as String,
      isActive: map['is_active'] == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  String get dayName {
    final days = [
      '',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[dayOfWeek];
  }

  String get shortDayName {
    final days = ['', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return days[dayOfWeek];
  }
}
