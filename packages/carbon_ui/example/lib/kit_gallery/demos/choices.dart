import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// Checkboxes, radios, switches, segments, chips, tabs and the slider.
Widget kitChoicesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Selection',
  sections: const [_Checks(), _Segments(), _Tabs(), _Slider()],
);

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
    note: "Carbon's checkbox, radio button and toggle; after a key, Carbon's 2 px focus outline.",
    children: [
      KitRow(
        children: [
          CarbonCheckbox(
            value: _a,
            semanticLabel: 'Read',
            onChanged: (v) => setState(() => _a = v!),
          ),
          CarbonCheckbox(
            value: _b,
            tristate: true,
            semanticLabel: 'Some read',
            onChanged: (v) => setState(() => _b = v),
          ),
          CarbonCheckbox(
            value: false,
            isError: true,
            semanticLabel: 'Required',
            onChanged: (_) {},
          ),
          const CarbonCheckbox(
            value: true,
            semanticLabel: 'Off',
            onChanged: null,
          ),
          CarbonSwitch(
            value: _on,
            semanticLabel: 'Reminder',
            onChanged: (v) => setState(() => _on = v),
          ),
          const CarbonSwitch(
            value: false,
            semanticLabel: 'Off',
            onChanged: null,
          ),
        ],
      ),
      CarbonRadioGroup<String>(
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
    note: "Carbon's content switcher: the chosen segment on layer-selected-inverse with text-inverse.",
    children: [
      CarbonSegmentedButton<String>(
        semanticLabel: 'Theme',
        segments: const [
          CarbonSegment(value: 'day', label: 'Day'),
          CarbonSegment(value: 'night', label: 'Night'),
          CarbonSegment(value: 'system', label: 'System'),
        ],
        selected: {_mode},
        onSelectionChanged: (s) => setState(() => _mode = s.first),
      ),
      KitRow(
        children: [
          for (final c in const ['Reading', 'To read', 'Finished', 'Paused'])
            CarbonChip(
              label: Text(c),
              selected: _chips.contains(c),
              onSelected: (on) =>
                  setState(() => on ? _chips.add(c) : _chips.remove(c)),
            ),
          const CarbonChip(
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
    note: "Carbon's line tabs: the chosen one over a 2 px border-interactive, the rest over border-subtle.",
    children: [
      CarbonTabBar<String>(
        semanticLabel: 'Book',
        tabs: const [
          CarbonSegment(value: 'notes', label: 'Notes'),
          CarbonSegment(value: 'quotes', label: 'Quotes'),
          CarbonSegment(value: 'details', label: 'Details'),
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
      CarbonSlider(
        semanticLabel: 'Daily goal',
        value: _goal,
        min: 5,
        max: 90,
        divisions: 17,
        valueText: (v) => '${v.round()} minutes',
        onChanged: (v) => setState(() => _goal = v),
      ),
      CarbonSlider(
        semanticLabel: 'Speed',
        value: _speed,
        onChanged: (v) => setState(() => _speed = v),
      ),
      const CarbonSlider(semanticLabel: 'Off', value: 0.6, onChanged: null),
    ],
  );
}
