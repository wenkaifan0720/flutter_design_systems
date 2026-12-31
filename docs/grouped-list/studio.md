# Grouped list in Studio

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/studio.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/studio.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/studio.md) for a name above anything else.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Choose a delivery channel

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

void main() => runApp(
  const StudioApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `children`: The rows, usually `StudioListTile`s.
- `header`: A heading above the group.
- `footer`: A note below the group.
- `dividerIndent`: How far the lines between the rows stand from the start, so that they begin where the text does.

API: [StudioListGroup](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioListGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
