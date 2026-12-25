# Keyboard key: `FrostedKbd`

A keyboard key label shows which key runs a command. Place it beside the name of the command, within the part of the interface where the shortcut works.

## How it is made

`FrostedKbd(label, …)`

- `String label`: Escape key shown beside the reset command.
- `String? semanticsLabel`: What a screen reader says; null says the keys.

`FrostedKbd.combo(…)`: Keys pressed together. Also takes `List<String> keys`. Without `label`.

Used with it: [`FrostedButton`](button.md).

## Reset a counter

Activate Count one a few times. With focus still in the example, press Escape to reset the count.

```dart
import 'package:frosted_ui/frosted_ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;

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
        FrostedButton(
          onPressed: () => setState(() => count++),
          child: Text('Count one'),
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [FrostedKbd('Esc'), Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}
```
