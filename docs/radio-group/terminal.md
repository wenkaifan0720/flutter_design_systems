# Radio group in Terminal

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/terminal.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/terminal.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/terminal.md) for a short choice that takes effect at once.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Choose a delivery method

Tab to Pickup or Courier and press Space to select it.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ChooseDelivery extends StatefulWidget {
  const ChooseDelivery({super.key});

  @override
  State<ChooseDelivery> createState() => _ChooseDeliveryState();
}

class _ChooseDeliveryState extends State<ChooseDelivery> {
  String? delivery = 'Pickup';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Delivery method'),
            const SizedBox(height: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final name in const ['Pickup', 'Courier'])
                  TermRadio<String>(
                    value: name,
                    groupValue: delivery,
                    label: Text(name),
                    onChanged: (value) => setState(() => delivery = value),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `label`: Spoken name of this option.
- `value`: Value represented by this radio.
- `groupValue`: Value currently shared by the group.
- `onChanged`: Updates the current delivery method.

API: [TermRadio](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermRadio-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to enter the choices. Try the arrow keys in groups with roving focus, or Tab and Space on individually focusable radios.
- **Screen readers.** Each choice has a distinct name and a checked state. Read the confirmation after the group to hear the chosen delivery method.
- **Direction and type.** The options follow reading order. Try both directions and larger type on the phone to inspect the labels beside their controls.
