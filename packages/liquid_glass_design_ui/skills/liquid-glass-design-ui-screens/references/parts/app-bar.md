# App bar: `GlassNavigationBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`GlassToolbar`](toolbar.md) for the tools that work on the content.
- [`GlassMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`GlassListSection`](section-header.md) for the name of one part of a page.

## How it is made

`GlassNavigationBar(…)`

- `Widget? title`: The title, mostly a `Text`: 17 points semibold, or 15 over a `subtitle`; 34 points bold when `large`, or 22 over a `subtitle` with `titleInRow`.
- `Widget? subtitle`: A small grey text under the title, on one line.
- `List<GlassMenuItem> titleMenu = const []`: What can be done with what the `title` names, a document or a project, in a menu that the title opens: a disc with an arrow stands after it.
- `GlassRename? rename`: Lets the title be renamed where it stands, by a row Rename at the head of its menu.
- `List<Widget> leading = const []`: What is at the start: groups of buttons.
- `List<Widget> trailing = const []`: What is at the end: groups of buttons.
- `bool large = false`: Whether the title stands large under the buttons, or with `titleInRow` beside them.
- `bool titleInRow = false`: Whether a `large` title stands in the row of the buttons, at its start, rather than under them, as in Apple's Music and App Store: the page starts right under the row then.
- `bool smallTitle = true`: Whether the small title shows in the middle of the bar; with `large`, once the large one has gone under the buttons.
- `ScrollController? controller`: What scrolls under the bar, for a `large` title to go up with it, and for the soft edge to come once something is under the bar.
- `bool hidesOnScroll = false`: Whether the bar goes away while the page of `controller` scrolls down, as on iOS, and comes back, by the rules a `GlassTabBar` that `GlassTabBar.shrinksOnScroll` follows its page by.
- `bool backOnScrollUp = true`: Whether a bar that `hidesOnScroll` comes back as soon as its page is scrolled up 16 points, as iOS's does; otherwise only at the top.
- `bool scrollEdge = true`: Whether the content that scrolls under the bar is blurred, so that the bar stays easy to read, as on iOS.
- `GlassScrollEdgeStyle? scrollEdgeStyle`: How what scrolls under the bar is veiled.
- `Color? scrollEdgeColor`: The colour of the page under the bar. In a `GlassBarRoom` the bar finds it by itself; give it where a picture or a part of your own fills the page.
- `bool shown = true`: Whether it is there.
- `GlassToolbarSearch? search`: A `GlassToolbarSearch` under the title, which comes as the page is pulled down.
- `bool searchStays = false`: Whether the search is there without a pull, and stays while the page scrolls. The bar then keeps the colour of the page.
- `bool searchInMiddle = false`: Whether on an iPad the `search` lies in the middle of the bar, in all the room between the title, which goes to the start, and the buttons at the end, as iOS's toolbar principal placement; the bar then needs no `GlassBarRoom` for it.
- `Brightness? brightness`: Light or dark words; the platform's when null.

## Its pieces

`GlassDevice`: `mobile`, `desktop`

`GlassRename(…)`: Lets the title of a `GlassNavigationBar` be renamed where it stands, as a document's on iOS.

- `required String name`: What the field starts with: the title in words, as the bar's own title can be any widget.
- `required ValueChanged<String> onRenamed`: Called once with the new name as the field goes, but not where the name is the same or empty.

`GlassScrollEdgeStyle`: `hard`, `soft`

`GlassToolbarSearch(…)`: The search among the buttons of a `GlassToolbar`, as Apple's in the bar at the foot of a screen: a field in the room its neighbours leave, or with `GlassToolbarSearch.button` a round button until it is used.

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Shown while it is empty; "Search", in the app's language, when null.
- `ValueChanged<String>? onChanged`: Called on every change of the words.
- `ValueChanged<String>? onSubmitted`: Called by the keyboard's search key.
- `ValueChanged<bool>? onOpenChanged`: Called as the search begins and as it ends.
- `String? closeLabel`: What a screen reader calls the round button that ends the search; "Close", in the app's language, when null.
- `String? clearLabel`: What a screen reader calls the button that clears the words; "Clear text", in the app's language, when null.
- `List<GlassSearchToken> tokens = const []`: What it searches by besides the words, each a small plate before them.
- `ValueChanged<GlassSearchToken>? onTokenRemoved`: Called with a token that was deleted, or with each as the search is cleared: leave it out of `tokens` then.
- `List<Widget> scopes = const []`: Where to search, side by side on glass of their own while the search is on; mostly a word each.
- `int scope = 0`: The chosen one of the `scopes`.
- `ValueChanged<int>? onScopeChanged`: Called as another one of the `scopes` is chosen.
- `bool enabled = true`: Whether it can be used; it is faint when not.
- `double width = 240`: How wide it is in a bar at the top, 240 as an iPad's unless you say otherwise.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass, the same as its neighbours'.
- `Brightness? brightness`: Light or dark, the same as its neighbours'; the platform's when null.

`GlassToolbarSearch.button(…)`: A round button with a lens, that the field comes out of and goes back into.

Used with it: [`GlassBarItem`](bars.md), [`GlassBarRoom`](app-and-page.md), [`GlassButtonGroup`](button-group.md), [`GlassDeviceScope`](app-and-page.md), [`GlassEmptyState`](empty-state.md), [`GlassList`](app-and-page.md), [`GlassListRow`](list-row.md), [`GlassListSection`](grouped-list.md), [`GlassMenuItem`](over-the-page.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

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
```

## Rename from the title

Press the title to open its menu and choose Rename. Type a name and press Enter to keep it, or Escape to leave it as it was.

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
```

## Keep a search in sight

Scroll the list: the title goes small, the search stays under it, and the bar keeps the grey of the page. Type some letters to see the trees that have them.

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
```
