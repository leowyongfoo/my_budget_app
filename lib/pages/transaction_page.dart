import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_budget_app/providers/transaction_model.dart';
import 'package:my_budget_app/shared_widget/loading_indicator.dart';
import 'package:my_budget_app/utils.dart';
import 'package:provider/provider.dart';

import '../models/cash_record.dart';
import 'cash_record_form_page.dart';
import '../local_database.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  final dateRangeController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    final model = context.read<TransactionModel>();
    dateRangeController.text =
    "${Utils.DMYFormatter(model.dateTimeRange.start)} - "
        "${Utils.DMYFormatter(model.dateTimeRange.end)}";
    model.readCashRecordFromDb(isInitialLoad: true);
    //final model = Provider.of<TransactionModel>(context, listen: false);

  }

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<TransactionModel>(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        //toolbarHeight: MediaQuery.of(context).size.height / 6,
        title: TextFormField(
          readOnly: true,
          controller: dateRangeController,
          decoration: InputDecoration(
            suffixIcon: Icon(Icons.arrow_drop_down),
          ),
          onTap: () async {
            final selectedDateRange = await showDateRangePicker(
              context: context,
              firstDate: model.currentDateTime.subtract(Duration(days: 365)),
              lastDate: model.currentDateTime,
              initialDateRange: model.dateTimeRange,
              currentDate: model.currentDateTime,
            );

            if (selectedDateRange != null) {
              print('selectedDate: ${selectedDateRange.toString()}');
              model.updateDateTimeRange(selectedDateRange);
              model.readCashRecordFromDb();
              dateRangeController.text =
                  "${Utils.DMYFormatter(model.dateTimeRange.start)} - "
                  "${Utils.DMYFormatter(model.dateTimeRange.end)}";
            }
          },
        ),
        actions: [
          IconButton(
            onPressed: (){
              displayModalBottom(
                context: context,
                builder: (context) {
                  return ChangeNotifierProvider<TransactionModel>.value(
                    value: model,
                    child: Consumer<TransactionModel>(
                      builder: (context, model, child) {
                        return Column(
                          mainAxisSize: .min,
                          children: [
                            CheckboxListTile(
                              title: Text('Expenses'),
                              value: model.filterExpanses,
                              onChanged: (bool? value) {
                                model.updateFilterExpenses(value!);
                              },
                            ),
                            CheckboxListTile(
                              title: Text('Income'),
                              value: model.filterExpanses,
                              onChanged: (bool? value) {
                                model.updateFilterExpenses(value!);
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  );
                },
              );
            },
            icon: Icon(Icons.filter_alt),
          )
        ],
        bottom: model.isLoading
            ? PreferredSize(
                preferredSize: Size.fromHeight(4.0),
                child: LinearProgressIndicator(minHeight: 4.0),
              )
            : null,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await model.readCashRecordFromDb();
        },
        child: model.isLoading
            ? SizedBox.shrink()
            : ListView.builder(
                //shrinkWrap: true,
                padding: EdgeInsets.all(8.0),
                itemCount: model.cashRecordList.length + 1,
                itemBuilder: (context, index) {
                  List<CashRecord> cashRecordList = model.cashRecordList;
                  if (index == cashRecordList.length) {
                    return const SizedBox(height: 80);
                  }
                  return Card(
                    elevation: 5.0,
                    child: ListTile(
                      key: ValueKey(cashRecordList[index].id),
                      title: Text(cashRecordList[index].title ),
                      subtitle: Text(
                        '${cashRecordList[index].date}, ${Utils.convertTimeTo12Hour(cashRecordList[index].time)}',
                      ),
                      onTap: () =>
                          context.push('/transaction/details', extra: cashRecordList[index]),
                      // Navigator.push(
                      //   context,
                      //   MaterialPageRoute(builder: (context) => CashRecordFormPage(cashRecord: cashRecordList[index], enableEdit: false,)),
                      // ),
                      trailing: Text(
                        "${getTypeSymbol(cashRecordList[index].type)}"
                        "RM${Utils.getAmountInDecimalString(cashRecordList[index].amount)}",
                      ),
                      onLongPress: () {
                        displayModalBottom(
                          context: context,
                          builder: (context) {
                            return Column(
                              mainAxisSize: .min,
                              children: [
                                ListTile(
                                  leading: Icon(Icons.edit),
                                  title: Text('Edit'),
                                  onTap: () async {
                                    Navigator.pop(context);
                                    final uri = Uri(
                                      path: '/transaction/details',
                                      queryParameters: {'editable': 'true'},
                                    );
                                    var result = await context.push(
                                      uri.toString(),
                                      extra: cashRecordList[index],
                                    );
                                    if (result == true) {
                                      model.readCashRecordFromDb();
                                    }
                                  },
                                ),
                                ListTile(
                                  leading: Icon(Icons.delete),
                                  title: Text('Delete'),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: Text('Delete record?'),
                                          content: Text(
                                            "This will permanently delete record.\nThis action cannot be undone",
                                          ),
                                          actions: [
                                            ElevatedButton(
                                              onPressed: () async {
                                                Navigator.of(context).pop();
                                                await model.deleteCashRecordFromDb(
                                                  cashRecordList[index].id!,
                                                );
                                                model.readCashRecordFromDb();
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text("delete successful")),
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red,
                                              ),
                                              child: Text("Delete record"),
                                            ),
                                            ElevatedButton(
                                              onPressed: () => Navigator.of(context).pop(),
                                              child: Text("Cancel"),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          // final uri = Uri(path: '/transaction/details', queryParameters: {'editable': 'true'});
          // var result = await context.push(uri.toString());
          //var result = await context.push('/transaction/details');
          //var result = await Navigator.push(context, MaterialPageRoute(builder: (context) => CashRecordFormPage()));
          var result = await context.push('/addTransaction');
          if (result == true) {
            model.readCashRecordFromDb();
          }
        },
      ),
    );
  }

  void displayModalBottom({required BuildContext context, required WidgetBuilder builder}) {
    showModalBottomSheet(
      useSafeArea: true,
      shape: LinearBorder(),
      context: context,
      builder: builder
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

  // deleteCashRecordFromDb(int id) async {
  //   final db = await LocalDatabase.instance.appDatabase();
  //   await db.rawDelete("DELETE FROM $tbCashRecord WHERE id = ? ", [id]);
  // }

  String getTypeSymbol(int type) {
    return type == 0 ? '-' : '+';
  }
}
