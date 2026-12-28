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

- `destinations`: The pages to switch between, each with an icon and a label.
- `selectedIndex`: The index of the page shown.
- `onDestinationSelected`: Called with the index of the chosen page.
- `header`: Content above the items.
- `footer`: Content at the bottom of the rail.
- `isCollapsed`: Set to true to show only the icons.

API: [SpectrumSideNavigation](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSideNavigation-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the destinations and move down the rail. Activate Search if moving focus alone leaves Home selected.
- **Screen readers.** Inspect the destination names and selected state, then read the content next to the rail.
- **Direction and type.** The rail sits at the reading start. Switch to RTL to move it to the other side of the content and try larger text at phone width.
