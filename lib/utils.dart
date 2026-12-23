import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class Utils {
  static int getAmountInCents(String amount){
    return (double.parse(amount) * 100).round();
  }

  static String getAmountInDecimalString(int amountInSen) {
    return (amountInSen / 100).toStringAsFixed(2);
  }

  static String convertTimeTo24Hour(String time) {
    var parsedTime = DateFormat("h:mm a").parse(time);
    return DateFormat.Hm().format(parsedTime);
  }

  static String convertTimeTo12Hour(String time) {
    var parsedTime = DateFormat("HH:mm").parse(time);
    return DateFormat("h:mm a").format(parsedTime);
  }

  static TimeOfDay stringToTimeOfDay(String time) {
    final parts = time.split(':');

    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  static String convertToDbTimestamp(DateTime time) {
    return DateFormat("yyyy-MM-dd HH:mm:ss").format(time);
  }

  static String DMYFormatter(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy').format(dateTime);
  }

  static String YMDFormatter(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd').format(dateTime);
  }
}