import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// The date picker, the time field, the date-time picker, the filters, the
/// ruler, the dial and the rating.
Widget kitPickersDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Date, time and rating',
  sections: const [
    _When(),
    _DateTime(),
    _Filters(),
    _Ruler(),
    _Dial(),
    _Rating(),
  ],
);

class _When extends StatefulWidget {
  const _When();

  @override
  State<_When> createState() => _WhenState();
}

class _WhenState extends State<_When> {
  DateTime? _day = DateTime(2026, 11, 2);
  CarbonTime? _at = const CarbonTime(hour: 20, minute: 30);
  DateTime? _month = DateTime(2026, 10);
  RawTimeRange? _hours = const RawTimeRange(
    CarbonTime(hour: 9, minute: 0),
    CarbonTime(hour: 17, minute: 30),
  );

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Date picker and time',
    note: "Carbon's date picker opens its calendar under the field; the time field takes hours and minutes.",
    children: [
      CarbonDatePicker(
        labelText: 'Started on',
        value: _day,
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        clearable: true,
        onChanged: (v) => setState(() => _day = v),
      ),
      CarbonTimeField(
        labelText: 'Remind me at',
        value: _at,
        onChanged: (v) => setState(() => _at = v),
      ),
      CarbonDatePicker(
        labelText: 'Invoice month',
        unit: RawCalendarUnit.month,
        value: _month,
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        onChanged: (v) => setState(() => _month = v),
      ),
      CarbonTimeRangePicker(
        labelText: 'Opening hours',
        value: _hours,
        onChanged: (v) => setState(() => _hours = v),
      ),
    ],
  );
}

class _Filters extends StatefulWidget {
  const _Filters();

  @override
  State<_Filters> createState() => _FiltersState();
}

class _FiltersState extends State<_Filters> {
  static const _fields = <RawFilterField<Object?>>[
    RawFilterField.date('due', label: 'Due date'),
    RawFilterField.number('hours', label: 'Hours'),
    RawFilterField.yesNo('done', label: 'Done'),
  ];

  RawFilterGroup _filter = const RawFilterGroup.all([
    RawFilterCondition(
      'due',
      RawFilterOperator.before,
      RawFilterDate.weekday(DateTime.friday),
    ),
    RawFilterCondition('hours', RawFilterOperator.greaterThan, 2),
  ]);

  void _change(RawFilterGroup next) => setState(() => _filter = next);

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Filters',
    note: 'The same conditions as blocks that open, and open in a panel.',
    children: [
      CarbonFilterEditor(fields: _fields, filter: _filter, onChanged: _change),
      CarbonFilterEditor.panel(
        fields: _fields,
        filter: _filter,
        onChanged: _change,
      ),
    ],
  );
}

class _Rating extends StatefulWidget {
  const _Rating();

  @override
  State<_Rating> createState() => _RatingState();
}

class _RatingState extends State<_Rating> {
  double _stars = 4;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Rating',
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CarbonRating(
          value: _stars,
          onChanged: (v) => setState(() => _stars = v),
          semanticLabel: 'Your rating',
        ),
      ),
    ],
  );
}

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
    note: "Carbon's date picker and time input on one plane: the day and the time typed in one field, or picked and committed once with OK.",
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: CarbonDateTimePicker(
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
    note: "A scale slid under a fixed mark in a field, drawn from Carbon's slider: hairline ticks, the mark in the slider's ink.",
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: CarbonRulerPicker(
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
    note: "Carbon's slider bent round an arc: a 4 px track, the stretch to the value and the slider's thumb.",
    children: [
      Center(
        child: CarbonDialPicker(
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
