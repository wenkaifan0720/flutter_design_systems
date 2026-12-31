# Tabs: `KeycapTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`KeycapSegmentedButton`](segmented-control.md) for another view of the same content.
- [`KeycapNavigationBar`](navigation-bar.md) for the main places of an app.
- [`KeycapAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`KeycapTabBar<T>(…)`

- `required List<KeycapSegment<T>> tabs`: The tabs, in order; at least two.
- `required T value`: The value of the selected tab.
- `required ValueChanged<T>? onChanged`: Called with the value of the pressed tab; null disables the tabs.
- `bool? tray`: Whether all tabs are on one recessed surface, where only the selected one looks like a button; null uses `KeycapThemeData.tabTray`.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `tabs.length >= 2`.

## Its pieces

`KeycapSegment<T>(…)`: An option of a `KeycapSegmentedButton`, or a tab of a `KeycapTabBar`.

- `required T value`: The value it stands for.
- `required Widget label`: The label, usually a `Text`.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapTabBar<int>(
        tabs: const [
          KeycapSegment(value: 0, label: Text('Overview')),
          KeycapSegment(value: 1, label: Text('Activity')),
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
