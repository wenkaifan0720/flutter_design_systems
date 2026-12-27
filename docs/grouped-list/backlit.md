# Grouped list in Backlit

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/backlit.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/backlit.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/backlit.md) for a name above anything else.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Choose a delivery channel

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitListGroup(
            header: const Text('Delivery'),
            footer: Text('Deliver by $channel'),
            children: [
              BacklitListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              BacklitListTile(
                title: const Text('Post'),
                selected: channel == 'Post',
                onTap: () => setState(() => channel = 'Post'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `children`: The rows, usually `BacklitListTile`s.
- `header`: The section's name, over the panel.
- `footer`: A note under the panel.
- `divided`: Whether thin lines stand between the rows.

API: [BacklitListGroup](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitListGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two actions and activate a channel. The current choice appears below the rows.
- **Screen readers.** Read the two choices in order, then continue to the line that names the chosen channel.
- **Direction and type.** The choices keep their vertical order in RTL. At larger text sizes check that both actions remain readable.
