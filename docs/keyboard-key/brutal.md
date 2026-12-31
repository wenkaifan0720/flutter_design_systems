# Keyboard key in Brutalism

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Reset a counter

```dart
import 'package:brutal_ui/brutal_ui.dart';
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
        BrutalButton(
          child: Text('Count one'),
          onPressed: () => setState(() => count++),
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [BrutalKbd.shortcut(reset), Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

- `activator`: The shortcut whose keys are shown, with `BrutalKbd.shortcut`.

API: [BrutalKbd](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalKbd-class.html)

## Shared behaviour

- **Keyboard and focus.** The label takes no focus. The shortcut itself is the app’s to set up.
- **Screen readers.** Put the name of the command beside the key, so that the two are read together.
- **Direction and type.** The key stands beside its command in reading order.
