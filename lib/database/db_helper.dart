import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notes.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE notes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          content TEXT,
          createdAt TEXT,
          updatedAt TEXT
        )
        ''');
      },
    );
  }

  Future<int> create(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('notes', data);
  }

  Future<List<Map<String, dynamic>>> readAll() async {
    final db = await database;
    return await db.query('notes', orderBy: 'updatedAt DESC');
  }

  Future<int> update(Map<String, dynamic> data) async {
    final db = await database;
    return await db.update(
      'notes',
      data,
      where: 'id = ?',
      whereArgs: [data['id']],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
