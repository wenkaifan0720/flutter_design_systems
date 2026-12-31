# Keyboard key: `Fluent2Kbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`Fluent2Kbd(keys)`

- `List<String> keys`: The names of the keys; empty with `Fluent2Kbd.shortcut`.

`Fluent2Kbd.shortcut(…)`: The keys of `shortcut`, written as the platform does: "Ctrl+Shift+N", or "⇧ ⌘ N" on macOS and iOS. Also takes `MenuSerializableShortcut shortcut`. Without `keys`.

Used with it: [`Fluent2Button`](button.md).

## Reset a counter

Press Count one a few times, then press Escape to set the count back to zero.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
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
        Fluent2Button(
          onPressed: () => setState(() => count++),
          child: Text('Count one'),
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [Fluent2Kbd.shortcut(reset), Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}
```
