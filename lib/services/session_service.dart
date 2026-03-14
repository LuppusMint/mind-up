import '../database/database_helper.dart';
import '../models/session_model.dart';

class SessionService {
  static final SessionService instance = SessionService._init();

  SessionService._init();

  Future<int> createSession(Session session) async {
    final db = await DatabaseHelper.instance.database;
    return await db.insert('sessions', session.toMap());
  }

  Future<List<Session>> getStudentSessions(
    int studentId, {
    SessionStatus? status,
  }) async {
    final db = await DatabaseHelper.instance.database;

    String whereClause = 'student_id = ?';
    List<dynamic> whereArgs = [studentId];

    if (status != null) {
      whereClause += ' AND status = ?';
      whereArgs.add(status.name);
    }

    final results = await db.query(
      'sessions',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'session_date ASC, start_time ASC',
    );

    return results.map((map) => Session.fromMap(map)).toList();
  }

  Future<List<Session>> getTutorSessions(
    int tutorId, {
    SessionStatus? status,
  }) async {
    final db = await DatabaseHelper.instance.database;

    String whereClause = 'tutor_id = ?';
    List<dynamic> whereArgs = [tutorId];

    if (status != null) {
      whereClause += ' AND status = ?';
      whereArgs.add(status.name);
    }

    final results = await db.query(
      'sessions',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'session_date ASC, start_time ASC',
    );

    return results.map((map) => Session.fromMap(map)).toList();
  }

  Future<List<Session>> getUpcomingSessions(int userId, bool isStudent) async {
    final db = await DatabaseHelper.instance.database;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day).toIso8601String();

    final column = isStudent ? 'student_id' : 'tutor_id';

    final results = await db.query(
      'sessions',
      where: '$column = ? AND session_date >= ? AND status IN (?, ?)',
      whereArgs: [userId, today, 'pending', 'confirmed'],
      orderBy: 'session_date ASC, start_time ASC',
    );

    return results.map((map) => Session.fromMap(map)).toList();
  }

  Future<List<Session>> getSessionHistory(int userId, bool isStudent) async {
    final db = await DatabaseHelper.instance.database;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day).toIso8601String();

    final column = isStudent ? 'student_id' : 'tutor_id';

    final results = await db.query(
      'sessions',
      where: '$column = ? AND (session_date < ? OR status = ?)',
      whereArgs: [userId, today, 'completed'],
      orderBy: 'session_date DESC, start_time DESC',
    );

    return results.map((map) => Session.fromMap(map)).toList();
  }

  Future<bool> updateSessionStatus(int sessionId, SessionStatus status) async {
    final db = await DatabaseHelper.instance.database;

    final count = await db.update(
      'sessions',
      {'status': status.name, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [sessionId],
    );

    return count > 0;
  }

  Future<bool> cancelSession(int sessionId) async {
    return await updateSessionStatus(sessionId, SessionStatus.cancelled);
  }

  Future<bool> confirmSession(int sessionId) async {
    return await updateSessionStatus(sessionId, SessionStatus.confirmed);
  }

  Future<bool> completeSession(int sessionId) async {
    return await updateSessionStatus(sessionId, SessionStatus.completed);
  }

  Future<bool> deleteSession(int sessionId) async {
    final db = await DatabaseHelper.instance.database;

    final count = await db.delete(
      'sessions',
      where: 'id = ?',
      whereArgs: [sessionId],
    );

    return count > 0;
  }

  Future<Session?> getSessionById(int sessionId) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'sessions',
      where: 'id = ?',
      whereArgs: [sessionId],
    );

    if (results.isNotEmpty) {
      return Session.fromMap(results.first);
    }
    return null;
  }

  Future<Map<String, dynamic>> getSessionStats(
    int userId,
    bool isStudent,
  ) async {
    final db = await DatabaseHelper.instance.database;
    final column = isStudent ? 'student_id' : 'tutor_id';

    // Total sessions completadas
    final totalResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM sessions WHERE $column = ? AND status = ?',
      [userId, 'completed'],
    );

    // Total earnings (solo para tutores)
    double totalEarnings = 0;
    double weeklyHours = 0;
    int uniqueStudents = 0;
    int pendingSessions = 0;
    int confirmedSessions = 0;

    if (!isStudent) {
      // Earnings totales
      final earningsResult = await db.rawQuery(
        '''
        SELECT SUM(s.duration_minutes / 60.0 * u.hourly_rate) as total
        FROM sessions s
        JOIN users u ON s.tutor_id = u.id
        WHERE s.tutor_id = ? AND s.status = ?
      ''',
        [userId, 'completed'],
      );
      totalEarnings = (earningsResult.first['total'] as double?) ?? 0;

      // Horas semanales (últimos 7 días)
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7)).toIso8601String();
      final weeklyHoursResult = await db.rawQuery(
        '''
        SELECT SUM(duration_minutes) / 60.0 as hours
        FROM sessions
        WHERE tutor_id = ? AND status = ? AND session_date >= ?
      ''',
        [userId, 'completed', weekAgo],
      );
      weeklyHours = (weeklyHoursResult.first['hours'] as double?) ?? 0;

      // Estudiantes únicos
      final studentsResult = await db.rawQuery(
        '''
        SELECT COUNT(DISTINCT student_id) as count
        FROM sessions
        WHERE tutor_id = ? AND status IN (?, ?)
      ''',
        [userId, 'completed', 'confirmed'],
      );
      uniqueStudents = (studentsResult.first['count'] as int?) ?? 0;

      // Sesiones pendientes
      final pendingResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM sessions WHERE tutor_id = ? AND status = ?',
        [userId, 'pending'],
      );
      pendingSessions = (pendingResult.first['count'] as int?) ?? 0;

      // Sesiones confirmadas
      final confirmedResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM sessions WHERE tutor_id = ? AND status = ?',
        [userId, 'confirmed'],
      );
      confirmedSessions = (confirmedResult.first['count'] as int?) ?? 0;
    }

    return {
      'totalSessions': (totalResult.first['count'] as int?) ?? 0,
      'totalEarnings': totalEarnings,
      'weeklyHours': weeklyHours,
      'uniqueStudents': uniqueStudents,
      'pendingSessions': pendingSessions,
      'confirmedSessions': confirmedSessions,
    };
  }
}
