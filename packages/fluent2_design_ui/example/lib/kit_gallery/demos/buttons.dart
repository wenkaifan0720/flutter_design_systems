/// Fluent 2's buttons by its spec: the five appearances (secondary,
/// primary, outline, subtle, transparent) at its three sizes, the shapes,
/// a glyph before or after, the icon button (with a selected and a badged
/// cut), the toggle button, the compound button with its second line, the
/// menu button with its chevron and the split button, each disabled too,
/// and the danger button for an act that loses something.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

Widget kitButtonsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Buttons',
  sections: [
    kitSection('Appearances', children: [kitSpecimenButtonAppearances()]),
    kitSection('Sizes', children: [kitSpecimenButtonSizes()]),
    kitSection(
      'Shapes',
      children: [
        kitRow([
          for (final shape in Fluent2ButtonShape.values)
            Fluent2Button(
              shape: shape,
              onPressed: () {},
              child: Text(kitSay(shape)),
            ),
        ]),
      ],
    ),
    kitSection(
      'With a glyph',
      children: [
        kitRow([
          Fluent2Button(
            icon: Fluent2Icon(Fluent2Icons.calendarAdd),
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: () {},
            child: Text('New meeting'),
          ),
          Fluent2Button(
            icon: Fluent2Icon(Fluent2Icons.arrowUpload),
            onPressed: () {},
            child: Text('Upload'),
          ),
          Fluent2Button(
            icon: Fluent2Icon(Fluent2Icons.chevronRight),
            iconPosition: Fluent2IconPosition.after,
            appearance: Fluent2ButtonAppearance.subtle,
            onPressed: () {},
            child: Text('Next'),
          ),
        ]),
      ],
    ),
    kitSection('Disabled', children: [kitSpecimenButtonDisabled()]),
    kitSection(
      'Danger',
      children: [
        kitRow([
          Fluent2Button(
            icon: Fluent2Icon(Fluent2Icons.delete),
            appearance: Fluent2ButtonAppearance.primary,
            danger: true,
            onPressed: () {},
            child: Text('Delete'),
          ),
          Fluent2Button(danger: true, onPressed: () {}, child: Text('Discard')),
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.subtle,
            danger: true,
            onPressed: () {},
            child: Text('Remove'),
          ),
        ]),
      ],
    ),
    kitSection('Icon buttons', children: [kitSpecimenIconButtons()]),
    kitSection('Toggle buttons', children: [const _Toggles()]),
    kitSection('Compound', children: [kitSpecimenCompoundButton()]),
    kitSection('Menu and split', children: [kitSpecimenMenuSplit()]),
    kitSection(
      'Full width',
      children: [
        Fluent2Button(
          appearance: Fluent2ButtonAppearance.primary,
          size: Fluent2ButtonSize.large,
          expand: true,
          onPressed: () {},
          child: Text('Join meeting'),
        ),
      ],
    ),
  ],
);

class _Toggles extends StatefulWidget {
  const _Toggles();

  @override
  State<_Toggles> createState() => _TogglesState();
}

class _TogglesState extends State<_Toggles> {
  bool _mic = true;
  bool _camera = false;
  bool _pinned = true;

  @override
  Widget build(BuildContext context) => kitRow([
    Fluent2ToggleButton(
      value: _mic,
      icon: Fluent2Icon(Fluent2Icons.mic),
      checkedIcon: Fluent2Icon(Fluent2Icons.micFilled),
      onChanged: (v) => setState(() => _mic = v),
      child: Text('Mic'),
    ),
    Fluent2ToggleButton(
      value: _camera,
      icon: Fluent2Icon(Fluent2Icons.video),
      checkedIcon: Fluent2Icon(Fluent2Icons.videoFilled),
      onChanged: (v) => setState(() => _camera = v),
      child: Text('Camera'),
    ),
    Fluent2ToggleButton(
      value: _pinned,
      appearance: Fluent2ButtonAppearance.subtle,
      icon: Fluent2Icon(Fluent2Icons.pin),
      checkedIcon: Fluent2Icon(Fluent2Icons.pinFilled),
      onChanged: (v) => setState(() => _pinned = v),
      child: Text('Pinned'),
    ),
  ]);
}

// --- Specimens --------------------------------------------------------------
// One builder per specimen in metadata.yaml. The stage (kitSpecimenStage)
// styles them; a builder never names a style.

Widget kitSpecimenButtonAppearances() => kitRow([
  for (final appearance in Fluent2ButtonAppearance.values)
    Fluent2Button(
      appearance: appearance,
      icon: Fluent2Icon(Fluent2Icons.calendarLtr),
      onPressed: () {},
      child: Text(switch (appearance) {
        Fluent2ButtonAppearance.primary => 'Primary',
        Fluent2ButtonAppearance.secondary => 'Secondary',
        Fluent2ButtonAppearance.outline => 'Outline',
        Fluent2ButtonAppearance.subtle => 'Subtle',
        Fluent2ButtonAppearance.transparent => 'Transparent',
      }),
    ),
]);

Widget kitSpecimenButtonSizes() => kitRow([
  for (final size in Fluent2ButtonSize.values)
    Fluent2Button(
      size: size,
      appearance: Fluent2ButtonAppearance.primary,
      onPressed: () {},
      child: Text(switch (size) {
        Fluent2ButtonSize.small => 'Small',
        Fluent2ButtonSize.medium => 'Medium',
        Fluent2ButtonSize.large => 'Large',
      }),
    ),
  for (final size in Fluent2ButtonSize.values)
    Fluent2Button(
      size: size,
      onPressed: () {},
      child: Text(switch (size) {
        Fluent2ButtonSize.small => 'Small',
        Fluent2ButtonSize.medium => 'Medium',
        Fluent2ButtonSize.large => 'Large',
      }),
    ),
]);

Widget kitSpecimenButtonDisabled() => kitRow([
  for (final appearance in const [
    Fluent2ButtonAppearance.primary,
    Fluent2ButtonAppearance.secondary,
    Fluent2ButtonAppearance.subtle,
  ])
    Fluent2Button(
      appearance: appearance,
      icon: Fluent2Icon(Fluent2Icons.send),
      onPressed: null,
      child: Text('Send'),
    ),
]);

Widget kitSpecimenIconButtons() => kitRow([
  Fluent2IconButton(
    Fluent2Icon(Fluent2Icons.edit),
    semanticLabel: 'Edit',
    onPressed: () {},
  ),
  Fluent2IconButton(
    Fluent2Icon(Fluent2Icons.share),
    semanticLabel: 'Share',
    appearance: Fluent2ButtonAppearance.secondary,
    onPressed: () {},
  ),
  Fluent2IconButton(
    Fluent2Icon(Fluent2Icons.add),
    semanticLabel: 'New',
    appearance: Fluent2ButtonAppearance.primary,
    shape: Fluent2ButtonShape.circular,
    onPressed: () {},
  ),
  Fluent2IconButton(
    Fluent2Icon(Fluent2Icons.star),
    semanticLabel: 'Favourite',
    selected: true,
    filled: Fluent2Icon(Fluent2Icons.starFilled),
    onPressed: () {},
  ),
  Fluent2IconButton(
    Fluent2Icon(Fluent2Icons.moreHorizontal),
    semanticLabel: 'More',
    size: Fluent2ButtonSize.small,
    onPressed: () {},
  ),
]);

Widget kitSpecimenCompoundButton() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: Fluent2Spacing.s,
  children: [
    Fluent2CompoundButton(
      secondary: Text('Schedule a video call'),
      icon: Fluent2Icon(Fluent2Icons.calendarAdd),
      appearance: Fluent2ButtonAppearance.primary,
      onPressed: () {},
      child: Text('New meeting'),
    ),
    Fluent2CompoundButton(
      secondary: Text('From Northwind Files'),
      icon: Fluent2Icon(Fluent2Icons.documentText),
      onPressed: () {},
      child: Text('Share a file'),
    ),
  ],
);

Widget kitSpecimenMenuSplit() => kitRow([
  Fluent2MenuButton(
    icon: Fluent2Icon(Fluent2Icons.arrowSort),
    onPressed: () {},
    child: Text('Sort'),
  ),
  Fluent2MenuButton(
    appearance: Fluent2ButtonAppearance.primary,
    onPressed: () {},
    child: Text('New'),
  ),
  Fluent2SplitButton(
    icon: Fluent2Icon(Fluent2Icons.arrowReply),
    onPressed: () {},
    actions: [
      Fluent2SplitAction('Reply all', onPressed: () {}),
      Fluent2SplitAction('Forward', onPressed: () {}),
    ],
    child: Text('Reply'),
  ),
  Fluent2SplitButton(
    appearance: Fluent2ButtonAppearance.primary,
    onPressed: () {},
    actions: [
      Fluent2SplitAction('Schedule send', onPressed: () {}),
      Fluent2SplitAction('Save as draft', onPressed: () {}),
    ],
    child: Text('Send'),
  ),
  Fluent2SplitButton(
    icon: Fluent2Icon(Fluent2Icons.textBulletListLtr),
    selected: true,
    onPressed: () {},
    actions: [Fluent2SplitAction('Tasks', onPressed: () {})],
    child: Text('Bullets'),
  ),
]);
