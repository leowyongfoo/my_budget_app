import 'package:material_ui/material_ui.dart';

enum TrxTypeEnum {

  expenses(0, 'Expenses'),
  income(1, 'Income');

  final int id;
  final String label;

  const TrxTypeEnum(this.id, this.label);
}