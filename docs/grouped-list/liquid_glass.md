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

## Fold a section

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class FoldSection extends StatefulWidget {
  const FoldSection({super.key});

  @override
  State<FoldSection> createState() => _FoldSectionState();
}

class _FoldSectionState extends State<FoldSection> {
  static const albums = {
    'Trips': ['Lisbon', 'Alps'],
    'Family': ['Birthdays', 'Garden'],
  };
  final shut = {'Family'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 330,
      child: GlassList(
        children: [
          for (final MapEntry(key: group, value: names) in albums.entries)
            GlassListSection(
              header: Text(group),
              expanded: !shut.contains(group),
              onExpansionChanged: (open) =>
                  setState(() => open ? shut.remove(group) : shut.add(group)),
              children: [
                for (final name in names) GlassListRow(title: Text(name)),
              ],
            ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: FoldSection()),
  ),
);
```

## Parameters

- `header`: A short title above the rows, in semibold grey; a screen reader hears it as a heading.
- `footer`: Words under the rows, in small grey.
- `children`: The rows.
- `expanded`: Whether its rows and its `footer` show, where `onExpansionChanged` lets a person fold them.
- `onExpansionChanged`: Called with the new state when a person folds the section or opens it: by a press anywhere on the `header`, which has a chevron at its end then, by the arrow keys on it or by a screen reader.
- `margin`: The room beside the rows.
- `GlassListRow`: A row of a `GlassListSection`'s card: words, and what iOS's list puts beside them.

API: [GlassListSection](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassListSection-class.html)

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
