# Keyboard key in Liquid Glass

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Reset a counter

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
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
        GlassButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            GlassKeyCap(child: Text('Esc')),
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
  const GlassApp(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

- `child`: Its sign: a `Text`, or an icon as large as the text.
- `held`: Whether the key is down.
- `brightness`: Light or dark; the platform's when null.
- `GlassShortcut`: A whole shortcut, such as ⌘ S, in the platform’s order and signs.

API: [GlassKeyCap](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassKeyCap-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Count one and use Enter or Space to increment. The displayed key is a hint. Its Escape shortcut works while the button holds focus.
- **Screen readers.** Read the key label together with “Reset count”. The count appears after the hint.
- **Direction and type.** The key and its description follow reading order and can wrap at larger text sizes.
