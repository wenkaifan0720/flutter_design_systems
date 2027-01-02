# Phone field: `Win95PhoneField`

A phone field takes a phone number of any country and writes it as people there do.

**Use it** where you call or text people, such as about a delivery.

**Use instead:**

- [`Win95OtpField`](one-time-code.md) for the code you sent to a phone.
- [`Win95TextField`](text-field.md) for other digits, such as a customer number.

## How it is made

`Win95PhoneField(…)`

- `required RawPhoneNumber? value`: The number; null for none.
- `required ValueChanged<RawPhoneNumber?>? onChanged`: Called with the number as it changes, and with null when the field is cleared; null disables it.
- `String? initialCountry`: The ISO 3166 code of the country of an empty field, such as `GB`; the user's own when null.
- `FocusNode? focusNode`: The focus node of the text; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputAction? textInputAction`: What the button for done on an on-screen keyboard says and does.
- `String? labelText`: The label above it.
- `String? hintText`: Grey text in it while it is empty.
- `String? helperText`: What helps to fill in the field, below it.
- `String? errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.

## Its pieces

`RawPhoneNumber(number)`: A phone number with its calling code, such as '+442079460018'.

- `String number`: The plus sign, the calling code and the digits, without spaces.

## Add a phone number

Type 020 7946 0018. Then type +49 30 23125 014 in its place, and the country changes to Germany. The button opens the list of countries, which you can search by name, by code or by what a number begins with.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95PhoneField(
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
