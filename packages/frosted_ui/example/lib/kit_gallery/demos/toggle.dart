/// [FrostedToggleGroup]: pressed-in buttons, one or several on at once,
/// and [FrostedSplitButton]: an act with its alternatives behind a chevron.
library;

import 'package:frosted_ui/frosted_ui.dart';

import '../kit.dart';

Widget kitToggleDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  measured: true,
  title: 'Toggle',
  sections: [
    kitSection(
      'One at a time',
      children: [
        KitHeld<Set<String>>(
          const {'left'},
          (on, set) => FrostedToggleGroup<String>(
            semanticLabel: 'Alignment',
            segments: const [
              FrostedButtonSegment('left', Text('Left')),
              FrostedButtonSegment('centre', Text('Centre')),
              FrostedButtonSegment('right', Text('Right')),
            ],
            selected: on,
            onSelectionChanged: set,
          ),
        ),
      ],
    ),
    kitSection(
      'Several at once',
      children: [
        KitHeld<Set<String>>(
          const {'b'},
          (on, set) => FrostedToggleGroup<String>(
            semanticLabel: 'Text style',
            multiSelectionEnabled: true,
            emptySelectionAllowed: true,
            segments: const [
              FrostedButtonSegment('b', Text('Bold')),
              FrostedButtonSegment('i', Text('Italic')),
              FrostedButtonSegment('u', Text('Underline')),
            ],
            selected: on,
            onSelectionChanged: set,
          ),
        ),
      ],
    ),
    kitSection(
      'Inert',
      children: [
        const FrostedToggleGroup<String>(
          semanticLabel: 'View',
          segments: [
            FrostedButtonSegment('list', Text('List')),
            FrostedButtonSegment('grid', Text('Grid')),
          ],
          selected: {'list'},
          onSelectionChanged: null,
        ),
      ],
    ),
    kitSection(
      'Split button',
      children: [
        kitRow([
          FrostedSplitButton(
            label: Text('Save'),
            onPressed: () {},
            actions: [
              FrostedSplitAction(label: Text('Save as…'), onPressed: () {}),
              FrostedSplitAction(label: Text('Save all'), onPressed: () {}),
              // No onPressed: disabled.
              const FrostedSplitAction(label: Text('Export'), onPressed: null),
            ],
          ),
          FrostedSplitButton(
            label: Text('Share'),
            glass: true,
            onPressed: () {},
            actions: [
              FrostedSplitAction(label: Text('Copy link'), onPressed: () {}),
              FrostedSplitAction(
                label: Text('Invite people'),
                onPressed: () {},
              ),
            ],
          ),
        ]),
      ],
    ),
  ],
);

/// Save, and its other ways behind the arrow.
Widget kitSpecimenSplitButton() => Center(
  heightFactor: 1,
  child: FrostedSplitButton(
    label: Text('Save'),
    onPressed: () {},
    actions: [
      FrostedSplitAction(label: Text('Save as draft'), onPressed: () {}),
    ],
  ),
);

/// Money out shown, of in and out.
Widget kitSpecimenToggleGroup() => Center(
  heightFactor: 1,
  child: FrostedToggleGroup<String>(
    semanticLabel: 'Show',
    multiSelectionEnabled: true,
    segments: const [
      FrostedButtonSegment('in', Text('Money in')),
      FrostedButtonSegment('out', Text('Money out')),
    ],
    selected: const {'out'},
    onSelectionChanged: (_) {},
  ),
);
