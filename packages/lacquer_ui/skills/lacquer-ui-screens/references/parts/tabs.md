# Tabs: `LacquerTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`LacquerSegmentedButton`](segmented-control.md) for another view of the same content.
- [`LacquerNavigationBar`](navigation-bar.md) for the main places of an app.
- [`LacquerAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`LacquerTabBar<T>(…)`

- `required List<LacquerSegment<T>> tabs`: The tabs, in order.
- `required T value`: The value of the selected tab.
- `required ValueChanged<T>? onChanged`: Called with the value of the tab the user chose; null disables it.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `tabs.length >= 2`.

## Its pieces

`LacquerSegment<T>(…)`: An option of a `LacquerSegmentedButton` or a `LacquerTabBar`.

- `required T value`: What it stands for.
- `required Widget label`: Its text.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader; the label when null.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerTabBar<int>(
        tabs: const [
          LacquerSegment(value: 0, label: Text('Overview')),
          LacquerSegment(value: 1, label: Text('Activity')),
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
