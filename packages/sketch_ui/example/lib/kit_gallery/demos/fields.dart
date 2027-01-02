import 'package:sketch_ui/sketch_ui.dart';

import '../kit.dart';

/// Text fields: a label in the hand, help, an error, a glyph, many lines.
Widget kitFieldsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Text fields',
  sections: const [_Fields(), _Dates()],
);

class _Dates extends StatefulWidget {
  const _Dates();

  @override
  State<_Dates> createState() => _DatesState();
}

class _DatesState extends State<_Dates> {
  DateTime? _month = DateTime(2026, 11);
  RawTimeRange? _hours = const RawTimeRange(
    SketchTime(hour: 20, minute: 30),
    SketchTime(hour: 22, minute: 0),
  );

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'A month and two times',
    note:
        'A month is ringed in one long line. Two times are typed in one '
        'box, or turned on its wheels.',
    gap: SketchSpacing.large,
    children: [
      SketchDatePicker(
        labelText: 'Read in',
        unit: RawCalendarUnit.month,
        value: _month,
        firstDate: DateTime(2020),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 11, 16),
        onChanged: (month) => setState(() => _month = month),
      ),
      SketchTimeRangePicker(
        labelText: 'Reading hour',
        value: _hours,
        onChanged: (hours) => setState(() => _hours = hours),
      ),
    ],
  );
}

class _Fields extends StatelessWidget {
  const _Fields();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Fields',
    note:
        'A box drawn round paper pressed in. After a key, a zigzag is '
        'scribbled under the label; an error draws the box twice in the '
        'danger ink.',
    gap: SketchSpacing.large,
    children: [
      SketchTextField(
        labelText: 'Title',
        hintText: 'The Salt Orchard',
        onChanged: (_) {},
      ),
      SketchTextField(
        labelText: 'Author',
        helperText: 'Leave it empty if you don’t know yet',
        onChanged: (_) {},
      ),
      SketchTextField(
        labelText: 'Pages',
        errorText: 'How many pages? A number above 0',
        onChanged: (_) {},
      ),
      SketchTextField(
        semanticLabel: 'Search books',
        hintText: 'Search books',
        leading: const SketchIcon(SketchIcons.search),
        onChanged: (_) {},
      ),
      SketchTextField(
        labelText: 'Note',
        hintText: 'What stayed with you?',
        maxLines: 4,
        minLines: 3,
        onChanged: (_) {},
      ),
      const SketchTextField(
        labelText: 'Shelf',
        hintText: 'Kitchen',
        enabled: false,
      ),
    ],
  );
}
