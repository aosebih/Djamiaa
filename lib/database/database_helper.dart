import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/school_model.dart';
import '../models/student_model.dart';
import '../models/lesson_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'student_management.db');
    return await openDatabase(
      path,
      version: 4, // Upgraded to add boolean status fields
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE schools ADD COLUMN manager TEXT DEFAULT ""');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE lessons(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date TEXT NOT NULL,
          start_time TEXT NOT NULL,
          book_name TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE lesson_attendance(
          lesson_id INTEGER NOT NULL,
          student_id INTEGER NOT NULL,
          PRIMARY KEY (lesson_id, student_id),
          FOREIGN KEY (lesson_id) REFERENCES lessons (id) ON DELETE CASCADE,
          FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE
        )
      ''');
    }
    if (oldVersion < 4) {
      await db.execute('ALTER TABLE students ADD COLUMN is_excellent INTEGER DEFAULT 0');
      await db.execute('ALTER TABLE students ADD COLUMN is_completed INTEGER DEFAULT 0');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE schools(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        principal TEXT NOT NULL,
        manager TEXT DEFAULT "",
        address TEXT NOT NULL,
        created_at TEXT NOT NULL,
        student_count INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        registration_number TEXT UNIQUE NOT NULL,
        full_name TEXT NOT NULL,
        birth_date TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT NOT NULL,
        school_id INTEGER NOT NULL,
        level TEXT NOT NULL,
        juz_completed INTEGER DEFAULT 0,
        is_excellent INTEGER DEFAULT 0,
        is_completed INTEGER DEFAULT 0,
        enrollment_date TEXT NOT NULL,
        guardian_name TEXT,
        guardian_phone TEXT,
        FOREIGN KEY (school_id) REFERENCES schools (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE hifd_sessions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        juz_number INTEGER NOT NULL,
        page_number INTEGER NOT NULL,
        notes TEXT,
        status INTEGER DEFAULT 0,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE lessons(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        start_time TEXT NOT NULL,
        book_name TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE lesson_attendance(
        lesson_id INTEGER NOT NULL,
        student_id INTEGER NOT NULL,
        PRIMARY KEY (lesson_id, student_id),
        FOREIGN KEY (lesson_id) REFERENCES lessons (id) ON DELETE CASCADE,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE
      )
    ''');
  }

  // School CRUD
  Future<int> insertSchool(School school) async {
    Database db = await database;
    return await db.insert('schools', school.toMap());
  }

  Future<List<School>> getAllSchools() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('schools', orderBy: 'name');
    return List.generate(maps.length, (i) => School.fromMap(maps[i]));
  }

  Future<School?> getSchoolById(int id) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('schools', where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty ? School.fromMap(maps.first) : null;
  }

  Future<int> updateSchool(School school) async {
    Database db = await database;
    return await db.update('schools', school.toMap(), where: 'id = ?', whereArgs: [school.id]);
  }

  Future<int> deleteSchool(int id) async {
    Database db = await database;
    return await db.delete('schools', where: 'id = ?', whereArgs: [id]);
  }

  // Student CRUD
  Future<int> insertStudent(Student student) async {
    Database db = await database;
    return await db.insert('students', student.toMap());
  }

  Future<List<Student>> getAllStudents() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('students', orderBy: 'full_name');
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  Future<List<Student>> getStudentsBySchool(int schoolId) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('students', where: 'school_id = ?', whereArgs: [schoolId], orderBy: 'full_name');
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  Future<List<Student>> getFilteredStudents({int? schoolId, bool? isExcellent, bool? isCompleted, String? level}) async {
    Database db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];
    if (schoolId != null) { whereClause += 'school_id = ?'; whereArgs.add(schoolId); }
    if (isExcellent != null) { if (whereClause.isNotEmpty) whereClause += ' AND '; whereClause += 'is_excellent = ?'; whereArgs.add(isExcellent ? 1 : 0); }
    if (isCompleted != null) { if (whereClause.isNotEmpty) whereClause += ' AND '; whereClause += 'is_completed = ?'; whereArgs.add(isCompleted ? 1 : 0); }
    if (level != null && level.isNotEmpty) { if (whereClause.isNotEmpty) whereClause += ' AND '; whereClause += 'level = ?'; whereArgs.add(level); }
    List<Map<String, dynamic>> maps = await db.query('students', where: whereClause.isEmpty ? null : whereClause, whereArgs: whereArgs.isEmpty ? null : whereArgs, orderBy: 'full_name');
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  Future<int> updateStudent(Student student) async {
    Database db = await database;
    return await db.update('students', student.toMap(), where: 'id = ?', whereArgs: [student.id]);
  }

  Future<int> deleteStudent(int id) async {
    Database db = await database;
    return await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Student>> searchStudents(String query) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'full_name LIKE ? OR registration_number LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  // Lesson CRUD
  Future<int> insertLesson(Lesson lesson) async {
    Database db = await database;
    int lessonId = await db.insert('lessons', lesson.toMap());
    for (int studentId in lesson.attendeeIds) {
      await db.insert('lesson_attendance', {'lesson_id': lessonId, 'student_id': studentId});
    }
    return lessonId;
  }

  Future<int> updateLesson(Lesson lesson) async {
    Database db = await database;
    await db.update('lessons', lesson.toMap(), where: 'id = ?', whereArgs: [lesson.id]);
    // Refresh attendance
    await db.delete('lesson_attendance', where: 'lesson_id = ?', whereArgs: [lesson.id]);
    for (int studentId in lesson.attendeeIds) {
      await db.insert('lesson_attendance', {'lesson_id': lesson.id, 'student_id': studentId});
    }
    return lesson.id!;
  }

  Future<List<Lesson>> getAllLessons() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('lessons', orderBy: 'date DESC');
    List<Lesson> lessons = [];
    for (var map in maps) {
      List<Map<String, dynamic>> attendance = await db.query('lesson_attendance', where: 'lesson_id = ?', whereArgs: [map['id']]);
      List<int> attendeeIds = attendance.map((e) => e['student_id'] as int).toList();
      lessons.add(Lesson.fromMap(map, attendees: attendeeIds));
    }
    return lessons;
  }

  // Statistics
  Future<int> getTotalStudents() async {
    Database db = await database;
    var result = await db.rawQuery('SELECT COUNT(*) as count FROM students');
    return result.first['count'] as int;
  }

  Future<int> getTotalSchools() async {
    Database db = await database;
    var result = await db.rawQuery('SELECT COUNT(*) as count FROM schools');
    return result.first['count'] as int;
  }

  Future<int> getStudentAttendanceCount(int studentId) async {
    Database db = await database;
    var result = await db.rawQuery('SELECT COUNT(*) as count FROM lesson_attendance WHERE student_id = ?', [studentId]);
    return result.first['count'] as int;
  }

  Future<int> getStudentHifdSessionsCount(int studentId) async {
    Database db = await database;
    var result = await db.rawQuery('SELECT COUNT(*) as count FROM hifd_sessions WHERE student_id = ?', [studentId]);
    return result.first['count'] as int;
  }
}
