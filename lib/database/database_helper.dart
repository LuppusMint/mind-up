import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tutoring_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Crear tabla de mensajes
      await db.execute('''
        CREATE TABLE messages (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          session_id INTEGER NOT NULL,
          sender_id INTEGER NOT NULL,
          receiver_id INTEGER NOT NULL,
          content TEXT NOT NULL,
          created_at TEXT NOT NULL,
          is_read INTEGER DEFAULT 0,
          FOREIGN KEY (session_id) REFERENCES sessions (id) ON DELETE CASCADE,
          FOREIGN KEY (sender_id) REFERENCES users (id) ON DELETE CASCADE,
          FOREIGN KEY (receiver_id) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');
    }
  }

  Future _createDB(Database db, int version) async {
    // Tabla de usuarios
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        user_type TEXT NOT NULL,
        major TEXT,
        year TEXT,
        avatar_path TEXT,
        bio TEXT,
        hourly_rate REAL DEFAULT 25.0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Tabla de tutores (para aplicaciones de tutor)
    await db.execute('''
      CREATE TABLE tutor_applications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        subjects TEXT NOT NULL,
        transcript_path TEXT,
        bio TEXT,
        status TEXT DEFAULT 'pending',
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Tabla de disponibilidad del tutor
    await db.execute('''
      CREATE TABLE availability (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tutor_id INTEGER NOT NULL,
        day_of_week INTEGER NOT NULL,
        date TEXT,
        time_slot TEXT NOT NULL,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        FOREIGN KEY (tutor_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Tabla de sesiones
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        tutor_id INTEGER NOT NULL,
        subject TEXT NOT NULL,
        topic TEXT,
        session_date TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        duration_minutes INTEGER DEFAULT 60,
        location TEXT,
        is_virtual INTEGER DEFAULT 0,
        status TEXT DEFAULT 'pending',
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (student_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (tutor_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Tabla de reviews/ratings
    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER NOT NULL,
        student_id INTEGER NOT NULL,
        tutor_id INTEGER NOT NULL,
        rating REAL NOT NULL,
        comment TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (session_id) REFERENCES sessions (id) ON DELETE CASCADE,
        FOREIGN KEY (student_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (tutor_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Tabla de mensajes/chat
    await db.execute('''
      CREATE TABLE messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER NOT NULL,
        sender_id INTEGER NOT NULL,
        receiver_id INTEGER NOT NULL,
        content TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        FOREIGN KEY (session_id) REFERENCES sessions (id) ON DELETE CASCADE,
        FOREIGN KEY (sender_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (receiver_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // NOTA: Los datos de prueba están deshabilitados
    // Solo los usuarios registrados realmente aparecerán en la app
    // await _insertDummyData(db);
  }

  Future _insertDummyData(Database db) async {
    final now = DateTime.now().toIso8601String();

    // Usuario estudiante de prueba
    await db.insert('users', {
      'full_name': 'Estudiante Demo',
      'email': 'estudiante@test.com',
      'password': 'estudiante123',
      'user_type': 'student',
      'major': 'Computer Science',
      'year': 'Junior',
      'created_at': now,
      'updated_at': now,
    });

    // Usuario profesor de prueba
    await db.insert('users', {
      'full_name': 'Maestro Demo',
      'email': 'maestro@test.com',
      'password': 'maestro123',
      'user_type': 'teacher',
      'major': 'Mathematics',
      'year': 'Senior',
      'bio':
          'Experienced tutor with 3+ years teaching mathematics and computer science.',
      'hourly_rate': 30.0,
      'created_at': now,
      'updated_at': now,
    });

    // Tutores adicionales
    await db.insert('users', {
      'full_name': 'Sarah Jenkins',
      'email': 'sarah.j@university.edu',
      'password': 'password123',
      'user_type': 'teacher',
      'major': 'Mathematics',
      'year': 'Senior',
      'bio': 'Mathematics major specializing in Calculus and Linear Algebra.',
      'hourly_rate': 25.0,
      'created_at': now,
      'updated_at': now,
    });

    await db.insert('users', {
      'full_name': 'Marcus Thompson',
      'email': 'marcus.t@university.edu',
      'password': 'password123',
      'user_type': 'teacher',
      'major': 'Computer Science',
      'year': 'Senior',
      'bio': 'CS major with expertise in Algorithms and Data Structures.',
      'hourly_rate': 30.0,
      'created_at': now,
      'updated_at': now,
    });

    await db.insert('users', {
      'full_name': 'Elena Rodriguez',
      'email': 'elena.r@university.edu',
      'password': 'password123',
      'user_type': 'teacher',
      'major': 'Applied Mathematics',
      'year': 'Graduate',
      'bio': 'Graduate student specializing in Statistics and Calculus.',
      'hourly_rate': 28.0,
      'created_at': now,
      'updated_at': now,
    });

    // Disponibilidad para el profesor demo (tutor_id = 2)
    for (int day = 1; day <= 5; day++) {
      // Morning slot
      await db.insert('availability', {
        'tutor_id': 2,
        'day_of_week': day,
        'time_slot': '08:00 AM - 12:00 PM',
        'is_active': 1,
        'created_at': now,
      });
      // Afternoon slot
      await db.insert('availability', {
        'tutor_id': 2,
        'day_of_week': day,
        'time_slot': '12:00 PM - 05:00 PM',
        'is_active': 1,
        'created_at': now,
      });
    }

    // Sesiones de ejemplo
    await db.insert('sessions', {
      'student_id': 1,
      'tutor_id': 3,
      'subject': 'Calculus I',
      'topic': 'Preparing for midterm exam',
      'session_date': '2024-10-24',
      'start_time': '14:00',
      'end_time': '15:00',
      'duration_minutes': 60,
      'location': 'Virtual (Zoom)',
      'is_virtual': 1,
      'status': 'confirmed',
      'created_at': now,
      'updated_at': now,
    });

    await db.insert('sessions', {
      'student_id': 1,
      'tutor_id': 2,
      'subject': 'Linear Algebra',
      'topic': 'Matrix operations',
      'session_date': '2024-10-26',
      'start_time': '10:00',
      'end_time': '11:30',
      'duration_minutes': 90,
      'location': 'Library, Room 205',
      'is_virtual': 0,
      'status': 'confirmed',
      'created_at': now,
      'updated_at': now,
    });
  }

  // Métodos de utilidad
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
