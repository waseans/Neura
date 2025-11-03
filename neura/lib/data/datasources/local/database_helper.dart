import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'neura_local.db');

    return await openDatabase(
      path,
      version: 2, // Incremented version for schema migration
      onCreate: _createDB,
      onUpgrade: _onUpgrade, // Callback to handle migration
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE recordings(
        id TEXT PRIMARY KEY,
        userTitle TEXT,
        filePath TEXT,
        createdAt TEXT,
        status TEXT,
        remoteId INTEGER 
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE recordings ADD COLUMN remoteId INTEGER');
    }
  }
}
