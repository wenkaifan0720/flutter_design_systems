# Toggle group: `GlassToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`GlassSegmentedControl`](segmented-control.md) when exactly one is always on.
- [`GlassButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`GlassCheckbox`](checkbox-group.md) for an answer in a form.

## How it is made

`GlassToggleGroup<T>(…)`

- `required Set<T> values`: The ones that are on, keys of `children`.
- `required ValueChanged<Set<T>>? onChanged`: Called with the ones that are on after a finger, a key or a screen reader turns one on or off.
- `required Map<T, Widget> children`: What there is to turn on, in this order, and how it looks: a word or a small icon.
- `Map<T, String>? semanticLabels`: What a screen reader calls each, where its child shows no words that say it (an icon, a letter in bold); the child's words when null.
- `Color? color`: The colour behind those that are on; the accent colour when null.
- `Color? trackColor`: The trough; a soft grey when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: The name for a screen reader.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  String layout = 'List';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassToggleGroup<String>(
        semanticLabel: 'Layout',
        values: {layout},
        onChanged: (next) {
          // The one that was off takes over; the one that is on stays on.
          final pressed = next.difference({layout});
          if (pressed.isNotEmpty) setState(() => layout = pressed.single);
        },
        children: const {'List': Text('List'), 'Grid': Text('Grid')},
      ),
      const SizedBox(height: 12),
      Text('Layout: $layout'),
    ],
  );
}
```
