# Radio group in Retro Desktop

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/retro_desktop.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/retro_desktop.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/retro_desktop.md) for a short choice that takes effect at once.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a delivery method

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ChooseDelivery extends StatefulWidget {
  const ChooseDelivery({super.key});

  @override
  State<ChooseDelivery> createState() => _ChooseDeliveryState();
}

class _ChooseDeliveryState extends State<ChooseDelivery> {
  String delivery = 'Pickup';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopRadioGroup<String>(
            labelText: 'Delivery method',
            value: delivery,
            options: const [
              RetroDesktopRadio('Pickup', 'Pickup'),
              RetroDesktopRadio('Courier', 'Courier'),
            ],
            onChanged: (value) => setState(() => delivery = value),
          ),
          const SizedBox(height: 12),
          Text('Delivery: $delivery'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: Pickup and Courier in reading order.
- `value`: The single chosen delivery method.
- `onChanged`: Updates the confirmation when another method is chosen.
- `labelText`: Names the choice the group represents.

API: [RetroDesktopRadioGroup](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to enter the choices. Try the arrow keys in groups with roving focus, or Tab and Space on individually focusable radios.
- **Screen readers.** Each choice has a distinct name and a checked state. Read the confirmation after the group to hear the chosen delivery method.
- **Direction and type.** The options follow reading order. Try both directions and larger type on the phone to inspect the labels beside their controls.
