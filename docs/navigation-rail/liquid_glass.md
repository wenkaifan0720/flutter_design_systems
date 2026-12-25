# Navigation rail in Liquid Glass

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/liquid_glass.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/liquid_glass.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/liquid_glass.md) to change between them as the window changes.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Navigate along a rail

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

  static const pages = [
    ['Meet at the west entrance.', 'Bring the route note.'],
    ['Recent: west entrance'],
  ];

  // A tab bar upright at the side of a tablet's or a desktop's window, as high as the page beside it: there it has the corners of the cards.
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassTabBar.rail(
          semanticLabel: 'Destinations',
          index: selected,
          onChanged: (next) => setState(() => selected = next),
          leading: Icon(
            CupertinoIcons.compass_fill,
            size: 30,
            color: GlassScope.accentOf(context),
            semanticLabel: 'Riverside Walks',
          ),
          trailing: const GlassAvatar(
            initials: 'AL',
            size: 32,
            semanticLabel: 'Ana Lee',
          ),
          tabs: const [
            GlassTab(label: 'Home', icon: Icon(CupertinoIcons.house_fill)),
            GlassTab(label: 'Search', icon: Icon(CupertinoIcons.search)),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ListView(
            children: [
              Text(
                selected == 0 ? 'Home page' : 'Search page',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final line in pages[selected]) ...[
                const SizedBox(height: 12),
                GlassCard(child: Text(line)),
              ],
            ],
          ),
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

- `tabs`: The places, each a name with an icon above it.
- `index`: The place chosen.
- `onChanged`: Called with the place a finger, a key or a screen reader chooses; nothing can be chosen when null.
- `leading`: What lies on the rail above its tabs, as an app’s mark.
- `trailing`: What lies at its foot, as a button or a picture of the person.
- `tint`: The colour of its glass; plain glass when null. The names are white or black, whichever reads better on it.
- `shape`: Its outline. When null, its ends are round about its first and last tab; with something at both ends and up to three tabs it is a capsule, and in a place that makes it higher it has a card’s corners.
- `semanticLabel`: What a screen reader calls it.

API: [GlassTabBar.rail](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTabBar/GlassTabBar.rail.html)

## Shared behaviour

- **Keyboard and focus.** Focus the destinations and move down the rail. Activate Search if moving focus alone leaves Home selected.
- **Screen readers.** Inspect the destination names and selected state, then read the content next to the rail.
- **Direction and type.** The rail sits at the reading start. Switch to RTL to move it to the other side of the content and try larger text at phone width.
