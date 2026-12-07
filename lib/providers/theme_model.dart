import 'package:material_ui/material_ui.dart';

class ThemeModel extends ChangeNotifier {
  bool _isDarkMode = false;
  final Color _seedColor = Colors.blueGrey;

  bool get isDarkMode => _isDarkMode;
  Color get seedColor => _seedColor;
  ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seedColor,
        brightness: Brightness.light,
      ),
    );
  }
  ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seedColor,
        brightness: Brightness.dark,
      ),
    );
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

}