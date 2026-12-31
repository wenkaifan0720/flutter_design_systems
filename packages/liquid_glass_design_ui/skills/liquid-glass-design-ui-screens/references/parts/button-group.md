# Button group: `GlassButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`GlassToggleGroup`](toggle-group.md) for options that stay on.
- [`GlassToolbar`](toolbar.md) for a longer set of tools.
- [`GlassSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`GlassButtonGroup(…)`

- `required List<GlassBarItem> items`: Its buttons, in reading order.
- `GlassBarPlace? place`: How large it is; the bar's around it, or `GlassBarPlace.top`, when null.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `Color? tint`: A colour to dye the glass in.
- `List<GlassMenuItem> overflow = const []`: Rows of the group's ··· menu after the buttons that have gone into it, as iOS's toolbar overflow menu: where there are any, ··· is always there.
- `bool shown = true`: Whether it is there: see `Glass.shown`.
- `Key? from`: The glass it comes out of and goes back into, by its key: see `Glass.from`.
- `Object? union`: The glass it is drawn as one with in its `GlassGroup`: see `Glass.union`.

## Its pieces

`GlassBarPlace`: `top`, `bottom`

`GlassKind`: `regular`, `clear`, `sheet`

Used with it: [`GlassBarItem`](bars.md), [`GlassMenuItem`](over-the-page.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Zoom',
        child: GlassButtonGroup(
          items: [
            GlassBarItem(
              label: const Text('Out'),
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            GlassBarItem(
              label: const Text('In'),
              onPressed: () => setState(() => zoom += 10),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}
```
