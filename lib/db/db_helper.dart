import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/LocationModel.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;
  final String tableName = 'locations';

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'locations.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE $tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            createdAt TEXT NOT NULL,
            address TEXT
          )
        ''');
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE $tableName ADD COLUMN address TEXT');
        }
      },
    );
  }

  Future<int> insertLocation(LocationModel loc) async {
    final database = await db;
    return await database.insert(tableName, loc.toMap());
  }

  Future<List<LocationModel>> getAllLocations() async {
    final database = await db;
    final List<Map<String, dynamic>> maps =
        await database.query(tableName, orderBy: 'id DESC');
    return List.generate(maps.length, (i) => LocationModel.fromMap(maps[i]));
  }

  Future<int> deleteLocation(int id) async {
    final database = await db;
    return await database.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final database = await db;
    await database.close();
    _db = null;
  }
}
