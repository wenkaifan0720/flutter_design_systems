# Grouped list in Neumorphism

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/neumorphism.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/neumorphism.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/neumorphism.md) for a name above anything else.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Choose a delivery channel

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicListSection(
            label: Text('Delivery'),
            children: [
              for (final name in ['Email', 'Post'])
                NeumorphicListTile(
                  title: Text(name),
                  isFirst: name == 'Email',
                  onPressed: () => setState(() => channel = name),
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
  const NeumorphicApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `style`: Frame styling before the shared card component theme.
- `label`: The text identifying this item or control.
- `footer`: Optional text beneath the grouped rows.
- `children`: The content widgets, in reading order.

API: [NeumorphicListSection](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicListSection-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two actions and activate a channel. The current choice appears below the rows.
- **Screen readers.** Read the two choices in order, then continue to the line that names the chosen channel.
- **Direction and type.** The choices keep their vertical order in RTL. At larger text sizes check that both actions remain readable.
