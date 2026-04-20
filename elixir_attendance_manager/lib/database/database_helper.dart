import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB("elixirLearningHub.db");
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_table(
        user_id TEXT PRIMARY KEY,
        phone_number TEXT UNIQUE,
        password TEXT,
        type_of_user TEXT
      )
    ''');

    await db.insert("user_table", {
      "user_id": "AD00",
      "phone_number": "9876",
      "password": "admin",
      "type_of_user": "i"
    });

    await db.execute('''
      CREATE TABLE instructor_tb(
        instructor_id TEXT PRIMARY KEY,
        instructor_name TEXT,
        phone TEXT,
        email TEXT,
        age INTEGER,
        dob TEXT,
        joined_date TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE student_table(
        student_id TEXT PRIMARY KEY,
        student_name TEXT,
        course_id TEXT,
        phone_num TEXT,
        address TEXT,
        dob TEXT,
        date_joined TEXT,
        profileImage TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE course_table(
        course_id TEXT PRIMARY KEY,
        course_name TEXT,
        instructor_id TEXT,
        fees REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE assignment_table(
        assignment_id TEXT PRIMARY KEY,
        course_id TEXT,
        title TEXT,
        description TEXT,
        due_date TEXT,
        max_marks INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE submission_table(
        submission_id INTEGER PRIMARY KEY AUTOINCREMENT,
        assignment_id TEXT,
        student_id TEXT,
        submitted INTEGER,
        marks INTEGER,
        submission_date TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE attendance_table(
        attendance_id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id TEXT,
        course_id TEXT,
        date TEXT,
        status TEXT
      )
    ''');

    await db.execute('''
      CREATE TRIGGER student_id_trigger
      BEFORE INSERT ON student_table
      FOR EACH ROW
      WHEN NEW.student_id IS NULL
      BEGIN
        SELECT
        CASE
          WHEN (SELECT COUNT(*) FROM student_table) = 0
          THEN NEW.student_id = 'EST01'
          ELSE NEW.student_id =
            'EST' ||
            printf('%02d',
            (SELECT COUNT(*) + 1 FROM student_table))
        END;
      END;
    ''');

    await db.execute('''
      CREATE TABLE instructor_attendance_tb(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        instructor_id TEXT,
        date TEXT,
        status TEXT
      )
    ''');

    await db.execute('''
        CREATE TABLE payment_table(
        payment_id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id TEXT,
        course_id TEXT,
        amount_paid REAL,
        payment_date TEXT
      )
    ''');
  }
}