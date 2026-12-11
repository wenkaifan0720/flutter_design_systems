// Selection: the cut checkbox, the diamond radio, the cut switch with grip
// ticks, chips that invert, a segmented control, the tick-ruler slider and
// the segmented progress bar.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import '../kit.dart';

/// The selection page.
Widget kitChoicesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Selection',
  sections: const [_Choices()],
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
