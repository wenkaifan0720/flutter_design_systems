# Phone field: `ExpressivePhoneField`

A phone field takes a phone number of any country and writes it as people there do.

**Use it** where you call or text people, such as about a delivery.

**Use instead:**

- [`ExpressiveInputOtp`](one-time-code.md) for the code you sent to a phone.
- [`ExpressiveTextField`](text-field.md) for other digits, such as a customer number.

## How it is made

`ExpressivePhoneField(…)`

- `required RawPhoneNumber? value`: The number; null for an empty field.
- `required ValueChanged<RawPhoneNumber?>? onChanged`: Called with the new number, and with null when the field is emptied; null disables it.
- `String? initialCountry`: The country of an empty field, such as "DE"; that of the device when null.
- `List<String>? countries`: The codes of the countries to choose from, such as "AT" and "DE"; null for all.
- `List<String> topCountries = const []`: The codes of the countries that come first in the list, above a line and after the chosen one.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText` and of what the field itself finds wrong; null when there is no error.
- `bool readOnly = false`: Whether the number can be selected and copied but not changed.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: Whether it is filled or has a border.
- `bool rounded = false`: Whether it has round ends.
- `bool tonal = false`: Whether it has the tonal colours.
- `FocusNode? focusNode`: The focus node of the number; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputAction? textInputAction`: What the button for done on an on-screen keyboard says.

## Its pieces

`ExpressiveTextFieldKind`: `filled`, `outlined`

`RawPhoneNumber(number)`: A phone number with its calling code, such as '+442079460018'.

- `String number`: The plus sign, the calling code and the digits, without spaces.

## Add a phone number

Type 020 7946 0018. Then type +49 30 23125 014 in its place, and the country changes to Germany. The button opens the list of countries, which you can search by name, by code or by what a number begins with.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressivePhoneField(
            labelText: 'Phone',
            helperText: 'For a text when your parcel is near.',
            value: phone,
            initialCountry: 'GB',
            onChanged: (value) => setState(() => phone = value),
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
