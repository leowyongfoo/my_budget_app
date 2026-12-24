import 'package:material_ui/material_ui.dart';

enum CategoryEnum {
  foodBeverage(0, 'Food & Beverage', Icon(Icons.fastfood)),
  groceries(1, 'Groceries', Icon(Icons.local_grocery_store)),
  transport(2, 'Transport', Icon(Icons.directions_car)),
  bills(3, 'Bills', Icon(Icons.receipt_long));

  final int id;
  final String label;
  final Icon icon;

  const CategoryEnum(this.id, this.label, this.icon);
}