import 'package:flutter/material.dart';
import 'package:my_budget_app/cash_record.dart';
import 'package:my_budget_app/local_database.dart';
import 'package:my_budget_app/shared_widget/amount_input.dart';

import 'utils.dart';

class CashRecordFormPage extends StatefulWidget {
  final CashRecord? cashRecord;
  final bool enableEdit;
  const CashRecordFormPage({super.key, this.cashRecord, this.enableEdit = true});

  @override
  State<CashRecordFormPage> createState() => _CashRecordFormPageState();
}

class _CashRecordFormPageState extends State<CashRecordFormPage> {

  String title = "Add cash record";
  final formKey = GlobalKey<FormState>();
  final amtController = TextEditingController();
  final descController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if(widget.cashRecord != null){
      title = "Cash record detail";
      amtController.text = Utils.getAmountInDecimalString(widget.cashRecord!.amount);
      descController.text = widget.cashRecord!.description;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar( 
        title: Text(title) ,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              AmountInput(controller: amtController, enableEdit: widget.enableEdit),
              SizedBox(height: 10.0),
              TextFormField(
                enabled: widget.enableEdit,
                controller: descController,
                decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
                    labelText: "Description",
                ),
                validator: (value) {
                  if(value == null || value.isEmpty) {
                    return "Please enter description";
                  }
                  return null;
                },
              ),
              ElevatedButton(
                onPressed: !widget.enableEdit ? null : () async {
                  if(formKey.currentState!.validate()) {
                    CashRecord record = CashRecord(
                      id: widget.cashRecord?.id,
                      Utils.getAmountInCents(amtController.value.text),
                      descController.value.text,
                    );
                    var db = await LocalDatabase.instance.appDatabase();
                    if(widget.cashRecord != null){
                      db.rawUpdate("UPDATE $tbCashRecord SET amount = ?, description =?  WHERE id = ? ",
                        [record.amount, record.description, record.id],
                      );
                    } else {
                      db.insert(tbCashRecord, record.toJson());
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Submit successful"))
                    );
                    Navigator.of(context).pop(true);
                  }
                },
                child: Text("Submit"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
