import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'grades.db');

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute("PRAGMA foreign_keys = ON");
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE semesters(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            start_date TEXT,
            end_date TEXT,
            is_current INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE courses(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            semester_id INTEGER,
            name TEXT,
            code TEXT,
            credits INTEGER,
            instructor TEXT,
            color TEXT,
            target_grade REAL,
            FOREIGN KEY (semester_id) REFERENCES semesters(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE assignments(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            course_id INTEGER,
            name TEXT,
            type TEXT,
            weight REAL,
            max_score REAL,
            earned_score REAL,
            due_date TEXT,
            FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE attendance(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            course_id INTEGER,
            date TEXT,
            status TEXT,
            FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  Future<int> insert(String table, Map<String, Object> data) async {
    final db = await database;
    return db.insert(table, data);
  }

  Future<int> update(String table, Map<String, Object> data, int id) async {
    final db = await database;
    return db.update(table, data, where: 'id=?', whereArgs: [id]);
  }

  Future<int> delete(String table, int id) async {
    final db = await database;
    return db.delete(table, where: 'id=?', whereArgs: [id]);
  }

  Future<List<Map<String, Object?>>> query(String table,
      {String? where, List<Object?>? whereArgs}) async {
    final db = await database;
    return db.query(table, where: where, whereArgs: whereArgs);
  }

  Future<double> calculateCourseGrade(int courseId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM((earned_score/max_score)*weight) as grade
      FROM assignments
      WHERE course_id=?
    ''', [courseId]);
    return (result.first['grade'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> attendancePercent(int courseId) async {
    final db = await database;
    final total = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM attendance WHERE course_id=?', [courseId])) ?? 0;
    final present = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM attendance WHERE course_id=? AND status=?', [courseId, 'present'])) ?? 0;
    if (total == 0) return 0.0;
    return (present / total) * 100;
  }

  Future<double> calculateSemesterGPA(int semesterId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT AVG(course_grade) as gpa FROM (
        SELECT SUM((earned_score/max_score)*weight) as course_grade
        FROM assignments
        JOIN courses ON assignments.course_id = courses.id
        WHERE courses.semester_id=?
        GROUP BY courses.id
      )
    ''', [semesterId]);

    final percent = (result.first['gpa'] as num?)?.toDouble() ?? 0.0;
    if (percent >= 90) return 4.0;
    if (percent >= 80) return 3.0;
    if (percent >= 70) return 2.0;
    if (percent >= 60) return 1.0;
    return 0.0;
  }

  Future<List<Map<String, dynamic>>> gpaTrend() async {
    final db = await database;
    final semesters = await db.query('semesters', orderBy: 'start_date');
    List<Map<String, dynamic>> trend = [];
    for (var sem in semesters) {
      final gpa = await calculateSemesterGPA(sem['id'] as int);
      trend.add({'semester': sem['name'], 'gpa': gpa});
    }
    return trend;
  }
}