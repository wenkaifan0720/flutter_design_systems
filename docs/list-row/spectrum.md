# List row in Adobe Spectrum

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/spectrum.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/spectrum.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/spectrum.md) for comparing several facts of each item.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Read a message

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
    child: SpectrumListTile(
      title: const Text('Route change'),
      description: Text(read ? 'Read' : 'Unread'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The first line of the row.
- `description`: A second line in a softer grey.
- `leading`: An icon or avatar before the text.
- `trailing`: A value, icon or control at the end of the row.
- `onPressed`: Called when the row is tapped. Without it the row is not a button.
- `isSelected`: Whether this is the chosen row.
- `enabled`: Whether the row can be used.

API: [SpectrumListTile](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
