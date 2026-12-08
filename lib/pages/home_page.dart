import 'package:material_ui/material_ui.dart';
import 'package:my_budget_app/cash_record.dart';
import 'package:my_budget_app/local_database.dart';
import 'package:my_budget_app/pages/transaction_page.dart';
import 'package:my_budget_app/providers/home_model.dart';
import 'package:provider/provider.dart';

import '../utils.dart';
import 'cash_record_form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  List<CashRecord> cashRecordList = [];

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
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        toolbarHeight: MediaQuery.of(context).size.height / 6,
        title: Row(
          mainAxisAlignment: .center,
          children: [
            Expanded(
              child: Card(
                child: ListTile(
                  title: Text('Income', style: TextStyle(fontSize: 12.0),),
                  subtitle:  Text('RM${Utils.getAmountInDecimalString(model.totalIncome)}'),
                ),
              ),
            ),
            Expanded(
              child: Card(
                child: ListTile(
                  title: Text('Expenses', style: TextStyle(fontSize: 12.0),),
                  subtitle:  Text('RM${Utils.getAmountInDecimalString(model.totalExpenses)}'),
                ),
              ),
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


  String getTypeSymbol(int type){
    return type == 0 ? '-' : '+';
  }
}
