# Input group: `FrostedInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`FrostedTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`FrostedNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`FrostedInputGroup(…)`

- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `Widget? prefix`: What is at the start of the field.
- `Widget? suffix`: What is at the end of the field.
- `String? value`: The text, when your app keeps it.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called at Enter.
- `TextEditingController? controller`: The controller of the text; null uses its own.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `String? hintText`: The hint in the empty field.
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? errorText`: The error message below it, instead of `helperText`.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `bool enabled = true`: Whether it can be used.
- `TextInputType? keyboardType`: The type of the on-screen keyboard.
- `List<TextInputFormatter>? inputFormatters`: Change or refuse what is typed.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `labelText != null || label != null`.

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
