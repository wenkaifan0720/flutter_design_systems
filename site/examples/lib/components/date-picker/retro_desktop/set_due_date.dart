import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopDatePicker(
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 12, 31),
              value: due,
              onChanged: (next) => setState(() => due = next),
            ),
            const SizedBox(height: 12),
            Text(
              'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
            ),
          ],
        ),
      ),
    ),
  );
}
