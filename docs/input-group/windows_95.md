# Input group in Windows 95

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/windows_95.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/windows_95.md) for an amount people step up and down.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Weigh a parcel

`leading` and `trailing` stand inside the field.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95TextField(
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
  const Win95App(
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `controller`: The text; null creates a controller.
- `labelText`: The label above it.
- `hintText`: Grey text in it while it is empty, such as "Find a task".
- `helperText`: What helps to fill in the field, below it.
- `errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `leading`: A picture inside its edge, before the text, such as a `Win95Icon`.
- `trailing`: A picture or a button inside its edge, at the end.
- `onChanged`: Called as the text changes.
- `onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `onEditingComplete`: Called when the user submits the text, before `onSubmitted`.
- `keyboardType`: The kind of keyboard to show, such as one for numbers.
- `textInputAction`: What the button for done on an on-screen keyboard says and does.
- `textCapitalization`: How text is capitalised while typing.
- `textAlign`: How the text is aligned.
- `obscureText`: Whether the text is hidden.
- `autofillHints`: What autofill can fill in.
- `inputFormatters`: Rules for what can be typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether the text can be selected but not changed.
- `maxLines`: The most lines it grows to; null for no limit.
- `minLines`: The least lines it shows.
- `maxLength`: The most characters; null for no limit.
- `suggestion`: How the text could go on, in grey after the typed letters, such as `See you on Monday` for `See`: the whole text, as the field shows it only while it begins with what is typed.
- `contextMenuBuilder`: Builds its menu, for a right click or for selected text; null for none.

API: [Win95TextField](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95TextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Only the field takes the focus. The unit is text.
- **Screen readers.** Say the unit in the field’s name too, such as "Weight in kilograms".
- **Direction and type.** The unit keeps its place beside the number in reading order, and both grow with the text.
