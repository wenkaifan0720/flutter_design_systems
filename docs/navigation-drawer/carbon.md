# Navigation drawer in IBM Carbon

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/carbon.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/carbon.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/carbon.md) for folders within folders.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose from a sidebar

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
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: CarbonSideNavigation(
              destinations: destinations,
              selectedIndex: selected,
              onDestinationSelected: (next) => setState(() => selected = next),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(selected == 0 ? 'Home page' : 'Search page'),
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
- `header`: What sits above the destinations: the app's name, one line. Its text uses `CarbonTextTheme.headingCompact01` unless it sets its own style, in a band as tall as a desktop `CarbonAppBar` with its capitals centred, so the name's baseline is the page title's beside it and `Text('Shelf')` is enough.
- `action`: A key under the header (a screen's main action).
- `footer`: What sits at the foot of the column.
- `style`: Overrides, over `CarbonThemeData.navigationStyle`: the column's fill (`RawStyle.backgroundColor`), the rule along it (`RawStyle.side`, else `RawStyle.sideColor`), its width (`RawStyle.fixedSize`, at most `RawStyle.maximumSize`; `width` of its own); each destination, for its state (selected for the current one, hovered, pressed, focused): its overlay (`RawStyle.overlayColor`), its icon (`RawStyle.iconColor`, `RawStyle.iconSize`), its name (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its height (`RawStyle.minimumSize`), its padding (`RawStyle.padding`; a side column's rows), its pointer (`RawStyle.mouseCursor`) and the mark round the current place: its line (`RawStyle.side`, else `RawStyle.sideColor`, for the selected state), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`) and `RawStyle.shadows`.

API: [CarbonSideNavigation](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSideNavigation-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the panel and follow the focus indicator to a destination. Activate it to change the page.
- **Screen readers.** Read the destination names and inspect which is selected. Continue past the panel for the current page.
- **Direction and type.** Switch to RTL to move the panel to the reading start. At larger type, inspect each destination’s label in the open panel.
