import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeModel extends ChangeNotifier {

  static const _darkModeKey = 'isDarkMode';

  bool _isDarkMode = false;
  final Color _seedColor = Colors.blueGrey;
  static final ThemeModel _instance = ThemeModel._();
  late final SharedPreferencesWithCache _prefs;

  ThemeModel._();

  factory ThemeModel() {
    return _instance;
  }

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

  Future<void> toggleTheme() async  {
    _isDarkMode = !_isDarkMode;
    await _prefs.setBool(_darkModeKey, _isDarkMode);
    notifyListeners();
  }

  Future<void> loadThemeSettings() async {
    _prefs = await SharedPreferencesWithCache.create(cacheOptions: SharedPreferencesWithCacheOptions(
      allowList: {_darkModeKey},
    ));
    _isDarkMode = _prefs.getBool(_darkModeKey) ?? false;
    notifyListeners();
  }

}