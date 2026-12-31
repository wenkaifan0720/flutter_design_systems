# Section header: `MinimalSectionHeader`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`MinimalListSection`](grouped-list.md) for a name that comes with its rows.
- [`MinimalAppBar`](app-bar.md) for the title of the whole page.
- [`MinimalDivider`](divider.md) for a break that needs no name.

## How it is made

`MinimalSectionHeader(label, …)`

- `String label`: The heading, shown in capitals.
- `Widget? count`: A number at the end, such as `2/3`.
- `Widget? trailing`: Something else at the end, such as a small button or a menu.
- `Widget? leading`: Something before the text: an icon or a status.
- `bool expanded = true`: Whether the group is open.
- `ValueChanged<bool>? onExpansionChanged`: Called with whether the group should be open; your app shows or hides the rows.
- `EdgeInsetsGeometry? padding`: The padding; null uses the style's, or `inset`.

Has to be true: `count == null || trailing == null`.

Used with it: [`MinimalButton`](button.md).

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalSectionHeader(tomorrow ? 'Tomorrow' : 'Today'),
          const SizedBox(height: 12),
          Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            onPressed: () => setState(() => tomorrow = !tomorrow),
          ),
        ],
      ),
    ),
  );
}
```
