const String tbCashRecord = 'tb_cash_record';

class CashRecordFields {
  static const String id = 'id';
  static const String amount = 'amount';
  static const String title = 'title';
  static const String description = 'description';
  static const String date = 'date';
  static const String time = 'time';
  static const String day = 'day';
  static const String type = 'type';
  static const String categoryId = 'category_id';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

class CashRecord {
  final int? id;
  final int amount;
  final String title;
  final String description;
  final String date;
  final String time;
  final int day;
  final int type;
  final int categoryId;
  final String? createdAt;
  final String? updatedAt;

  CashRecord({
    this.id,
    required this.amount,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.day,
    required this.type,
    required this.categoryId,
    this.createdAt,
    this.updatedAt,
  });

  CashRecord.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      amount = json['amount'] as int,
      title = json['title'] as String,
      description = json['description'] as String,
      date = json['date'] as String,
      time = json['time'] as String,
      day = json['day'] as int,
      type = json['type'] as int,
        categoryId = json['category_id'] as int,
      createdAt = json['created_at'] as String?,
      updatedAt = json['updated_at'] as String?;

  Map<String, Object?> toJson() {
    return {
      CashRecordFields.id: id,
      CashRecordFields.amount: amount,
      CashRecordFields.title: title,
      CashRecordFields.description: description,
      CashRecordFields.date: date,
      CashRecordFields.time: time,
      CashRecordFields.day: day,
      CashRecordFields.type: type,
      CashRecordFields.categoryId: categoryId,
      CashRecordFields.createdAt: createdAt,
      CashRecordFields.updatedAt: updatedAt,
    };
  }
}
