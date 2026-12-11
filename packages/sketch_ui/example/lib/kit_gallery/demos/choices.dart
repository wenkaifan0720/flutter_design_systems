import 'package:sketch_ui/sketch_ui.dart';

import '../kit.dart';

/// Checkboxes, radios, switches, segments, chips, tabs and the slider.
Widget kitChoicesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Selection',
  sections: const [_Checks(), _Group(), _Segments(), _Tabs(), _Slider()],
);

class _Group extends StatefulWidget {
  const _Group();

  @override
  State<_Group> createState() => _GroupState();
}

class _GroupState extends State<_Group> {
  Set<String> _bring = const {'Pencils'};

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'A checkbox group',
    note: 'One legend, help and error for the set; the parent box dashes while some are ticked.',
    children: [
      SketchCheckboxGroup<String>(
        labelText: 'Bring to the workshop',
        helperText: 'Choose at least one.',
        errorText: _bring.isEmpty ? 'Choose at least one thing.' : null,
        options: const ['Pencils', 'Paper', 'An eraser'],
        labelOf: (option) => option,
        selectAllLabel: 'Everything',
        value: _bring,
        onChanged: (next) => setState(() => _bring = next),
      ),
    ],
  );
}

class _Checks extends StatefulWidget {
  const _Checks();

  @override
  State<_Checks> createState() => _ChecksState();
}

class _ChecksState extends State<_Checks> {
  bool _a = true;
  bool? _b;
  bool _on = true;
  String _format = 'Paper';

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Ticks, dots and switches',
    note: 'After a key, a ring of hatching round the control; the control stays clear.',
    children: [
      KitRow(
        children: [
          SketchCheckbox(
            value: _a,
            semanticLabel: 'Read',
            onChanged: (v) => setState(() => _a = v!),
          ),
          SketchCheckbox(
            value: _b,
            tristate: true,
            semanticLabel: 'Some read',
            onChanged: (v) => setState(() => _b = v),
          ),
          SketchCheckbox(
            value: false,
            isError: true,
            semanticLabel: 'Required',
            onChanged: (_) {},
          ),
          const SketchCheckbox(
            value: true,
            semanticLabel: 'Off',
            onChanged: null,
          ),
          SketchSwitch(
            value: _on,
            semanticLabel: 'Reminder',
            onChanged: (v) => setState(() => _on = v),
          ),
          const SketchSwitch(
            value: false,
            semanticLabel: 'Off',
            onChanged: null,
          ),
        ],
      ),
      SketchRadioGroup<String>(
        semanticLabel: 'Format',
        direction: Axis.horizontal,
        options: const ['Paper', 'Ebook', 'Audio'],
        groupValue: _format,
        labelOf: (v) => v,
        onChanged: (v) => setState(() => _format = v),
      ),
    ],
  );
}

class _Segments extends StatefulWidget {
  const _Segments();

  @override
  State<_Segments> createState() => _SegmentsState();
}

class _SegmentsState extends State<_Segments> {
  String _mode = 'day';
  final _chips = <String>{'Reading'};

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Segments and chips',
    note: 'The chosen one drawn round in the ink, twice.',
    children: [
      SketchSegmentedButton<String>(
        semanticLabel: 'Theme',
        segments: const [
          SketchSegment(value: 'day', label: 'Day'),
          SketchSegment(value: 'night', label: 'Night'),
          SketchSegment(value: 'system', label: 'System'),
        ],
        selected: {_mode},
        onSelectionChanged: (s) => setState(() => _mode = s.first),
      ),
      KitRow(
        children: [
          for (final c in const ['Reading', 'To read', 'Finished', 'Paused'])
            SketchChip(
              label: Text(c),
              selected: _chips.contains(c),
              onSelected: (on) =>
                  setState(() => on ? _chips.add(c) : _chips.remove(c)),
            ),
          const SketchChip(
            label: Text('Off'),
            selected: false,
            onSelected: null,
          ),
        ],
      ),
    ],
  );
}

class _Tabs extends StatefulWidget {
  const _Tabs();

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  String _tab = 'notes';

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Tabs',
    note:
        'The chosen tab underlined twice; focus is a zigzag, never that rule.',
    children: [
      SketchTabBar<String>(
        semanticLabel: 'Book',
        tabs: const [
          SketchSegment(value: 'notes', label: 'Notes'),
          SketchSegment(value: 'quotes', label: 'Quotes'),
          SketchSegment(value: 'details', label: 'Details'),
        ],
        value: _tab,
        onChanged: (v) => setState(() => _tab = v),
      ),
    ],
  );
}

class _Slider extends StatefulWidget {
  const _Slider();

  @override
  State<_Slider> createState() => _SliderState();
}

class _SliderState extends State<_Slider> {
  double _goal = 30;
  double _speed = 0.4;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Slider',
    children: [
      SketchSlider(
        semanticLabel: 'Daily goal',
        value: _goal,
        min: 5,
        max: 90,
        divisions: 17,
        valueText: (v) => '${v.round()} minutes',
        onChanged: (v) => setState(() => _goal = v),
      ),
      SketchSlider(
        semanticLabel: 'Speed',
        value: _speed,
        onChanged: (v) => setState(() => _speed = v),
      ),
      const SketchSlider(semanticLabel: 'Off', value: 0.6, onChanged: null),
    ],
  );
}
