# Grouped list: `GlassListSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`GlassListRow`](list-row.md) for one long list without groups.
- [`GlassCard`](card.md) for content that isn’t a list.

## How it is made

`GlassListSection(…)`

- `Widget? header`: A short title above the rows, in semibold grey; a screen reader hears it as a heading.
- `Widget? footer`: Words under the rows, in small grey.
- `required List<Widget> children`: The rows.
- `bool expanded = true`: Whether its rows and its `footer` show, where `onExpansionChanged` lets a person fold them.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new state when a person folds the section or opens it: by a press anywhere on the `header`, which has a chevron at its end then, by the arrow keys on it or by a screen reader.
- `String? indexLabel`: Its letter in the index at the side of the `GlassList` that has it among its `GlassList.children`: 'A', or a few letters such as 'Jan'.
- `EdgeInsetsGeometry? margin`: The room beside the rows.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `expanded || onExpansionChanged != null`; `onExpansionChanged == null || header != null`.

`GlassListSection.column(…)`: Creates a section whose `children` lie on the page itself with no card, as iPadOS draws a list in the middle column of a `GlassSplitView`: hairlines between them, and a row that is `GlassListRow.selected` on a rounded card of its own.

Used with it: [`GlassList`](app-and-page.md), [`GlassListRow`](list-row.md), [`GlassRowAccessory`](rows-and-forms.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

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
```

## Fold a section

Press Family to see its albums, and Trips to put its own away.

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
```
