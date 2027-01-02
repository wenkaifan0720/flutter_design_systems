# Money field in Material 3 Expressive

A money field takes an amount in a currency, such as €1,250.00.

**Use it** for a price, a rate or a budget.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/material_expressive.md) for a quantity people step up and down.
- [Input group](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/material_expressive.md) for an amount of something else, such as a weight.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/material_expressive.md) when a rough amount will do.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Set an hourly rate

Not in Material 3 Expressive: only Minimal has it so far; a text field with the number keyboard takes the amount.

## Shared behaviour

- **Keyboard and focus.** The button for the currency is a Tab stop before or after the amount. A full stop or a comma works as the decimal sign. An amount can be pasted with its sign, in the writing of another country too.
- **Screen readers.** The currency is read by its name, such as "Euro", not by its sign.
- **Direction and type.** The sign, the separators and the digits are those of the reader’s language. With one currency the sign is text, not a button.
- **Mistakes.** An amount below or above what you allow gets its message once the focus has left the field, and so does one that can be read in two ways, such as 1.234 in English.
