# Button group: `LedgerButtonRow`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`LedgerToggleGroup`](toggle-group.md) for options that stay on.
- [`LedgerToolbar`](toolbar.md) for a longer set of tools.
- [`LedgerSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`LedgerButtonRow(…)`

- `required List<Widget> children`: The buttons.

Used with it: [`LedgerButton`](button.md).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        child: LedgerButtonRow(
          children: [
            LedgerButton(
              Text('Out'),
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            LedgerButton(
              Text('In'),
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
