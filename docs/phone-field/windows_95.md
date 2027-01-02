# Phone field in Windows 95

A phone field takes a phone number of any country and writes it as people there do.

**Use it** where you call or text people, such as about a delivery.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/windows_95.md) for the code you sent to a phone.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/windows_95.md) for other digits, such as a customer number.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Add a phone number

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

void main() => runApp(
  const Win95App(
    home: Center(child: AddPhoneNumber()),
  ),
);
```

## Parameters

- `value`: The number; null for none.
- `onChanged`: Called with the number as it changes, and with null when the field is cleared; null disables it.
- `initialCountry`: The ISO 3166 code of the country of an empty field, such as `GB`; the user's own when null.
- `textInputAction`: What the button for done on an on-screen keyboard says and does.
- `labelText`: The label above it.
- `hintText`: Grey text in it while it is empty.
- `helperText`: What helps to fill in the field, below it.
- `errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [Win95PhoneField](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95PhoneField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button for the country is a Tab stop before the number. The list opens with the focus in its search, and once you choose a country the focus is in the number.
- **Screen readers.** The country is read by its name, such as "United Kingdom, +44", not by its code.
- **Direction and type.** The number runs from left to right in every language. The list is in the order of the language’s alphabet, with the reader’s own country first.
- **Mistakes.** A number that is too short or too long gets its message once the focus has left the field. One that its country isn’t known to have gets a word of advice, and the form goes on.
