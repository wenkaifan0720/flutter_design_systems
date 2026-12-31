# List row in Comic

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/comic.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/comic.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/comic.md) for comparing several facts of each item.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Read a message

A screen reader reads the title. The example sets `label` as well, so that it also reads whether the message is read.

```dart
import 'package:comic_ui/comic_ui.dart';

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
    child: ComicListTile(
      title: Text('Route change'),
      semanticLabel: read ? 'Route change, read' : 'Route change, unread',
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Read beside the list

A screen reader reads the title. The example sets `label` as well, so that it also reads whether the message is read.

```dart
import 'package:comic_ui/comic_ui.dart';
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
                    builder: (context, row) => ComicListTile(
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
  const ComicApp(
    home: Center(child: ReadBeside()),
  ),
);
```

## Parameters

- `title`: The title.
- `note`: A quieter text below the subtitle.
- `leading`: Something before the title, such as an icon or an avatar.
- `trailing`: Something at the end, such as a number, a `ComicTag` or a small control.
- `action`: A button at the end, such as a `ComicButton` with one or two words.
- `onTap`: Called when pressed; null for a row that opens nothing.
- `isFirst`: Whether it is the first of a list and has no line above it.
- `semanticLabel`: The name for a screen reader, in place of the title, the subtitle and the text at the end.
- `isDestructiveAction`: Whether the action is destructive, such as deleting.
- `enabled`: Whether it can be used.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `selected`: Whether the row is the one shown beside its list.
- `subtitle`: A second line.

API: [ComicListTile](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** A row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Rows chosen by keys.** In a `RawListSelection` of ui_core the whole list is one Tab stop, at the chosen row. Up and Down choose the next row, and a typed letter a row that starts with it. With `arrowsSelect` off they only move, and Space or Enter chooses.
- **Direction and type.** What is at the start and at the end changes sides in right-to-left text. The row grows with larger text.
