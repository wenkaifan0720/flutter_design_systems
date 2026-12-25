# Radio group in Cupertino (Flutter)

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/cupertino.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/cupertino.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/cupertino.md) for a short choice that takes effect at once.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Choose a delivery method

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

class ChooseDelivery extends StatefulWidget {
  const ChooseDelivery({super.key});
  @override
  State<ChooseDelivery> createState() => _ChooseDeliveryState();
}

class _ChooseDeliveryState extends State<ChooseDelivery> {
  static const methods = ['Pickup', 'Courier'];
  String delivery = 'Pickup';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RadioGroup<String>(
          groupValue: delivery,
          onChanged: (value) {
            if (value != null) setState(() => delivery = value);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final method in methods)
                CupertinoListTile(
                  leading: CupertinoRadio<String>(value: method),
                  title: Text(method),
                  onTap: () => setState(() => delivery = method),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: ChooseDelivery())),
  ),
);
```

## Parameters

- `value`: The value this radio represents; the enclosing RadioGroup holds the chosen one.
- `toggleable`: Whether a second tap clears the choice.
- `useCheckmarkStyle`: Draws a check mark instead of a filled circle.
- `activeColor`: The fill of the chosen radio.
- `enabled`: Whether the radio can be chosen.

API: [CupertinoRadio](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoRadio-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to enter the choices. Try the arrow keys in groups with roving focus, or Tab and Space on individually focusable radios.
- **Screen readers.** Each choice has a distinct name and a checked state. Read the confirmation after the group to hear the chosen delivery method.
- **Direction and type.** The options follow reading order. Try both directions and larger type on the phone to inspect the labels beside their controls.
