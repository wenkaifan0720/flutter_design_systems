# Keyboard key

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/cupertino.md).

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
