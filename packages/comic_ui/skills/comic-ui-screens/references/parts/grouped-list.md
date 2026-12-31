# Grouped list: `ComicListSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`ComicListTile`](list-row.md) for one long list without groups.
- [`ComicCard`](card.md) for content that isn’t a list.
- [`ComicSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`ComicListSection(…)`

- `required List<Widget> children`: The rows.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`ComicListTile`](list-row.md), [`ComicSectionHeader`](section-header.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ComicSectionHeader(Text('Delivery')),
              const SizedBox(height: 12),
              ComicListSection(
                semanticLabel: 'Delivery',
                children: [
                  ComicListTile(
                    title: Text('Email'),
                    selected: channel == 'Email',
                    onTap: () => setState(() => channel = 'Email'),
                  ),
                  ComicListTile(
                    title: Text('Post'),
                    selected: channel == 'Post',
                    onTap: () => setState(() => channel = 'Post'),
                  ),
                ],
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
