import 'dart:ui';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'models/cash_record.dart';

class LocalDatabase {

  late Database _localDb;

  static LocalDatabase? _instance;

  LocalDatabase._();

  static LocalDatabase get instance {
    _instance ??= LocalDatabase._();
    return _instance!;
  }

  Future<Database> appDatabase() async {
    _localDb = await _openAppDatabase();
    return _localDb;
  }

  Future<Database> _openAppDatabase() async {
    final textNotNull = 'TEXT NOT NULL';
    var path = join(await getDatabasesPath(), 'app.db');

    return await openDatabase(path, version: 1, onCreate: (Database db, int version) async {
      await db.execute("CREATE TABLE $tbCashRecord ("
          "id INTEGER PRIMARY KEY, "
          "amount INTEGER NOT NULL, "
          "description $textNotNull, "
          "date $textNotNull, "
          "time $textNotNull, "
          "type INTEGER NOT NULL,"
          "created_at $textNotNull)");
    });
  }

}