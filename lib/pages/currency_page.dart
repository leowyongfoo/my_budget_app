import 'package:material_ui/material_ui.dart';
import 'package:my_budget_app/http.dart';

class CurrencyPage extends StatelessWidget {
  const CurrencyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => Http().getExcangeRate(),
          child: Text('Get exchange rate'),
        ),
      ),
    );
  }
}
