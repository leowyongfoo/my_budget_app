import 'package:material_ui/material_ui.dart';

import '../amount_input_formatter.dart';

class AmountInput extends StatelessWidget {
  final TextEditingController controller;
  final bool enableEdit;
  const AmountInput({super.key, required this.controller, this.enableEdit = true});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled: enableEdit,
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
        prefixText: "RM ",
        labelText: "Amount",
      ),
      inputFormatters: [
        AmountInputFormatter()
      ],
      validator: (value) {
        if(value == null || value.isEmpty || value == "0.00") {
          return "Please enter a valid amount";
        }
        return null;
      },
    );
  }
}
