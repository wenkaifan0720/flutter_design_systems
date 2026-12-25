# Keyboard key in Pixel

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Reset a counter

```dart
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const PixelGapY(6),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            PixelKbd.shortcut(context, reset),
            const Text('Reset count'),
          ],
        ),
        const PixelGapY(6),
        Text('Count: $count'),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

- `label`: The one key's legend.

API: [PixelKbd](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelKbd-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Count one and use Enter or Space to increment. The displayed key is a hint. Its Escape shortcut works while the button holds focus.
- **Screen readers.** Read the key label together with “Reset count”. The count appears after the hint.
- **Direction and type.** The key and its description follow reading order and can wrap at larger text sizes.
