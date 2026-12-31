# Navigation rail in Adobe Spectrum

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/spectrum.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/spectrum.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/spectrum.md) to change between them as the window changes.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Navigate along a rail

The rail is the side navigation without its names. Rest the pointer on an icon, or tab to it, to read its name.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    SpectrumDestination(icon: SpectrumIcon(SpectrumIcons.home), label: 'Home'),
    SpectrumDestination(
      icon: SpectrumIcon(SpectrumIcons.search),
      label: 'Search',
    ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpectrumSideNavigation(
          isCollapsed: true,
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
  const SpectrumApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The destinations, in order.
- `selectedIndex`: The index of the current destination.
- `onDestinationSelected`: Called with the index of the pressed destination; null disables all of them.
- `header`: Something above the destinations, such as the name of the app; not shown while it `isCollapsed`.
- `footer`: Something at the bottom, such as an account; not shown while it `isCollapsed`.
- `isCollapsed`: Whether only the icons are shown.

API: [SpectrumSideNavigation](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSideNavigation-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the rail is one Tab stop: Up and Down go along it, and Enter or Space opens a place. A rail on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The rail stands at the reading start, on the right in right-to-left text.
