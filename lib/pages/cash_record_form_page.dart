import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:my_budget_app/models/cash_record.dart';
import 'package:my_budget_app/local_database.dart';
import 'package:my_budget_app/shared_widget/amount_input.dart';

import '../utils.dart';

class CashRecordFormPage extends StatefulWidget {
  final CashRecord? cashRecord;
  final bool enableEdit;
  const CashRecordFormPage({super.key, this.cashRecord, this.enableEdit = true});

  @override
  State<CashRecordFormPage> createState() => _CashRecordFormPageState();
}

class _CashRecordFormPageState extends State<CashRecordFormPage> {
  String title = "Add cash record";
  int selectedType = 0;
  int selectedDay = 0;
  DateTime selectedDateTime = DateTime.now();

  final currentDateTime = DateTime.now();
  final formKey = GlobalKey<FormState>();
  final amtController = TextEditingController();
  final descController = TextEditingController();
  final dateController = TextEditingController();
  final timeController = TextEditingController();

  final DateFormat timeFormatter = DateFormat('h:mm a');

  final Map<int, String> cashRecordType = {0: 'Expenses', 1: 'Income'};

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.cashRecord != null) {
      title = "Cash record detail";
      selectedDateTime = DateTime.parse(widget.cashRecord!.date);
      amtController.text = Utils.getAmountInDecimalString(widget.cashRecord!.amount);
      descController.text = widget.cashRecord!.description;
      updateDateControllerText(DateTime.parse(widget.cashRecord!.date));
      timeController.text = Utils.convertTimeTo12Hour(widget.cashRecord!.time);
      selectedType = widget.cashRecord!.type;
      selectedDay = widget.cashRecord!.day;
    } else {
      updateDateControllerText(selectedDateTime);
      timeController.text = timeFormatter.format(selectedDateTime);
      updateSelectedDayFromDate(selectedDateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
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
                  if (value == null || value.isEmpty) {
                    return "Please enter description";
                  }
                  return null;
                },
              ),
              SizedBox(height: 10.0),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      readOnly: true,
                      enabled: widget.enableEdit,
                      controller: dateController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
                        labelText: "Date",
                        suffixIcon: Icon(Icons.calendar_month),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please select a date";
                        }
                        return null;
                      },
                      onTap: () async {
                        DateTime? selectedDate = await showDatePicker(
                          context: context,
                          firstDate: DateTime(currentDateTime.year),
                          lastDate: currentDateTime,
                          initialDate: selectedDateTime,
                        );

                        if (selectedDate != null) {
                          selectedDateTime = selectedDate;
                          updateDateControllerText(selectedDateTime);
                          updateSelectedDayFromDate(selectedDateTime);
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 10.0),
                  Expanded(
                    child: TextFormField(
                      readOnly: true,
                      enabled: widget.enableEdit,
                      controller: timeController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
                        labelText: "Time",
                        suffixIcon: Icon(Icons.access_time),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please select a time";
                        }
                        return null;
                      },
                      onTap: () async {
                        TimeOfDay? selectedTime = await showTimePicker(
                          context: context,
                          initialTime: widget.cashRecord != null
                              ? Utils.stringToTimeOfDay(widget.cashRecord!.time)
                              : TimeOfDay.now(),
                        );

                        if (selectedTime != null) {
                          timeController.text = selectedTime.format(context);
                        }
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.0),
              DropdownMenu(
                enabled: widget.enableEdit,
                width: double.infinity,
                inputDecorationTheme: InputDecorationTheme(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
                ),
                initialSelection: selectedType,
                dropdownMenuEntries: cashRecordType.entries
                    .map((e) => DropdownMenuEntry(value: e.key, label: e.value))
                    .toList(),
                onSelected: (value) => selectedType = value!,
              ),
              Visibility(
                visible: widget.enableEdit,
                child: ElevatedButton(
                  onPressed: !widget.enableEdit
                      ? null
                      : () async {
                          if (formKey.currentState!.validate()) {
                            CashRecord record = CashRecord(
                              id: widget.cashRecord?.id,
                              amount: Utils.getAmountInCents(amtController.value.text),
                              description: descController.value.text,
                              date: Utils.YMDFormatter(selectedDateTime),
                              time: Utils.convertTimeTo24Hour(timeController.value.text),
                              day: selectedDay,
                              type: selectedType,
                              createdAt: widget.cashRecord?.id != null
                                  ? widget.cashRecord!.createdAt
                                  : Utils.convertToDbTimestamp(DateTime.now()),
                            );
                            var db = await LocalDatabase.instance.appDatabase();
                            if (widget.cashRecord?.id != null) {
                              db.rawUpdate(
                                "UPDATE $tbCashRecord SET "
                                "amount = ?, description = ?, date = ?, time = ?, day = ?, type = ? "
                                "WHERE id = ? ",
                                [
                                  record.amount,
                                  record.description,
                                  record.date,
                                  record.time,
                                  record.day,
                                  record.type,
                                  record.id,
                                ],
                              );
                            } else {
                              db.insert(tbCashRecord, record.toJson());
                            }
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Submit successful")));
                            context.pop(true);
                            //Navigator.of(context).pop(true);
                          }
                        },
                  child: Text("Submit"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void updateSelectedDayFromDate(DateTime date){
    selectedDay = date.weekday - 1;
  }

  void updateDateControllerText(DateTime date){
    dateController.text = Utils.DMYFormatter(date);
  }
}
