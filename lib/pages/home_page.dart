import 'dart:convert';
import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_budget_app/models/cash_record.dart';
import 'package:my_budget_app/local_database.dart';
import 'package:my_budget_app/pages/transaction_page.dart';
import 'package:my_budget_app/providers/home_model.dart';
import 'package:my_budget_app/shared_widget/app_card.dart';
import 'package:provider/provider.dart';

import '../receipt_parser_service.dart';
import '../utils.dart';
import 'cash_record_form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<CashRecord> cashRecordList = [];

  final smallTextStyle = TextStyle(fontSize: 12.0);

  @override
  void initState() {
    // TODO: implement initState
    Provider.of<HomeModel>(context, listen: false).readCashRecordFromDb();
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<HomeModel>(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('Home'),
            Spacer(),
            ActionChip(
              label: Text(DateFormat('MMM yyyy').format(DateTime.now())),
              padding: EdgeInsets.zero,
              shape: StadiumBorder(),
            ),
            IconButton(
              onPressed: () {},
              icon: Badge.count(count: 100, maxCount: 99, child: Icon(Icons.notifications)),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            buildAppCardWidget(model),
            SizedBox(height: 8.0,),
            Text('Quick action'),
            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        SizedBox.expand(
                          child: AppCardWidget(
                            child: InkWell(
                              onTap: () async {
                                final picker = ImagePicker();
                                final picked = await picker.pickImage(
                                  source: ImageSource.camera,
                                  imageQuality: 85,
                                );
                                if (picked == null) return;

                                // Show loading dialog while OCR + Gemini run
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (_) => const Center(child: CircularProgressIndicator()),
                                );

                                try {
                                  final parsed = await ReceiptParserService().scanAndParse(
                                    File(picked.path),
                                  );
                                  if (!context.mounted) return;
                                  Navigator.of(
                                    context,
                                    rootNavigator: true,
                                  ).pop(); // Dismiss loader

                                  print('parsed receipt: ${jsonEncode(parsed)}');
                                  final cashRecord = CashRecord(
                                    amount: Utils.getAmountInCents(parsed.amount),
                                    description: parsed.merchant,
                                    date: parsed.date,
                                    time: parsed.time,
                                    type: 0,
                                  );
                                  // Navigate via GoRouter with pre-filled data for user confirmation
                                  context.push('/addTransaction', extra: cashRecord);
                                } catch (e) {
                                  if (!context.mounted) return;
                                  Navigator.of(context, rootNavigator: true).pop();
                                  print('error: $e');
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Could not read receipt: $e')),
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  children: [Icon(Icons.camera_alt), Text('Scan receipt')],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(right: 1.0, child: Badge(label: Text('AI scan'))),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: AppCardWidget(
                      child: InkWell(
                        onTap: () async {
                          await context.push('/addTransaction');
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(children: [Icon(Icons.add_circle), Text('Add')]),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      // Center(
      //   child: ElevatedButton(
      //     onPressed: () async {
      //       final picker = ImagePicker();
      //       final picked = await picker.pickImage(
      //         source: ImageSource.camera,
      //         imageQuality: 85,
      //       );
      //       if (picked == null) return;
      //
      //       // Show loading dialog while OCR + Gemini run
      //       showDialog(
      //         context: context,
      //         barrierDismissible: false,
      //         builder: (_) => const Center(child: CircularProgressIndicator()),
      //       );
      //
      //       try {
      //         final parsed = await ReceiptParserService().scanAndParse(File(picked.path));
      //         if (!context.mounted) return;
      //         Navigator.of(context, rootNavigator: true).pop(); // Dismiss loader
      //
      //         print('parsed receipt: ${jsonEncode(parsed)}');
      //         final cashRecord = CashRecord(
      //           amount: Utils.getAmountInCents(parsed.amount),
      //           description: parsed.merchant,
      //           date: parsed.date,
      //           time: parsed.time,
      //           type: 0,
      //         );
      //         // Navigate via GoRouter with pre-filled data for user confirmation
      //         context.push('/addCashRecord', extra: cashRecord);
      //       } catch (e) {
      //         if (!context.mounted) return;
      //         Navigator.of(context, rootNavigator: true).pop();
      //         print('error: $e');
      //         ScaffoldMessenger.of(context).showSnackBar(
      //           SnackBar(content: Text('Could not read receipt: $e')),
      //         );
      //       }
      //     },
      //     child: Icon(Icons.image),
      //   ),
      // ),
    );
  }

  AppCardWidget buildAppCardWidget(HomeModel model) {
    return AppCardWidget(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              children: [
                Text('Monthly budget: RM 500', style: smallTextStyle),
                Spacer(),
                Text(
                  'RM${Utils.getAmountInDecimalString(model.totalExpenses)} '
                  'spent (${(model.expensesProgress).toInt()}%)',
                  style: smallTextStyle,
                ),
              ],
            ),
            LinearProgressIndicator(
              minHeight: 8.0,
              borderRadius: BorderRadius.circular(8.0),
              value: model.expensesProgress / 100,
            ),
            SizedBox(height: 8.0),
            Row(
              children: [
                Expanded(
                  child: AppCardWidget(
                    child: ListTile(
                      dense: true,
                      title: Text('Income', style: TextStyle(fontSize: 12.0)),
                      subtitle: Text('RM${Utils.getAmountInDecimalString(model.totalIncome)}'),
                      trailing: Icon(Icons.trending_up, color: Colors.greenAccent),
                    ),
                  ),
                ),
                Expanded(
                  child: AppCardWidget(
                    child: ListTile(
                      dense: true,
                      title: Text('Expenses', style: smallTextStyle, maxLines: 1),
                      subtitle: Text(
                        'RM${Utils.getAmountInDecimalString(model.totalExpenses)}',
                        //'RM99999999999999999999.00',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Icon(Icons.trending_down, color: Colors.redAccent),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // readCashRecordFromDb() async {
  //   final db = await LocalDatabase.instance.appDatabase();
  //   var data = await db.query(tbCashRecord, orderBy: 'created_at DESC, date DESC, time DESC');
  //   setState(() {
  //     cashRecordList = data.map((json) => CashRecord.fromJson(json)).toList();
  //     totalExpenses = cashRecordList.where((element) => element.type == 0).map((e) => e.amount).fold(0, (a, b) => a + b);
  //     totalIncome = cashRecordList.where((element) => element.type == 1).map((e) => e.amount).fold(0, (a, b) => a + b);
  //   });
  // }

  String getTypeSymbol(int type) {
    return type == 0 ? '-' : '+';
  }
}
