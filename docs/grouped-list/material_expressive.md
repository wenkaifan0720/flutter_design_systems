# Grouped list in Material 3 Expressive

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material_expressive.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/material_expressive.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/material_expressive.md) for a name above anything else.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Choose a delivery channel

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveListSection(
            header: Text('Delivery'),
            children: [
              ExpressiveListTile(
                title: Text('Email'),
                onTap: () => setState(() => channel = 'Email'),
              ),
              ExpressiveListTile(
                title: Text('Post'),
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
  const ExpressiveApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `children`: The items, top to bottom.
- `header`: The group's title, above it.
- `footer`: A note beneath the group.
- `segmented`: Whether the items are segments (gapped, cornered) or a plain list.
- `divider`: Supplies the divider between adjacent rows.
- `containerColor`: Overrides the group’s background colour.

API: [ExpressiveListSection](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveListSection-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two actions and activate a channel. The current choice appears below the rows.
- **Screen readers.** Read the two choices in order, then continue to the line that names the chosen channel.
- **Direction and type.** The choices keep their vertical order in RTL. At larger text sizes check that both actions remain readable.
