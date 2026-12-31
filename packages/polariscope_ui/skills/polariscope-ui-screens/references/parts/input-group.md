# Input group: `PolariscopeTextField`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`PolariscopeNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`PolariscopeTextField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? label`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it; null when there is no error.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden, as a password is.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The kind of keyboard to show, such as one for numbers.
- `TextInputAction? textInputAction`: What the button for done on an on-screen keyboard says and does.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How text is capitalised while typing.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard, before `onSubmitted`.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `int? maxLines = 1`: The most lines it grows to; null for no limit.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters; null for no limit.
- `String? suggestion`: How the text could go on: the whole text, with what is typed at its beginning.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `Iterable<String> autofillHints = const <String>[]`: What autofill can fill in.
- `Widget? leading`: An icon before the text.
- `Widget? trailing`: Something after the text, such as a button to clear it or a unit.
- `EditableTextContextMenuBuilder? contextMenuBuilder = PolariscopeTextSelectionMenu.editable`: Builds the menu for selected text; null for none.
- `String? semanticLabel`: The name for a screen reader, when there is no `label`.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeTextField(
          label: 'Parcel weight in kilograms',
          trailing: const Text('kg'),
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
