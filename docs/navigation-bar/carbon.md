# Bottom navigation bar in IBM Carbon

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/carbon.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/carbon.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/carbon.md) for the sections of one page.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Switch destinations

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      CarbonNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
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
- `style`: Overrides, over `CarbonThemeData.navigationStyle`: the bar's background (`RawStyle.backgroundColor`), the hairline along it (`RawStyle.side`, else `RawStyle.sideColor`) and the padding round its destinations (`RawStyle.padding`, over the safe area at its foot); each destination, for its state (selected for the current one, hovered, pressed, focused): its overlay (`RawStyle.overlayColor`), its icon (`RawStyle.iconColor`, `RawStyle.iconSize`), its name (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its height (`RawStyle.minimumSize`), its pointer (`RawStyle.mouseCursor`) and the mark round the current place: its line (`RawStyle.side`, else `RawStyle.sideColor`, for the selected state), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`) and `RawStyle.shadows`.

API: [CarbonNavigationBar](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonNavigationBar-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the bar is one Tab stop: the arrow keys go along it, and Enter or Space opens a place. In the others each place is a stop.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The first place stands at the reading start. Keep labels to a word: at 200% text they share the width of a phone.
