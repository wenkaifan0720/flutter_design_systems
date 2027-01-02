# Tabs in Fluent

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/fluent2.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/fluent2.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/fluent2.md) for sections people read one below the other.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Switch sections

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: DraftSections()),
  ),
);
```

## Open, close and move documents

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: DocumentTabs()),
  ),
);
```

## Parameters

- `tabs`: The labels.
- `selectedIndex`: The index of the selected tab.
- `onChanged`: Called with the index of the pressed tab; null disables all of them.
- `vertical`: Whether the tabs are one below the other.
- `appearance`: How the tabs are drawn.
- `size`: The size of the tabs.
- `semanticLabel`: The name for a screen reader.
- `style`: Its style, over `Fluent2ThemeData.tabListTheme`.

API: [Fluent2TabList](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2TabList-class.html)

## Parameters of Fluent2TabView

- `tabs`: The tabs in order.
- `selected`: The value of the selected tab; null for none.
- `onChanged`: Called with the value of the tab the user selects; null disables the tabs.
- `onClose`: Called when the user closes the tab of `value`; null if none can be closed.
- `onReorder`: Called when the user has moved a tab: remove it at `from`, then insert it at `to`.
- `onAccept`: Called when the tab of `value` is put here from another `Fluent2TabView` in the same `RawDragArea`: take it out there and insert it at `index` here.
- `onAdd`: Called when the button after the tabs is pressed, or Ctrl+T, to open a new tab; null for no such button.
- `equalWidths`: Whether the tabs share the width.
- `leading`: Shown before the tabs.
- `trailing`: Shown at the end of the row.
- `semanticLabel`: The name of the tabs for a screen reader.
- `style`: Its style, over `Fluent2ComponentThemes.tabView`, around the whole component; see `Fluent2Styled`.
- `child`: The page of the selected tab, which fills the room under the tabs.

API: [Fluent2TabView](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2TabView-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the bar is one Tab stop, on the open tab. The arrow keys go along it and round the ends, and Home and End to the first and the last tab.
- **Screen readers.** Each tab is read as a tab, with its label and whether it is open.
- **Direction and type.** The first tab is at the reading start, and Left and Right follow the reading direction.
