# Input group in WeUI

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/weui.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/weui.md) for an amount people step up and down.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Weigh a parcel

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeTextField(
          labelText: 'Parcel weight in kilograms',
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

void main() => runApp(
  const WeApp(
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `trailing`: An icon or a `WeFieldButton` after the text.
- `leading`: An icon before the text.
- `labelText`: The label.
- `keyboardType`: The type of the on-screen keyboard, such as one for numbers.
- `onChanged`: Called with the text when it changes.
- `prefixText`: A text before the user's text, such as a currency.
- `suffixText`: A text after the user's text, such as a unit.
- `controller`: The controller of the text; null creates one.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard.
- `textInputAction`: What the button for done on an on-screen keyboard says.
- `textCapitalization`: Which letters the on-screen keyboard writes as capitals.
- `obscureText`: Whether the text is hidden, for a password.
- `autofillHints`: What the device can fill in, such as an e-mail address.
- `inputFormatters`: Change or limit the text while it is typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether the text can only be read and copied.
- `maxLines`: The most lines it shows before it scrolls; null grows with the text.
- `minLines`: The least lines it shows.
- `maxLength`: The most characters; null for no limit.
- `suggestion`: A whole text that starts with what the user typed.
- `contextMenuBuilder`: Builds the menu for selected text, with actions such as copy and paste.
- `validator`: Checks the text in a Flutter `Form` and returns the error, or null when it is good.
- `onSaved`: Called with the text when the `Form` is saved.
- `autovalidateMode`: When `validator` checks the text without being asked.
- `required`: Whether it must be filled in.

API: [WeTextField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Only the field takes the focus. The unit is text.
- **Screen readers.** Say the unit in the field’s name too, such as "Weight in kilograms".
- **Direction and type.** The unit keeps its place beside the number in reading order, and both grow with the text.
