# Grouped list: `KeycapListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`KeycapListTile`](list-row.md) for one long list without groups.
- [`KeycapCard`](card.md) for content that isn’t a list.
- [`KeycapSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`KeycapListGroup(…)`

- `required List<Widget> children`: The rows, usually `KeycapListTile`s.
- `Widget? header`: The heading above the group, usually a `Text`.
- `Widget? headerTrailing`: A widget at the end of the heading.
- `Widget? footer`: A note below the group.

Used with it: [`KeycapListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapListGroup(
            header: Text('Delivery'),
            children: [
              KeycapListTile(
                title: Text('Email'),
                selected: channel == 'Email',
                showChevron: false,
                onTap: () => setState(() => channel = 'Email'),
              ),
              KeycapListTile(
                title: Text('Post'),
                selected: channel == 'Post',
                showChevron: false,
                onTap: () => setState(() => channel = 'Post'),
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
