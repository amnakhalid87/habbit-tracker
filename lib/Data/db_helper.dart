import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'hobby.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE hobbies (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userEmail TEXT,
            name TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE hobby_status (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            hobbyId INTEGER,
            date TEXT,
            isDone INTEGER
          )
        ''');
      },
    );
  }

  // Insert hobby
  static Future<int> insertHobby(String userEmail, String name) async {
    final db = await database;
    return db.insert('hobbies', {'userEmail': userEmail, 'name': name});
  }

  // Fetch hobbies for user
  static Future<List<Map<String, dynamic>>> getHobbies(String userEmail) async {
    final db = await database;
    return db.query('hobbies', where: 'userEmail = ?', whereArgs: [userEmail]);
  }

  // Update hobby status for specific date
  static Future<void> updateHobbyStatus(
    int hobbyId,
    String date,
    bool isDone,
  ) async {
    final db = await database;
    final existing = await db.query(
      'hobby_status',
      where: 'hobbyId = ? AND date = ?',
      whereArgs: [hobbyId, date],
    );

    if (existing.isEmpty) {
      await db.insert('hobby_status', {
        'hobbyId': hobbyId,
        'date': date,
        'isDone': isDone ? 1 : 0,
      });
    } else {
      await db.update(
        'hobby_status',
        {'isDone': isDone ? 1 : 0},
        where: 'hobbyId = ? AND date = ?',
        whereArgs: [hobbyId, date],
      );
    }
  }

  // Get status for date
  static Future<Map<int, bool>> getHobbyStatusForDate(String date) async {
    final db = await database;
    final data = await db.query(
      'hobby_status',
      where: 'date = ?',
      whereArgs: [date],
    );
    return {
      for (var row in data) row['hobbyId'] as int: (row['isDone'] as int) == 1,
    };
  }

  // Get dates where hobbies are done
  static Future<List<String>> getDoneDates() async {
    final db = await database;
    final data = await db.query('hobby_status', where: 'isDone = 1');
    return data.map((e) => e['date'] as String).toList();
  }
}
