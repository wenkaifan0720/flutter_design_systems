# Grouped list in Liquid Glass

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/liquid_glass.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/liquid_glass.md) for a name above anything else.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a delivery channel

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    child: SizedBox(
      height: 220,
      child: GlassList(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassListSection(
                header: const Text('Delivery'),
                children: [
                  for (final option in ['Email', 'Post'])
                    GlassListRow(
                      title: Text(option),
                      accessory: channel == option
                          ? GlassRowAccessory.checkmark
                          : GlassRowAccessory.none,
                      onTap: () => setState(() => channel = option),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: GlassListSection.marginOf(context),
                child: Text('Deliver by $channel'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `header`: A short title above the card, in semibold grey; a screen reader hears it as a heading.
- `footer`: Words under the card, in small grey.
- `children`: The rows.
- `margin`: The room beside the card: 20 points on each side, as on a phone.
- `GlassListRow`: A row of the section: its title, what more it says, and what a tap does.

API: [GlassListSection](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassListSection-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two actions and activate a channel. The current choice appears below the rows.
- **Screen readers.** Read the two choices in order, then continue to the line that names the chosen channel.
- **Direction and type.** The choices keep their vertical order in RTL. At larger text sizes check that both actions remain readable.
