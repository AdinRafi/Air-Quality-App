import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('history.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cityName TEXT NOT NULL
      )
    ''');
  }

  Future<void> insertCity(String city) async {
    final db = await instance.database;
    final existing = await db.query(
      'history',
      where: 'cityName = ?',
      whereArgs: [city],
    );
    if (existing.isEmpty) {
      await db.insert('history', {'cityName': city});
    }
  }

  Future<List<String>> getSearchHistory() async {
    final db = await instance.database;
    final result = await db.query('history', orderBy: 'id DESC');
    return result.map((json) => json['cityName'] as String).toList();
  }
}