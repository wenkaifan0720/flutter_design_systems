# Docked panels: `MinimalDockView`

Docked panels stand side by side, in groups with tabs, and people arrange them as in an editor.

**Use them** for an app that people work in for hours on a wide window, with many things open at once.

**Use instead:**

- [`MinimalResizable`](resizable-panels.md) for two views that stay where they are.
- [`MinimalTabBar`](tabs.md) for a few views that are always the same.
- [`showMinimalSheet`](side-sheet.md) for details that come and go.

## How it is made

`MinimalDockView(…)`

- `required RawDockLayout layout`: Where the panels are.
- `required ValueChanged<RawDockLayout>? onChanged`: Called with the next layout when people select, close, move or resize something.
- `required RawDockPanel? Function(String) panelOf`: Gives the panel for an id in `layout`; null for one that is gone.
- `Widget? Function(BuildContext, RawDockGroup)? trailingBuilder`: Builds what stands right after the last tab of a group, such as a button for a new one; null for none.
- `Widget? Function(BuildContext, RawDockGroup)? actionsBuilder`: Builds the buttons at the end of a group's bar; null for none.
- `Widget Function(BuildContext, RawDockGroup)? emptyBuilder`: Fills a group that has an id and no panel; null leaves it empty.

## Its pieces

`MinimalGlyph(role, …)`: An icon from the theme by its `role`, such as close or search.

- `RawGlyph role`: What the icon stands for.
- `double? size`: Its size; `MinimalIconSize.i18` when null.
- `Color? color`: Its colour; `MinimalThemeData.mutedForeground` when null.
- `String? semanticLabel`: The name for a screen reader; null for an icon beside text that says the same.

`RawDockGroup(panels, …)`: Panels of a `RawDockLayout` in one place, one of them shown and each with its tab.

- `List<String> panels`: The ids of the panels, in the order of their tabs.
- `String? id`: A name to find the group by (`RawDockLayout.put`), other than any panel's.
- `String? selected`: The panel that is shown.
- `bool expanded = true`: Whether it is open.
- `double? extent`: Its width in a split from side to side, or its height in one from top to bottom, which it keeps when the window grows.
- `double flex = 1`: How much it gets of the room that the areas without an `extent` share.

`RawDockLayout(root, …)`: Where the panels of a window are: which of them are open, in which groups, and how large these are.

- `RawDockNode root`: All of it: one group, or a split.
- `String? front`: The panel that was opened or selected last.

`RawDockLayout.fromJson(…)`: The layout that `toJson` wrote. Also takes `Map<String, Object?> json`. Without `root`, `front`.

`RawDockPanel(…)`: A panel of a `RawDockView`.

- `required String label`: The name on its tab and for a screen reader.
- `Widget? icon`: The icon for its tab.
- `bool closable = false`: Whether people can close it.
- `bool movable = true`: Whether people can move it to another place.
- `double minWidth = 160`: The smallest size it has while there is room for that.
- `double minHeight = 96`: The smallest size it has while there is room for that.
- `required WidgetBuilder builder`: Builds the content, which fills the panel.

Has to be true: `minWidth >= 0 && minHeight >= 0`.

Used with it: [`MinimalButtonSize`](button.md), [`MinimalCard`](card.md), [`MinimalIconButton`](icon-button.md), [`MinimalListTile`](list-row.md), [`MinimalTextArea`](text-area.md).

## Arrange the panels

Drag a tab to the lower half of the other page, and the two stand one above the other. Drag it back to the tabs, and they are one group again. Words that are half typed stay through all of it. Press a page in the list to open it. Press the tab of the list to close that side, and again to open it.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ArrangePanels extends StatefulWidget {
  const ArrangePanels({super.key});
  @override
  State<ArrangePanels> createState() => _ArrangePanelsState();
}

class _ArrangePanelsState extends State<ArrangePanels> {
  final pages = ['Route', 'Map', 'Captions'];
  var layout = const RawDockLayout(
    RawDockSplit(
      children: [
        RawDockGroup(['Pages'], extent: 160),
        RawDockGroup(['Route', 'Map'], id: 'open'),
      ],
    ),
  );

  void open(String page) =>
      setState(() => layout = layout.put(page, near: 'open'));

  void add() {
    pages.add('Page ${pages.length + 1}');
    open(pages.last);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 400,
    child: MinimalCard(
      padding: EdgeInsets.zero,
      child: MinimalDockView(
        layout: layout,
        onChanged: (next) => setState(() => layout = next),
        panelOf: (id) => id == 'Pages'
            ? RawDockPanel(
                label: id,
                builder: (context) => ListView(
                  children: [
                    for (final page in pages)
                      MinimalListTile(
                        title: Text(page),
                        onTap: () => open(page),
                      ),
                  ],
                ),
              )
            : RawDockPanel(
                label: id,
                closable: true,
                builder: (context) => ListView(
                  padding: const EdgeInsets.all(16),
                  children: [MinimalTextArea(labelText: 'Notes on $id')],
                ),
              ),
        trailingBuilder: (context, group) => group.id != 'open'
            ? null
            : MinimalIconButton(
                const MinimalGlyph(RawGlyph.add),
                semanticLabel: 'New page',
                size: MinimalButtonSize.small,
                onPressed: add,
              ),
        emptyBuilder: (context, group) =>
            const Center(child: Text('No page is open')),
      ),
    ),
  );
}
```
