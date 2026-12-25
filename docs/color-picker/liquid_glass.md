# Color picker in Liquid Glass

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/liquid_glass.md) for a few set colours.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a colour

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});

  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  Color color = const Color(0xff32628c);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              const Text('Ink'),
              GlassColorWell(
                value: color,
                title: 'Ink',
                onChanged: (next) => setState(() => color = next),
              ),
            ],
          ),
          GlassColorPicker(
            value: color,
            onChanged: (next) => setState(() => color = next),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ChooseInk()),
  ),
);
```

## Parameters

- `value`: The colour chosen.
- `onChanged`: Called with the colour a tap, a drag or a key chooses; null: it can't be used.
- `title`: The words over it, between the close button and the end.
- `onClose`: Called by its close button; null: it has none.
- `supportsOpacity`: Whether the colour's opacity can be chosen too.
- `mode`: What it shows first to choose from.
- `saved`: The colours saved, along its foot.
- `onSavedChanged`: Called with the colours saved when the plus adds one; null: the plus keeps them only while it is there.
- `GlassColorWell`: A swatch that opens the picker on glass, as a colour well does.

API: [GlassColorPicker](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassColorPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab between the picker’s adjustable controls. Use the arrows on the focused control and inspect the hexadecimal result.
- **Screen readers.** Read the names and values of the colour controls and the hex code beneath the picker.
- **Direction and type.** Try the picker in RTL and at 200% text. The hexadecimal value keeps its written order.
