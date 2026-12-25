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

## Parameters

- `tabs`: The tabs, at least two.
- `index`: The chosen tab.
- `onChanged`: Called when a finger, a key or a screen reader chooses another tab.
- `kind`: Regular or clear glass.
- `color`: The colour of the chosen tab; blue when null.
- `tint`: The colour of the glass; plain glass when null. On it the names are white, or black on a light colour.
- `semanticLabel`: What a screen reader calls the bar.
- `GlassTab`: One tab: its name and its icon.

API: [GlassTabBar](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Follow the focus indicator through the destinations. Most bars accept Tab or the arrows to reach Search and Enter to choose it.
- **Screen readers.** Read both destination names and inspect the selected state. The content identifies the page that opened.
- **Direction and type.** Compare destination order in RTL. At 200% text, check the labels beneath or beside the icons.
