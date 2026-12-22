class DailyAmount {
  final int day;
  final int amount;

  DailyAmount({
    required this.day,
    required this.amount,
  });

  factory DailyAmount.fromJson(Map<String, dynamic> json) {
    return DailyAmount(
      day: json['day'] as int? ?? 0,
      amount: json['amount'] as int? ?? 0,
    );
  }
}