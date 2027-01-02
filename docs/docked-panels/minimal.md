# Docked panels in Minimal

Docked panels stand side by side, in groups with tabs, and people arrange them as in an editor.

**Use them** for an app that people work in for hours on a wide window, with many things open at once.

**Use instead:**

- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/minimal.md) for two views that stay where they are.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/minimal.md) for a few views that are always the same.
- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/minimal.md) for details that come and go.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Arrange the panels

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

void main() => runApp(
  const MinimalApp(
    home: Center(child: ArrangePanels()),
  ),
);
```

## Parameters

- `layout`: Where the panels are.
- `onChanged`: Called with the next layout when people select, close, move or resize something.
- `panelOf`: Gives the panel for an id in `layout`; null for one that is gone.
- `trailingBuilder`: Builds what stands right after the last tab of a group, such as a button for a new one; null for none.
- `actionsBuilder`: Builds the buttons at the end of a group's bar; null for none.
- `emptyBuilder`: Fills a group that has an id and no panel; null leaves it empty.

API: [MinimalDockView](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalDockView-class.html)

## Shared behaviour

- **Keyboard and focus.** F6 goes from group to group. The arrow keys go along the tabs, and Enter selects one. Alt+Enter, or Option+Return on a Mac, picks a tab up. The arrow keys take it from place to place, Enter puts it down and Escape puts it back. Delete closes it.
- **Touch.** Hold a tab for a moment to pick it up. A swipe scrolls the tabs.
- **Screen readers.** Each tab says which panel it shows, and offers its places as actions, such as "Left of Map".
- **Narrow windows.** All panels are tabs of one group. With room again they are where they were.
- **Save and bring back.** `toJson` of the `RawDockLayout` writes down where everything is. A panel that isn't shown keeps its state, and `TickerMode.valuesOf(context).enabled` is false in it, so that it can let go of something large such as a video.
- **Ask before closing.** `panels` of the old and the next `RawDockLayout` say what is about to close. Keep the old one until people have answered.
- **Direction and type.** In right-to-left text the first panel is at the right. Tabs grow with larger text.
