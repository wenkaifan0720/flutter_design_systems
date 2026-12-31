# List row in Civic

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/civic.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/civic.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/civic.md) for comparing several facts of each item.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Read a message

Civic exposes the whole row as a link. Press Enter to change the message’s read status.

```dart
import 'package:civic_ui/civic_ui.dart';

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
    child: CivicListRow(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The title.
- `subtitle`: A second line under the title.
- `leading`: Something before the title, such as an icon, an avatar or a checkbox.
- `trailing`: Something after the title, such as a `CivicTag`.
- `onTap`: Called when pressed; null makes it no link.
- `showRule`: Whether it has a line below it.
- `showChevron`: Whether a row with `onTap` has an arrow or `endIcon` at its end.
- `endIcon`: The icon at the end; an arrow when null.
- `selected`: Whether its page is open beside the list.
- `semanticLabel`: The name for a screen reader; all texts of the row when null.
- `style`: Its style, over `CivicThemeData.listRowStyle`.
- `focusNode`: The focus node; null creates one.

API: [CivicListRow](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicListRow-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
