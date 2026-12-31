# App shell: `GlassTabBar`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`GlassTabBar.rail`](navigation-rail.md) for the rail alone.
- [`GlassSegmentedControl`](tabs.md) for the sections of one page.

## How it is made

`GlassTabBar(…)`

- `required List<GlassTab> tabs`: The tabs, at least two.
- `required int index`: The chosen tab.
- `required ValueChanged<int>? onChanged`: Called when a finger, a key or a screen reader chooses another tab.
- `VoidCallback? onChosenAgain`: Called when the chosen tab is pressed once more, by a finger, a key or a screen reader: bring its page back to the top, or to its first page.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `Brightness? brightness`: Light or dark; the platform's when null.
- `Color? color`: The colour of the chosen tab: the page's accent when null, and on a `tint` of at least half its strength the names' colour.
- `Color? tint`: The colour of the glass; plain glass when null.
- `String? semanticLabel`: The name for a screen reader.
- `ScrollController? controller`: The page over which the bar lies, for `shrinksOnScroll`.
- `bool shrinksOnScroll = false`: Whether a bar along the bottom gets small as the page of `controller` scrolls down, as `GlassNavigationBar.hidesOnScroll` lets the bar at the top go.
- `bool backOnScrollUp = false`: Whether a bar that `shrinksOnScroll` comes back whole as soon as its page is scrolled back up 16 points, as Apple's documentation has it, and not only at the top.
- `Widget? accessory`: What stands on glass of its own over a bar along the bottom, as wide as it, as a player of what is playing: 48 points high, 8 over the bar.
- `GlassSearchTab? search`: A search tab at the end of a bar along the bottom.
- `GlassMoreTab? more`: The last tab of a bar along the bottom that has more than five places, `search` counted: the bar shows the first four tabs and More, or the first three, search and More.

`GlassTabBar.strip(…)`: A strip of names along the top of a wide screen, as on an iPad: each tab as wide as its name, the chosen one in bold. Also takes `VoidCallback? onShowSidebar`, `String? showSidebarLabel`. Without `controller`, `shrinksOnScroll`, `backOnScrollUp`, `accessory`, `more`.

`GlassTabBar.rail(…)`: A bar that stands upright at the side of a tablet's or a desktop's window, its tabs one under another: an icon above each name, all of one height. Also takes `Widget? leading`, `Widget? trailing`, `GlassShape? shape`. Without `controller`, `shrinksOnScroll`, `backOnScrollUp`, `accessory`, `search`, `more`.

`GlassTabBar.shownOf(tabs, …)` gives `int`: How many of `tabs`, from the first, a bar along the bottom with a `more` shows, `search` or not: the rest are for the page behind More.

- `List<GlassTab> tabs`: The tabs, at least two.
- `bool search = false`: A search tab at the end of a bar along the bottom.

## Its pieces

`GlassKind`: `regular`, `clear`, `sheet`

`GlassMoreTab(…)`

- `required bool open`: Whether the page behind More shows.
- `required VoidCallback onPressed`: Called when More is pressed, chosen or not, and when a search opened from it closes.

`GlassSearchTab(…)`

- `String? label`: What the tab is called, and what a screen reader calls its button; "Search", in the app's language, when null.

`GlassSearchTab.field(…)`: Search in the bar: a round button of its own at the bar's end, which opens into a search field with the keyboard when chosen, the tabs folding into the circle of the tab chosen before. Also takes `TextEditingController? controller`, `FocusNode? focusNode`, `String? hintText`, `ValueChanged<String>? onChanged`, `ValueChanged<String>? onSubmitted`.

`GlassShape.capsule()`

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

`GlassTab(…)`

- `required String label`: Its name, which a screen reader says too.
- `Widget? icon`: Shown above the `label` in a bar along the bottom and on a rail; a strip leaves it out.

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  // A phone's shell: the page fills the window and the tab bar floats over its foot.
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
      ),
      PositionedDirectional(
        start: 0,
        end: 0,
        bottom: 0,
        child: SafeArea(
          top: false,
          child: GlassTabBar(
            semanticLabel: 'Workspace',
            index: selected,
            onChanged: (next) => setState(() => selected = next),
            tabs: const [
              GlassTab(label: 'Home', icon: Icon(CupertinoIcons.house_fill)),
              GlassTab(label: 'Search', icon: Icon(CupertinoIcons.search)),
            ],
          ),
        ),
      ),
    ],
  );
}
```
