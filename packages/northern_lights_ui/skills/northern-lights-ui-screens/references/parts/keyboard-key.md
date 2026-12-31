# Keyboard key: `AuroraKbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`AuroraKbd(label, …)`

- `String label`: What is on the key.
- `String? semanticLabel`: The name for a screen reader, if `label` is a symbol.

Used with it: [`AuroraButton`](button.md).

## Reset a counter

Press Count one a few times, then press Escape to set the count back to zero.

```dart
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [const AuroraKbd('Esc'), const Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}
```
