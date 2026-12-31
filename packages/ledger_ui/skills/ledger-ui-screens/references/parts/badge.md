# Count badge: `LedgerBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`LedgerTag`](tag.md) for a word.
- [`LedgerStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`LedgerBadge(…)`

- `required Widget child`: What has the badge.
- `int? count`: The number; null shows a dot, 0 nothing.
- `bool urgent = false`: Whether it is red.
- `String semanticLabel = 'unread'`: What is counted, for a screen reader.

Has to be true: `count == null || count >= 0`.

## Its pieces

`LedgerGlyph(icon, …)`: An icon in a circle, at the start of a row or a page.

- `Widget icon`: Its icon.
- `LedgerGlyphTone tone = LedgerGlyphTone.plain`: Its colours.
- `LedgerGlyphSize size = LedgerGlyphSize.row`: Its size.

Used with it: [`LedgerButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inbox'),
        const SizedBox(height: 12),
        LedgerBadge(
          count: unread,
          child: const LedgerGlyph(Icon(LucideIcons.mail)),
        ),
        const SizedBox(height: 12),
        LedgerButton(
          Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
        ),
      ],
    ),
  );
}
```
