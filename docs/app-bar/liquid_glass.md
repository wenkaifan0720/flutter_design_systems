# App bar in Liquid Glass

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/liquid_glass.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/liquid_glass.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/liquid_glass.md) for the name of one part of a page.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Save a note from the app bar

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});

  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassNavigationBar(
        // Nothing scrolls under this bar.
        scrollEdge: false,
        title: const Text('Notes'),
        trailing: [
          GlassButtonGroup(
            items: [
              GlassBarItem(
                label: const Text('Save'),
                onPressed: () => setState(() => saved = true),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: The title, mostly a `Text`: 17 points semibold, or 15 over a `subtitle`; 34 points bold when `large`.
- `subtitle`: Words under the small title, 12 points in a soft grey.
- `leading`: What lies at the start: groups of buttons.
- `trailing`: What lies at the end: groups of buttons.
- `large`: Whether the title stands large under the buttons.
- `smallTitle`: Whether the small title shows in the middle of the bar; with `large`, once the large one has gone under the buttons. Off where something else holds the middle, as an iPad's tabs along the top do; without `large` the title then has a line of its own under the buttons.
- `controller`: What scrolls under the bar, for a `large` title to go up with it, and for the soft edge to come once something is under the bar.
- `edge`: Whether what scrolls under the bar is blurred and veiled, so that the bar stands clear of it, as on iOS.

API: [GlassNavigationBar](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassNavigationBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions stand at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
