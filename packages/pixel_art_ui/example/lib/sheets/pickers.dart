// The M2 pickers, live: calendars, date, range, time and date-time fields,
// the wheel, the colour mosaic, the ruler and the dial.
import 'package:pixel_art_ui/pixel_art_ui.dart';

/// The pickers sheet.
class PickersSheet extends StatefulWidget {
  /// The sheet.
  const PickersSheet({super.key});

  @override
  State<PickersSheet> createState() => _PickersSheetState();
}

class _PickersSheetState extends State<PickersSheet> {
  static final _today = DateTime(2026, 12, 11);
  static final _first = DateTime(2026);
  static final _last = DateTime(2027, 12, 31);
  DateTime _day = DateTime(2026, 12, 18);
  PixelDateRange _span = PixelDateRange(
    start: DateTime(2026, 12, 7),
    end: DateTime(2026, 12, 12),
  );
  DateTime? _due = DateTime(2026, 12, 24);
  DateTime? _pass = DateTime(2026, 12);
  RawTimeRange? _open = const RawTimeRange(
    PixelTime(hour: 9, minute: 0),
    PixelTime(hour: 17, minute: 30),
  );
  PixelDateRange? _away;
  DateTime? _starts = DateTime(2026, 12, 14, 9, 30);
  PixelTime? _at = const PixelTime(hour: 20, minute: 30);
  List<int> _wheel = const [9, 30];
  Color _ink = const Color(0xFF3B5BDB);
  double _kg = 72;
  double _heat = 21;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    final c = PixelTheme.of(context).colors;
    final words = PixelTheme.of(context).textTheme;
    Widget cell(String title, Widget child, {int width = 150}) => SizedBox(
      width: grid.art(width),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: words.caption.copyWith(color: c.textMuted)),
          const PixelGapY(3),
          child,
        ],
      ),
    );
    Widget row(String title, List<Widget> cells) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: words.title.copyWith(color: c.text)),
        const PixelGapY(4),
        Wrap(spacing: grid.art(10), runSpacing: grid.art(8), children: cells),
        const PixelGapY(10),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row('Calendar', [
          cell(
            'One day',
            PixelCalendar(
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              selectedDate: _day,
              onDateChanged: (d) => setState(() => _day = d),
            ),
            width: 160,
          ),
          cell(
            'A span',
            PixelCalendar.range(
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              selectedRange: _span,
              onRangeChanged: (r) => setState(() => _span = r),
            ),
            width: 160,
          ),
        ]),
        row('Fields', [
          cell(
            'Date',
            PixelDatePicker(
              labelText: 'Due back',
              value: _due,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              clearable: true,
              onChanged: (d) => setState(() => _due = d),
            ),
          ),
          cell(
            'Range, empty',
            PixelDateRangePicker(
              labelText: 'Away',
              hintText: 'Pick the days',
              value: _away,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              onChanged: (r) => setState(() => _away = r),
            ),
          ),
          cell(
            'Month',
            PixelDatePicker(
              labelText: 'Season pass from',
              unit: RawCalendarUnit.month,
              value: _pass,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              onChanged: (d) => setState(() => _pass = d),
            ),
          ),
          cell(
            'Time range',
            PixelTimeRangePicker(
              labelText: 'Shop open',
              value: _open,
              onChanged: (r) => setState(() => _open = r),
            ),
          ),
          cell(
            'Date and time',
            PixelDateTimePicker(
              labelText: 'Starts',
              value: _starts,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              onChanged: (t) => setState(() => _starts = t),
            ),
          ),
          cell(
            'Time',
            PixelTimeField(
              labelText: 'Remind me at',
              value: _at,
              onChanged: (t) => setState(() => _at = t),
            ),
          ),
          cell(
            'Time, wrong',
            PixelTimeField(
              labelText: 'Closes at',
              value: null,
              errorText: 'Give a time',
              onChanged: (_) {},
            ),
          ),
          cell(
            'Date, off',
            PixelDatePicker(
              labelText: 'Returned',
              value: DateTime(2026, 11, 2),
              firstDate: _first,
              lastDate: _last,
              onChanged: null,
            ),
          ),
        ]),
        row('Wheel and colour', [
          cell(
            'Wheel',
            PixelWheelPicker(
              semanticLabel: 'Alarm',
              columns: [
                PixelWheelColumn(
                  itemCount: 24,
                  itemLabel: (i) => i.toString().padLeft(2, '0'),
                  semanticLabel: 'Hour',
                ),
                PixelWheelColumn(
                  itemCount: 60,
                  itemLabel: (i) => i.toString().padLeft(2, '0'),
                  semanticLabel: 'Minute',
                ),
              ],
              selection: _wheel,
              onChanged: (s) => setState(() => _wheel = s),
            ),
            width: 100,
          ),
          cell(
            'Colour',
            PixelColorPicker(
              value: _ink,
              showAlpha: true,
              onChanged: (v) => setState(() => _ink = v),
            ),
            width: 160,
          ),
        ]),
        row('Ruler and dial', [
          cell(
            'Ruler',
            PixelRulerPicker(
              value: _kg,
              min: 30,
              max: 200,
              semanticLabel: 'Weight',
              onChanged: (v) => setState(() => _kg = v),
            ),
            width: 160,
          ),
          cell(
            'Dial',
            PixelDialPicker(
              value: _heat,
              min: 10,
              max: 30,
              step: 0.5,
              semanticLabel: 'Temperature',
              onChanged: (v) => setState(() => _heat = v),
            ),
            width: 90,
          ),
          cell(
            'Dial, off',
            PixelDialPicker(
              value: 18,
              min: 10,
              max: 30,
              semanticLabel: 'Fan',
              onChanged: null,
            ),
            width: 90,
          ),
        ]),
      ],
    );
  }
}
