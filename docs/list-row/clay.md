# List row in Claymorphism

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/clay.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/clay.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/clay.md) for comparing several facts of each item.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Read a message

```dart
import 'package:clay_ui/clay_ui.dart';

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
    child: ClayListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Read beside the list

```dart
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core/ui_core.dart';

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final name in messages.keys)
                  RawListSelectionItem<String>(
                    value: name,
                    builder: (context, row) => ClayListTile(
                      title: Text(name),
                      selected: row.selected,
                      onTap: row.press,
                      focusNode: row.focusNode,
                      showChevron: false,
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
  const ClayApp(
    home: Center(child: ReadBeside()),
  ),
);
```

## Parameters

- `title`: The title, usually a `Text`.
- `subtitle`: A second line below the title.
- `leading`: An icon, an avatar or a small picture at the start.
- `trailing`: A widget at the end, such as a switch or a button.
- `trailingText`: A value as text at the end.
- `onTap`: Called when the row is pressed; null for a row that isn't a button.
- `selected`: Whether it is the selected row, such as the one whose details are beside the list.
- `showChevron`: Whether an arrow at the end shows that the row opens something.
- `isDestructiveAction`: Whether the row destroys something.
- `enabled`: Whether it can be used.
- `semanticLabel`: The name for a screen reader; null reads the texts of the row.
- `focusNode`: The focus node; null creates one.
- `style`: The style; it overrides `ClayThemeData.listTileStyle`.

API: [ClayListTile](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** A row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Rows chosen by keys.** In a `RawListSelection` of ui_core the whole list is one Tab stop, at the chosen row. Up and Down choose the next row, and a typed letter a row that starts with it. With `arrowsSelect` off they only move, and Space or Enter chooses.
- **Direction and type.** What is at the start and at the end changes sides in right-to-left text. The row grows with larger text.
