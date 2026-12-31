# Tabs: `MinimalTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`MinimalSegmentedButton`](segmented-control.md) for another view of the same content.
- [`MinimalNavigationBar`](navigation-bar.md) for the main places of an app.
- [`MinimalAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`MinimalTabBar(…)`

- `required List<Widget> tabs`: The labels of the tabs.
- `int? selectedIndex`: The index of the selected tab, when there is no `controller`.
- `ValueChanged<int>? onChanged`: Called with the index of the tab that is chosen.
- `RawTabController? controller`: Keeps the selected tab, shared with a `RawTabBarView`.
- `List<Widget?>? icons`: An icon before the label of each tab; null for a tab without one.
- `List<int?>? counts`: A number after the label of each tab; null for a tab without one.
- `EdgeInsetsGeometry? padding`: The space around the tabs, but not around the line below them; null uses the style's, or none.

Has to be true: `controller != null || selectedIndex != null`.

## Its pieces

`RawTabController(…)`: Holds which tab is selected.

- `required int length`: The number of tabs.
- `int initialIndex = 0`: `initialIndex` is the tab that is selected at first.
- `required TickerProvider vsync`: `vsync` is usually `this`, a `State` with a `SingleTickerProviderStateMixin`.
- `RawMotion? motion`: How `animateTo` moves.

Has to be true: `length >= 0`; `initialIndex >= 0 && (length == 0 || initialIndex < length)`; `dampingRatio > 0 && stiffness > 0`.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalTabBar(
        tabs: const [Text('Overview'), Text('Activity')],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
