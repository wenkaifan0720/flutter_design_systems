# Button group: `ExpressiveButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`ExpressiveToggleGroup`](toggle-group.md) for options that stay on.
- [`ExpressiveFloatingToolbar`](toolbar.md) for a longer set of tools.
- [`ExpressiveSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`ExpressiveButtonGroup(…)`

- `required List<Widget> children`: The buttons, in order.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size of the buttons, which decides the space between them.
- `bool expand = false`: Whether the buttons share the available width equally.
- `List<double>? weights`: The part of the width for each button; 0 for one that keeps its own width.
- `double expandedRatio = ExpressiveButtonGroupBehavior.expandedRatio`: How much wider a pressed button gets, as a part of its width.

Has to be true: `weights == null || weights.length == children.length`.

## Its pieces

`ExpressiveButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

Used with it: [`ExpressiveFilledButton`](button.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        child: ExpressiveButtonGroup(
          children: [
            ExpressiveFilledButton.tonal(
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
              child: Text('Out'),
            ),
            ExpressiveFilledButton.tonal(
              child: Text('In'),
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
