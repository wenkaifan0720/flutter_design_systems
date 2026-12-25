# Grouped list in Cyberdeck

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cyberdeck.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/cyberdeck.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/cyberdeck.md) for a name above anything else.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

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
                onTap: () => setState(() => channel = 'Email'),
              ),
              CyberdeckListTile(
                title: const Text('Post'),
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

- `header`: Optional column header bar (e.g. `CyberdeckListHeader`).
- `children`: The list rows inside the frame.
- `trailingWidth`: Optional fixed width for the trailing column so dividers align across rows.
- `style`: Overrides for fill, edge or corners.

API: [CyberdeckDataFrame](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckDataFrame-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two actions and activate a channel. The current choice appears below the rows.
- **Screen readers.** Read the two choices in order, then continue to the line that names the chosen channel.
- **Direction and type.** The choices keep their vertical order in RTL. At larger text sizes check that both actions remain readable.
