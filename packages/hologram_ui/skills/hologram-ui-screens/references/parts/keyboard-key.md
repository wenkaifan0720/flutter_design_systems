# Keyboard key: `HologramKbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`HologramKbd(label, …)`

- `String label`: The name of the key.
- `String? semanticLabel`: What a screen reader says instead of the label.

Used with it: [`HologramButton`](button.md).

## Reset a counter

Press Count one a few times, then press Escape to set the count back to zero.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:flutter/services.dart';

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
        HologramButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            HologramKbd.shortcut(context, reset),
            const Text('Reset count'),
          ],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}
```
