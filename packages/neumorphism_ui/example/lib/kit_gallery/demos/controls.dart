/// What a person presses, types or picks. The ones you can latch say so three ways, so they read with no shadow: a pigment mark, bold words, a pressed face.
library;

import 'package:neumorphism_ui/neumorphism_ui.dart';

import '../kit.dart';

Widget kitControlsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Buttons, latches, fields',
  sections: [
    kitSection('An icon that acts', children: [kitSpecimenIconButton()]),
    kitSection('The act', children: [kitSpecimenActButton()]),
    kitSection('A plain button', children: [kitSpecimenLineButton()]),
    kitSection('A quiet action', children: [kitSpecimenQuietButton()]),
    kitSection('A destructive action', children: [kitSpecimenDangerButton()]),
    kitSection('Button sizes and waiting', children: [kitButtonStates()]),
    kitSection('Removable chips', children: [kitRemovableChips()]),
    kitSection('A link', children: [kitSpecimenTextLink()]),
    kitSection('A round push button', children: [kitSpecimenRoundButton()]),
    kitSection('A chip', children: [kitSpecimenChip()]),
    kitSection('A latch bank', children: [kitSpecimenLatches()]),
    kitSection('A field', children: [kitSpecimenTextField()]),
    kitSection('A select', children: [kitSpecimenSelectField()]),
    kitSection('Bigger choices', children: [kitSpecimenChoices()]),
    kitSection('A stepper', children: [kitSpecimenStepper()]),
    kitSection('A switch', children: [kitSpecimenSwitch()]),
    kitSection('A switch with its words', children: [kitSpecimenSwitchRow()]),
    kitSection('A slider', children: [kitSpecimenSlider()]),
    kitSection('A progress line', children: [kitSpecimenProgress()]),
  ],
);

Widget kitSpecimenActButton() => NeumorphicButton.filled(
  icon: const Icon(NeumorphicGlyphs.power),
  onPressed: () {},
  child: Text('Turn off'),
);

Widget kitSpecimenLineButton() => NeumorphicButton(
  icon: const Icon(NeumorphicGlyphs.arrowRight),
  onPressed: () {},
  child: Text('Open'),
);

Widget kitSpecimenTextLink() =>
    NeumorphicLink(onPressed: () {}, child: Text('A link'));

Widget kitSpecimenRoundButton() => Wrap(
  spacing: 16,
  children: [
    NeumorphicRoundButton(
      const Icon(NeumorphicGlyphs.moon),
      semanticLabel: 'Off',
      onPressed: () {},
    ),
    NeumorphicRoundButton(
      const Icon(NeumorphicGlyphs.clapperboard),
      semanticLabel: 'On',
      selected: true,
      onPressed: () {},
    ),
    NeumorphicRoundButton(
      const Icon(NeumorphicGlyphs.inbox),
      semanticLabel: 'Inbox',
      badge: Text('2'),
      onPressed: () {},
    ),
  ],
);

Widget kitSpecimenChip() => Wrap(
  spacing: 10,
  runSpacing: 10,
  children: [
    const NeumorphicChip(
      label: Text('A fact'),
      icon: Icon(NeumorphicGlyphs.zap),
    ),
    const NeumorphicChip(
      label: Text('A live fact'),
      icon: Icon(NeumorphicGlyphs.shieldCheck),
      live: true,
    ),
    NeumorphicChip(label: Text('Chosen'), selected: true, onPressed: () {}),
  ],
);

Widget kitSpecimenLatches() => NeumorphicLatchGroup(
  options: const [
    NeumorphicLatch(label: Text('Run'), icon: Icon(NeumorphicGlyphs.play)),
    NeumorphicLatch(label: Text('Eco'), icon: Icon(NeumorphicGlyphs.leaf)),
    NeumorphicLatch(label: Text('Off'), icon: Icon(NeumorphicGlyphs.power)),
  ],
  value: 'Run',
  onChanged: (_) {},
);

Widget kitSpecimenTextField() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [
    NeumorphicTextField(hintText: 'A name'),
    NeumorphicTextField(hintText: 'A longer note', maxLines: 3),
  ],
);

Widget kitSpecimenSelectField() =>
    NeumorphicSelectField(value: Text('A town'), onPressed: () {});

Widget kitSpecimenChoices() => NeumorphicChoices(
  options: const [
    NeumorphicChoice(label: Text('The first'), note: Text('A small note')),
    NeumorphicChoice(label: Text('The second'), note: Text('A small note')),
  ],
  value: 'The first',
  onChanged: (_) {},
);

Widget kitSpecimenStepper() => NeumorphicNumberField(
  value: 2,
  min: 1,
  max: 12,
  unit: Text('people'),
  helperText: 'Up to 12',
  onChanged: (_) {},
);

Widget kitSpecimenSwitch() {
  var a = false, b = true;
  return StatefulBuilder(
    builder: (context, setState) => Wrap(
      spacing: 16,
      children: [
        NeumorphicSwitch(
          value: a,
          semanticLabel: 'Lights',
          onChanged: (v) => setState(() => a = v),
        ),
        NeumorphicSwitch(
          value: b,
          semanticLabel: 'Fan',
          onChanged: (v) => setState(() => b = v),
        ),
      ],
    ),
  );
}

Widget kitSpecimenSwitchRow() => NeumorphicSwitchRow(
  label: Text('Reminders'),
  subtitle: Text('On, at 09:00'),
  value: true,
  onChanged: (_) {},
);

Widget kitSpecimenSlider() =>
    NeumorphicSlider(semanticLabel: 'Level', value: .3, onChanged: (_) {});

Widget kitSpecimenProgress() => const NeumorphicProgress(
  value: .21,
  start: Text('0:25:12'),
  end: Text('1:58:00'),
);

// Each check stands at its target (the 40 touch floor), its 28 face at the start: the targets' own air and 8 between
// them set the faces 20 apart.
Widget kitSpecimenIconButton() => Wrap(
  spacing: 12,
  children: [
    NeumorphicIconButton(
      const Icon(NeumorphicGlyphs.plus),
      semanticLabel: 'Add',
      onPressed: () {},
    ),
    NeumorphicIconButton(
      const Icon(NeumorphicGlyphs.bell),
      semanticLabel: 'Notifications',
      selected: true,
      badge: Text('2'),
      onPressed: () {},
    ),
    const NeumorphicIconButton(
      Icon(NeumorphicGlyphs.lock),
      semanticLabel: 'Locked',
    ),
  ],
);

Widget kitSpecimenQuietButton() =>
    NeumorphicButton.text(onPressed: () {}, child: Text('Skip for now'));
Widget kitSpecimenDangerButton() => NeumorphicButton(
  isDestructiveAction: true,
  onPressed: () {},
  child: Text('Delete file'),
);
Widget kitButtonStates() => Wrap(
  spacing: 14,
  runSpacing: 14,
  children: [
    for (final size in NeumorphicButtonSize.values)
      NeumorphicButton(size: size, onPressed: () {}, child: Text('Save')),
    const NeumorphicButton.filled(busy: true, child: Text('Saving')),
    const NeumorphicButton(child: Text('Unavailable')),
  ],
);
Widget kitRemovableChips() => Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [
    NeumorphicChip(label: Text('Studio'), onPressed: () {}, onDeleted: () {}),
    NeumorphicChip(label: Text('Selected'), selected: true, onDeleted: () {}),
    NeumorphicChip(
      label: Text('Unavailable'),
      isEnabled: false,
      onDeleted: () {},
    ),
  ],
);
