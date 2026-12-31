# Grouped list in Brutalism

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/brutal.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/brutal.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/brutal.md) for a name above anything else.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Choose a delivery channel

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalListGroup(
            header: Text('Delivery'),
            children: [
              BrutalListTile(
                title: Text('Email'),
                selected: channel == 'Email',
                showChevron: false,
                onTap: () => setState(() => channel = 'Email'),
              ),
              BrutalListTile(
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
  const BrutalApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `children`: The rows, usually `BrutalListTile`s.
- `header`: A heading over the frame, as a `BrutalSectionHeader`.
- `footer`: A help text below the frame.
- `style`: Its style, over `BrutalThemeData.listGroupStyle`.

API: [BrutalListGroup](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalListGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
