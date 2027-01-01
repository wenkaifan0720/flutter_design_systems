# Toolbar in Liquid Glass

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/liquid_glass.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/liquid_glass.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/liquid_glass.md) for the title and the actions of a page.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Format a note

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassToolbar(
        semanticLabel: 'Text formatting',
        children: [
          GlassButtonGroup(
            items: [
              GlassBarItem(
                label: const Text(
                  'B',
                  semanticsLabel: '',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                semanticLabel: 'Bold',
                selected: bold,
                onPressed: () => setState(() => bold = !bold),
              ),
              GlassBarItem(
                label: const Text(
                  'I',
                  semanticsLabel: '',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
                semanticLabel: 'Italic',
                selected: italic,
                onPressed: () => setState(() => italic = !italic),
              ),
              GlassBarItem(
                label: const Text(
                  'U',
                  semanticsLabel: '',
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
                semanticLabel: 'Underline',
                selected: underline,
                onPressed: () => setState(() => underline = !underline),
              ),
            ],
          ),
          const GlassBarSpacer(),
          GlassButtonGroup(
            items: [
              GlassBarItem(
                label: const Text('Clear'),
                onPressed: () =>
                    setState(() => bold = italic = underline = false),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontStyle: italic ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Let people arrange the tools

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ArrangeTools extends StatefulWidget {
  const ArrangeTools({super.key});

  @override
  State<ArrangeTools> createState() => _ArrangeToolsState();
}

class _ArrangeToolsState extends State<ArrangeTools> {
  static const tools = {
    'Bold': CupertinoIcons.bold,
    'Italic': CupertinoIcons.italic,
    'List': CupertinoIcons.list_bullet,
    'Link': CupertinoIcons.link,
    'Photo': CupertinoIcons.photo,
    'Table': CupertinoIcons.table,
  };
  // Your app saves this list and starts with it the next time.
  List<String>? order;
  String used = 'none';

  // A phone's toolbar can't be arranged, as on an iPhone.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.desktop,
    child: SizedBox(
      height: 380,
      child: Column(
        children: [
          GlassToolbar(
            semanticLabel: 'Note tools',
            children: [
              GlassCustomizableGroup(
                order: order,
                onOrderChanged: (ids) => setState(() => order = ids),
                items: [
                  for (final MapEntry(key: name, value: icon) in tools.entries)
                    GlassCustomizableItem(
                      id: name,
                      removable: name != 'Bold',
                      shownAtFirst: name != 'Photo' && name != 'Table',
                      item: GlassBarItem(
                        icon: Icon(icon),
                        semanticLabel: name,
                        onPressed: () => setState(() => used = name),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Text('Last used: $used'),
          const SizedBox(height: 16),
          Builder(
            builder: (context) => GlassButton(
              onPressed: () => GlassCustomizableGroup.customize(context),
              child: const Text('Customize toolbar'),
            ),
          ),
          const Spacer(),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ArrangeTools()),
  ),
);
```

## Parameters

- `children`: The groups of buttons, texts and spacers, in reading order.
- `semanticLabel`: The name for a screen reader.
- `GlassButtonGroup`: Buttons on one piece of glass.
- `GlassBarSpacer`: Room that grows in a `GlassToolbar`, to push the groups on either side of it apart.

API: [GlassToolbar](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassToolbar-class.html)

## Parameters of GlassCustomizableGroup

- `items`: Every item there is, in the bar or not.
- `order`: The ids of the tools in the bar, in reading order: the list your app saved. Null is the first set.
- `onOrderChanged`: Called with the new order after each change, for your app to save.
- `overflow`: See `GlassButtonGroup.overflow`.

API: [GlassCustomizableGroup](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassCustomizableGroup-class.html)

## Parameters of GlassCustomizableItem

- `id`: What it is known by in the saved order: the same in every version of the app, and another for each item of the group.
- `item`: The button.
- `removable`: Whether it may be taken out of the bar.
- `shownAtFirst`: Whether it is in the bar before the person has arranged it.

API: [GlassCustomizableItem](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassCustomizableItem-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop, on the first tool or the one used last. Left and Right go from tool to tool and round the ends, Home and End to the first and the last. Enter or Space uses one.
- **Screen readers.** The toolbar is read with the name you give it, and each tool with its own. One that stays on is read with whether it is on.
- **Direction and type.** In right-to-left text the first tool is at the right, and Left goes to the next one.
