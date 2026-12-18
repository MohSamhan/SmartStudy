
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// Handle local database operations
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'smartstudy.db');

    return await openDatabase(path,version: 7,onCreate: (db, version) async {
        
        await db.execute('''
          CREATE TABLE study_tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            subject TEXT NOT NULL,
            date TEXT NOT NULL,
            time TEXT NOT NULL,
            duration INTEGER NOT NULL,
            isCompleted INTEGER NOT NULL,
            syncStatus INTEGER NOT NULL DEFAULT 0,
            isDeleted INTEGER NOT NULL DEFAULT 0
          )''');

        // Assignments table
        await db.execute('''
          CREATE TABLE assignments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            subject TEXT NOT NULL,
            description TEXT NOT NULL,
            dueDate TEXT NOT NULL,
            status TEXT NOT NULL
          )
        ''');

        // Notes table
        await db.execute('''
          CREATE TABLE notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            content TEXT NOT NULL
          )
        ''');
        // Student Profile table
        await db.execute('''
          CREATE TABLE student_profile (
            id INTEGER PRIMARY KEY,
            fullName TEXT NOT NULL,
            studentId TEXT NOT NULL,
            email TEXT NOT NULL,
            contactNumber TEXT NOT NULL,
            course TEXT NOT NULL,
            university TEXT NOT NULL
          )
        ''');

        // Subjects table
        await db.execute('''
          CREATE TABLE subjects (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE,
            category TEXT NOT NULL
          )
        ''');

      },

      // Upgrade existing database
onUpgrade: (db, oldVersion, newVersion) async {
  if (oldVersion < 2) {
    await db.execute('''
      CREATE TABLE assignments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        subject TEXT NOT NULL,
        description TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');
  }

         if (oldVersion < 3) {
          await db.execute('''
            ALTER TABLE study_tasks
            ADD COLUMN syncStatus INTEGER NOT NULL DEFAULT 0
          ''');
        }
        if (oldVersion < 4) {
          await db.execute('''
            ALTER TABLE study_tasks
            ADD COLUMN isDeleted INTEGER NOT NULL DEFAULT 0
          ''');
        }
        if (oldVersion < 5) {
          await db.execute('''
            CREATE TABLE notes (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              content TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 6) {
          await db.execute('''
            CREATE TABLE student_profile (
              id INTEGER PRIMARY KEY,
              fullName TEXT NOT NULL,
              studentId TEXT NOT NULL,
              email TEXT NOT NULL,
              contactNumber TEXT NOT NULL,
              course TEXT NOT NULL,
              university TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 7) {
          await db.execute('''
            CREATE TABLE subjects (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL UNIQUE,
              category TEXT NOT NULL
            )
          ''');
        }
      },
    );
  }

  
  Future<int> insertTask(Map<String, dynamic> task) async {
    final db = await database;
    return await db.insert('study_tasks', task);
  }


Future<List<Map<String, dynamic>>> getTasks() async {
  final db = await database;
  return await db.query('study_tasks',where: 'isDeleted = ?',whereArgs: [0],);
}

// Get study tasks waiting for synchronization
Future<List<Map<String, dynamic>>> getPendingTasks() async {
  final db = await database;

  return await db.query(
    'study_tasks',
    where: 'syncStatus = ?',
    whereArgs: [0],
  );
}

// Get tasks waiting for deletion from Firestore
Future<List<Map<String, dynamic>>> getPendingDeletions() async {
  final db = await database;

  return await db.query(
    'study_tasks',
    where: 'isDeleted = ?',
    whereArgs: [1],
  );
}

  Future<int> updateTask(int id, Map<String, dynamic> task) async {
    final db = await database;
    return await db.update('study_tasks',task,
      where: 'id = ?',whereArgs: [id],);
  }

   // study task as deleted
  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.update('study_tasks',
      {
        'isDeleted': 1,'syncStatus': 0,
      },
      where: 'id = ?',
      whereArgs: [id],);
  }

  // Permanently remove a synchronized deleted task
  Future<int> removeTask(int id) async {
    final db = await database;
    return await db.delete('study_tasks',
      where: 'id = ?',
      whereArgs: [id],);
  }

// Insert a note
Future<int> insertNote(String content) async {
  final db = await database;
  return await db.insert('notes', {
    'content': content,
  });
}

// Get all notes
Future<List<Map<String, dynamic>>> getNotes() async {
  final db = await database;
  return await db.query('notes', orderBy: 'id DESC');
}

// Delete a note
Future<int> deleteNote(int id) async {
  final db = await database;
  return await db.delete(
    'notes',
    where: 'id = ?',
    whereArgs: [id],
  );
}
  // Insert an assignment
  Future<int> insertAssignment(
    Map<String, dynamic> assignment,
  ) async {
    final db = await database;
    return await db.insert('assignments', assignment);
  }

  // Get all assignments
  Future<List<Map<String, dynamic>>> getAssignments() async {
    final db = await database;
    return await db.query('assignments');
  }

  // Update an assignment
  Future<int> updateAssignment(
    int id,
    Map<String, dynamic> assignment,
  ) async {
    final db = await database;
    return await db.update(
      'assignments',
      assignment,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete an assignment
  Future<int> deleteAssignment(int id) async {
    final db = await database;
    return await db.delete(
      'assignments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Save student profile
Future<int> saveProfile(Map<String, dynamic> profile) async {
  final db = await database;

  return await db.insert(
    'student_profile',
    profile,
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

// Get student profile
Future<Map<String, dynamic>?> getProfile() async {
  final db = await database;

  final result = await db.query(
    'student_profile',
    where: 'id = ?',
    whereArgs: [1],
  );

  if (result.isNotEmpty) {
    return result.first;
  }

  return null;
}

// Insert a subject
Future<int> insertSubject(Map<String, dynamic> subject) async {
  final db = await database;
  return await db.insert('subjects', subject);
}

// Get all subjects
Future<List<Map<String, dynamic>>> getSubjects() async {
  final db = await database;
  return await db.query('subjects', orderBy: 'id ASC');
}

// Update a subject
Future<int> updateSubject(
  int id,
  Map<String, dynamic> subject,
) async {
  final db = await database;
  return await db.update(
    'subjects',
    subject,
    where: 'id = ?',
    whereArgs: [id],
  );
}

// Delete a subject
Future<int> deleteSubject(int id) async {
  final db = await database;
  return await db.delete(
    'subjects',
    where: 'id = ?',
    whereArgs: [id],
  );
}

}
