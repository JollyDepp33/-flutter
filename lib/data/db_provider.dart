import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'imt_record.dart';

class DBProvider {
  DBProvider._();

  static final DBProvider db = DBProvider._();

  Future<Database>? _database;

  Future<Database> get database {
    return _database ??= _initDB();
  }

  Future<Database> _initDB() async {
    try {
      final path = p.join(
        await getDatabasesPath(),
        'imt_lab5.db',
      );

      return await openDatabase(
        path,
        version: 1,
        onCreate: _createDB,
      );
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE calculations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        weight_text TEXT NOT NULL,
        height_text TEXT NOT NULL,
        agreement INTEGER NOT NULL,
        bmi REAL NOT NULL,
        category TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
  }

  Future<int> addCalculation(ImtRecord record) async {
    final db = await database;

    return db.insert(
      'calculations',
      record.toMap(),
    );
  }

  Future<List<ImtRecord>> getAllCalculations() async {
    final db = await database;

    final rows = await db.query(
      'calculations',
      orderBy: 'id DESC',
    );

    return rows.map(ImtRecord.fromMap).toList();
  }
}