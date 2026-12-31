# List row in Gloss

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/gloss.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/gloss.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/gloss.md) for comparing several facts of each item.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Read a message

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
    child: GlossListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const GlossApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Read beside the list

```dart
import 'package:gloss_ui/gloss_ui.dart';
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
                    builder: (context, row) => GlossListTile(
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
  const GlossApp(
    home: Center(child: ReadBeside()),
  ),
);
```

## Parameters

- `title`: The row's name.
- `subtitle`: A second line.
- `leading`: An icon or a `GlossAvatar` at the start.
- `trailing`: Something at the end: a switch, a button or a `GlossTag`.
- `value`: A value at the row's end.
- `onTap`: Called when pressed; null for a row that opens nothing.
- `selected`: Whether the row is the one shown beside its list.
- `showChevron`: Whether an arrow shows at the end.
- `isDestructiveAction`: Whether the row destroys something, which makes its text red.
- `enabled`: Whether it can be used.
- `semanticLabel`: What a screen reader reads in place of the row's text.
- `focusNode`: The focus node; null creates one.
- `style`: Its style, over `GlossThemeData.listTileStyle`.

API: [GlossListTile](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** A row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Rows chosen by keys.** In a `RawListSelection` of ui_core the whole list is one Tab stop, at the chosen row. Up and Down choose the next row, and a typed letter a row that starts with it. With `arrowsSelect` off they only move, and Space or Enter chooses.
- **Direction and type.** What is at the start and at the end changes sides in right-to-left text. The row grows with larger text.
