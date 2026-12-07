import 'package:material_ui/material_ui.dart';

import '../cash_record.dart';
import '../local_database.dart';

class TransactionModel with ChangeNotifier {

  List<CashRecord> _cashRecordList = [];

  TransactionModel(){
    readCashRecordFromDb();
  }

  List<CashRecord> get cashRecordList => _cashRecordList;

  Future<void> deleteCashRecordFromDb(int id) async {
    final db = await LocalDatabase.instance.appDatabase();
    await db.rawDelete("DELETE FROM $tbCashRecord WHERE id = ? ", [id]);
  }

  Future<void> readCashRecordFromDb() async {
    final db = await LocalDatabase.instance.appDatabase();
    var data = await db.query(tbCashRecord, orderBy: 'created_at DESC, date DESC, time DESC');
    _cashRecordList = data.map((json) => CashRecord.fromJson(json)).toList();
    notifyListeners();
  }
}