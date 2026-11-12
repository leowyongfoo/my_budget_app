const String tbCashRecord = 'tb_cash_record';

class CashRecordTable {
  static const String id = 'id';
  static const String amount = 'amount';
  static const String description = 'description';
}

class CashRecord {
  final int? id;
  final int amount;
  final String description;

  CashRecord(this.amount, this.description, {this.id});

  CashRecord.fromJson(Map<String, dynamic> json) :
        id = json['id'] as int,
        amount = json['amount'] as int,
        description = json['description'] as String;

  Map<String, Object?> toJson() {
    return {CashRecordTable.amount: amount, CashRecordTable.description: description};
  }
}
