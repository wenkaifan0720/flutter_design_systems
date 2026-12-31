# Grouped list: `SketchListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`SketchListTile`](list-row.md) for one long list without groups.
- [`SketchCard`](card.md) for content that isn’t a list.
- [`SketchSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`SketchListGroup(…)`

- `required List<Widget> children`: The rows.
- `Widget? header`: The heading above the group, usually a `Text`.
- `Widget? footer`: A note below the group.

Used with it: [`SketchListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
          SketchListGroup(
            header: Text('Delivery'),
            children: [
              for (final name in ['Email', 'Post'])
                SketchListTile(
                  title: Text(name),
                  selected: channel == name,
                  showChevron: false,
                  onTap: () => setState(() => channel = name),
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
