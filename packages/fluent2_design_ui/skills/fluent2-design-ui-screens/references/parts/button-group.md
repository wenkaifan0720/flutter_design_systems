# Button group: `Fluent2ToolbarGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`Fluent2ToolbarToggleGroup`](toggle-group.md) for options that stay on.
- [`Fluent2Toolbar`](toolbar.md) for a longer set of tools.
- [`Fluent2SplitButton`](split-button.md) for one main action and its variants.

## How it is made

`Fluent2ToolbarGroup(…)`

- `required List<Fluent2ToolbarItem> items`: The buttons, toggles and dividers, in order.
- `required String semanticLabel`: The name for a screen reader.
- `bool vertical = false`: Whether they are one below the other.

## Its pieces

`Fluent2ToolbarItem.button(…)`: A button, a toggle, a button with a menu or a divider in a `Fluent2Toolbar` or a `Fluent2ToolbarGroup`.

- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `required Widget icon`: The icon; null for a divider.
- `required String label`: The label, shown with `showLabel`, and the name for a screen reader.
- `required VoidCallback? onPressed`: Called when a button is pressed; null disables it.
- `bool showLabel = false`: Whether the label is shown after the icon.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S", shown in the tooltip and in the menu of a toolbar without room for the button.
- `String? tooltip`: The tooltip, for more than the `label` says; null shows the label of an item that shows only its icon, and the `shortcut`.

`Fluent2ToolbarItem.toggle(…)`: A button that is on or off, with `icon`. Also takes `required bool checked`, `required ValueChanged<bool>? onChanged`, `Widget? checkedIcon`. Without `onPressed`.

`Fluent2ToolbarItem.menu(…)`: A button that opens a menu with `entries`, with `icon`. Also takes `required List<RawMenuEntry> entries`. Without `onPressed`, `shortcut`.

`Fluent2ToolbarItem.divider(…)`: A line between two groups of buttons. Without `icon`, `label`, `onPressed`, `showLabel`, `shortcut`, `tooltip`.

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class AdjustZoom extends StatefulWidget {
  const AdjustZoom({super.key});

  @override
  State<AdjustZoom> createState() => _AdjustZoomState();
}

class _AdjustZoomState extends State<AdjustZoom> {
  int zoom = 100;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2ToolbarGroup(
        semanticLabel: 'Zoom',
        items: [
          Fluent2ToolbarItem.button(
            icon: Icon(Fluent2Icons.subtract),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          Fluent2ToolbarItem.button(
            icon: Icon(Fluent2Icons.add),
            label: 'Zoom in',
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}
```
