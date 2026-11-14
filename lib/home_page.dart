import 'package:flutter/material.dart';
import 'package:my_budget_app/cash_record.dart';
import 'package:my_budget_app/local_database.dart';

import 'utils.dart';
import 'cash_record_form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  List<CashRecord> cashRecordList = [];
  int totalExpenses = 0, totalIncome = 0;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    readCashRecordFromDb();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        toolbarHeight: MediaQuery.of(context).size.height / 6,
        title: Column(
          children: [
            Row(
              mainAxisAlignment: .center,
              children: [
                Expanded(
                  child: Card(
                    child: ListTile(
                      title: Text('Income', style: TextStyle(fontSize: 12.0),),
                      subtitle:  Text('RM${Utils.getAmountInDecimalString(totalIncome)}'),
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    child: ListTile(
                      title: Text('Expenses', style: TextStyle(fontSize: 12.0),),
                      subtitle:  Text('RM${Utils.getAmountInDecimalString(totalExpenses)}'),
                    ),
                  ),
                ),

              ],
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await readCashRecordFromDb();
        },
        child: ListView.builder(
          //shrinkWrap: true,
          padding: EdgeInsets.all(8.0),
          itemCount: cashRecordList.length,
          itemBuilder: (context, index) {
            return Card(
              elevation: 5.0,
              child: ListTile(
                key: ValueKey(cashRecordList[index].id),
                title: Text(cashRecordList[index].description),
                subtitle: Text('${cashRecordList[index].date}, ${Utils.convertTimeTo12Hour(cashRecordList[index].time)}'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CashRecordFormPage(cashRecord: cashRecordList[index], enableEdit: false,)),
                ),
                trailing: Text("${getTypeSymbol(cashRecordList[index].type)}"
                    "RM${Utils.getAmountInDecimalString(cashRecordList[index].amount)}"),
                onLongPress: () {
                  showModalBottomSheet(
                    useSafeArea: true,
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
                              var result = await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => CashRecordFormPage(cashRecord: cashRecordList[index],)),
                              );
                              if(result == true) {
                                readCashRecordFromDb();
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
                                    content: Text("Are you sure to delete cash record ?"),
                                    actions: [
                                      TextButton(
                                        onPressed: () async  {
                                          Navigator.of(context).pop();
                                          await deleteCashRecordFromDb(cashRecordList[index].id!);
                                          readCashRecordFromDb();
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text("delete successful")),
                                          );
                                        },
                                        child: Text("OK"),
                                      ),
                                      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text("Cancel"))
                                    ],
                                  );
                                },
                              );
                            }
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            );
          }
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          var result = await Navigator.push(context, MaterialPageRoute(builder: (context) => CashRecordFormPage()));
          if(result == true) {
            readCashRecordFromDb();
          }
        },
      ),
    );
  }

  readCashRecordFromDb() async {
    final db = await LocalDatabase.instance.appDatabase();
    var data = await db.query(tbCashRecord, orderBy: 'created_at DESC, date DESC, time DESC');
    setState(() {
      cashRecordList = data.map((json) => CashRecord.fromJson(json)).toList();
      totalExpenses = cashRecordList.where((element) => element.type == 0).map((e) => e.amount).fold(0, (a, b) => a + b);
      totalIncome = cashRecordList.where((element) => element.type == 1).map((e) => e.amount).fold(0, (a, b) => a + b);
    });
  }

  deleteCashRecordFromDb(int id) async {
    final db = await LocalDatabase.instance.appDatabase();
    await db.rawDelete("DELETE FROM $tbCashRecord WHERE id = ? ", [id]);
  }

  String getTypeSymbol(int type){
    return type == 0 ? '-' : '+';
  }
}
