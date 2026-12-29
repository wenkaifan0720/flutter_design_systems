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

- `title`: The first line of the row.
- `subtitle`: A second line in a softer grey.
- `leading`: An icon or avatar before the text.
- `trailing`: A value, icon or control at the end of the row.
- `onTap`: Called when the row is tapped. Without it the row is not a button.
- `selected`: Whether this is the chosen row.
- `enabled`: Whether the row can be used.
- `onLongPress`: Called when the row is held down.
- `value`: With `NothingListTile.toggle`: whether its switch is on.
- `onChanged`: With `NothingListTile.toggle`: called with the new value of the switch.
- `isMain`: With `NothingListTile.toggle`: whether it is the main switch of a page. The row is then a card in a colour of its own.

API: [NothingListTile](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingListTile-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
