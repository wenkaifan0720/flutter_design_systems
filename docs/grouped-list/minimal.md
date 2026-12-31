# Grouped list in Minimal

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/minimal.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/minimal.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/minimal.md) for a name above anything else.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Choose a delivery channel

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MinimalSectionHeader('Delivery'),
              const SizedBox(height: 12),
              MinimalListSection(
                inset: true,
                children: [
                  MinimalListTile(
                    title: Text('Email'),
                    selected: channel == 'Email',
                    onTap: () => setState(() => channel = 'Email'),
                  ),
                  MinimalListTile(
                    title: Text('Post'),
                    selected: channel == 'Post',
                    onTap: () => setState(() => channel = 'Post'),
                  ),
                ],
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
  const MinimalApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `children`: The rows.
- `dividers`: What stands between the rows, lines or a gap; `MinimalThemeData.dividers` when null.
- `gutter`: Whether the rows get the side padding of the page or the card.
- `inset`: Whether it stands in a card.
- `style`: The style of its card, over `MinimalComponentThemes.listSection` and `MinimalComponentThemes.card`.

API: [MinimalListSection](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalListSection-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
