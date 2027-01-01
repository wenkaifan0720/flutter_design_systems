# App bar in Liquid Glass

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/liquid_glass.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/liquid_glass.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/liquid_glass.md) for the name of one part of a page.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Save a note from the app bar

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});

  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassNavigationBar(
        // Nothing scrolls under this bar.
        scrollEdge: false,
        title: const Text('Notes'),
        trailing: [
          GlassButtonGroup(
            items: [
              GlassBarItem(
                label: const Text('Save'),
                onPressed: () => setState(() => saved = true),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Rename from the title

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class RenameNote extends StatefulWidget {
  const RenameNote({super.key});

  @override
  State<RenameNote> createState() => _RenameNoteState();
}

class _RenameNoteState extends State<RenameNote> {
  String name = 'Packing list';
  int copies = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassNavigationBar(
        // Nothing scrolls under this bar.
        scrollEdge: false,
        title: Text(name),
        rename: GlassRename(
          name: name,
          onRenamed: (next) => setState(() => name = next),
        ),
        titleMenu: [
          GlassMenuItem(
            label: 'Duplicate',
            onPressed: () => setState(() => copies++),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Copies: $copies'),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: RenameNote()),
  ),
);
```

## Keep a search in sight

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class FindTree extends StatefulWidget {
  const FindTree({super.key});

  @override
  State<FindTree> createState() => _FindTreeState();
}

class _FindTreeState extends State<FindTree> {
  static const trees = [
    'Alder',
    'Ash',
    'Beech',
    'Birch',
    'Cedar',
    'Elm',
    'Hazel',
    'Larch',
    'Lime',
    'Maple',
    'Oak',
    'Pine',
    'Rowan',
    'Spruce',
    'Willow',
    'Yew',
  ];
  String words = '';

  @override
  Widget build(BuildContext context) {
    final found = [
      for (final tree in trees)
        if (tree.toLowerCase().contains(words.trim().toLowerCase())) tree,
    ];
    // As on a phone. With a Mac's sizes the search stands beside the title.
    return GlassDeviceScope(
      device: GlassDevice.mobile,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SizedBox(
          height: 380,
          child: GlassBarRoom(
            bar: GlassNavigationBar(
              title: const Text('Trees'),
              large: true,
              search: GlassToolbarSearch(
                onChanged: (next) => setState(() => words = next),
              ),
              searchStays: true,
            ),
            builder: (context, top) => GlassList(
              padding: EdgeInsets.only(top: top, bottom: 20),
              children: [
                if (found.isEmpty)
                  GlassEmptyState.search(text: words)
                else
                  GlassListSection(
                    children: [
                      for (final tree in found) GlassListRow(title: Text(tree)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void main() => runApp(
  const GlassApp(
    home: Center(child: FindTree()),
  ),
);
```

## Parameters

- `title`: The title, mostly a `Text`: 17 points semibold, or 15 over a `subtitle`; 34 points bold when `large`, or 22 over a `subtitle` with `titleInRow`.
- `subtitle`: A small grey text under the title, on one line.
- `leading`: What is at the start: groups of buttons.
- `trailing`: What is at the end: groups of buttons.
- `large`: Whether the title stands large under the buttons, or with `titleInRow` beside them.
- `smallTitle`: Whether the small title shows in the middle of the bar; with `large`, once the large one has gone under the buttons.
- `controller`: What scrolls under the bar, for a `large` title to go up with it, and for the soft edge to come once something is under the bar.
- `scrollEdge`: Whether the content that scrolls under the bar is blurred, so that the bar stays easy to read, as on iOS.
- `scrollEdgeStyle`: How what scrolls under the bar is veiled.
- `scrollEdgeColor`: The colour of the page under the bar. In a `GlassBarRoom` the bar finds it by itself; give it where a picture or a part of your own fills the page.
- `search`: A `GlassToolbarSearch` under the title, which comes as the page is pulled down.
- `searchStays`: Whether the search is there without a pull, and stays while the page scrolls. The bar then keeps the colour of the page.
- `titleMenu`: What can be done with what the `title` names, a document or a project, in a menu that the title opens: a disc with an arrow stands after it.
- `rename`: Lets the title be renamed where it stands, by a row Rename at the head of its menu.

API: [GlassNavigationBar](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassNavigationBar-class.html)

## Parameters of GlassRename

- `name`: What the field starts with: the title in words, as the bar's own title can be any widget.
- `onRenamed`: Called once with the new name as the field goes, but not where the name is the same or empty.

API: [GlassRename](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassRename-class.html)

## Parameters of GlassBarRoom

- `bar`: The bar over the page.
- `builder`: Builds the page.

API: [GlassBarRoom](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassBarRoom-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions are at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
