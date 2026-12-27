# App shell

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for the sections of one page.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/cupertino.md).

## Navigate a workspace

```dart
import 'package:appliance_ui/appliance_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ApplianceScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      ApplianceDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      ApplianceDestination(
        icon: Icon(LucideIcons.search),
        label: Text('Search'),
      ),
    ],
    selectedIndex: selected,
    onSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const ApplianceScreen(
        topBar: ApplianceAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const ApplianceScreen(
        topBar: ApplianceAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `header`: Names the app beside its navigation on wider windows.
- `destinations`: The destinations, each an icon and a label, in reading order.
- `selectedIndex`: The place on screen.
- `onSelected`: Receives the place the reader chooses.
- `branches`: Builds each place’s first page; each place keeps its own pages, and choosing it again returns to its first.

API: [ApplianceScaffold](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a destination and activate it. The current page stays in the same shell while the content changes.
- **Screen readers.** Read the destinations and their selected state, then locate the content of the current page.
- **Direction and type.** Compare where navigation sits at phone and desktop widths. Try larger text and RTL while Search is selected.
