# Phone field: `Fluent2PhoneField`

A phone field takes a phone number of any country and writes it as people there do.

**Use it** where you call or text people, such as about a delivery.

**Use instead:**

- [`Fluent2TextField`](text-field.md) for other digits, such as a customer number.

## How it is made

`Fluent2PhoneField(…)`

- `required RawPhoneNumber? value`: The number; null for an empty field.
- `required ValueChanged<RawPhoneNumber?>? onChanged`: Called with the number as it changes, or null when it is emptied; null disables the field.
- `String? initialCountry`: The ISO 3166 code of the country of an empty field, such as `GB`; the user's own when null.
- `List<String>? countries`: The codes of the countries one can choose, such as `AT` and `DE`; null for all.
- `List<String> topCountries = const []`: The codes of the countries that stand first in the list, in this order and above a line, after the chosen one.
- `String? semanticLabel`: The name for a screen reader, where no form field names it.
- `String? hintText`: Shown while it is empty.
- `String? validationMessage`: What is wrong with the number, under the field in place of its own text.
- `bool invalid = false`: Whether it has a red border for an error.
- `bool readOnly = false`: Whether the number can be selected and copied but not changed.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputAction? textInputAction`: The action of the keyboard's enter key.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How strongly it stands out.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

`RawPhoneNumber(number)`: A phone number with its calling code, such as '+442079460018'.

- `String number`: The plus sign, the calling code and the digits, without spaces.

Used with it: [`Fluent2FormField`](form-field.md).

## Add a phone number

Type 020 7946 0018. Then type +49 30 23125 014 in its place, and the country changes to Germany. The button opens the list of countries, which you can search by name, by code or by what a number begins with.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class AddPhoneNumber extends StatefulWidget {
  const AddPhoneNumber({super.key});

  @override
  State<AddPhoneNumber> createState() => _AddPhoneNumberState();
}

class _AddPhoneNumberState extends State<AddPhoneNumber> {
  RawPhoneNumber? phone;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2FormField(
            labelText: 'Phone',
            helperText: 'For a text when your parcel is near.',
            child: Fluent2PhoneField(
              value: phone,
              initialCountry: 'GB',
              onChanged: (value) => setState(() => phone = value),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            phone == null ? 'No number yet' : 'Your app gets ${phone!.number}',
          ),
        ],
      ),
    ),
  );
}
```
