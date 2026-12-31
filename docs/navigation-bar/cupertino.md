# Bottom navigation bar in Cupertino (Flutter)

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/cupertino.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/cupertino.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/cupertino.md) for the sections of one page.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Switch destinations

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const items = [
    BottomNavigationBarItem(icon: Icon(CupertinoIcons.house), label: 'Home'),
    BottomNavigationBarItem(icon: Icon(CupertinoIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(selected == 0 ? 'Home page' : 'Search page'),
        const SizedBox(height: 12),
        CupertinoTabBar(
          currentIndex: selected,
          onTap: (next) => setState(() => selected = next),
          items: items,
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: SwitchDestination())),
  ),
);
```

## Parameters

- `items`: The tabs, as BottomNavigationBarItem icons with labels.
- `currentIndex`: The index of the current place.
- `onTap`: Called with the index of the chosen place.
- `activeColor`: The colour of the current place.
- `iconSize`: The size of the icons.

API: [CupertinoTabBar](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the bar is one Tab stop: the arrow keys go along it, and Enter or Space opens a place. A bar on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The first place stands at the reading start. Keep labels to a word: at 200% text they share the width of a phone.
