import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_budget_app/models/cash_record.dart';
import 'package:my_budget_app/pages/currency_page.dart';
import 'package:my_budget_app/pages/home_page.dart';
import 'package:my_budget_app/main_page_wrapper.dart';
import 'package:my_budget_app/pages/setting_page.dart';
import 'package:my_budget_app/providers/home_model.dart';
import 'package:my_budget_app/providers/theme_model.dart';
import 'package:my_budget_app/providers/transaction_model.dart';
import 'package:my_budget_app/pages/transaction_page.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/cash_record_form_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseAppCheck.instance.activate(
    providerAndroid: AndroidDebugProvider()
  );
  await ThemeModel().loadThemeSettings();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => HomeModel()),
        //ChangeNotifierProvider(create: (context) => TransactionModel()),
        ChangeNotifierProvider<ThemeModel>.value(value: ThemeModel()),
      ],
      child: const MyApp(),
    )
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeModel = Provider.of<ThemeModel>(context);
    return MaterialApp.router(
      title: 'My budget app',
      theme: themeModel.lightTheme,
      darkTheme: themeModel.darkTheme,
      themeMode: themeModel.isDarkMode ? ThemeMode.dark : ThemeMode.light,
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
          builder: (context, state) => ChangeNotifierProvider(
            create: (context) => TransactionModel(),
            child: TransactionPage(),
          ),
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
        GoRoute(path: '/currency', builder: (context, state) => CurrencyPage()),
        GoRoute(path: '/setting', builder: (context, state) => SettingPage()),
      ],
    ),
    GoRoute(path: '/addTransaction', builder: (context, state) {
      final cashRecord = state.extra as CashRecord?;
      return CashRecordFormPage(cashRecord: cashRecord);
    }),
  ],
);
