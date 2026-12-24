import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:my_budget_app/models/cash_record.dart';
import 'package:my_budget_app/local_database.dart';
import 'package:my_budget_app/models/category_enum.dart';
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
  CategoryEnum selectedCategory = CategoryEnum.foodBeverage;
  DateTime selectedDateTime = DateTime.now();

  final currentDateTime = DateTime.now();
  final formKey = GlobalKey<FormState>();
  final amtController = TextEditingController();
  final titleController = TextEditingController();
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
      titleController.text = widget.cashRecord!.title;
      descController.text = widget.cashRecord!.description;
      updateDateControllerText(DateTime.parse(widget.cashRecord!.date));
      timeController.text = Utils.convertTimeTo12Hour(widget.cashRecord!.time);
      selectedType = widget.cashRecord!.type;
      selectedDay = widget.cashRecord!.day;
      selectedCategory = CategoryEnum.values.firstWhere((e) => widget.cashRecord!.categoryId == e.id);
    } else {
      updateDateControllerText(selectedDateTime);
      timeController.text = timeFormatter.format(selectedDateTime);
      updateSelectedDayFromDate(selectedDateTime);
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    amtController.dispose();
    titleController.dispose();
    descController.dispose();
    dateController.dispose();
    timeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(
          onPressed: () async {
            if(!widget.enableEdit) return context.pop();

            final shouldPop = await showBackDialog() ?? false;
            if(shouldPop && context.mounted){
              context.pop();
            }
          },
          icon: Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
        children: [
          Form(
            key: formKey,
            child: Column(
              children: [
                AmountInput(controller: amtController, enableEdit: widget.enableEdit),
                SizedBox(height: 10.0),
                TextFormField(
                  maxLines: 1,
                  enabled: widget.enableEdit,
                  controller: titleController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                    labelText: "Title",
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter title";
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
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
                DropdownMenuFormField(
                  enabled: widget.enableEdit,
                  width: double.infinity,
                  dropdownMenuEntries: cashRecordType.entries
                      .map((e) => DropdownMenuEntry(value: e.key, label: e.value))
                      .toList(),
                  initialSelection: selectedType,
                  onSelected: (value) => selectedType = value!,
                  inputDecorationTheme: InputDecorationTheme(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                  ),
                ),
                SizedBox(height: 10.0),
                DropdownMenuFormField(
                  enabled: widget.enableEdit,
                  width: double.infinity,
                  dropdownMenuEntries: CategoryEnum.values
                      .map((e) => DropdownMenuEntry(value: e, label: e.label, trailingIcon: e.icon))
                      .toList(),
                  initialSelection: selectedCategory,
                  onSelected: (value) => selectedCategory = value!,
                  inputDecorationTheme: InputDecorationTheme(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                  ),
                ),
                SizedBox(height: 10.0),
                TextFormField(
                  maxLines: 5,
                  enabled: widget.enableEdit,
                  controller: descController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                    labelText: "Description",
                  ),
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
                          title: titleController.value.text,
                          description: descController.value.text,
                          date: Utils.YMDFormatter(selectedDateTime),
                          time: Utils.convertTimeTo24Hour(timeController.value.text),
                          day: selectedDay,
                          type: selectedType,
                          categoryId: selectedCategory.id,
                          createdAt: widget.cashRecord?.id != null
                              ? widget.cashRecord!.createdAt
                              : Utils.convertToDbTimestamp(DateTime.now()),
                          updatedAt: widget.cashRecord?.id != null
                              ? Utils.convertToDbTimestamp(DateTime.now())
                              : '',
                        );
                        var db = await LocalDatabase.instance.appDatabase();
                        if (widget.cashRecord?.id != null) {
                          db.rawUpdate(
                            "UPDATE $tbCashRecord SET "
                                "amount = ?, title = ?, description = ?, date = ?, "
                                "time = ?, day = ?, type = ?, category_id = ?, updated_at = ? "
                                "WHERE id = ? ",
                            [record.amount, record.title, record.description, record.date, record.time,
                              record.day, record.type, record.categoryId, record.updatedAt, record.id],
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
        ],
      ),
    );
  }

  Future<bool?> showBackDialog() async {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Discard changes?'),
          content: Text('You have unsaved changes. Are you sure you want to leave?'),
          actions: [
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: Text("Discard"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text("Cancel"),
            ),
          ],
        );
      },
    );
  }

  void updateSelectedDayFromDate(DateTime date){
    selectedDay = date.weekday;
  }

  void updateDateControllerText(DateTime date){
    dateController.text = Utils.DMYFormatter(date);
  }
}
