import '../database/database_helper.dart';
import '../models/availability_model.dart';

class AvailabilityService {
  static final AvailabilityService instance = AvailabilityService._init();

  AvailabilityService._init();

  Future<int> createAvailability(Availability availability) async {
    final db = await DatabaseHelper.instance.database;
    return await db.insert('availability', availability.toMap());
  }

  Future<List<Availability>> getTutorAvailability(int tutorId) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'availability',
      where: 'tutor_id = ?',
      whereArgs: [tutorId],
      orderBy: 'day_of_week ASC',
    );

    return results.map((map) => Availability.fromMap(map)).toList();
  }

  Future<List<Availability>> getActiveAvailability(int tutorId) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'availability',
      where: 'tutor_id = ? AND is_active = 1',
      whereArgs: [tutorId],
      orderBy: 'day_of_week ASC',
    );

    return results.map((map) => Availability.fromMap(map)).toList();
  }

  Future<List<Availability>> getAvailabilityByDay(
    int tutorId,
    int dayOfWeek,
  ) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'availability',
      where: 'tutor_id = ? AND day_of_week = ? AND is_active = 1',
      whereArgs: [tutorId, dayOfWeek],
    );

    return results.map((map) => Availability.fromMap(map)).toList();
  }

  Future<bool> updateAvailabilityStatus(
    int availabilityId,
    bool isActive,
  ) async {
    final db = await DatabaseHelper.instance.database;

    final count = await db.update(
      'availability',
      {'is_active': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: [availabilityId],
    );

    return count > 0;
  }

  Future<bool> deleteAvailability(int availabilityId) async {
    final db = await DatabaseHelper.instance.database;

    final count = await db.delete(
      'availability',
      where: 'id = ?',
      whereArgs: [availabilityId],
    );

    return count > 0;
  }

  Future<void> toggleDayAvailability(
    int tutorId,
    int dayOfWeek,
    bool isActive,
  ) async {
    final db = await DatabaseHelper.instance.database;

    await db.update(
      'availability',
      {'is_active': isActive ? 1 : 0},
      where: 'tutor_id = ? AND day_of_week = ?',
      whereArgs: [tutorId, dayOfWeek],
    );
  }

  Future<void> addCustomTimeSlot(
    int tutorId,
    int dayOfWeek,
    String timeSlot,
  ) async {
    final db = await DatabaseHelper.instance.database;

    await db.insert('availability', {
      'tutor_id': tutorId,
      'day_of_week': dayOfWeek,
      'time_slot': timeSlot,
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<Map<int, List<Availability>>> getAvailabilityByDays(
    int tutorId,
  ) async {
    final allAvailability = await getTutorAvailability(tutorId);

    final Map<int, List<Availability>> grouped = {};
    for (int i = 1; i <= 7; i++) {
      grouped[i] = [];
    }

    for (var av in allAvailability) {
      grouped[av.dayOfWeek]?.add(av);
    }

    return grouped;
  }
}
