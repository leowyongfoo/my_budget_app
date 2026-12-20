import 'package:material_ui/material_ui.dart';

import '../models/cash_record.dart';
import '../local_database.dart';
import '../utils.dart';

class HomeModel extends ChangeNotifier {
  final _currentDateTime = DateTime.now();
  int _totalExpenses = 0, _totalIncome = 0;
  double _expensesProgress = 0.0;

  int get totalExpenses => _totalExpenses;
  int get totalIncome => _totalIncome;
  double get expensesProgress => _expensesProgress;

  HomeModel();

  Future<void> readCashRecordFromDb() async {
    final db = await LocalDatabase.instance.appDatabase();
    var data = await db.query(tbCashRecord,
      where: 'date >= ? AND date < ?',
      whereArgs: [
        Utils.YMDFormatter(DateTime(_currentDateTime.year, _currentDateTime.month)),
        Utils.YMDFormatter(_currentDateTime.add(Duration(days: 1))),
      ],
      orderBy: 'created_at DESC, date DESC, time DESC',
    );
    final cashRecordList = data.map((json) => CashRecord.fromJson(json)).toList();
    _totalExpenses = cashRecordList.where((element) => element.type == 0).map((e) => e.amount).fold(0, (a, b) => a + b);
    _totalIncome = cashRecordList.where((element) => element.type == 1).map((e) => e.amount).fold(0, (a, b) => a + b);
    _expensesProgress = ((_totalExpenses /100) / 500) * 100;
    notifyListeners();
  }
}