# List row in HyperOS

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/hyper.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/hyper.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/hyper.md) for comparing several facts of each item.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Read a message

Put rows in a `HyperListGroup`, which gives them their card. `HyperListTile.choice` shows what is chosen and opens the choice over itself, and `HyperListTile.link` does something at once.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ReadMessage extends StatefulWidget {
  const ReadMessage({super.key});
  @override
  State<ReadMessage> createState() => _ReadMessageState();
}

class _ReadMessageState extends State<ReadMessage> {
  bool read = false;
  String folder = 'Inbox';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: HyperListGroup(
        children: [
          HyperListTile(
            title: const Text('Route change'),
            subtitle: Text(read ? 'Read' : 'Unread'),
            onTap: () => setState(() => read = !read),
          ),
          // The choice opens over the row.
          HyperMenu(
            semanticLabel: 'Folder',
            entries: [
              for (final name in ['Inbox', 'Archive'])
                HyperMenuEntry(
                  label: name,
                  checked: name == folder,
                  onPressed: () => setState(() => folder = name),
                ),
            ],
            builder: (_, anchor) => HyperListTile.choice(
              title: const Text('Folder'),
              value: Text(folder),
              onTap: anchor.toggle,
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The first line of the row.
- `subtitle`: A second line in a softer grey.
- `leading`: An icon or avatar before the text.
- `trailing`: A value, icon or control at the end of the row.
- `onTap`: Called when the row is tapped. Without it the row is not a button.
- `selected`: Whether this is the chosen row.
- `enabled`: Whether the row can be used.
- `showChevron`: Whether an arrow at the end says that the row opens a page.
- `style`: The feel for this row: `press` is how dark it gets under a finger. Its text style, icons, padding and least size can change too.

API: [HyperListTile](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
