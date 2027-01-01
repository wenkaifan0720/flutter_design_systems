import 'package:minimal_ui/minimal_ui.dart';

class MonthRange extends StatefulWidget {
  const MonthRange({super.key});
  @override
  State<MonthRange> createState() => _MonthRangeState();
}

class _MonthRangeState extends State<MonthRange> {
  // A set day for this page; an app has DateTime.now().
  static final today = DateTime(2026, 11, 12);

  RawDateRange? months;

  String shown(BuildContext context) {
    final start = months?.start;
    final end = months?.end;
    if (start == null || end == null) return 'Choose the first month';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinimalDateRangePicker(
            labelText: 'Months',
            unit: RawCalendarUnit.month,
            firstDate: DateTime(2024),
            lastDate: DateTime(2026, 12, 31),
            currentDate: today,
            value: months,
            onChanged: (next) => setState(() => months = next),
          ),
          const SizedBox(height: 12),
          Text(shown(context)),
        ],
      ),
    ),
  );
}
