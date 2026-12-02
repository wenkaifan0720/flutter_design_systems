/// Typed choices, codes and longer text, with enabled and disabled states.
library;

import 'package:neumorphism_ui/neumorphism_ui.dart';

import '../kit.dart';

Widget kitEntriesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Search, codes and choices',
  sections: [
    kitSection('Search', children: [kitSpecimenSearchField()]),
    kitSection('A longer note', children: [kitSpecimenTextArea()]),
    kitSection('A code', children: [kitSpecimenCodeField()]),
    kitSection('One of a list', children: [kitSpecimenSelect()]),
    kitSection('Checks', children: [kitSpecimenCheckbox()]),
    kitSection('One choice', children: [kitSpecimenRadioGroup()]),
    kitSection('A period', children: [kitSpecimenSegmented()]),
    kitSection('A score', children: [kitSpecimenRating()]),
    kitSection('Files', children: [kitSpecimenFileDrop()]),
  ],
);
Widget kitSpecimenSearchField() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [
    NeumorphicSearchField(hintText: 'Search the shelf'),
    NeumorphicSearchField(hintText: 'Search unavailable', enabled: false),
  ],
);
Widget kitSpecimenTextArea() => const NeumorphicTextArea(
  labelText: 'A note for tomorrow',
  hintText: 'Write a few words',
  helperText: 'Only you can see this.',
);
Widget kitSpecimenCodeField() => const NeumorphicInputOtp(
  labelText: 'Verification code',
  helperText: 'Enter the six digits we sent you.',
);
Widget kitSpecimenSelect() {
  var value = 'room';
  return StatefulBuilder(
    // Alone, a select keeps to its content.
    builder: (context, setState) => Row(
      children: [
        NeumorphicSelect<String>(
          labelText: 'Space',
          value: value,
          helperText: 'Choose somewhere quiet.',
          options: const [
            NeumorphicMenuItem('room', label: Text('Reading room')),
            NeumorphicMenuItem('window', label: Text('Beside the window')),
            NeumorphicMenuItem(
              'court',
              label: Text('Courtyard'),
              enabled: false,
            ),
          ],
          onChanged: (v) => setState(() => value = v),
        ),
      ],
    ),
  );
}

Widget kitSpecimenCheckbox() {
  bool? value = true;
  return StatefulBuilder(
    builder: (context, setState) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        NeumorphicCheckRow(
          label: Text('Remember this space'),
          value: value,
          tristate: true,
          onChanged: (v) => setState(() => value = v),
        ),
        NeumorphicCheckRow(
          label: Text('Some reminders'),
          subtitle: Text('Mixed, then off on the next press'),
          value: null,
          tristate: true,
          onChanged: (_) {},
        ),
        const NeumorphicCheckRow(label: Text('Unavailable'), value: false),
        NeumorphicCheckRow(
          label: Text('Review this choice'),
          value: false,
          isError: true,
          onChanged: (_) {},
        ),
      ],
    ),
  );
}

Widget kitSpecimenRadioGroup() {
  var value = 'room';
  return StatefulBuilder(
    builder: (context, setState) => NeumorphicRadioGroup<String>(
      semanticLabel: 'Space',
      value: value,
      options: const [
        NeumorphicRadio(
          'room',
          label: Text('Reading room'),
          note: Text('Near the books'),
        ),
        NeumorphicRadio('window', label: Text('Beside the window')),
        NeumorphicRadio('court', label: Text('Courtyard'), enabled: false),
      ],
      onChanged: (v) => setState(() => value = v),
    ),
  );
}

Widget kitSpecimenSegmented() {
  var value = 'day';
  return StatefulBuilder(
    builder: (context, setState) => NeumorphicSegmentedButton<String>(
      semanticLabel: 'Period',
      value: value,
      segments: const [
        NeumorphicButtonSegment('day', label: Text('Day')),
        NeumorphicButtonSegment('week', label: Text('Week')),
        NeumorphicButtonSegment('month', label: Text('Month')),
      ],
      onChanged: (v) => setState(() => value = v),
    ),
  );
}

Widget kitSpecimenRating() {
  var stars = 4;
  return StatefulBuilder(
    builder: (context, setState) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        NeumorphicRating(
          semanticLabel: 'Your rating',
          value: stars.toDouble(),
          onChanged: (v) => setState(() => stars = v),
        ),
        const NeumorphicRating(
          semanticLabel: 'Average rating',
          value: 3.5,
          size: 18,
        ),
      ],
    ),
  );
}

Widget kitSpecimenFileDrop() {
  var files = <String>['floor-plan.pdf'];
  return StatefulBuilder(
    builder: (context, setState) => NeumorphicFileUpload(
      hint: Text('PDF or image, up to 10\u00a0MB'),
      files: files,
      onPressed: () =>
          setState(() => files = [...files, 'photo-${files.length}.jpg']),
      onRemove: (i) => setState(() => files = [...files]..removeAt(i)),
    ),
  );
}
