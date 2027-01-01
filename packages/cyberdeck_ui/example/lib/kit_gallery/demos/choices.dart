// Selection: the cut checkbox, the diamond radio, the cut switch with grip
// ticks, chips that invert, a segmented control, the tick-ruler slider and
// the segmented progress bar; a day and a time in one well, a tuning scale
// and a dial.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import '../kit.dart';

/// The selection page.
Widget kitChoicesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Selection',
  sections: const [_Choices(), _DateTime(), _Ruler(), _Dial()],
);

class _Choices extends StatefulWidget {
  const _Choices();

  @override
  State<_Choices> createState() => _ChoicesState();
}

class _ChoicesState extends State<_Choices> {
  bool lent = true;
  bool? mixed;
  bool sync = true;
  bool remind = false;
  String format = 'Paper';
  String shelf = 'fiction';
  final chips = <String>{'Fiction'};
  Set<String> formats = {'Paper'};
  double goal = 24;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Checkboxes',
        children: [
          KitRow(
            children: [
              CyberdeckCheckbox(
                value: lent,
                semanticLabel: 'Lent out',
                onChanged: (v) => setState(() => lent = v!),
              ),
              CyberdeckCheckbox(
                value: mixed,
                tristate: true,
                semanticLabel: 'Some shelves',
                onChanged: (v) => setState(() => mixed = v),
              ),
              const CyberdeckCheckbox(
                value: true,
                semanticLabel: 'Off',
                onChanged: null,
              ),
            ],
          ),
          CyberdeckCheckboxListTile(
            title: const Text('Borrowed from the library'),
            value: lent,
            onChanged: (v) => setState(() => lent = v!),
          ),
        ],
      ),
      KitSection(
        title: 'Checkbox group',
        children: [
          CyberdeckCheckboxGroup<String>(
            labelText: 'Formats',
            helperText: 'Any you would read.',
            errorText: formats.isEmpty ? 'Pick at least one.' : null,
            options: const ['Paper', 'Ebook', 'Audio'],
            labelOf: (f) => f,
            selectAllLabel: 'Every format',
            value: formats,
            onChanged: (next) => setState(() => formats = next),
          ),
        ],
      ),
      KitSection(
        title: 'Radios',
        children: [
          CyberdeckRadioGroup<String>(
            options: const ['Paper', 'Ebook', 'Audio'],
            groupValue: format,
            labelOf: (f) => f,
            semanticLabel: 'Format',
            onChanged: (v) => setState(() => format = v),
          ),
        ],
      ),
      KitSection(
        title: 'Switches',
        children: [
          CyberdeckSwitchListTile(
            title: const Text('Sync to the cloud'),
            subtitle: const Text('Every 15 minutes'),
            value: sync,
            onChanged: (v) => setState(() => sync = v),
          ),
          CyberdeckSwitchListTile(
            title: const Text('Reading reminders'),
            value: remind,
            onChanged: (v) => setState(() => remind = v),
          ),
        ],
      ),
      KitSection(
        title: 'Chips',
        children: [
          KitRow(
            children: [
              for (final c in const ['Fiction', 'Essays', 'Poetry', 'Science'])
                CyberdeckChip(
                  label: Text(c),
                  selected: chips.contains(c),
                  onSelected: (on) =>
                      setState(() => on ? chips.add(c) : chips.remove(c)),
                ),
            ],
          ),
        ],
      ),
      KitSection(
        title: 'Segmented',
        children: [
          CyberdeckSegmentedButton<String>(
            segments: const [
              CyberdeckSegment(value: 'fiction', label: Text('Fiction')),
              CyberdeckSegment(value: 'essays', label: Text('Essays')),
              CyberdeckSegment(value: 'poetry', label: Text('Poetry')),
            ],
            value: shelf,
            semanticLabel: 'Shelf',
            onChanged: (v) => setState(() => shelf = v),
          ),
        ],
      ),
      KitSection(
        title: 'Slider and progress',
        children: [
          Text(
            'Yearly goal: ${goal.round()} books',
            style: context.cyberdeckTheme.textTheme.secondary,
          ),
          CyberdeckSlider(
            value: goal,
            min: 0,
            max: 60,
            divisions: 60,
            semanticLabel: 'Yearly goal',
            onChanged: (v) => setState(() => goal = v),
          ),
          const CyberdeckProgressBar(value: 0.62, semanticLabel: 'Read'),
          const CyberdeckProgressBar(value: 0.18, semanticLabel: 'Read'),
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
  DateTime? _month = DateTime(2026, 10);
  RawTimeRange? _watch = const RawTimeRange(
    RawTimeOfDay(hour: 22, minute: 0),
    RawTimeOfDay(hour: 6, minute: 0),
  );

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Date and time',
    note: 'The day and the time typed in one cut well; its key opens the month, an Enter time well, Cancel and OK on a panel.',
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: CyberdeckDateTimePicker(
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
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: CyberdeckDatePicker(
          labelText: 'Log of',
          unit: RawCalendarUnit.month,
          value: _month,
          firstDate: DateTime(2024),
          lastDate: DateTime(2027, 12, 31),
          currentDate: DateTime(2026, 11, 19),
          onChanged: (month) => setState(() => _month = month),
        ),
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: CyberdeckTimeRangePicker(
          labelText: 'On watch',
          value: _watch,
          onChanged: (watch) => setState(() => _watch = watch),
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
    note: "A scale slid in a cut well under the fill ink's needle, capped with the slider's diamond; vernier ticks and mono figures.",
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: CyberdeckRulerPicker(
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
    note: "The slider's rail bent round, vernier ticks outside it, the fill ink to the diamond thumb.",
    children: [
      Center(
        child: CyberdeckDialPicker(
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
