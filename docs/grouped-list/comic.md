# Grouped list in Comic

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/comic.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/comic.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/comic.md) for a name above anything else.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Choose a delivery channel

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

void main() => runApp(
  const ComicApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `children`: The rows.
- `semanticLabel`: The name for a screen reader.

API: [ComicListSection](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicListSection-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
