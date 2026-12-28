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

- `trailing`: An icon or a small button after it; in a field for several lines a `WeFieldButton` stands on the last.
- `leading`: An icon before the text.
- `labelText`: Its name, before the text.
- `keyboardType`: The keyboard a phone shows.
- `onChanged`: Called with the text at each change.
- `prefixText`: Words before the text that are not part of it, such as a currency.
- `suffixText`: Words after the text that are not part of it, such as a unit.
- `controller`: Its text; its own when null.
- `hintText`: What stands in it while it is empty.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `onSubmitted`: Called with the text when the reader is done with it.
- `onEditingComplete`: Called as `onSubmitted`, in place of moving the focus on.
- `textInputAction`: The keyboard's action key.
- `textCapitalization`: What the keyboard capitalises.
- `obscureText`: Whether the text is hidden, as a password's.
- `autofillHints`: What the platform can fill in.
- `inputFormatters`: What may be typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether it can be read and copied but not changed.
- `maxLines`: The most lines it shows; null grows with the text.
- `minLines`: The least lines it shows.
- `maxLength`: The most characters it takes.
- `suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter. Tab takes it all, Alt (Ctrl on Windows) with the arrow key one word, Escape hides it; typing the same letters goes on with it. On a phone a small button beside it takes it. Null: none.
- `contextMenuBuilder`: The menu over a selection.
- `validator`: Says what is wrong with the text, or null, in a `Form`.
- `onSaved`: Called with the text when the `Form` is saved.
- `autovalidateMode`: When `validator` runs by itself.
- `required`: Whether it has to be filled in.

API: [WeTextField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the field and edit the number. The unit is fixed text and has no separate action.
- **Screen readers.** The field name includes “kilograms”. The summary below repeats the entered amount with its unit.
- **Direction and type.** Watch the unit beside the field in RTL. At large text sizes the field and the summary still share the width of a phone.
