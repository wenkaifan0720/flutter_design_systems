# Grouped list: `FrostedListSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`FrostedListTile`](list-row.md) for one long list without groups.
- [`FrostedCard`](card.md) for content that isn’t a list.
- [`FrostedSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`FrostedListSection(…)`

- `required List<Widget> rows`: The rows.
- `Widget? title`: The title; null for a card without a header.
- `Widget? aside`: The text at the end of the header, as "3 people".
- `Widget? trailing`: The button at the end of the header, as "See all".
- `bool tile = true`: Whether the header is in the card; false puts it above the card.
- `bool timeline = false`: Whether a line connects the rows, as in a timeline.
- `bool hairlines = false`: Whether there are thin lines between the rows.
- `String? label`: Its name for a screen reader; null for none.

Used with it: [`FrostedListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:frosted_ui/frosted_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
                  selected: channel == name,
                  trailing: channel == name
                      ? const Icon(LucideIcons.check)
                      : null,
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
