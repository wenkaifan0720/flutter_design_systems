# List row: `GlassListRow`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`GlassCard`](card.md) for an item with more content and actions of its own.
- [`GlassListSection`](grouped-list.md) for rows that belong under one name.
- [`GlassTable`](table.md) for comparing several facts of each item.

## How it is made

`GlassListRow(…)`

- `Widget? leading`: A picture before the text.
- `required Widget title`: What the row is.
- `Widget? subtitle`: More about it, under the title in smaller grey words.
- `Widget? additionalInfo`: More about it at the end in grey, such as a setting's value (under the title at the accessibility text sizes), as CupertinoListTile's additionalInfo.
- `Widget? badge`: A count or a short word at the end in grey, as SwiftUI's `.badge` on a list row: unlike `additionalInfo` it stays on the title's line at the accessibility text sizes too, and goes under the title only where one of the title's words would break in two beside it.
- `Widget? trailing`: A control at the end, before the `accessory`.
- `GlassRowAccessory accessory = GlassRowAccessory.none`: A chevron or a checkmark at the end.
- `GlassRowRole role = GlassRowRole.plain`: The colour of the title: that of text, the accent colour for an action, or red for one that removes something.
- `VoidCallback? onTap`: Called when the row is tapped; the row is a button when it is set.
- `bool selected = false`: Whether it is the list's choice, whose page shows beside it: in the accent with white words while its column is the one in use (`GlassSplitView.activeOf`), grey while another is, and no separator beside it.
- `bool enabled = true`: Whether it can be used: at half its strength when not, as Apple's.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `FocusNode? focusNode`: Its focus, while `onTap` is set.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassDevice`: `mobile`, `desktop`

`GlassRowRole`: `plain`, `action`, `destructive`

Used with it: [`GlassBarItem`](bars.md), [`GlassBarRoom`](app-and-page.md), [`GlassButtonGroup`](button-group.md), [`GlassDeviceScope`](app-and-page.md), [`GlassList`](app-and-page.md), [`GlassListSection`](grouped-list.md), [`GlassNavigationBar`](app-bar.md), [`GlassRowAccessory`](rows-and-forms.md).

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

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
```

## Read beside the list

Choose a sender to read the message beside the list. With the keyboard, Tab goes to the chosen row, and Up, Down or the first letter of a name chooses another.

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
```

## Jump to a letter

Press a letter at the side, or slide a finger or the mouse along them: the list shows each letter’s names at once.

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
```

## Choose several rows

Press Edit, then draw along the circles with a finger or the mouse: each row they come to is chosen, and drawing back lets it go. A press turns one row over. On a touchscreen two fingers on the rows begin it without Edit. Done puts the circles away.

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
```
