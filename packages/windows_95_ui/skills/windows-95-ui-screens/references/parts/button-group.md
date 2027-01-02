# Button group: `Win95ButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`Win95ToggleGroup`](toggle-group.md) for options that stay on.
- [`Win95Toolbar`](toolbar.md) for a longer set of tools.
- [`Win95SplitButton`](split-button.md) for one main action and its variants.

## How it is made

`Win95ButtonGroup(…)`

- `required List<Widget> children`: The buttons, from the start to the end: `Win95Button`s and `Win95IconButton`s.
- `String? semanticLabel`: What the buttons are for, for a screen reader.

Used with it: [`Win95Button`](button.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        child: Win95ButtonGroup(
          children: [
            Win95Button(
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
              child: Text('Out'),
            ),
            Win95Button(
              onPressed: () => setState(() => zoom += 10),
              child: Text('In'),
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
