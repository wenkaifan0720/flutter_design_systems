# Bottom navigation bar in Liquid Glass

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/liquid_glass.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/liquid_glass.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/liquid_glass.md) for the sections of one page.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Switch destinations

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

void main() => runApp(
  const GlassApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Open more places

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

void main() => runApp(
  const GlassApp(
    home: Center(child: OpenMore()),
  ),
);
```

## Parameters

- `tabs`: The tabs, at least two.
- `index`: The chosen tab.
- `onChanged`: Called when a finger, a key or a screen reader chooses another tab.
- `kind`: Regular or clear glass.
- `color`: The colour of the chosen tab: the page's accent when null, and on a `tint` of at least half its strength the names' colour.
- `tint`: The colour of the glass; plain glass when null.
- `semanticLabel`: The name for a screen reader.
- `GlassTab`: One tab of a `GlassTabBar`.
- `more`: The last tab of a bar along the bottom that has more than five places, `search` counted: the bar shows the first four tabs and More, or the first three, search and More.

API: [GlassTabBar](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTabBar-class.html)

## Parameters of GlassMoreTab

- `open`: Whether the page behind More shows.
- `onPressed`: Called when More is pressed, chosen or not, and when a search opened from it closes.

API: [GlassMoreTab](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassMoreTab-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the bar is one Tab stop: the arrow keys go along it, and Enter or Space opens a place. A bar on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The first place is at the reading start. Keep labels to a word: at 200% text they share the width of a phone.
