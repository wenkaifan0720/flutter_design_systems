# Toolbar: `GlassToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`GlassButtonGroup`](button-group.md) for two to four buttons.
- [`GlassMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`GlassNavigationBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`GlassToolbar(…)`

- `required List<Widget> children`: The groups of buttons, texts and spacers, in reading order.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`GlassCustomizableGroup(…)`: Buttons on one glass whose order the person chooses, as in the toolbar of a Mac's app.

- `required List<GlassCustomizableItem> items`: Every item there is, in the bar or not.
- `required List<String>? order`: The ids of the items in the bar, in reading order; null for those that are `GlassCustomizableItem.shownAtFirst`, as `items` has them.
- `required ValueChanged<List<String>>? onOrderChanged`: Called with the new order when the person has let go of an item.
- `List<GlassMenuItem> overflow = const []`: See `GlassButtonGroup.overflow`.
- `GlassBarPlace? place`: See `GlassButtonGroup.place`.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `Brightness? brightness`: Light or dark; null follows the platform.

`GlassCustomizableItem(…)`: One button of a `GlassCustomizableGroup`.

- `required String id`: What it is known by in the saved order: the same in every version of the app, and another for each item of the group.
- `required GlassBarItem item`: The button.
- `bool removable = true`: Whether it may be taken out of the bar.
- `bool shownAtFirst = true`: Whether it is in the bar before the person has arranged it.

`GlassDevice`: `mobile`, `desktop`

Used with it: [`GlassBarItem`](bars.md), [`GlassBarSpacer`](bars.md), [`GlassButton`](button.md), [`GlassButtonGroup`](button-group.md), [`GlassDeviceScope`](app-and-page.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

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
```

## Let people arrange the tools

Press Customize toolbar, then drag a tool into the bar, along it or out of it, or press it. Show as List does the same with the keyboard. The order is your app's to keep: save the list that `onOrderChanged` gives, and pass it back as `order` at the next start.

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
```
