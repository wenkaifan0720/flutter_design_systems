# Grouped list: `ExpressiveListSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`ExpressiveListTile`](list-row.md) for one long list without groups.
- [`ExpressiveCard`](card.md) for content that isn’t a list.
- [`ExpressiveSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`ExpressiveListSection(…)`

- `required List<Widget> children`: The items.
- `Widget? header`: The title above the rows.
- `Widget? footer`: A text below the rows.
- `bool segmented = true`: Whether the rows have a small space between them and round outer corners.
- `ExpressiveDividerInset? divider`: The line between the rows of a plain list; null for none.
- `Color? containerColor`: The background of the rows; when null, that of the style, or else the theme's.

## Its pieces

`ExpressiveDividerInset`: `none`, `start`, `both`

Used with it: [`ExpressiveListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveListSection(
            header: Text('Delivery'),
            children: [
              ExpressiveListTile.selectable(
                title: Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              ExpressiveListTile.selectable(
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
