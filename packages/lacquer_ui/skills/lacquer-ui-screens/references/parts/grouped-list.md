# Grouped list: `LacquerListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`LacquerListTile`](list-row.md) for one long list without groups.
- [`LacquerCard`](card.md) for content that isn’t a list.
- [`LacquerSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`LacquerListGroup(…)`

- `required List<Widget> children`: The rows.
- `bool ruled = true`: Whether there is a line below each row.

Used with it: [`LacquerListTile`](list-row.md), [`LacquerSectionHeader`](section-header.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          const LacquerSectionHeader(Text('Delivery')),
          LacquerListGroup(
            children: [
              LacquerListTile(
                title: Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              LacquerListTile(
                title: Text('Post'),
                selected: channel == 'Post',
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
