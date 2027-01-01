import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class MonthRange extends StatefulWidget {
  const MonthRange({super.key});
  @override
  State<MonthRange> createState() => _MonthRangeState();
}

class _MonthRangeState extends State<MonthRange> {
  final months = RawCalendarController(
    unit: RawCalendarUnit.month,
    firstDate: DateTime(2024),
    lastDate: DateTime(2026, 12, 31),
    // A set day for this page; an app leaves it out.
    currentDate: DateTime(2026, 11, 12),
    mode: RawCalendarMode.range,
  );
  @override
  void dispose() {
    months.dispose();
    super.dispose();
  }

  String shown(BuildContext context) {
    final start = months.selectedRange?.start;
    final end = months.selectedRange?.end;
    if (start == null || end == null) return 'Choose the first month';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2DateRangePicker(controller: months, months: 1),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: months,
            builder: (context, _) => Text(shown(context)),
          ),
        ],
      ),
    ),
  );
}
