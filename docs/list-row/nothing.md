# List row in Nothing OS

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/nothing.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/nothing.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/nothing.md) for comparing several facts of each item.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Read a message

`NothingListTile.toggle` is a row with a switch. Give it `onTap` as well and a thin line stands between the two: the words open the page, the switch only switches.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
    child: NothingListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The title.
- `subtitle`: The second line.
- `leading`: What is before the title, such as an icon or a picture.
- `trailing`: What is at the end, such as a switch or a value.
- `onTap`: Called when pressed; null: it can't be pressed.
- `selected`: Whether it is the chosen one.
- `enabled`: Whether it can be used.
- `onLongPress`: Called on a long press.
- `value`: Whether its switch is on; null for a row without a switch.
- `onChanged`: Called with the new value of its switch; null disables the switch.
- `isMain`: Whether it is the switch that the page is about.

API: [NothingListTile](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
