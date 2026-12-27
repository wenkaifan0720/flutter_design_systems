# Navigation rail in IBM Carbon

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/carbon.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/carbon.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/carbon.md) to change between them as the window changes.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Navigate along a rail

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CarbonDestination(icon: Icon(CarbonIcons.home), label: 'Home'),
    CarbonDestination(icon: Icon(CarbonIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CarbonNavigationRail(
          destinations: destinations,
          selectedIndex: selected,
          onDestinationSelected: (next) => setState(() => selected = next),
        ),
        Expanded(
          child: Center(
            child: Text(selected == 0 ? 'Home page' : 'Search page'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The destinations.
- `selectedIndex`: The current place.
- `onDestinationSelected`: Called with the place chosen.
- `action`: A key over the places (a screen's main action).
- `style`: Overrides, over `CarbonThemeData.navigationStyle`: the rail's fill (`RawStyle.backgroundColor`), the rule along it (`RawStyle.side`, else `RawStyle.sideColor`), its width (`RawStyle.fixedSize`, at most `RawStyle.maximumSize`; `width` of its own) and the padding round its destinations (`RawStyle.padding`, over the safe area); each destination, for its state (selected for the current one, hovered, pressed, focused): its overlay (`RawStyle.overlayColor`), its icon (`RawStyle.iconColor`, `RawStyle.iconSize`), its name (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its height (`RawStyle.minimumSize`), its pointer (`RawStyle.mouseCursor`) and the mark round the current place: its line (`RawStyle.side`, else `RawStyle.sideColor`, for the selected state), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`) and `RawStyle.shadows`.

API: [CarbonNavigationRail](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonNavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the destinations and move down the rail. Activate Search if moving focus alone leaves Home selected.
- **Screen readers.** Inspect the destination names and selected state, then read the content next to the rail.
- **Direction and type.** The rail sits at the reading start. Switch to RTL to move it to the other side of the content and try larger text at phone width.
