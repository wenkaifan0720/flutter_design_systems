# Grouped list: `NeumorphicListSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`NeumorphicListTile`](list-row.md) for one long list without groups.
- [`NeumorphicCard`](card.md) for content that isn’t a list.
- [`NeumorphicSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`NeumorphicListSection(…)`

- `Widget? label`: The title.
- `Widget? footer`: The text below the rows.
- `required List<Widget> children`: The rows.

Used with it: [`NeumorphicListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicListSection(
            label: Text('Delivery'),
            children: [
              for (final name in ['Email', 'Post'])
                NeumorphicListTile(
                  title: Text(name),
                  selected: channel == name,
                  isFirst: name == 'Email',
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
