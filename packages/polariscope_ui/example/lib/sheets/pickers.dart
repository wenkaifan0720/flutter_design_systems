import 'package:polariscope_ui/polariscope_ui.dart';

/// Dates, times and pickers, every state.
class PickersSheet extends StatefulWidget {
  /// The sheet.
  const PickersSheet({super.key});

  @override
  State<PickersSheet> createState() => _PickersSheetState();
}

class _PickersSheetState extends State<PickersSheet> {
  static final _today = DateTime(2026, 12, 13);
  static final _first = DateTime(2026);
  static final _last = DateTime(2027, 12, 31);

  DateTime? _day = DateTime(2026, 12, 18);
  DateTime? _due;
  DateTime? _statement = DateTime(2026, 11);
  RawTimeRange? _office = const RawTimeRange(
    PolariscopeTimeOfDay(hour: 9, minute: 0),
    PolariscopeTimeOfDay(hour: 17, minute: 30),
  );
  PolariscopeDateRange? _span = PolariscopeDateRange(
    start: DateTime(2026, 12, 8),
    end: DateTime(2026, 12, 12),
  );
  DateTime? _meet = DateTime(2026, 12, 16, 14, 30);
  PolariscopeTimeOfDay? _start = const PolariscopeTimeOfDay(
    hour: 9,
    minute: 30,
  );
  DateTime? _born = DateTime(1990, 4, 12);
  double _weight = 72;
  double _volume = 40;
  Color _color = const Color(0xFF2F6FDE);
  List<int> _duration = const [1, 30];

  Widget _group(BuildContext context, String title, List<Widget> children) {
    final t = PolariscopeTheme.of(context);
    // Each section is a traversal group: Tab walks a section's parts top
    // to bottom before the next section, not across the sheet's columns.
    return FocusTraversalGroup(
      child: SizedBox(
        width: 340,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: t.textTheme.caption.copyWith(
                letterSpacing: 1.2,
                color: t.colors.inkSoft,
              ),
            ),
            const SizedBox(height: 12),
            for (final (i, c) in children.indexed) ...[
              if (i > 0) const SizedBox(height: 14),
              c,
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Wrap(
      spacing: 40,
      runSpacing: 36,
      children: [
        _group(context, 'Calendar', [
          PolariscopeCalendar(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            selectedDate: _day,
            selectableDayPredicate: (d) => d.weekday != DateTime.sunday,
            onDateChanged: (d) => setState(() => _day = d),
          ),
        ]),
        _group(context, 'Range calendar', [
          PolariscopeCalendar.range(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            selectedRange: _span,
            onRangeChanged: (r) => setState(() => _span = r),
          ),
        ]),
        _group(context, 'Date pickers', [
          PolariscopeDatePicker(
            label: 'Due',
            hintText: 'Choose a day',
            value: _due,
            clearable: true,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (d) => setState(() => _due = d),
          ),
          PolariscopeDateRangePicker(
            label: 'Billing period',
            value: _span,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (r) => setState(() => _span = r),
          ),
          PolariscopeDatePicker(
            label: 'Statement',
            unit: RawCalendarUnit.month,
            value: _statement,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (d) => setState(() => _statement = d),
          ),
          PolariscopeTimeRangePicker(
            label: 'Office hours',
            value: _office,
            onChanged: (r) => setState(() => _office = r),
          ),
          PolariscopeDateTimePicker(
            label: 'Review meeting',
            value: _meet,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (d) => setState(() => _meet = d),
          ),
          PolariscopeDatePicker(
            label: 'Invoiced',
            value: DateTime(2026, 11, 30),
            firstDate: _first,
            lastDate: _last,
            errorText: 'After the period ends.',
            onChanged: (_) {},
          ),
          PolariscopeDatePicker(
            label: 'Locked',
            value: DateTime(2026, 11, 1),
            firstDate: _first,
            lastDate: _last,
            onChanged: null,
          ),
        ]),
        _group(context, 'Typed dates and times', [
          PolariscopeTimeField(
            label: 'Starts at',
            value: _start,
            onChanged: (t) => setState(() => _start = t),
          ),
          PolariscopeDateField(
            label: 'Date of birth',
            value: _born,
            onChanged: (d) => setState(() => _born = d),
          ),
          PolariscopeTimeField(
            label: 'Ends at',
            value: null,
            errorText: 'Give an end time.',
            onChanged: (_) {},
          ),
          const PolariscopeTimeField(
            label: 'Fixed',
            value: PolariscopeTimeOfDay(hour: 17, minute: 0),
            onChanged: null,
          ),
        ]),
        _group(context, 'Ruler and dial', [
          PolariscopeRulerPicker(
            value: _weight,
            min: 30,
            max: 160,
            step: 0.5,
            majorEvery: 10,
            semanticLabel: 'Weight',
            format: (v, _) => '${v.toStringAsFixed(1)} kg',
            onChanged: (v) => setState(() => _weight = v),
          ),
          Center(
            child: PolariscopeDialPicker(
              value: _volume,
              semanticLabel: 'Volume',
              onChanged: (v) => setState(() => _volume = v),
            ),
          ),
          const Center(
            child: PolariscopeDialPicker(value: 25, size: 120, onChanged: null),
          ),
        ]),
        _group(context, 'Colour and wheel', [
          PolariscopeColorPicker(
            value: _color,
            showAlpha: true,
            onChanged: (c) => setState(() => _color = c),
          ),
          PolariscopeWheelPicker(
            semanticLabel: 'Duration',
            selection: _duration,
            onChanged: (s) => setState(() => _duration = s),
            columns: [
              PolariscopeWheelColumn(
                itemCount: 24,
                itemLabel: (i) => '$i h',
                semanticLabel: 'Hours',
              ),
              PolariscopeWheelColumn(
                itemCount: 60,
                itemLabel: (i) => '${i.toString().padLeft(2, '0')} min',
                semanticLabel: 'Minutes',
                looping: true,
              ),
            ],
          ),
        ]),
      ],
    ),
  );
}
