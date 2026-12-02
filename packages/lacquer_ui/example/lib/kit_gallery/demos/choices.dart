/// Lacquer's choices: the checkbox, the cabochon radio, the turned-knob
/// switch, chips, cartouche tags, segments and tabs, the slider and the
/// progress bar.
library;

import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The choices page.
Widget kitChoicesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Choices, sliders and progress',
  sections: const [
    KitSection(
      title: 'Checkbox, radio and switch',
      note: 'Keyboard focus inlays two lines inside each part’s own face.',
      children: [_Toggles()],
    ),
    KitSection(title: 'Chips and tags', children: [_Chips()]),
    KitSection(title: 'Segments and tabs', children: [_Segments()]),
    KitSection(title: 'Slider, progress and spinners', children: [_Values()]),
  ],
);

class _Toggles extends StatefulWidget {
  const _Toggles();

  @override
  State<_Toggles> createState() => _TogglesState();
}

class _TogglesState extends State<_Toggles> {
  bool? _a = true;
  bool? _b = false;
  String _r = 'paper';
  bool _s1 = true;
  bool _s2 = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      KitRow(
        children: [
          LacquerCheckbox(
            value: _a,
            semanticLabel: 'Finished',
            onChanged: (v) => setState(() => _a = v),
          ),
          LacquerCheckbox(
            value: _b,
            semanticLabel: 'Lent out',
            onChanged: (v) => setState(() => _b = v),
          ),
          const LacquerCheckbox(
            value: true,
            semanticLabel: 'Signed copy',
            onChanged: null,
          ),
          const LacquerCheckbox(
            value: false,
            semanticLabel: 'First edition',
            onChanged: null,
          ),
        ],
      ),
      const SizedBox(height: LacquerSpacing.regular),
      KitRow(
        children: [
          for (final v in const ['paper', 'ebook', 'audio'])
            LacquerRadio<String>(
              value: v,
              groupValue: _r,
              semanticLabel: v,
              onChanged: (x) => setState(() => _r = x),
            ),
          const LacquerRadio<String>(
            value: 'lent',
            groupValue: 'lent',
            semanticLabel: 'Lent',
            onChanged: null,
          ),
        ],
      ),
      const SizedBox(height: LacquerSpacing.regular),
      KitRow(
        children: [
          LacquerSwitch(
            value: _s1,
            semanticLabel: 'Reminder',
            onChanged: (v) => setState(() => _s1 = v),
          ),
          LacquerSwitch(
            value: _s2,
            semanticLabel: 'Public shelf',
            onChanged: (v) => setState(() => _s2 = v),
          ),
          const LacquerSwitch(
            value: true,
            semanticLabel: 'Sync',
            onChanged: null,
          ),
        ],
      ),
      const SizedBox(height: LacquerSpacing.regular),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: LacquerRadioGroup<String>(
          semanticLabel: 'Format',
          options: const ['paper', 'ebook', 'audio'],
          groupValue: _r,
          labelOf: (v) => switch (v) {
            'paper' => 'Paper',
            'ebook' => 'E-book',
            _ => 'Audiobook',
          },
          onChanged: (v) => setState(() => _r = v),
        ),
      ),
    ],
  );
}

class _Chips extends StatefulWidget {
  const _Chips();

  @override
  State<_Chips> createState() => _ChipsState();
}

class _ChipsState extends State<_Chips> {
  final _on = {'Novel'};

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LacquerChipGroup(
        children: [
          for (final k in const ['Novel', 'Mystery', 'Satire', 'Poetry'])
            LacquerChip(
              label: Text(k),
              selected: _on.contains(k),
              onSelected: (v) => setState(() => v ? _on.add(k) : _on.remove(k)),
            ),
          LacquerChip(
            label: Text('Book club'),
            icon: const Icon(LucideIcons.users),
            selected: _on.contains('club'),
            onSelected: (v) =>
                setState(() => v ? _on.add('club') : _on.remove('club')),
          ),
        ],
      ),
      const SizedBox(height: LacquerSpacing.regular),
      const Wrap(
        spacing: LacquerSpacing.small,
        runSpacing: LacquerSpacing.small,
        children: [
          LacquerTag(Text('Novel')),
          LacquerTag(Text('Reading'), tone: LacquerTone.info),
          LacquerTag(Text('Finished'), tone: LacquerTone.success),
          LacquerTag(Text('Due back'), tone: LacquerTone.warning),
          LacquerTag(Text('Overdue'), tone: LacquerTone.danger),
        ],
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
  String _view = 'shelf';
  String _tab = 'reading';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: LacquerSegmentedButton<String>(
          semanticLabel: 'View',
          segments: const [
            LacquerSegment(value: 'shelf', label: Text('Shelf')),
            LacquerSegment(value: 'list', label: Text('List')),
            LacquerSegment(value: 'grid', label: Text('Covers')),
          ],
          value: _view,
          onChanged: (v) => setState(() => _view = v),
        ),
      ),
      const SizedBox(height: LacquerSpacing.large),
      LacquerTabBar<String>(
        semanticLabel: 'Shelves',
        tabs: const [
          LacquerSegment(value: 'reading', label: Text('Reading')),
          LacquerSegment(value: 'finished', label: Text('Finished')),
          LacquerSegment(value: 'wishlist', label: Text('Wishlist')),
        ],
        value: _tab,
        onChanged: (v) => setState(() => _tab = v),
      ),
    ],
  );
}

class _Values extends StatefulWidget {
  const _Values();

  @override
  State<_Values> createState() => _ValuesState();
}

class _ValuesState extends State<_Values> {
  double _v = 0.4;
  LacquerRangeValues _pages = const LacquerRangeValues(0.2, 0.7);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LacquerSlider(
          value: _v,
          semanticLabel: 'Reading goal',
          onChanged: (v) => setState(() => _v = v),
        ),
        const LacquerSlider(
          value: 0.7,
          semanticLabel: 'Volume',
          onChanged: null,
        ),
        LacquerRangeSlider(
          values: _pages,
          startLabel: 'Shortest book',
          endLabel: 'Longest book',
          onChanged: (v) => setState(() => _pages = v),
        ),
        const SizedBox(height: LacquerSpacing.regular),
        LacquerProgressBar(value: _v, semanticLabel: 'Goal'),
        const SizedBox(height: LacquerSpacing.regular),
        const LacquerProgressBar(semanticLabel: 'Syncing'),
        const SizedBox(height: LacquerSpacing.large),
        KitRow(
          children: [
            const LacquerSpinner(),
            LacquerSpinner(value: _v, semanticLabel: 'Uploading'),
            const LacquerSpinner(size: 40),
          ],
        ),
      ],
    ),
  );
}
