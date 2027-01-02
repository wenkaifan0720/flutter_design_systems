import 'package:brutal_ui/brutal_ui.dart';

import '../kit.dart';

/// Pickers: the month as a table, a date and a span in a field, wheels, a
/// time and a colour; a day and a time in one field, a ruler and a dial.
Widget kitPickersDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Pickers',
  sections: const [_Pickers(), _DateTime(), _Ruler(), _Dial()],
);

class _Pickers extends StatefulWidget {
  const _Pickers();

  @override
  State<_Pickers> createState() => _PickersState();
}

class _PickersState extends State<_Pickers> {
  static final _first = DateTime(2026, 11);
  static final _last = DateTime(2027, 2, 28);
  static final _today = DateTime(2026, 11, 14);
  DateTime _day = DateTime(2026, 11, 19);
  DateTime? _when;
  DateTime _month = DateTime(2026, 11);
  RawTimeRange? _open = const RawTimeRange(
    RawTimeOfDay(hour: 19, minute: 0),
    RawTimeOfDay(hour: 2, minute: 0),
  );
  BrutalDateRange? _span = BrutalDateRange(
    start: DateTime(2026, 11, 17),
    end: DateTime(2026, 11, 22),
  );
  int _count = 2;
  BrutalTime _doors = const BrutalTime(hour: 19, minute: 30);
  Color _tint = const Color(0xFFB8F02E);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Calendar',
        note:
            'The month as a table on shared rules. The chosen day is ink; '
            'today stands heavy over a bar.',
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 360,
              child: BrutalCalendar(
                firstDate: _first,
                lastDate: _last,
                currentDate: _today,
                selectedDate: _day,
                onDateChanged: (d) => setState(() => _day = d),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: BrutalSpacing.extraLarge),
      KitSection(
        title: 'A span',
        note: 'Its ends ink, its middle lime.',
        children: [
          BrutalCalendar.range(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            selectedRange: _span,
            months: MediaQuery.sizeOf(context).width >= 600 ? 2 : 1,
            onRangeChanged: (r) => setState(() => _span = r),
          ),
        ],
      ),
      const SizedBox(height: BrutalSpacing.extraLarge),
      KitSection(
        title: 'In a field',
        note: 'A field that drops the month; a chosen day closes it.',
        children: [
          BrutalDatePicker(
            labelText: 'Date',
            value: _when,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (d) => setState(() => _when = d),
          ),
          BrutalDateRangePicker(
            labelText: 'Dates',
            value: _span,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (r) => setState(() => _span = r),
          ),
          BrutalDatePicker(
            labelText: 'Month of the report',
            unit: RawCalendarUnit.month,
            value: _month,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (d) => setState(() => _month = d),
          ),
          BrutalTimeRangePicker(
            labelText: 'Doors open',
            value: _open,
            onChanged: (r) => setState(() => _open = r),
          ),
          BrutalDatePicker(
            labelText: 'Date',
            value: DateTime(2026, 11, 21),
            firstDate: _first,
            lastDate: _last,
            onChanged: null,
          ),
        ],
      ),
      const SizedBox(height: BrutalSpacing.extraLarge),
      KitSection(
        title: 'Wheels',
        note:
            'Flat rows that scroll and snap; the chosen one heavy between '
            'two rules.',
        children: [
          Wrap(
            spacing: BrutalSpacing.large,
            runSpacing: BrutalSpacing.large,
            children: [
              BrutalWheelPicker<int>(
                items: const [1, 2, 3, 4, 5, 6, 7, 8],
                value: _count,
                labelOf: (n) => n == 1 ? '1 ticket' : '$n tickets',
                semanticLabel: 'Tickets',
                onChanged: (n) => setState(() => _count = n),
              ),
              BrutalTimePicker(
                value: _doors,
                semanticLabel: 'Doors open',
                onChanged: (t) => setState(() => _doors = t),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: BrutalSpacing.extraLarge),
      KitSection(
        title: 'Colour',
        note: 'A ruled field of colour, a hue track, the colour and its code.',
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 320,
              child: BrutalColorPicker(
                value: _tint,
                onChanged: (c) => setState(() => _tint = c),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

Widget kitSpecimenCalendar() => kitState(
  DateTime(2026, 11, 14),
  (context, day, change) => BrutalCalendar(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: day,
    onDateChanged: change,
  ),
);

Widget kitSpecimenDatePicker() => kitState<DateTime?>(
  DateTime(2026, 11, 14),
  (context, day, change) => BrutalDatePicker(
    labelText: 'Date',
    value: day,
    onChanged: change,
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
  ),
);

Widget kitSpecimenDateRangePicker() => kitState<BrutalDateRange?>(
  BrutalDateRange(start: DateTime(2026, 11, 14), end: DateTime(2026, 11, 16)),
  (context, span, change) => BrutalDateRangePicker(
    labelText: 'Dates',
    value: span,
    onChanged: change,
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
  ),
);

Widget kitSpecimenWheelPicker() => kitState(
  2,
  (context, count, change) => Center(
    child: BrutalWheelPicker<int>(
      items: const [1, 2, 3, 4, 5, 6],
      value: count,
      onChanged: change,
      labelOf: (n) => n == 1 ? '1 ticket' : '$n tickets',
      semanticLabel: 'Tickets',
    ),
  ),
);

Widget kitSpecimenTimePicker() => kitState(
  const BrutalTime(hour: 19, minute: 30),
  (context, time, change) => Center(
    child: BrutalTimePicker(
      value: time,
      onChanged: change,
      semanticLabel: 'Doors',
    ),
  ),
);

Widget kitSpecimenColorPicker() => kitState(
  const Color(0xFF3355FF),
  (context, colour, change) =>
      BrutalColorPicker(value: colour, onChanged: change),
);

class _DateTime extends StatefulWidget {
  const _DateTime();

  @override
  State<_DateTime> createState() => _DateTimeState();
}

class _DateTimeState extends State<_DateTime> {
  DateTime? _when = DateTime(2026, 11, 26, 9, 30);

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Date and time',
    note: "The date picker's field with figures to type: its calendar cell opens the month, an Enter time field, Cancel and OK on one panel.",
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: BrutalDateTimePicker(
          labelText: 'Call starts',
          helperText: 'Calls last 30 minutes.',
          errorText: _when == null ? 'Choose when the call starts.' : null,
          value: _when,
          firstDate: DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          currentDate: DateTime(2026, 11, 19),
          onChanged: (when) => setState(() => _when = when),
        ),
      ),
    ],
  );
}

class _Ruler extends StatefulWidget {
  const _Ruler();

  @override
  State<_Ruler> createState() => _RulerState();
}

class _RulerState extends State<_Ruler> {
  double _kg = 68;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Ruler',
    note: "A scale slid in a ruled field under a block in the signal colour, the value in the headline's figures over it.",
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: BrutalRulerPicker(
          value: _kg,
          min: 30,
          max: 200,
          semanticLabel: 'Weight',
          format: (kg, words) => '${words.formatDecimal(kg)} kg',
          onChanged: (kg) => setState(() => _kg = kg),
        ),
      ),
    ],
  );
}

class _Dial extends StatefulWidget {
  const _Dial();

  @override
  State<_Dial> createState() => _DialState();
}

class _DialState extends State<_Dial> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Dial',
    note: 'The slider bent round an arc: its ruled track on its hard shadow, inked to the value, and its square thumb.',
    children: [
      Center(
        child: BrutalDialPicker(
          value: _degrees,
          min: 10,
          max: 30,
          step: 0.5,
          label: 'Living room',
          format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
          onChanged: (degrees) => setState(() => _degrees = degrees),
        ),
      ),
    ],
  );
}
