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
                onPressed: () => setState(() => channel = 'Email'),
              ),
              AntListItem(
                title: const Text('Post'),
                isSelected: channel == 'Post',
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
- `header`: What stands over them.
- `footer`: What stands under them.
- `bordered`: Whether a line is round them on a computer.
- `inset`: Whether they stand on a card of their own on a phone.
- `split`: Whether a line is between two rows.
- `size`: How much room the rows leave on a computer.
- `semanticLabel`: What a screen reader calls it.

API: [AntList](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two actions and activate a channel. The current choice appears below the rows.
- **Screen readers.** Read the two choices in order, then continue to the line that names the chosen channel.
- **Direction and type.** The choices keep their vertical order in RTL. At larger text sizes check that both actions remain readable.
