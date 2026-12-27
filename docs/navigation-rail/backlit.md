# Navigation rail in Backlit

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/backlit.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/backlit.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/backlit.md) to change between them as the window changes.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Navigate along a rail

The chosen place glows, and the light glides to the next one.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    BacklitDestination(icon: BacklitIcon(BacklitIcons.home), label: 'Home'),
    BacklitDestination(icon: BacklitIcon(BacklitIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 28, top: 28),
          child: BacklitNavigationRail(
            destinations: destinations,
            selectedIndex: selected,
            onDestinationSelected: (next) => setState(() => selected = next),
          ),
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
  const BacklitApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The places, each an icon and a label.
- `selectedIndex`: The place shown.
- `onDestinationSelected`: Receives the chosen place's index.
- `extended`: Whether labels stand beside the icons: the sidebar.
- `header`: Above the places.
- `footer`: At the foot of the rail.

API: [BacklitNavigationRail](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitNavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the destinations and move down the rail. Activate Search if moving focus alone leaves Home selected.
- **Screen readers.** Inspect the destination names and selected state, then read the content next to the rail.
- **Direction and type.** The rail sits at the reading start. Switch to RTL to move it to the other side of the content and try larger text at phone width.
