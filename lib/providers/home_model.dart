import 'package:material_ui/material_ui.dart';

import '../cash_record.dart';
import '../local_database.dart';

class HomeModel extends ChangeNotifier {
  int _totalExpenses = 0, _totalIncome = 0;

  int get totalExpenses => _totalExpenses;
  int get totalIncome => _totalIncome;

  HomeModel(){
    readCashRecordFromDb();
  }

  readCashRecordFromDb() async {
    final db = await LocalDatabase.instance.appDatabase();
    var data = await db.query(tbCashRecord, orderBy: 'created_at DESC, date DESC, time DESC');
    final cashRecordList = data.map((json) => CashRecord.fromJson(json)).toList();
    _totalExpenses = cashRecordList.where((element) => element.type == 0).map((e) => e.amount).fold(0, (a, b) => a + b);
    _totalIncome = cashRecordList.where((element) => element.type == 1).map((e) => e.amount).fold(0, (a, b) => a + b);
    notifyListeners();
  }
}