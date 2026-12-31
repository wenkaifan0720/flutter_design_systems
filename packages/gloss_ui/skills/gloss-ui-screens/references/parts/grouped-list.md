# Grouped list: `GlossWell`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`GlossListTile`](list-row.md) for one long list without groups.
- [`GlossCard`](card.md) for content that isn’t a list.
- [`GlossSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`GlossWell(…)`

- `required List<Widget> children`: The rows.
- `String? header`: A heading above the panel.
- `String? footer`: A note below the panel.
- `double? dividerIndent`: Where the lines between rows start; at the rows' text when null.

Used with it: [`GlossListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossWell(
            header: 'Delivery',
            children: [
              GlossListTile(
                title: Text('Email'),
                selected: channel == 'Email',
                showChevron: false,
                onTap: () => setState(() => channel = 'Email'),
              ),
              GlossListTile(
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
