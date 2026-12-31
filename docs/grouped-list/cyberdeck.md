# Grouped list in Cyberpunk

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cyberdeck.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/cyberdeck.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/cyberdeck.md) for a name above anything else.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Choose a delivery channel

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckDataFrame(
            header: const CyberdeckListHeader(titleLabel: Text('Delivery')),
            children: [
              CyberdeckListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              CyberdeckListTile(
                title: const Text('Post'),
                selected: channel == 'Post',
                showRule: false,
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
  const CyberdeckApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `header`: The titles of the columns, as a `CyberdeckListHeader`.
- `children`: The rows.
- `trailingWidth`: The width of the last column in all rows; null: each row has its own.
- `style`: Its style, over `CyberdeckThemeData.dataFrameStyle` and `CyberdeckThemeData.cardStyle`.

API: [CyberdeckDataFrame](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckDataFrame-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
