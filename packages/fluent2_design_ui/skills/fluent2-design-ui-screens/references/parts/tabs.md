# Tabs: `Fluent2TabList`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`Fluent2SegmentedButton`](segmented-control.md) for another view of the same content.
- [`Fluent2NavigationBar`](navigation-bar.md) for the main places of an app.
- [`Fluent2Accordion`](accordion.md) for sections people read one below the other.

## How it is made

`Fluent2TabList(…)`

- `required List<Widget> tabs`: The labels.
- `required int selectedIndex`: The index of the selected tab.
- `ValueChanged<int>? onChanged`: Called with the index of the pressed tab; null disables all of them.
- `Fluent2TabAppearance appearance = Fluent2TabAppearance.transparent`: How the tabs are drawn.
- `Fluent2TabSize size = Fluent2TabSize.medium`: The size of the tabs.
- `bool vertical = false`: Whether the tabs are one below the other.
- `String? semanticLabel`: The name for a screen reader.

`Fluent2TabList.items(…)`: Tabs from `items`, which can have icons. Also takes `required List<Fluent2Tab> items`. Without `tabs`.

## Its pieces

`Fluent2Tab(label, …)`: A tab with an icon, or one that can't be selected, for `Fluent2TabList.items`.

- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before the text.
- `Widget? selectedIcon`: The icon while the tab is selected; when null, the filled version of a `Fluent2Icon`.
- `bool enabled = true`: Whether it can be selected.

`Fluent2TabAppearance`: `transparent`, `subtle`, `subtleCircular`, `filledCircular`

`Fluent2TabSize`: `small`, `medium`, `large`

`Fluent2TabView<T>(…)`: The open documents of an app as tabs that the user can close, move and add, over the page of the selected one.

- `required List<Fluent2TabViewItem<T>> tabs`: The tabs in order.
- `required T? selected`: The value of the selected tab; null for none.
- `required ValueChanged<T>? onChanged`: Called with the value of the tab the user selects; null disables the tabs.
- `void Function(T, T?)? onClose`: Called when the user closes the tab of `value`; null if none can be closed.
- `void Function(int, int)? onReorder`: Called when the user has moved a tab: remove it at `from`, then insert it at `to`.
- `void Function(T, int)? onAccept`: Called when the tab of `value` is put here from another `Fluent2TabView` in the same `RawDragArea`: take it out there and insert it at `index` here.
- `VoidCallback? onAdd`: Called when the button after the tabs is pressed, or Ctrl+T, to open a new tab; null for no such button.
- `bool equalWidths = true`: Whether the tabs share the width.
- `Widget? leading`: Shown before the tabs.
- `Widget? trailing`: Shown at the end of the row.
- `String? semanticLabel`: The name of the tabs for a screen reader.
- `Widget? child`: The page of the selected tab, which fills the room under the tabs.

`Fluent2TabViewItem<T>(value, label, …)`: A tab of a `Fluent2TabView`.

- `T value`: What the tab stands for, such as the id of a document.
- `String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool canClose = true`: Whether the user can close it.
- `bool canMove = true`: Whether the user can move it.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2TabList(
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

## Open, close and move documents

For an app that has several documents open. Press the plus for a new note, close one with its cross, and drag a tab to another place. The widths stay as they are while you close several in a row with the mouse.

In an app on a computer, Ctrl+Tab goes to the next tab, Ctrl+W closes the open one and Ctrl+T opens a new one. In a browser these keys belong to the browser.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class DocumentTabs extends StatefulWidget {
  const DocumentTabs({super.key});
  @override
  State<DocumentTabs> createState() => _DocumentTabsState();
}

class _DocumentTabsState extends State<DocumentTabs> {
  final open = ['Packing list', 'Route', 'Costs'];
  String? shown = 'Packing list';
  int made = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    child: Fluent2TabView<String>(
      semanticLabel: 'Open notes',
      tabs: [
        for (final name in open)
          Fluent2TabViewItem(
            name,
            name,
            icon: const Icon(Fluent2Icons.document),
          ),
      ],
      selected: shown,
      onChanged: (name) => setState(() => shown = name),
      onClose: (name, next) => setState(() {
        open.remove(name);
        shown = next;
      }),
      onReorder: (from, to) =>
          setState(() => open.insert(to, open.removeAt(from))),
      onAdd: () => setState(() {
        shown = 'Note ${++made}';
        open.add(shown!);
      }),
      child: Center(
        child: Text(shown == null ? 'No note is open.' : 'The note "$shown"'),
      ),
    ),
  );
}
```
