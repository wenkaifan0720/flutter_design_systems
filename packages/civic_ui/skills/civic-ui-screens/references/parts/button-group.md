# Button group: `CivicButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`CivicToggleGroup`](toggle-group.md) for options that stay on.
- [`CivicToolbar`](toolbar.md) for a longer set of tools.
- [`CivicSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`CivicButtonGroup(…)`

- `required List<Widget> children`: The buttons and links, the most important first.

Used with it: [`CivicButton`](button.md).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        child: CivicButtonGroup(
          children: [
            CivicButton(
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
              child: Text('Out'),
            ),
            CivicButton(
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
