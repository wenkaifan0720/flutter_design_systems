# Keyboard key: `CivicKbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`CivicKbd(label, …)`

- `String label`: The name of the key.
- `String? semanticLabel`: The name for a screen reader, such as "Command" for "⌘"; the names of the keys when null.

`CivicKbd.combination(…)`: Keys that are pressed together, with a plus between them, such as `CivicKbd.combination(['Ctrl', 'K'])`. Also takes `List<String> keys`. Without `label`.

Used with it: [`CivicButton`](button.md).

## Reset a counter

Press Count one a few times, then press Escape to set the count back to zero.

```dart
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/services.dart';

class ResetCounter extends StatefulWidget {
  const ResetCounter({super.key});
  @override
  State<ResetCounter> createState() => _ResetCounterState();
}

class _ResetCounterState extends State<ResetCounter> {
  int count = 0;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape): () =>
          setState(() => count = 0),
    },
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        CivicButton.secondary(
          expand: false,
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Count: $count. Press '),
              const WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: CivicKbd('Esc', semanticLabel: 'Escape'),
              ),
              const TextSpan(text: ' to reset it.'),
            ],
          ),
        ),
      ],
    ),
  );
}
```
