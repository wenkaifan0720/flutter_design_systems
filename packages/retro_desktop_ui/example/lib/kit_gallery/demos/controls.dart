/// What a person presses, types or picks.
library;

import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';
import 'papers_words.dart';

Widget kitControlsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Buttons, fields and choices',
  sections: [
    kitSection('The default button', children: [kitSpecimenActButton()]),
    kitSection('A line button', children: [kitSpecimenLineButton()]),
    kitSection('An icon button', children: [kitSpecimenIconButton()]),
    kitSection('A popup', children: [kitSpecimenPopup()]),
    kitSection('A text box', children: [kitSpecimenTextBox()]),
    kitSection('A key', children: [kitSpecimenKbd()]),
    kitSection('A checkbox', children: [kitSpecimenCheck()]),
    kitSection('A radio', children: [_radioExamples()]),
    kitSection('A check row', children: [kitSpecimenCheckRow()]),
    kitSection('A chip', children: [kitSpecimenChip()]),
    kitSection('A flag', children: [kitSpecimenFlag()]),
    kitSection('A priority', children: [kitSpecimenPriority()]),
    kitSection('A progress bar', children: [kitSpecimenProgress()]),
    kitSection('An etched line', children: [kitSpecimenEtch()]),
    kitSection('A disclosure', children: [kitSpecimenDisclosure()]),
    kitSection('An accordion', children: [kitSpecimenAccordion()]),
    kitSection('Choices', children: [kitSpecimenChoices()]),
    kitSection('A stepper', children: [kitSpecimenStepper()]),
    kitSection('A group box', children: [kitSpecimenGroupBox()]),
    kitSection('A checkbox group', children: [kitSpecimenCheckboxGroup()]),
    kitSection('A fieldset', children: [kitSpecimenFieldset()]),
    kitSection('Folder tabs', children: [kitSpecimenFolderTabs()]),
  ],
);

Widget kitSpecimenActButton() => kitAction(
  'Document opened',
  (press) => RetroDesktopButton(
    Text('Open it'),
    isDefaultAction: true,
    icon: const Icon(LucideIcons.play),
    onPressed: press,
  ),
);

Widget kitSpecimenLineButton() => kitAction(
  'Action completed',
  // Each size on a line of its own: buttons sharing a row show one height.
  (press) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RetroDesktopButton(Text('Snooze'), onPressed: press),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          RetroDesktopButton(
            Text('Small'),
            size: RetroDesktopButtonSize.small,
            onPressed: press,
          ),
          RetroDesktopButton(
            Text('Add'),
            icon: const Icon(LucideIcons.plus),
            size: RetroDesktopButtonSize.small,
            onPressed: press,
          ),
        ],
      ),
    ],
  ),
);

Widget kitSpecimenIconButton() => kitAction(
  'Toolbar action completed',
  // Each size on a line of its own.
  (press) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RetroDesktopIconButton(
        const Icon(LucideIcons.tag),
        semanticLabel: 'Tag',
        onPressed: press,
      ),
      const SizedBox(height: 8),
      RetroDesktopIconButton(
        const Icon(LucideIcons.plus),
        semanticLabel: 'Add',
        size: RetroDesktopButtonSize.small,
        onPressed: press,
      ),
    ],
  ),
);

Widget kitSpecimenPopup() => kitValue(
  'Pick one',
  (value, change) => RetroDesktopMenuAnchor<String>(
    items: const [
      RetroDesktopMenuItem('Documents', 'Documents'),
      RetroDesktopMenuItem('Archive', 'Archive'),
    ],
    onSelected: change,
    builder: (context, open) =>
        RetroDesktopPopupButton(Text(value), onPressed: open),
  ),
);

Widget kitSpecimenTextBox() => const KitColumn(
  gap: 8,
  children: [
    RetroDesktopTextField(
      hintText: 'Search everything',
      leading: Icon(LucideIcons.search),
      trailing: RetroDesktopKbd('Ctrl K'),
    ),
    RetroDesktopTextField(initialValue: 'What you wrote'),
    RetroDesktopTextField(hintText: 'A few lines', lines: 3),
  ],
);

Widget kitSpecimenKbd() => const RetroDesktopKbd('Ctrl K');

Widget kitSpecimenCheck() => Wrap(
  spacing: 12,
  children: [
    for (final item in [
      (true, 'Option'),
      (false, 'Option'),
      (true, 'With a label'),
    ])
      kitValue(
        item.$1,
        (value, change) => RetroDesktopCheckbox(
          value: value,
          onChanged: (next) => change(next ?? false),
          semanticLabel: item.$2,
        ),
      ),
  ],
);

/// Two radio groups with their own questions, for the example's Selection page (two alike, both "Choice: First,
/// Second", read as one demo shown twice).
Widget kitRadioSamples() => _radioExamples();

Widget _radioExamples() => Wrap(
  spacing: 24,
  runSpacing: 12,
  children: [
    kitValue(
      1,
      (value, change) => RetroDesktopRadioGroup<int>(
        labelText: 'Sort by',
        options: const [
          RetroDesktopRadio<int>(1, 'Name'),
          RetroDesktopRadio<int>(2, 'Date changed'),
        ],
        value: value,
        onChanged: change,
      ),
    ),
    kitValue(
      2,
      (value, change) => RetroDesktopRadioGroup<int>(
        labelText: 'Paper',
        options: const [
          RetroDesktopRadio<int>(1, 'A4'),
          RetroDesktopRadio<int>(2, 'Letter'),
        ],
        value: value,
        onChanged: change,
      ),
    ),
  ],
);

Widget kitSpecimenCheckRow() => kitValue(
  true,
  (value, change) => RetroDesktopCheckRow(
    label: Text('Before something is due'),
    subtitle: 'An hour ahead',
    value: value,
    onChanged: change,
  ),
);

// The small chip on a line of its own: chips sharing a row show one height.
Widget kitSpecimenChip() => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        kitValue(
          true,
          (value, change) => RetroDesktopChip(
            Text('All'),
            selected: value,
            onPressed: () => change(!value),
          ),
        ),
        kitValue(
          false,
          (value, change) => RetroDesktopChip(
            Text('first'),
            leading: const Text('#'),
            selected: value,
            onPressed: () => change(!value),
          ),
        ),
        kitAction(
          'Tag added',
          (press) => RetroDesktopChip.outlined(
            Text('Tag'),
            icon: const Icon(LucideIcons.plus),
            onPressed: press,
          ),
        ),
      ],
    ),
    const SizedBox(height: 8),
    kitValue(
      false,
      (value, change) => RetroDesktopChip(
        Text('Small'),
        size: RetroDesktopButtonSize.small,
        selected: value,
        onPressed: () => change(!value),
      ),
    ),
  ],
);

Widget kitSpecimenFlag() => const RetroDesktopFlag(Text('1 day late'));

Widget kitSpecimenPriority() => const Wrap(
  spacing: 12,
  children: [
    RetroDesktopPriority(1),
    RetroDesktopPriority(2),
    RetroDesktopPriority(3),
  ],
);

Widget kitSpecimenProgress() => Builder(
  builder: (context) => RetroDesktopLinearProgressIndicator(
    value: .4,
    label: Text(context.say('2 of 5 done')),
  ),
);

Widget kitSpecimenEtch() => const RetroDesktopDivider.etched();

Widget kitSpecimenDisclosure() => const RetroDesktopDisclosure(
  subtitle: Text('12 versions'),
  initiallyExpanded: true,
  title: Text('Versions'),
  child: Text('What it opens onto.'),
);

Widget kitSpecimenAccordion() => const RetroDesktopAccordion<String>(
  multiple: false,
  initiallyExpanded: {'cut'},
  children: [
    RetroDesktopDisclosure(
      value: 'cut',
      title: Text('Cut list'),
      subtitle: Text('18 parts'),
      child: Text('Sides, shelves and a back panel.'),
    ),
    RetroDesktopDisclosure(
      value: 'tools',
      title: Text('Tools'),
      child: Text('A saw, a square and clamps.'),
    ),
  ],
);

Widget kitSpecimenCheckboxGroup() => kitValue<Set<String>>(
  const {'Extensions'},
  (value, change) => RetroDesktopCheckboxGroup<String>(
    labelText: 'Show',
    helperText: 'In every folder window.',
    errorText: value.isEmpty ? 'Show at least one.' : null,
    options: const ['Hidden files', 'Extensions', 'Sizes'],
    labelOf: (option) => option,
    selectAllLabel: 'Everything',
    value: value,
    onChanged: change,
  ),
);

Widget kitSpecimenFieldset() => kitValue<bool>(
  true,
  (value, change) => RetroDesktopFieldset(
    labelText: 'Startup',
    helperText: 'Takes effect next time.',
    children: [
      RetroDesktopCheckRow(
        label: const Text('Sync on start'),
        value: value,
        onChanged: change,
      ),
    ],
  ),
);

Widget kitSpecimenChoices() => kitValue(
  'Every week',
  (value, change) => RetroDesktopChoices(
    options: const [
      RetroDesktopChoice('Every day', subtitle: 'At nine'),
      RetroDesktopChoice('Every week', subtitle: 'On Monday'),
      RetroDesktopChoice('Never', subtitle: 'Only when asked'),
    ],
    onChanged: change,
    value: value,
  ),
);

Widget kitSpecimenStepper() => kitValue(
  2,
  (value, change) => RetroDesktopNumberField(
    value: value,
    max: 5,
    onChanged: change,
    unit: 'a day',
    helperText: 'Up to 5',
  ),
);

Widget kitSpecimenGroupBox() => const RetroDesktopGroupBox(
  title: Text('Checklist'),
  icon: Icon(LucideIcons.listChecks),
  count: Text('2 of 4'),
  child: Text('What belongs together.'),
);

Widget kitSpecimenFolderTabs() => kitValue(
  0,
  (value, change) => RetroDesktopTabBar(
    tabs: const [Text('Today'), Text('Soon'), Text('Later')],
    onChanged: change,
    selectedIndex: value,
    counts: ['3', '4', '5'],
    child: RetroDesktopList(
      share: true,
      children: [
        RetroDesktopListTile(
          title: Text('One row'),
          subtitle: value == 0
              ? Text('Under the first tab')
              : value == 1
              ? Text('Coming soon')
              : Text('Saved for later'),
        ),
      ],
    ),
  ),
);
