import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('food_assistant.db');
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
      CREATE TABLE scans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ean TEXT UNIQUE,                -- Identificatore univoco (Anti-Restart)
        title TEXT NOT NULL,            -- Nome prodotto / Titolo libro
        brand TEXT,                     -- Marca / Autore
        scanned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        json_data TEXT,                 -- Qui salviamo il payload raffinato (L5)
        is_synced_ha INTEGER DEFAULT 0  -- Flag per Home Assistant
      )
    ''');
  }
}
