# Input group: `FrostedInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`FrostedTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`FrostedNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`FrostedInputGroup(…)`

- `String? labelText`: Identifies the value and its unit.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `Widget? prefix`: The add-on at the well's start.
- `Widget? suffix`: Fixed kilogram unit beside the editable value.
- `String? value`: The text, when the page owns it.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Called on Return.
- `TextEditingController? controller`: The text's controller, when the caller holds it.
- `FocusNode? focusNode`: The field's focus.
- `String? hintText`: The placeholder.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in the empty field in its place.
- `String? helperText`
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `String? errorText`
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.
- `bool enabled = true`: Whether it takes input.
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `List<TextInputFormatter>? inputFormatters`: Rules the text is held to.
- `bool autofocus = false`

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class WeighParcel extends StatefulWidget {
  const WeighParcel({super.key});

  @override
  State<WeighParcel> createState() => _WeighParcelState();
}

class _WeighParcelState extends State<WeighParcel> {
  String weight = '';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FrostedInputGroup(
          labelText: 'Parcel weight in kilograms',
          suffix: const Text('kg'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}
```
