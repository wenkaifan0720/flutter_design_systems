# List row in Liquid Glass

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/liquid_glass.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/liquid_glass.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/liquid_glass.md) for comparing several facts of each item.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read a message

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadMessage extends StatefulWidget {
  const ReadMessage({super.key});

  @override
  State<ReadMessage> createState() => _ReadMessageState();
}

class _ReadMessageState extends State<ReadMessage> {
  bool read = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 110,
      child: GlassList(
        children: [
          GlassListSection(
            children: [
              GlassListRow(
                title: const Text('Route change'),
                subtitle: Text(read ? 'Read' : 'Unread'),
                accessory: GlassRowAccessory.chevron,
                onTap: () => setState(() => read = !read),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Read beside the list

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadBeside extends StatefulWidget {
  const ReadBeside({super.key});
  @override
  State<ReadBeside> createState() => _ReadBesideState();
}

class _ReadBesideState extends State<ReadBeside> {
  static const messages = {
    'Ada': 'The route has changed.',
    'Ben': 'Lunch at one?',
    'Mia': 'The photos are ready.',
  };
  String sender = 'Ada';
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: RawListSelection<String>(
            values: [...messages.keys],
            selected: {sender},
            onChanged: (chosen) => setState(() => sender = chosen.single),
            labelOf: (name) => name,
            child: GlassListSection(
              children: [
                for (final name in messages.keys)
                  RawListSelectionItem<String>(
                    value: name,
                    builder: (context, row) => GlassListRow(
                      title: Text(name),
                      selected: row.selected,
                      onTap: row.press,
                      focusNode: row.focusNode,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(child: Text(messages[sender]!)),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ReadBeside()),
  ),
);
```

## Jump to a letter

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class JumpToLetter extends StatelessWidget {
  const JumpToLetter({super.key});

  static const people = {
    'A': ['Ada', 'Amir', 'Anna'],
    'B': ['Ben', 'Bo'],
    'C': ['Carla', 'Chen', 'Cleo'],
    'E': ['Elif', 'Emma'],
    'J': ['Jan', 'Jonas', 'Jun'],
    'L': ['Lena', 'Luis'],
    'M': ['Marta', 'Mia', 'Milo'],
    'S': ['Sam', 'Sofia'],
    'T': ['Tariq', 'Tom'],
    'Y': ['Yara', 'Yuki'],
  };

  // The index is for a finger: with a Mac's sizes a list has none.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.mobile,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SizedBox(
        height: 380,
        child: GlassList(
          children: [
            for (final MapEntry(key: letter, value: names) in people.entries)
              GlassListSection(
                indexLabel: letter,
                header: Text(letter),
                children: [
                  for (final name in names) GlassListRow(title: Text(name)),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: JumpToLetter()),
  ),
);
```

## Choose several rows

`RawListSelection` and `RawListSelectionItem` come with the package. Your code keeps which rows are chosen and whether they are being edited. Without `onEditingChanged` two fingers scroll the list as one does.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseMessages extends StatefulWidget {
  const ChooseMessages({super.key});

  @override
  State<ChooseMessages> createState() => _ChooseMessagesState();
}

class _ChooseMessagesState extends State<ChooseMessages> {
  static const messages = [
    ('Ada', 'The keys are with the neighbour'),
    ('Ben', 'Lunch on Friday?'),
    ('Carla', 'Photos from the lake'),
    ('Elif', 'The train leaves at 8:10'),
    ('Jonas', 'Your parcel is here'),
    ('Mia', 'Thank you for the book'),
    ('Tom', 'Notes of the meeting'),
  ];
  Set<String> chosen = {};
  bool editing = false;

  void edit(bool on) => setState(() {
    editing = on;
    chosen = {};
  });

  // As on a phone. A finger and the mouse both draw along the circles.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.mobile,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SizedBox(
        height: 380,
        child: RawListSelection<String>(
          values: [for (final (name, _) in messages) name],
          selected: chosen,
          multiple: true,
          editing: editing,
          // Two fingers on the rows begin it as well.
          onEditingChanged: edit,
          onChanged: (now) => setState(() => chosen = now),
          child: GlassBarRoom(
            bar: GlassNavigationBar(
              title: Text(editing ? '${chosen.length} chosen' : 'Messages'),
              trailing: [
                GlassButtonGroup(
                  items: [
                    GlassBarItem(
                      label: Text(editing ? 'Done' : 'Edit'),
                      onPressed: () => edit(!editing),
                    ),
                  ],
                ),
              ],
            ),
            builder: (context, top) => GlassList(
              padding: EdgeInsets.only(top: top, bottom: 20),
              children: [
                GlassListSection(
                  children: [
                    for (final (name, words) in messages)
                      RawListSelectionItem<String>(
                        value: name,
                        builder: (context, row) => GlassListRow(
                          title: Text(name),
                          subtitle: Text(words),
                          focusNode: row.focusNode,
                          onTap: row.editing ? row.press : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ChooseMessages()),
  ),
);
```

## Parameters

- `title`: What the row is.
- `subtitle`: More about it, under the title in smaller grey words.
- `leading`: A picture before the text.
- `additionalInfo`: More about it at the end in grey, such as a setting's value (under the title at the accessibility text sizes), as CupertinoListTile's additionalInfo.
- `badge`: A count or a short word at the end in grey, as SwiftUI's `.badge` on a list row: unlike `additionalInfo` it stays on the title's line at the accessibility text sizes too, and goes under the title only where one of the title's words would break in two beside it.
- `trailing`: A control at the end, before the `accessory`.
- `accessory`: A chevron or a checkmark at the end.
- `role`: The colour of the title: that of text, the accent colour for an action, or red for one that removes something.
- `onTap`: Called when the row is tapped; the row is a button when it is set.
- `enabled`: Whether it can be used: at half its strength when not, as Apple's.
- `semanticLabel`: What a screen reader reads instead of the text.
- `focusNode`: Its focus, while `onTap` is set.

API: [GlassListRow](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassListRow-class.html)

## Parameters of GlassListSection

- `indexLabel`: Its letter in the index at the side of the `GlassList` that has it among its `GlassList.children`: 'A', or a few letters such as 'Jan'.

API: [GlassListSection](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassListSection-class.html)

## Parameters of GlassListIndex

- `child`: The scroll view.
- `padding`: The room at the top and the bottom of `child` that bars take, which the letters keep clear of: what the list itself leaves there.

API: [GlassListIndex](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassListIndex-class.html)

## Shared behaviour

- **Keyboard and focus.** A row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Rows chosen by keys.** In a `RawListSelection` of ui_core the whole list is one Tab stop, at the chosen row. Up and Down choose the next row, and a typed letter a row that starts with it. With `arrowsSelect` off they only move, and Space or Enter chooses.
- **Direction and type.** What is at the start and at the end changes sides in right-to-left text. The row grows with larger text.
