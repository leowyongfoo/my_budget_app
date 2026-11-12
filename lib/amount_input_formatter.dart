import 'package:flutter/services.dart';

class AmountInputFormatter extends TextInputFormatter{
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // remove everything besides digits
    String digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if(digits.isEmpty) {
      return TextEditingValue(
        text: "0.00",
        selection: TextSelection.collapsed(offset: 4)
      );
    }

    //remove leading zero
    digits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');

    //convert to cents
    final amount = int.parse(digits) / 100;

    final formatted = amount.toStringAsFixed(2);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: formatted.length,
      ),
    );
  }
}