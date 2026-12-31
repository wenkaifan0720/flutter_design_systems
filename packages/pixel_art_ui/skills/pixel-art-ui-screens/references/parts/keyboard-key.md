# Keyboard key: `PixelKbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`PixelKbd(label, …)`

- `String label`: What is on the key.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Reset a counter

Press Count one a few times, then press Escape to set the count back to zero.

```dart
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ResetCounter extends StatefulWidget {
  const ResetCounter({super.key});

  @override
  State<ResetCounter> createState() => _ResetCounterState();
}

class _ResetCounterState extends State<ResetCounter> {
  static const reset = SingleActivator(LogicalKeyboardKey.escape);
  int count = 0;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {reset: () => setState(() => count = 0)},
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const PixelGapY(6),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            PixelKbd.shortcut(context, reset),
            const Text('Reset count'),
          ],
        ),
        const PixelGapY(6),
        Text('Count: $count'),
      ],
    ),
  );
}
```
