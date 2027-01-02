# Button group: `MacOs9ButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`MacOs9ToggleGroup`](toggle-group.md) for options that stay on.
- [`MacOs9Toolbar`](toolbar.md) for a longer set of tools.
- [`MacOs9SplitButton`](split-button.md) for one main action and its variants.

## How it is made

`MacOs9ButtonGroup(…)`

- `required List<Widget> children`: The buttons, from the start to the end.
- `String? semanticLabel`: What the buttons are for, for screen readers.

Used with it: [`MacOs9Button`](button.md).

## Adjust zoom

Press Out or In to change the zoom by ten percent. The zoom is shown below the buttons.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        child: MacOs9ButtonGroup(
          children: [
            MacOs9Button(
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
              child: Text('Out'),
            ),
            MacOs9Button(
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
