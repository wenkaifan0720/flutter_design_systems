# Navigation rail: `GlassTabBar.rail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`GlassTabBar`](navigation-bar.md) on a phone.
- [`GlassSidebar`](navigation-drawer.md) for more places, or longer names.
- [`GlassTabBar`](app-shell.md) to change between them as the window changes.

## How it is made

`GlassTabBar.rail(…)`

- `required List<GlassTab> tabs`: The tabs, at least two.
- `required int index`: The chosen tab.
- `required ValueChanged<int>? onChanged`: Called when a finger, a key or a screen reader chooses another tab.
- `VoidCallback? onChosenAgain`: Called when the chosen tab is pressed once more, by a finger, a key or a screen reader: bring its page back to the top, or to its first page.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `Brightness? brightness`: Light or dark; the platform's when null.
- `Color? color`: The colour of the chosen tab: the page's accent when null, and on a `tint` of at least half its strength the names' colour.
- `Color? tint`: The colour of the glass; plain glass when null.
- `String? semanticLabel`: The name for a screen reader.
- `Widget? leading`: What is above the tabs, such as the app's logo.
- `Widget? trailing`: What is at the bottom, such as a button or a picture of the user.
- `GlassShape? shape`: The outline of the rail.

## Its pieces

`GlassScope(…)`: Holds the page that the glass inside it looks through: put one around each screen's content.

- `bool? reduceTransparency`: Whether the glass on it lets through only a hint of what is behind it, for people who read it better that way.
- `GlassAccent? accent`: The accent of the parts on it given no colour of their own, and of the ring that shows where the keyboard is.
- `double? tintAmount`: How tinted the glass on it is, from -1 to 1, as Apple's Tint Amount in Settings > Appearance > Liquid Glass: -1 is its clear end, where glass lets more of the page through and frosts it less, 0 its default, and 1 its tinted end, where glass is more opaque and frosted more, so that what is on it stands out more.
- `Widget? child`: What is on it.

Has to be true: `tintAmount == null || (tintAmount >= -1 && tintAmount <= 1)`.

Used with it: [`GlassAvatar`](avatar.md), [`GlassCard`](card.md), [`GlassTab`](navigation-bar.md).

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;

  static const pages = [
    ['Meet at the west entrance.', 'Bring the route note.'],
    ['Recent: west entrance'],
  ];

  // A tab bar upright at the side of a tablet's or a desktop's window, as high as the page beside it: there it has the corners of the cards.
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassTabBar.rail(
          semanticLabel: 'Destinations',
          index: selected,
          onChanged: (next) => setState(() => selected = next),
          leading: Icon(
            CupertinoIcons.compass_fill,
            size: 30,
            color: GlassScope.accentOf(context),
            semanticLabel: 'Riverside Walks',
          ),
          trailing: const GlassAvatar(
            initials: 'AL',
            size: 32,
            semanticLabel: 'Ana Lee',
          ),
          tabs: const [
            GlassTab(label: 'Home', icon: Icon(CupertinoIcons.house_fill)),
            GlassTab(label: 'Search', icon: Icon(CupertinoIcons.search)),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ListView(
            children: [
              Text(
                selected == 0 ? 'Home page' : 'Search page',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final line in pages[selected]) ...[
                const SizedBox(height: 12),
                GlassCard(child: Text(line)),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
```
