import 'dart:convert';
import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_budget_app/models/cash_record.dart';
import 'package:my_budget_app/local_database.dart';
import 'package:my_budget_app/models/category_enum.dart';
import 'package:my_budget_app/models/daily_amount.dart';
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
    Provider.of<HomeModel>(context, listen: false).loadHomeData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<HomeModel>(context);
    return Scaffold(
      appBar: buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView(
          children: [
            buildHeaderSummary(model),
            SizedBox(height: 10.0),
            Text('Quick action'),
            buildQuickAction(context, model),
            SizedBox(height: 10.0),
            Text('Daily expenses'),
            buildWeeklyChart(model),
            SizedBox(height: 10.0),
            Text('Recent transaction'),
            buildRecentTrx(model),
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

  Widget buildWeeklyChart(HomeModel model) {
    return Stack(
      children: [
        AppCardWidget(
          child: SizedBox(
            height: 160,
            width: double.infinity,
          ),
        ),
        Container(
          height: 140,
          padding: const EdgeInsets.fromLTRB(30, 30, 30, 0.0),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    //reservedSize: 0.5,
                    interval: 1,
                    getTitlesWidget: bottomTitleWidgets,
                  ),
                ),
              ),
              minX: 0,
              maxX: 6,
              minY: 0,
              maxY: generateMaxY(model.dailyAmount),
              lineBarsData: [
                LineChartBarData(
                  spots: generateChartData(model.dailyAmount),
                  isCurved: true,
                  dotData: const FlDotData(show: true),
                ),
              ],
            ),
          ),
        )
      ],
    );
  }

  double generateMaxY(List<DailyAmount> dailyAmount){
    List<int> amountList = dailyAmount.map((e) => e.amount).toList();
    int max = amountList.fold(0, (a, b) => a > b ? a : b);
    return max / 100;
  }

  List<FlSpot> generateChartData(List<DailyAmount> dailyAmount){
    final data = dailyAmount
        .map((e) => FlSpot((e.day - 1).toDouble(), e.amount / 100)
    ).toList();
    return data;
  }

  Widget bottomTitleWidgets(double value, TitleMeta meta) {
    const style = TextStyle(fontWeight: FontWeight.bold, fontSize: 10.0);
    String text = switch (value.toInt()) {
      0 => 'Mon',
      1 => 'Tue',
      2 => 'Wed',
      3 => 'Thu',
      4 => 'Fri',
      5 => 'Sat',
      6 => 'Sun',
      _ => '',
    };
    return SideTitleWidget(
      meta: meta,
      child: Text(text, style: style),
    );
  }

  IntrinsicHeight buildQuickAction(BuildContext context, HomeModel model) {
    return IntrinsicHeight(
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
                        final pickedImage = await pickImage();
                        if (pickedImage == null) return;

                        // Show loading dialog while OCR + Gemini run
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => const Center(child: CircularProgressIndicator()),
                        );
                        //scan receipt
                        // final parsed = await ReceiptParserService().scanReceiptText(
                        //   File(picked.path),
                        // );
                        //receipt parser
                        try {
                          final parsed = await ReceiptParserService().scanAndParse(
                            File(pickedImage.path),
                          );
                          if (!context.mounted) return;
                          Navigator.of(context, rootNavigator: true).pop(); // Dismiss loader

                          print('parsed receipt: ${jsonEncode(parsed)}');
                          final cashRecord = CashRecord(
                            amount: Utils.getAmountInCents(parsed.amount),
                            title: parsed.merchant,
                            description: '',
                            date: parsed.date,
                            time: parsed.time,
                            day: int.parse(parsed.day),
                            type: 0,
                            categoryId: CategoryEnum.values.byName(parsed.category).id,
                          );
                          // Navigate via GoRouter with pre-filled data for user confirmation
                          var result = await context.push('/addTransaction', extra: cashRecord);
                          if(result != null) {
                            model.loadHomeData();
                          }
                        } catch (e) {
                          if (!context.mounted) return;
                          Navigator.of(context, rootNavigator: true).pop();
                          print('error: $e');
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text('Could not read receipt: $e')));
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(children: [Icon(Icons.camera_alt), Text('Scan receipt')]),
                      ),
                    ),
                  ),
                ),
                Positioned(right: 1.0, child: Badge(label: Text('AI'))),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: AppCardWidget(
              child: InkWell(
                onTap: () async {
                  var result = await context.push('/addTransaction');
                  if(result != null) {
                    model.loadHomeData();
                  }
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
    );
  }

  Future<XFile?> pickImage() async {
    final picker = ImagePicker();
    final ImageSource? imgSrc = await showImageSrcDialog();
    print('imgSrc: ${imgSrc}');
    if(imgSrc == null) return null;
    final picked = await picker.pickImage(
      source: imgSrc,
      imageQuality: 85,
    );

    return picked;
  }

  Future<ImageSource?> showImageSrcDialog(){
    return showDialog<ImageSource>(
      context: context,
      builder: (context) => SimpleDialog(
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: ListTile(
              title: Text('Gallery'),
              leading: Icon(Icons.image),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: ListTile(
              title: Text('Camera'),
              leading: Icon(Icons.camera_alt),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  AppCardWidget buildRecentTrx(HomeModel model) {
    return AppCardWidget(
      child: Container(
        constraints: BoxConstraints(minHeight: 250),
        child: model.recentTrx.isEmpty
            ? Center(child: Text('No record'))
            : ListView.builder(
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsetsGeometry.all(5.0),
                shrinkWrap: true,
                itemCount: model.recentTrx.length,
                itemBuilder: (context, index) {
                  final trx = model.recentTrx;
                  return ListTile(
                    dense: true,
                    title: Text(trx[index].title, style: TextStyle(fontSize: 14)),
                    subtitle: Text(
                      '${trx[index].date}, ${Utils.convertTimeTo12Hour(trx[index].time)}',
                    ),
                    trailing: Text(
                      "${getTypeSymbol(trx[index].type)}"
                      "RM${Utils.getAmountInDecimalString(trx[index].amount)}",
                      style: TextStyle(color: trx[index].type == 0 ? Colors.red : Colors.green),
                    ),
                  );
                },
              ),
      ),
    );
  }

  AppCardWidget buildHeaderSummary(HomeModel model) {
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
            SizedBox(height: 8.0),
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
                      subtitle: Text('RM ${Utils.getAmountInDecimalString(model.totalIncome)}'),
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
                        'RM ${Utils.getAmountInDecimalString(model.totalExpenses)}',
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

  AppBar buildAppBar() {
    return AppBar(
      title: Text('Home'),
      actions: [
        ActionChip(
          label: Text(DateFormat('MMM yyyy').format(DateTime.now())),
          padding: EdgeInsets.zero,
          shape: StadiumBorder(),
          backgroundColor: Theme.of(context).primaryColor,
        ),
        IconButton(
          onPressed: () {},
          icon: Badge(child: Icon(Icons.notifications)),
        ),
      ],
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
