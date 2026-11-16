import 'package:flutter/material.dart';
import 'package:my_budget_app/home_page.dart';
import 'package:my_budget_app/transaction_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My budget app',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.blueGrey),
      ),
      home: TransactionPage(),//need to set to home page later
    );
  }
}
