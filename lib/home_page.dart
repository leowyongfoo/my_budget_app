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
  int totalExpenses = 0;
  final FocusNode _buttonFocusNode = FocusNode(debugLabel: 'Menu Button');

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
    _buttonFocusNode.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        toolbarHeight: MediaQuery.of(context).size.height / 6,
        title: Column(
          crossAxisAlignment: .start,
          children: [
            Text('Monthly expenses', style: TextStyle(fontSize: 12.0),),
            Text('RM${Utils.getAmountInDecimalString(totalExpenses)}')
          ],
        ),
      ),
      body: ListView.builder(
        //shrinkWrap: true,
        padding: EdgeInsets.all(8.0),
        itemCount: cashRecordList.length,
        itemBuilder: (context, index) {
          final reversedOrder = cashRecordList.reversed.toList();
          return Card(
            child: ListTile(
              focusNode: _buttonFocusNode,
              key: ValueKey(reversedOrder[index].id),
              title: Text("RM${Utils.getAmountInDecimalString(reversedOrder[index].amount)}"),
              subtitle: Text(reversedOrder[index].description),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CashRecordFormPage(cashRecord: reversedOrder[index], enableEdit: false,)),
              ),
              trailing: MenuAnchor(
                animated: true,
                childFocusNode: _buttonFocusNode,
                menuChildren: [
                  MenuItemButton(
                    onPressed: () async {
                      var result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CashRecordFormPage(cashRecord: reversedOrder[index],)),
                      );
                      if(result == true) {
                        readCashRecordFromDb();
                      }
                    },
                    child: Text("Edit"),
                  ),
                  MenuItemButton(
                    onPressed: () => showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          content: Text("Are you sure to delete cash record ?"),
                          actions: [
                            TextButton(
                              onPressed: () async  {
                                Navigator.of(context).pop();
                                await deleteCashRecordFromDb(reversedOrder[index].id!);
                                readCashRecordFromDb();
                              },
                              child: Text("OK"),
                            ),
                            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text("Cancel"))
                          ],
                        );
                      },
                    ),
                    child: Text("Delete"),
                  ),
                ],
                builder: (context, controller, child) {
                  return IconButton(
                    onPressed: () => controller.isOpen ? controller.close() : controller.open(),
                    icon: Icon(Icons.more_vert),
                  );
                },
              ),

            ),
          );
        }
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
    var data = await db.query(tbCashRecord);
    setState(() {
      cashRecordList = data.map((json) => CashRecord.fromJson(json)).toList();
      totalExpenses = cashRecordList.map((e) => e.amount).fold(0, (a, b) => a + b);
    });
  }

  deleteCashRecordFromDb(int id) async {
    final db = await LocalDatabase.instance.appDatabase();
    await db.rawDelete("DELETE FROM $tbCashRecord WHERE id = ? ", [id]);
  }
}
