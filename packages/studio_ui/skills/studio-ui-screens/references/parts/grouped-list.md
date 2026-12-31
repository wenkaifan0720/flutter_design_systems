# Grouped list: `StudioListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`StudioListTile`](list-row.md) for one long list without groups.
- [`StudioPanel`](card.md) for content that isn’t a list.
- [`StudioSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`StudioListGroup(…)`

- `required List<Widget> children`: The rows, usually `StudioListTile`s.
- `Widget? header`: A heading above the group.
- `Widget? footer`: A note below the group.
- `double dividerIndent = StudioSpacing.regular`: How far the lines between the rows stand from the start, so that they begin where the text does.

Used with it: [`StudioListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:studio_ui/studio_ui.dart';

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
          StudioListGroup(
            header: Text('Delivery'),
            children: [
              StudioListTile(
                title: Text('Email'),
                selected: channel == 'Email',
                showChevron: false,
                onTap: () => setState(() => channel = 'Email'),
              ),
              StudioListTile(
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
