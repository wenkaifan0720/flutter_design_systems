# Section header: `GlassListSection`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`GlassNavigationBar`](app-bar.md) for the title of the whole page.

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

`GlassListSection.column(…)`: Creates a section whose `children` lie on the page itself with no card, as iPadOS draws a list in the middle column of a `GlassSplitView`: hairlines between them, and a row that is `GlassListRow.selected` on a rounded card of its own.

Used with it: [`GlassButton`](icon-button.md), [`GlassList`](app-and-page.md), [`GlassListRow`](list-row.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class BrowseDays extends StatefulWidget {
  const BrowseDays({super.key});

  @override
  State<BrowseDays> createState() => _BrowseDaysState();
}

class _BrowseDaysState extends State<BrowseDays> {
  bool tomorrow = false;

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
                header: Text(tomorrow ? 'Tomorrow' : 'Today'),
                children: [
                  GlassListRow(
                    title: Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: GlassListSection.marginOf(context),
                child: GlassButton(
                  onPressed: () => setState(() => tomorrow = !tomorrow),
                  child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
