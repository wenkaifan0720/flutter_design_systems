# Grouped list: `FrostedListSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`FrostedListTile`](list-row.md) for one long list without groups.
- [`FrostedCard`](card.md) for content that isn’t a list.
- [`FrostedSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`FrostedListSection(…)`

- `required List<Widget> rows`: The tiles grouped beneath the section heading.
- `Widget? title`: The main heading or row label.
- `Widget? aside`: Words at the head's end (32 in October).
- `Widget? trailing`: An act at the head's end (See all).
- `bool tile = true`: Whether the head stands in the tile (true) or on the canvas above it.
- `bool timeline = false`: Whether the group runs a timeline's thread down its rows.
- `bool hairlines = false`: Whether the group rules hairlines between its rows.
- `String? label`: The label exposed to a screen reader.

Used with it: [`FrostedListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedListSection(
            title: Text('Delivery'),
            rows: [
              for (final name in ['Email', 'Post'])
                FrostedListTile(
                  title: Text(name),
                  onPressed: () => setState(() => channel = name),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}
```
