import 'package:material_ui/material_ui.dart';

class AppCardWidget extends StatelessWidget {
  final Widget child;
  const AppCardWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      elevation: 5.0,
      child: child,
    );
  }
}
