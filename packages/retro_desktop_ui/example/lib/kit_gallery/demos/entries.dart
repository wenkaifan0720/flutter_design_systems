/// The rest of the desktop's entry controls, with working controlled values.
library;

import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../kit.dart';

Widget kitEntriesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Search, selection and dates',
  sections: [
    kitSection('Search', children: [kitSpecimenSearchField()]),
    kitSection('A code field', children: [kitSpecimenCodeField()]),
    kitSection('A select menu', children: [kitSpecimenSelect()]),
    kitSection(
      'Switches',
      children: [kitSpecimenSwitch(), kitSpecimenSwitchRow()],
    ),
    kitSection('Radio group', children: [kitSpecimenRadioGroup()]),
    kitSection('Segments', children: [kitSpecimenSegmentedButton()]),
    kitSection('Slider', children: [kitSpecimenSlider()]),
    kitSection('Calendar', children: [kitSpecimenDatePicker()]),
    kitSection(
      'Time',
      children: [kitSpecimenTimeField(), kitSpecimenTimePicker()],
    ),
  ],
);
Widget kitSpecimenSearchField() => const RetroDesktopSearchField(
  hintText: 'Search documents',
  name: 'Search documents',
);
Widget kitSpecimenCodeField() => const RetroDesktopInputOtp(
  labelText: 'Verification code',
  helperText: 'Enter the six digits from your message.',
);
Widget kitSpecimenSelect() => kitValue(
  'local',
  (value, change) => kitAlone(
    RetroDesktopSelect<String>(
      labelText: 'Destination',
      value: value,
      onChanged: change,
      options: const [
        RetroDesktopOption('local', 'This computer'),
        RetroDesktopOption('server', 'File server'),
        RetroDesktopOption('off', 'Unavailable', enabled: false),
      ],
    ),
  ),
);
Widget kitSpecimenSwitch() => kitValue(
  false,
  (value, change) => RetroDesktopSwitch(
    value: value,
    semanticLabel: 'Synchronize',
    onChanged: change,
  ),
);
Widget kitSpecimenSwitchRow() => kitValue(
  true,
  (value, change) => RetroDesktopSwitchRow(
    label: Text('Keep a local copy'),
    subtitle: 'Available when you are offline',
    value: value,
    onChanged: change,
  ),
);
Widget kitSpecimenRadioGroup() => kitValue(
  'ask',
  (value, change) => RetroDesktopRadioGroup<String>(
    labelText: 'When a file exists',
    value: value,
    onChanged: change,
    options: const [
      RetroDesktopRadio('ask', 'Ask every time'),
      RetroDesktopRadio('keep', 'Keep both files'),
      RetroDesktopRadio('replace', 'Replace the older file'),
    ],
  ),
);
Widget kitSpecimenSegmentedButton() => kitValue(
  'list',
  (value, change) => RetroDesktopSegmentedButton<String>(
    label: Text('View'),
    value: value,
    onChanged: change,
    segments: const [
      RetroDesktopButtonSegment('list', 'List'),
      RetroDesktopButtonSegment('grid', 'Grid'),
    ],
  ),
);
Widget kitSpecimenSlider() => kitValue(
  .4,
  (value, change) => RetroDesktopSlider(
    label: Text('Volume'),
    value: value,
    divisions: 10,
    onChanged: change,
  ),
);
Widget kitSpecimenDatePicker() => kitValue(
  DateTime(2026, 6, 10),
  (value, change) => RetroDesktopDatePicker(
    value: value,
    onChanged: change,
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
  ),
);
Widget kitSpecimenTimeField() => kitValue(
  const RetroDesktopTime(9, 30),
  (value, change) => RetroDesktopTimeField(
    labelText: 'Reminder',
    value: value,
    onChanged: change,
  ),
);
Widget kitSpecimenTimePicker() => kitValue(
  const RetroDesktopTime(15, 45),
  (value, change) => RetroDesktopTimePicker(value: value, onChanged: change),
);
