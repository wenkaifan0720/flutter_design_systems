# Grouped list in Ant Design

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/ant.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/ant.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/ant.md) for a name above anything else.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Choose a delivery channel

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntList(
            bordered: true,
            header: const Text('Delivery'),
            children: [
              AntListItem(
                title: const Text('Email'),
                isSelected: channel == 'Email',
                arrow: false,
                onPressed: () => setState(() => channel = 'Email'),
              ),
              AntListItem(
                title: const Text('Post'),
                isSelected: channel == 'Post',
                arrow: false,
                onPressed: () => setState(() => channel = 'Post'),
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
  const AntApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `children`: The rows, usually `AntListItem`s.
- `header`: What is above the rows, such as a title.
- `footer`: What is below the rows.
- `bordered`: Whether it has a border on a desktop.
- `inset`: Whether it is a card with space around it on a phone.
- `split`: Whether a line is between two rows.
- `size`: The size of the rows on a desktop.
- `semanticLabel`: The name for a screen reader.

API: [AntList](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntList-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
