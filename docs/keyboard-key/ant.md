# Keyboard key in Ant Design

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Reset a counter

```dart
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: const [
            AntKbd(label: 'Esc'),
            Text('Reset count'),
          ],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

- `label`: What is on the key.
- `semanticLabel`: What a screen reader says in its place.

API: [AntKbd](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntKbd-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Count one and use Enter or Space to increment. The displayed key is a hint. Its Escape shortcut works while the button holds focus.
- **Screen readers.** Read the key label together with “Reset count”. The count appears after the hint.
- **Direction and type.** The key and its description follow reading order and can wrap at larger text sizes.
