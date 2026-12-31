# Keyboard key: `ApplianceKbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`ApplianceKbd(label)`

- `Widget? label`: The label: a `Text` or any widget; null for a `shortcut`.

`ApplianceKbd.shortcut(…)`: A key for each part of `shortcut`. Also takes `MenuSerializableShortcut shortcut`. Without `label`.

Used with it: [`ApplianceButton`](button.md).

## Reset a counter

Press Count one a few times, then press Escape to set the count back to zero.

```dart
import 'package:appliance_ui/appliance_ui.dart';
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
        ApplianceButton(
          child: Text('Count one'),
          onPressed: () => setState(() => count++),
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [ApplianceKbd.shortcut(reset), Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}
```
