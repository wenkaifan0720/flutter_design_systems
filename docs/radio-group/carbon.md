# Radio group in IBM Carbon

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/carbon.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/carbon.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/carbon.md) for a short choice that takes effect at once.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a delivery method

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarbonRadioGroup<String>(
          semanticLabel: 'Delivery method',
          options: const ['Pickup', 'Courier'],
          groupValue: delivery,
          labelOf: (name) => name,
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: The options, in order.
- `groupValue`: The chosen one, or null.
- `labelOf`: Each option's label.
- `onChanged`: Called with a new choice; null turns the group off.
- `isEnabled`: Whether one option can be chosen; all can when null.
- `direction`: Down the page or along a row.
- `semanticLabel`: What a screen reader calls the group.
- `secondaryOf`: What shows after an option's label, as `RadioListTile.secondary` does (a palette's `CarbonPaletteSwatch`); null, or a null return, shows nothing. It only shows: a screen reader hears the text.
- `legendText`: What the group is, over it (Carbon's `legendText`), 8 over the radios.
- `helperText`: Help 6 under it.
- `errorText`: What is wrong, 6 under it in `text-error`, in place of `helperText`.
- `style`: Overrides, over `CarbonThemeData.radioStyle`, for each option's state (selected for the chosen one, hovered, pressed, focused, disabled): its circle's fill (`RawStyle.backgroundColor`), line (`RawStyle.side`, else `RawStyle.sideColor`), outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`), `RawStyle.shadows` and size (`RawStyle.fixedSize`); the overlay under it (`RawStyle.overlayColor`); the dot's colour and side (`RawStyle.iconColor`, `RawStyle.iconSize`) and its spring (`RawStyle.motion`); the text (`RawStyle.foregroundColor`, `RawStyle.textStyle`); each row's padding (`RawStyle.padding`) and minimum height (`RawStyle.minimumSize`, 44 of its own).

API: [CarbonRadioGroup](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to enter the choices. Try the arrow keys in groups with roving focus, or Tab and Space on individually focusable radios.
- **Screen readers.** Each choice has a distinct name and a checked state. Read the confirmation after the group to hear the chosen delivery method.
- **Direction and type.** The options follow reading order. Try both directions and larger type on the phone to inspect the labels beside their controls.
