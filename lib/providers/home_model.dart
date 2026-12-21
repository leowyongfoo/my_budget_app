import 'package:material_ui/material_ui.dart';

import '../models/cash_record.dart';
import '../local_database.dart';
import '../utils.dart';

class HomeModel extends ChangeNotifier {
  final _currentDateTime = DateTime.now();
  int _totalExpenses = 0, _totalIncome = 0;
  double _expensesProgress = 0.0;
  List<CashRecord> _recentTrx = [];

  int get totalExpenses => _totalExpenses;
  int get totalIncome => _totalIncome;
  double get expensesProgress => _expensesProgress;
  List<CashRecord> get recentTrx => _recentTrx;

  HomeModel();

  Future<void> readCashRecordFromDb() async {
    final db = await LocalDatabase.instance.appDatabase();
    var data = await db.query(tbCashRecord,
      where: 'date >= ? AND date < ?',
      whereArgs: [
        Utils.YMDFormatter(DateTime(_currentDateTime.year, _currentDateTime.month)),
        Utils.YMDFormatter(_currentDateTime.add(Duration(days: 1))),
      ],
      orderBy: 'date DESC, time DESC, created_at DESC',
    );
    final cashRecordList = data.map((json) => CashRecord.fromJson(json)).toList();
    _totalExpenses = cashRecordList.where((element) => element.type == 0).map((e) => e.amount).fold(0, (a, b) => a + b);
    _totalIncome = cashRecordList.where((element) => element.type == 1).map((e) => e.amount).fold(0, (a, b) => a + b);
    _expensesProgress = ((_totalExpenses /100) / 500) * 100;
    print('length: ${cashRecordList.length}');
    _recentTrx = cashRecordList.sublist(0, 5);
    print('length: ${_recentTrx.length}');
    notifyListeners();
  }
}