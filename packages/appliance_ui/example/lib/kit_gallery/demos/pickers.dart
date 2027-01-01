import 'dart:async';

import 'package:appliance_ui/appliance_ui.dart';

import '../kit.dart';

/// Pickers: wells that suggest, choices latched as keys, chips, the
/// calendar and the date and time pickers, a tray for a file, a colour; a
/// day and a time in one well, a tuning scale and a thermostat dial.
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
  String? _town;
  List<String> _rooms = const ['Kitchen'];
  final Set<String> _filters = {'In stock'};
  final List<String> _picked = ['Kettles', 'Teapots'];
  DateTime? _day = DateTime(2026, 11, 20);
  RawDateRange? _away;
  DateTime _month = DateTime(2026, 10);
  RawTimeRange? _quiet = const RawTimeRange(
    RawTimeOfDay(hour: 22, minute: 0),
    RawTimeOfDay(hour: 7, minute: 0),
  );
  RawTimeOfDay _time = const RawTimeOfDay(hour: 18, minute: 30);
  RawTimeOfDay _alarm = const RawTimeOfDay(hour: 7, minute: 15);
  bool _over = false;
  final _calendar = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2027, 3, 31),
    mode: RawCalendarMode.range,
    selectedRange: RawDateRange(DateTime(2026, 11, 18), DateTime(2026, 11, 24)),
    currentDate: DateTime(2026, 11, 16),
  );
  final _colour = RawColorController(const Color(0xFFEE6A26));

  // The lookups' answers wait on timers the page cancels as it leaves, as an
  // app drops its requests when their screen closes.
  final _waits = <Timer>{};

  Future<T> _answer<T>(Duration after, T Function() reply) {
    final done = Completer<T>();
    late final Timer wait;
    wait = Timer(after, () {
      _waits.remove(wait);
      try {
        done.complete(reply());
      } on Object catch (error, stack) {
        done.completeError(error, stack);
      }
    });
    _waits.add(wait);
    return done.future;
  }

  /// A slow lookup of the shops that stock a kettle, as a server answers.
  Future<Iterable<String>> _stockists(String words) => _answer(
    const Duration(milliseconds: 1200),
    () => const [
      'Leith Hardware',
      'Portobello Kitchens',
      'Musselburgh Electric',
    ].where((s) => s.toLowerCase().contains(words.toLowerCase())),
  );

  /// A lookup with no connection: it fails after a moment.
  Future<Iterable<String>> _offline(String words) => _answer(
    const Duration(milliseconds: 600),
    () => throw StateError('No connection'),
  );

  @override
  void dispose() {
    for (final wait in _waits) {
      wait.cancel();
    }
    _calendar.dispose();
    _colour.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Wells that suggest',
        note: 'Type and the plate opens; Enter takes the lit row and keeps typing.',
        children: [
          ApplianceCombobox<String>(
            labelText: 'Town',
            value: _town,
            onSelected: (t) => setState(() => _town = t),
            options: const ['Leith', 'Portobello', 'Musselburgh', 'Dalkeith'],
            helperText: 'Where we deliver',
          ),
          ApplianceTagInput<String>(
            labelText: 'Rooms',
            values: _rooms,
            onChanged: (r) => setState(() => _rooms = r),
            options: const ['Kitchen', 'Hall', 'Garden', 'Larder', 'Bathroom'],
            onCreate: (text) => text.trim().isEmpty ? null : text.trim(),
            hintText: 'Add a room',
          ),
          const ApplianceCombobox<String>(
            labelText: 'Town (off)',
            options: ['Leith'],
            enabled: false,
          ),
          ApplianceCombobox<String>(
            labelText: 'Stockist',
            helperText:
                'Looked up as you type: the plate says so while it looks',
            debounceDuration: const Duration(milliseconds: 250),
            search: _stockists,
          ),
          ApplianceCombobox<String>(
            labelText: 'Stockist (offline)',
            helperText:
                'The lookup fails: the plate says so, with a row to try again',
            search: _offline,
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Chips',
        note: 'A chip latches down with its lamp; one with a cross removes.',
        children: [
          KitRow(
            children: [
              for (final f in const ['In stock', 'On offer', 'Electric'])
                ApplianceChip(
                  Text(f),
                  selected: _filters.contains(f),
                  onSelected: (on) =>
                      setState(() => on ? _filters.add(f) : _filters.remove(f)),
                ),
            ],
          ),
          KitRow(
            children: [
              for (final p in _picked)
                ApplianceChip(
                  Text(p),
                  onDeleted: () => setState(() => _picked.remove(p)),
                ),
              const ApplianceChip(Text('Shown only')),
            ],
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Dates and times',
        note: 'Chosen days are lit keys; the days between them a trough.',
        children: [
          ApplianceDatePicker(
            labelText: 'Delivery day',
            value: _day,
            firstDate: DateTime(2026, 11, 16),
            lastDate: DateTime(2027, 2, 28),
            currentDate: DateTime(2026, 11, 16),
            selectable: (d) => d.weekday != DateTime.sunday,
            helperText: 'No deliveries on Sundays',
            onChanged: (d) => setState(() => _day = d),
          ),
          // The same day in a form's well, among text fields.
          ApplianceDateField(
            labelText: 'Delivery day (form)',
            value: _day,
            firstDate: DateTime(2026, 11, 16),
            lastDate: DateTime(2027, 2, 28),
            currentDate: DateTime(2026, 11, 16),
            selectable: (d) => d.weekday != DateTime.sunday,
            onChanged: (d) => setState(() => _day = d),
          ),
          ApplianceDateRangePicker(
            labelText: 'Away',
            value: _away,
            firstDate: DateTime(2026, 11, 16),
            lastDate: DateTime(2027, 2, 28),
            currentDate: DateTime(2026, 11, 16),
            onChanged: (r) => setState(() => _away = r),
          ),
          ApplianceDateField(
            labelText: 'Electricity bill for',
            unit: RawCalendarUnit.month,
            value: _month,
            firstDate: DateTime(2024),
            lastDate: DateTime(2026, 11, 16),
            currentDate: DateTime(2026, 11, 16),
            onChanged: (d) => setState(() => _month = d),
          ),
          ApplianceTimeRangePicker(
            labelText: 'Quiet hours',
            value: _quiet,
            onChanged: (r) => setState(() => _quiet = r),
          ),
          SizedBox(width: 308, child: ApplianceCalendar(controller: _calendar)),
          KitRow(
            children: [
              ApplianceTimePicker(
                value: _time,
                onChanged: (t) => setState(() => _time = t),
                semanticLabel: 'Delivery time',
              ),
              ApplianceTimePicker(
                value: _alarm,
                twentyFourHour: false,
                onChanged: (t) => setState(() => _alarm = t),
                semanticLabel: 'Reminder',
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'A file and a colour',
        note: 'A tray lights while a file is over it; a colour in its window.',
        children: [
          ApplianceDropZone(
            label: const Text('Drop a photo of the receipt'),
            buttonLabel: 'Choose a file',
            hint: const Text('PNG or JPG, up to 10 MB'),
            icon: const Icon(LucideIcons.imageUp),
            active: _over,
            onPressed: () => setState(() => _over = !_over),
          ),
          SizedBox(
            width: 300,
            child: ApplianceColorPicker(controller: _colour, showAlpha: true),
          ),
        ],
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
    note: 'The day and the time typed in one well; its key opens the month, an Enter time well, Cancel and OK (a sheet on a phone).',
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: ApplianceDateTimePicker(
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
    note: "A tuning scale slid in a moulded well under a signal-coloured needle, the value in the title's figures over it.",
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: ApplianceRulerPicker(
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
    note: "The slider's slot bent round as a thermostat's, lit to a round moulded cap whose index line points at the middle.",
    children: [
      Center(
        child: ApplianceDialPicker(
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
