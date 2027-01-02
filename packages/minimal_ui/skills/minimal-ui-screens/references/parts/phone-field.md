# Phone field: `MinimalPhoneField`

A phone field takes a phone number of any country and writes it as people there do.

**Use it** where you call or text people, such as about a delivery.

**Use instead:**

- [`MinimalInputOtp`](one-time-code.md) for the code you sent to a phone.
- [`MinimalTextField`](text-field.md) for other digits, such as a customer number.

## How it is made

`MinimalPhoneField(…)`

- `required RawPhoneNumber? value`: The number; null for an empty field.
- `String? initialCountry`: The ISO 3166 code of the country of an empty field, such as `GB`; the user's own when null.
- `List<String>? countries`: The codes of the countries one can choose, such as `AT` and `DE`; null for all.
- `List<String> topCountries = const []`: The codes of the countries that stand first in the list, in this order and above a line, after the chosen one.
- `ValueChanged<RawPhoneNumber?>? onChanged`: Called with the number as it changes, or null when it is emptied; null disables the field.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of its own.
- `bool required = false`: Whether it has to be filled in: it shows an asterisk after the label.
- `bool readOnly = false`: Whether the number can be selected and copied but not changed.
- `FocusNode? focusNode`: The focus node of the text; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputAction? textInputAction`: The keyboard's action button.

## Its pieces

`RawPhoneNumber(number)`: A phone number with its calling code, such as '+442079460018'.

- `String number`: The plus sign, the calling code and the digits, without spaces.

## Add a phone number

Type 020 7946 0018. Then type +49 30 23125 014 in its place, and the country changes to Germany. The button opens the list of countries, which you can search by name, by code or by what a number begins with.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalPhoneField(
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
