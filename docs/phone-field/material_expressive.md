# Phone field in Material 3 Expressive

A phone field takes a phone number of any country and writes it as people there do.

**Use it** where you call or text people, such as about a delivery.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/material_expressive.md) for the code you sent to a phone.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/material_expressive.md) for other digits, such as a customer number.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Add a phone number

Not in Material 3 Expressive: only Minimal has it so far; a text field with the phone keyboard takes the number.

## Shared behaviour

- **Keyboard and focus.** The button for the country is a Tab stop before the number. The list opens with the focus in its search, and once you choose a country the focus is in the number.
- **Screen readers.** The country is read by its name, such as "United Kingdom, +44", not by its code.
- **Direction and type.** The number runs from left to right in every language. The list is in the order of the language’s alphabet, with the reader’s own country first.
- **Mistakes.** A number that is too short or too long gets its message once the focus has left the field. One that its country isn’t known to have gets a word of advice, and the form goes on.
