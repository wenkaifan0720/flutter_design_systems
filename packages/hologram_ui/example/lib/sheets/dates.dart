import 'package:hologram_ui/hologram_ui.dart';

import 'kit.dart';

/// Row B's dates: the calendar and the date, range, time and date-time
/// pickers (`?s=dates`). Today is held at 9 December 2026, so the sheet
/// shows the same month whenever it is opened.
class DatesSheet extends StatefulWidget {
  /// The sheet.
  const DatesSheet({super.key});

  @override
  State<DatesSheet> createState() => _DatesSheetState();
}

class _DatesSheetState extends State<DatesSheet> {
  static final _today = DateTime(2026, 12, 9);
  static final _first = DateTime(2026);
  static final _last = DateTime(2027, 12, 31);

  DateTime? _day = DateTime(2026, 12, 11);
  HologramDateRange? _span = HologramDateRange(
    start: DateTime(2026, 12, 14),
    end: DateTime(2026, 12, 18),
  );
  DateTime? _due = DateTime(2026, 12, 18);
  HologramDateRange? _away;
  HologramTime? _remind = const HologramTime(hour: 9, minute: 30);
  DateTime? _report = DateTime(2026, 11);
  RawTimeRange? _quiet = const RawTimeRange(
    HologramTime(hour: 22, minute: 0),
    HologramTime(hour: 7, minute: 0),
  );
  DateTime? _starts = DateTime(2026, 12, 10, 14, 0);

  @override
  Widget build(BuildContext context) {
    final t = HologramTheme.of(context).textTheme;
    String w(String en, String ar) => say(context, en, ar);
    bool weekday(DateTime d) => d.weekday <= DateTime.friday;
    return SheetPage(
      children: [
        Text(w('Dates', 'التواريخ'), style: t.headline),
        const SizedBox(height: 20),
        SheetSection(w('Calendars', 'التقويمات'), [
          HologramCard(
            child: HologramCalendar(
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              selectedDate: _day,
              onDateChanged: (d) => setState(() => _day = d),
            ),
          ),
          HologramCard(
            child: HologramCalendar.range(
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              selectedRange: _span,
              onRangeChanged: (r) => setState(() => _span = r),
            ),
          ),
          HologramCard(
            child: HologramCalendar(
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              selectedDate: DateTime(2026, 12, 15),
              selectableDayPredicate: weekday,
              onDateChanged: (_) {},
            ),
          ),
        ]),
        SheetSection(w('Pickers', 'المنتقيات'), [
          SheetColumn([
            HologramDatePicker(
              labelText: w('Due', 'الاستحقاق'),
              value: _due,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              clearable: true,
              onChanged: (d) => setState(() => _due = d),
            ),
            HologramDateRangePicker(
              labelText: w('Away', 'الإجازة'),
              hintText: w('Pick the days', 'اختر الأيام'),
              value: _away,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              clearable: true,
              onChanged: (r) => setState(() => _away = r),
            ),
            HologramDatePicker(
              labelText: w('Report for', 'تقرير عن'),
              unit: RawCalendarUnit.month,
              value: _report,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              onChanged: (d) => setState(() => _report = d),
            ),
            HologramTimeRangePicker(
              labelText: w('Quiet hours', 'ساعات الهدوء'),
              value: _quiet,
              onChanged: (r) => setState(() => _quiet = r),
            ),
            HologramTimeField(
              labelText: w('Remind me at', 'ذكّرني في'),
              value: _remind,
              onChanged: (v) => setState(() => _remind = v),
            ),
            HologramDateTimePicker(
              labelText: w('Starts', 'يبدأ'),
              value: _starts,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              onChanged: (v) => setState(() => _starts = v),
            ),
          ]),
          SheetColumn([
            HologramDatePicker(
              labelText: w('Invoice date', 'تاريخ الفاتورة'),
              hintText: w('Pick a day', 'اختر يومًا'),
              value: null,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              required: true,
              errorText: w('Pick the invoice date', 'اختر تاريخ الفاتورة'),
              onChanged: (_) {},
            ),
            HologramDatePicker(
              labelText: w('Locked', 'مقفل'),
              value: DateTime(2026, 12, 1),
              firstDate: _first,
              lastDate: _last,
              helperText: w('Closed by the admin', 'أغلقه المسؤول'),
              onChanged: null,
            ),
            HologramTimeField(
              labelText: w('Ends', 'ينتهي'),
              value: null,
              alwaysUse24HourFormat: true,
              helperText: w('24-hour clock', 'ساعة من ٢٤ ساعة'),
              onChanged: (_) {},
            ),
          ]),
        ]),
      ],
    );
  }
}
