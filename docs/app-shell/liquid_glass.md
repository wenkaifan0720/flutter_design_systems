# App shell in Liquid Glass

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/liquid_glass.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/liquid_glass.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/liquid_glass.md) for the sections of one page.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Navigate a workspace

Liquid Glass has no app shell. The example is a page with a glass tab bar over its lower end, as in an iPhone app.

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

void main() => runApp(
  const GlassApp(
    home: Center(child: NavigateWorkspace()),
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

API: [GlassTabBar](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
