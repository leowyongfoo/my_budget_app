import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_budget_app/utils.dart';

import '../cash_record.dart';
import '../local_database.dart';

class TransactionModel with ChangeNotifier {

  final monthDuration = Duration(days: 31);
  final currentDateTime = DateTime.now();
  List<CashRecord> _cashRecordList = [];
  bool _isLoading = false;
  late DateTimeRange _dateTimeRange;


  TransactionModel() {
    _dateTimeRange = DateTimeRange(start: currentDateTime.subtract(monthDuration), end: currentDateTime);
  }

  List<CashRecord> get cashRecordList => _cashRecordList;
  bool get isLoading => _isLoading;
  DateTimeRange get dateTimeRange => _dateTimeRange;

  void resetDateRange({bool notify = true}){
    _dateTimeRange = DateTimeRange(start: currentDateTime.subtract(monthDuration), end: currentDateTime);
    if(notify){
      notifyListeners();
    }
  }

  void updateDateTimeRange(DateTimeRange dateTimeRange){
    _dateTimeRange = dateTimeRange;
    readCashRecordFromDb();
    notifyListeners();
  }

  Future<void> deleteCashRecordFromDb(int id) async {
    final db = await LocalDatabase.instance.appDatabase();
    await db.rawDelete("DELETE FROM $tbCashRecord WHERE id = ? ", [id]);
  }

  Future<void> readCashRecordFromDb() async {
    _isLoading = true;
    try{
      final db = await LocalDatabase.instance.appDatabase();
      var data = await db.query(tbCashRecord,
        where: 'date >= ? AND date <= ?',
        whereArgs: [
          Utils.DMYFormatter(_dateTimeRange.start),
          Utils.DMYFormatter(_dateTimeRange.end),
        ],
        orderBy: 'created_at DESC, date DESC, time DESC',
      );
      _cashRecordList = data.map((json) => CashRecord.fromJson(json)).toList();
    }catch(e){
     print('error: $e');
    }
    await Future.delayed(Duration(seconds: 1));
    _isLoading = false;
    notifyListeners();
  }
}