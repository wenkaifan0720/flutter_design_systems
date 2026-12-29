# List row in Ledger

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/ledger.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/ledger.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/ledger.md) for comparing several facts of each item.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Read a message

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
    child: LedgerRow(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: The row's text, joined to its value by the dot leader.
- `leading`: A mark before the label (an icon, a monogram).
- `value`: The value at the line's end, on the leader (a LedgerAmount).
- `subtitle`: The second line's start text.
- `trailingSubtitle`: The second line's end text.
- `subtitleMonospace`: The start text in the monospace type (an account's kind and mask).
- `subtitleTone`: The colour of the second line's start text.
- `trailingSubtitleTone`: The colour of the second line's end text.
- `tag`: A tag after the title (Pending).
- `trailing`: A mark at the row's end (a chevron, a switch).
- `onTap`: Makes the whole row one link.
- `semanticLabel`: What a screen reader says when the row's text says too little.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.

API: [LedgerRow](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerRow-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
