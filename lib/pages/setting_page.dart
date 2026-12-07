import 'package:material_ui/material_ui.dart';
import 'package:my_budget_app/providers/theme_model.dart';
import 'package:provider/provider.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<ThemeModel>(context);
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: (){
            model.toggleTheme();
          },
          child: model.isDarkMode ? Icon(Icons.dark_mode): Icon(Icons.light_mode),
        ),
      ),
    );
  }
}
