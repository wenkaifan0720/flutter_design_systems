# List row: `ApplianceListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`AppliancePanel`](card.md) for an item with more content and actions of its own.
- [`ApplianceListGroup`](grouped-list.md) for rows that belong under one name.
- [`ApplianceTable`](table.md) for comparing several facts of each item.

## How it is made

`ApplianceListTile(…)`

- `required Widget title`: The title: a `Text` or any widget.
- `Widget? subtitle`: A second line under the title.
- `Widget? leading`: A widget at the start: an icon or an `ApplianceAvatar`.
- `Widget? trailing`: A widget at the end: a `Text` for a value, an `ApplianceTag`, or a control, as an `ApplianceSwitch`.
- `VoidCallback? onTap`: Called when the row is pressed; null for a row that can't be pressed.
- `bool selected = false`: Whether the row is the current one, which stays down.
- `bool? showChevron`: Whether an arrow shows at the end; null shows it when the row has an `onTap` and no `trailing`.
- `bool isDestructiveAction = false`: Whether the action destroys something; the row is then in the danger colour.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader, in place of the text.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    child: ApplianceListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
