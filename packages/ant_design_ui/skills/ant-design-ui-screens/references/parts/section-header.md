# Section header: `AntDivider`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`AntList`](grouped-list.md) for a name that comes with its rows.
- [`AntNavBar`](app-bar.md) for the title of the whole page.

## How it is made

`AntDivider(…)`

- `AntDividerAlign align = AntDividerAlign.center`: Where `child` is.
- `bool dashed = false`: Whether the line is dashed.
- `bool plain = false`: Whether `child` looks like normal text instead of a small heading, on a desktop.
- `AntSize size = AntSize.large`: The size, which sets the space above and below it on a desktop.
- `Widget? child`: The text in it.

`AntDivider.vertical(…)`: A short vertical line between two texts in a row. Without `align`, `plain`, `size`, `child`.

## Its pieces

`AntDividerAlign`: `start`, `center`, `end`

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntButton`](button.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AntDivider(
            align: AntDividerAlign.start,
            child: Text(tomorrow ? 'Tomorrow' : 'Today'),
          ),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => tomorrow = !tomorrow),
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
          ),
        ],
      ),
    ),
  );
}
```
