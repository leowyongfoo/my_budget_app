import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_budget_app/cash_record.dart';
import 'package:my_budget_app/home_page.dart';
import 'package:my_budget_app/main_page_wrapper.dart';
import 'package:my_budget_app/transaction_page.dart';

import 'cash_record_form_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'My budget app',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.blueGrey)),
      routerConfig: _router,
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    ShellRoute(
      builder: (context, state, child) {
        final hideBottomNavBar = state.uri.path == '/transaction/details';
        return MainPageWrapper(
          hideBottomNavBar: hideBottomNavBar,
          child: child,
        );
      },
      routes: [
        GoRoute(path: '/', builder: (context, state) => HomePage()),
        GoRoute(
          path: '/transaction',
          builder: (context, state) => TransactionPage(),
          routes: [
            GoRoute(
              path: 'details',
              builder: (context, state) {
                final cashRecord = state.extra as CashRecord?;
                final editable = state.uri.queryParameters['editable'] == 'true';
                return CashRecordFormPage(
                  cashRecord: cashRecord,
                  enableEdit: editable,
                );
              },
            ),
          ]
        ),
      ],
    ),
    GoRoute(path: '/addCashRecord', builder: (context, state) => CashRecordFormPage()),
  ],
);
