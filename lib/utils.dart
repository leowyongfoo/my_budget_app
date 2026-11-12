class Utils {
  static int getAmountInCents(String amount){
    return (double.parse(amount) * 100).round();
  }

  static String getAmountInDecimalString(int amountInSen) {
    return (amountInSen / 100).toStringAsFixed(2);
  }
}