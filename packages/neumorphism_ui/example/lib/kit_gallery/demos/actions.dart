/// Groups of buttons, toggles and keys.
library;

import 'package:neumorphism_ui/neumorphism_ui.dart';

import '../kit.dart';

Widget kitActionsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Groups of buttons, toggles and keys',
  sections: kitActionsSections(),
);

List<Widget> kitActionsSections() => [
  kitSection('Buttons that act together', children: [kitSpecimenButtonGroup()]),
  kitSection('Choices that stay pressed', children: [kitSpecimenToggleGroup()]),
  kitSection(
    'One action and its alternatives',
    children: [kitSpecimenSplitButton()],
  ),
  kitSection('Keys to press', children: [kitSpecimenKbd()]),
];

Widget kitSpecimenButtonGroup() => NeumorphicButtonGroup(
  semanticLabel: 'Week',
  items: [
    NeumorphicButtonGroupItem(label: Text('Previous'), onPressed: () {}),
    NeumorphicButtonGroupItem(label: Text('Today'), onPressed: () {}),
    NeumorphicButtonGroupItem(label: Text('Next'), onPressed: () {}),
  ],
);

Widget kitSpecimenToggleGroup() => kitValue<Set<String>>(
  const {'bed'},
  (context, on, change) => NeumorphicToggleGroup<String>(
    semanticLabel: 'Rooms that dim at dusk',
    selected: on,
    onChanged: change,
    items: const [
      NeumorphicButtonSegment('bed', label: Text('Bedroom')),
      NeumorphicButtonSegment('kitchen', label: Text('Kitchen')),
      NeumorphicButtonSegment('study', label: Text('Study')),
    ],
  ),
);

Widget kitSpecimenSplitButton() => NeumorphicSplitButton(
  label: Text('Start now'),
  onPressed: () {},
  actions: [
    NeumorphicSplitAction(label: Text('Start at dusk'), onPressed: () {}),
    NeumorphicSplitAction(label: Text('Start tomorrow'), onPressed: () {}),
  ],
);

Widget kitSpecimenKbd() => const NeumorphicKbd(['Ctrl', 'K']);
