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

## Parameters

- `title`: The row's main line.
- `subtitle`: A second line under the title.
- `leading`: A widget before the text, such as an Icon.
- `additionalInfo`: A value shown before the trailing widget.
- `trailing`: A widget at the end, such as a CupertinoListTileChevron.
- `onTap`: Called on a tap; null leaves the row inert.

API: [CupertinoListTile](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row and activate it. The entire row handles the action.
- **Screen readers.** Read the message title and its current status before and after activation.
- **Direction and type.** The title and status share a leading edge. Compare their positions in LTR and RTL at larger type.
