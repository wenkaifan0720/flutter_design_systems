# Navigation drawer: `TermSideBar`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`TermNavigationRail`](navigation-rail.md) for a few places with short names.
- [`TermNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`TermTree`](tree-view.md) for folders within folders.

## How it is made

`TermSideBar(…)`

- `Widget? title`: The title in the frame.
- `required List<TermNavigationDestination> destinations`: The pages.
- `required int selectedIndex`: The open page.
- `required ValueChanged<int>? onDestinationSelected`: Called with the page that is pressed.
- `List<Widget> children = const []`: What is below the pages, such as a list of projects.

Used with it: [`TermNavigationDestination`](screen.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    TermNavigationDestination(label: Text('Home'), glyph: Text('#')),
    TermNavigationDestination(label: Text('Search'), glyph: Text('?')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TermSideBar(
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
```
