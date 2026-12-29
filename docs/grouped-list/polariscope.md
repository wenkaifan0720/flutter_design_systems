# Grouped list in Polariscope

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/polariscope.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/polariscope.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/polariscope.md) for a name above anything else.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose a delivery channel

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeListGroup(
            header: 'Delivery',
            children: [
              PolariscopeListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              PolariscopeListTile(
                title: const Text('Post'),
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
  const PolariscopeApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `children`: The rows, usually `PolariscopeListTile`s.
- `header`: The section's name, above the plate.
- `footer`: A note under the plate.
- `dividerIndent`: How far in from the start the hairlines between rows begin.

API: [PolariscopeListGroup](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeListGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
