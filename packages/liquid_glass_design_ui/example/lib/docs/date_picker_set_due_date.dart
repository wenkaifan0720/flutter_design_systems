import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SetDueDate extends StatefulWidget {
  const SetDueDate({super.key});

  @override
  State<SetDueDate> createState() => _SetDueDateState();
}

class _SetDueDateState extends State<SetDueDate> {
  var due = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The date goes under its name where large text needs the width.
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              const Text('Due date'),
              GlassDatePicker(
                semanticLabel: 'Due date',
                firstDate: DateTime(2026, 11),
                lastDate: DateTime(2026, 12, 31),
                currentDate: DateTime(2026, 11, 12),
                value: due,
                onChanged: (next) => setState(() => due = next),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
          ),
        ],
      ),
    ),
  );
}
