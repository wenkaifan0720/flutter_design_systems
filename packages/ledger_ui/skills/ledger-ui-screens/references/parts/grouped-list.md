# Grouped list: `LedgerSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`LedgerRow`](list-row.md) for one long list without groups.
- [`LedgerSlip`](card.md) for content that isn’t a list.
- [`LedgerHead`](section-header.md) for a name above anything else.

## How it is made

`LedgerSection(…)`

- `required Widget head`: The heading, usually a `LedgerHead`.
- `required Widget child`: What is below it.

## Its pieces

`LedgerRows(…)`: Rows with a line between them.

- `required List<Widget> children`: The rows, usually `LedgerRow`s.
- `bool divided = true`: Whether there are lines between them.

Used with it: [`LedgerHead`](section-header.md), [`LedgerRow`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ChooseChannel extends StatefulWidget {
  const ChooseChannel({super.key});
  @override
  State<ChooseChannel> createState() => _ChooseChannelState();
}

class _ChooseChannelState extends State<ChooseChannel> {
  String channel = 'Email';
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LedgerSection(
            head: const LedgerHead(Text('Delivery')),
            child: LedgerRows(
              children: [
                LedgerRow(
                  title: Text('Email'),
                  selected: channel == 'Email',
                  onTap: () => setState(() => channel = 'Email'),
                ),
                LedgerRow(
                  title: Text('Post'),
                  selected: channel == 'Post',
                  onTap: () => setState(() => channel = 'Post'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}
```
