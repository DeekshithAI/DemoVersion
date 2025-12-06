import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'package:final_version/features/history/models/history_item.dart';

class DbService {
  static const _dbName = 'history.db';
  static const _dbVersion = 2;
  static const _table = 'history';

  static final DbService _instance = DbService._internal();
  factory DbService() => _instance;
  DbService._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dbPath, _dbName),
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            image_path TEXT NOT NULL,
            score REAL NOT NULL,
            label TEXT NOT NULL,
            recommendation_summary TEXT NOT NULL,
            created_at TEXT NOT NULL,
            part TEXT,
            status TEXT,
            part_confidence REAL,
            status_confidence REAL
          );
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE $_table ADD COLUMN part TEXT');
          await db.execute('ALTER TABLE $_table ADD COLUMN status TEXT');
          await db.execute(
            'ALTER TABLE $_table ADD COLUMN part_confidence REAL',
          );
          await db.execute(
            'ALTER TABLE $_table ADD COLUMN status_confidence REAL',
          );
        }
      },
    );
    return _db!;
  }

  Future<int> insert(HistoryItem item) async {
    final db = await database;
    return db.insert(_table, item.toMap());
  }

  Future<List<HistoryItem>> getAll() async {
    final db = await database;
    final rows = await db.query(_table, orderBy: 'created_at DESC');
    return rows.map((r) => HistoryItem.fromMap(r)).toList();
  }
}
