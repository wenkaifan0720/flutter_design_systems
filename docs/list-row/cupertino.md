# List row in Cupertino (Flutter)

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/cupertino.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/cupertino.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/cupertino.md) for comparing several facts of each item.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Read a message

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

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
    // A list tile takes the height it's given: in a column it keeps its own.
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CupertinoListTile(
          leading: Icon(
            read ? CupertinoIcons.envelope_open : CupertinoIcons.envelope,
          ),
          title: const Text('Route change'),
          subtitle: Text(read ? 'Read' : 'Unread'),
          onTap: () => setState(() => read = !read),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: ReadMessage())),
  ),
);
```

## Read beside the list

Each row of Cupertino’s list is a Tab stop of its own, and the arrow keys don’t choose one.

## Parameters

- `title`: The row's main line.
- `subtitle`: A second line under the title.
- `leading`: A widget before the text, such as an Icon.
- `additionalInfo`: A value shown before the trailing widget.
- `trailing`: A widget at the end, such as a CupertinoListTileChevron.
- `onTap`: Called on a tap; null leaves the row inert.

API: [CupertinoListTile](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** A row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Rows chosen by keys.** In a `RawListSelection` of ui_core the whole list is one Tab stop, at the chosen row. Up and Down choose the next row, and a typed letter a row that starts with it. With `arrowsSelect` off they only move, and Space or Enter chooses.
- **Direction and type.** What is at the start and at the end changes sides in right-to-left text. The row grows with larger text.
