import 'package:my_budget_app/models/category_enum.dart';

class ParsedReceipt {
  final String merchant;
  final String amount;
  final String date;
  final String time;
  final String day;
  final String category;

  ParsedReceipt({
    required this.merchant,
    required this.amount,
    required this.date,
    required this.time,
    required this.day,
    required this.category,
  });

  factory ParsedReceipt.fromJson(Map<String, dynamic> json) {
    return ParsedReceipt(
      merchant: json['merchant'] as String? ?? 'Unknown Merchant',
      amount: json['amount'] as String? ?? '0.00',
      date: json['date'] as String? ?? DateTime.now().toIso8601String().split('T').first,
      time: json['time'] as String? ?? DateTime.now().toIso8601String().split('T')[1],
      day: json['day'] as String? ?? (DateTime.now().weekday).toString(),
      category: json['category'] as String? ?? CategoryEnum.foodBeverage.name,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'merchant': merchant,
      'amount': amount,
      'date': date,
      'time': time,
      'day': day,
      'category': category,
    };
  }
}