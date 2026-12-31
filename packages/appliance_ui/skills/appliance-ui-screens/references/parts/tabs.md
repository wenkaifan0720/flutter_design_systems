# Tabs: `ApplianceTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`ApplianceSegmentedButton`](segmented-control.md) for another view of the same content.
- [`ApplianceNavigationBar`](navigation-bar.md) for the main places of an app.
- [`ApplianceAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`ApplianceTabBar<T>(…)`

- `required List<ApplianceSegment<T>> tabs`: The tabs, in order.
- `required T value`: The value of the selected tab.
- `required ValueChanged<T>? onChanged`: Called with the value of the tab the user chose; null disables it.
- `bool? expand`: Whether it fills the available width; null does so in a window under 600 wide.
- `String? semanticLabel`: What a screen reader calls the tabs.

Has to be true: `tabs.length >= 2`.

## Its pieces

`ApplianceSegment<T>(…)`: A button of an `ApplianceSegmentedButton`, or a tab of an `ApplianceTabBar`.

- `required T value`: The value it stands for.
- `required Widget label`: The label: a `Text` or any widget.
- `Widget? icon`: An icon before the label.
- `Widget? badge`: A small widget after the label, as an `ApplianceBadge` with a number.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ApplianceTabBar<int>(
        tabs: const [
          ApplianceSegment(value: 0, label: Text('Overview')),
          ApplianceSegment(value: 1, label: Text('Activity')),
        ],
        value: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
