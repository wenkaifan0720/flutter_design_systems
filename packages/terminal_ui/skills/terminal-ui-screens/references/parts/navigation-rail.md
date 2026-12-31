# Navigation rail: `TermNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`TermNavigationBar`](navigation-bar.md) on a phone.
- [`TermSideBar`](navigation-drawer.md) for more places, or longer names.
- [`TermScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`TermNavigationRail(…)`

- `required List<TermNavigationDestination> destinations`: The pages.
- `required int selectedIndex`: The open page.
- `required ValueChanged<int>? onDestinationSelected`: Called with the page that is pressed.

Used with it: [`TermNavigationDestination`](screen.md).

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TermNavigationRail(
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
```
