# Keyboard key in Fluent

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Reset a counter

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

- `shortcut`: The shortcut to write; null with the plain constructor.

API: [Fluent2Kbd](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Kbd-class.html)

## Shared behaviour

- **Keyboard and focus.** The label takes no focus. The shortcut itself is the app’s to set up.
- **Screen readers.** Put the name of the command beside the key, so that the two are read together.
- **Direction and type.** The key stands beside its command in reading order.
