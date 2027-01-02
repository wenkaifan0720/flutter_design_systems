# Phone field in Minimal

A phone field takes a phone number of any country and writes it as people there do.

**Use it** where you call or text people, such as about a delivery.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/minimal.md) for the code you sent to a phone.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/minimal.md) for other digits, such as a customer number.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Add a phone number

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

void main() => runApp(
  const MinimalApp(
    home: Center(child: AddPhoneNumber()),
  ),
);
```

## Parameters

- `labelText`: The label above it.
- `value`: The number; null for an empty field.
- `initialCountry`: The ISO 3166 code of the country of an empty field, such as `GB`; the user's own when null.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of its own.
- `onChanged`: Called with the number as it changes, or null when it is emptied; null disables the field.

API: [MinimalPhoneField](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalPhoneField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button for the country is a Tab stop before the number. The list opens with the focus in its search, and once you choose a country the focus is in the number.
- **Screen readers.** The country is read by its name, such as "United Kingdom, +44", not by its code.
- **Direction and type.** The number runs from left to right in every language. The list is in the order of the language’s alphabet, with the reader’s own country first.
- **Mistakes.** A number that is too short or too long gets its message once the focus has left the field. One that its country isn’t known to have gets a word of advice, and the form goes on.
