# Bottom navigation bar: `GlassTabBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`GlassTabBar.rail`](navigation-rail.md) on a wider window.
- [`GlassSidebar`](navigation-drawer.md) for more places than fit.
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

Has to be true: `!shrinksOnScroll || controller != null`.

`GlassTabBar.strip(…)`: A strip of names along the top of a wide screen, as on an iPad: each tab as wide as its name, the chosen one in bold. Also takes `VoidCallback? onShowSidebar`, `String? showSidebarLabel`. Without `controller`, `shrinksOnScroll`, `backOnScrollUp`, `accessory`, `more`.

`GlassTabBar.rail(…)`: A bar that stands upright at the side of a tablet's or a desktop's window, its tabs one under another: an icon above each name, all of one height. Also takes `Widget? leading`, `Widget? trailing`, `GlassShape? shape`. Without `controller`, `shrinksOnScroll`, `backOnScrollUp`, `accessory`, `search`, `more`.

`GlassTabBar.shownOf(tabs, …)` gives `int`: How many of `tabs`, from the first, a bar along the bottom with a `more` shows, `search` or not: the rest are for the page behind More.

- `List<GlassTab> tabs`: The tabs, at least two.
- `bool search = false`: A search tab at the end of a bar along the bottom.

## Its pieces

`GlassDevice`: `mobile`, `desktop`

`GlassKind`: `regular`, `clear`

`GlassMoreTab(…)`: The More tab of a `GlassTabBar` along the bottom, where an app has more places than a phone's bar has room for: five, search counted.

- `required bool open`: Whether the page behind More shows.
- `required VoidCallback onPressed`: Called when More is pressed, chosen or not, and when a search opened from it closes.

`GlassSearchTab(…)`: The search tab of a `GlassTabBar` along the bottom, chosen as the tab after the last of its tabs.

- `String? label`: What the tab is called, and what a screen reader calls its button; "Search", in the app's language, when null.

`GlassSearchTab.field(…)`: Search in the bar: a round button of its own at the bar's end, which opens into a search field with the keyboard when chosen, the tabs folding into the circle of the tab chosen before. Also takes `TextEditingController? controller`, `FocusNode? focusNode`, `String? hintText`, `ValueChanged<String>? onChanged`, `ValueChanged<String>? onSubmitted`.

`GlassShape.capsule()`: The outline of a `Glass`.

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

`GlassTab(…)`: One tab of a `GlassTabBar`.

- `required String label`: Its name, which a screen reader says too.
- `Widget? icon`: Shown above the `label` in a bar along the bottom and on a rail; a strip leaves it out.

Used with it: [`GlassDeviceScope`](app-and-page.md), [`GlassList`](app-and-page.md), [`GlassListRow`](list-row.md), [`GlassListSection`](grouped-list.md), [`GlassRowAccessory`](rows-and-forms.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(selected == 0 ? 'Home page' : 'Search page'),
        const SizedBox(height: 12),
        GlassTabBar(
          index: selected,
          onChanged: (next) => setState(() => selected = next),
          tabs: const [
            GlassTab(label: 'Home', icon: Icon(CupertinoIcons.house_fill)),
            GlassTab(label: 'Search', icon: Icon(CupertinoIcons.search)),
          ],
        ),
      ],
    ),
  );
}
```

## Open more places

Choose More and then Settings. The bar has room for four places and More, and the page behind More lists the others.

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class OpenMore extends StatefulWidget {
  const OpenMore({super.key});

  @override
  State<OpenMore> createState() => _OpenMoreState();
}

class _OpenMoreState extends State<OpenMore> {
  static const tabs = [
    GlassTab(label: 'Today', icon: Icon(CupertinoIcons.house_fill)),
    GlassTab(label: 'Walks', icon: Icon(CupertinoIcons.map_fill)),
    GlassTab(label: 'Photos', icon: Icon(CupertinoIcons.photo_fill)),
    GlassTab(label: 'Friends', icon: Icon(CupertinoIcons.person_2_fill)),
    GlassTab(label: 'Saved', icon: Icon(CupertinoIcons.bookmark_fill)),
    GlassTab(label: 'Settings', icon: Icon(CupertinoIcons.gear_solid)),
  ];
  int place = 0;
  bool more = false;

  void open(int next) => setState(() {
    place = next;
    more = false;
  });

  // More is for a phone's bar: with a Mac's sizes all the tabs are in it.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.mobile,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          SizedBox(
            height: 160,
            child: more
                ? GlassList(
                    children: [
                      GlassListSection(
                        children: [
                          for (
                            var i = GlassTabBar.shownOf(tabs);
                            i < tabs.length;
                            i++
                          )
                            GlassListRow(
                              title: Text(tabs[i].label),
                              accessory: GlassRowAccessory.chevron,
                              onTap: () => open(i),
                            ),
                        ],
                      ),
                    ],
                  )
                : Center(child: Text('${tabs[place].label} page')),
          ),
          GlassTabBar(
            tabs: tabs,
            index: place,
            onChanged: open,
            more: GlassMoreTab(
              open: more,
              onPressed: () => setState(() => more = true),
            ),
          ),
        ],
      ),
    ),
  );
}
```
