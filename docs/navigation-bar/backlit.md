# Bottom navigation bar in Backlit

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/backlit.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/backlit.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/backlit.md) for the sections of one page.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Switch destinations

The bar glows. The chosen place is brighter, and the light at its edge glides to the next one.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 48),
      BacklitNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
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

API: [BacklitNavigationBar](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitNavigationBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Follow the focus indicator through the destinations. Most bars accept Tab or the arrows to reach Search and Enter to choose it.
- **Screen readers.** Read both destination names and inspect the selected state. The content identifies the page that opened.
- **Direction and type.** Compare destination order in RTL. At 200% text, check the labels beneath or beside the icons.
