# Grouped list in Fluent

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/fluent2.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/fluent2.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/fluent2.md) for a name above anything else.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Choose a delivery channel

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2ListSection(
            title: Text('Delivery'),
            rows: [
              Fluent2ListItem(
                title: Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              Fluent2ListItem(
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

void main() => runApp(
  const Fluent2App(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `title`: The heading.
- `rows`: The rows, in order.
- `aside`: A count or a short note after the title.
- `action`: A button or a link at the end of the title, such as `Fluent2SectionHeader.link`.
- `selector`: Shown between the heading and the rows, such as tabs.
- `footer`: A small text below the rows.
- `asCard`: Whether the rows are on a card.
- `dividers`: Whether there are lines between the rows.

API: [Fluent2ListSection](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2ListSection-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
