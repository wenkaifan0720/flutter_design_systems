# Money field in Northern Lights

A money field takes an amount in a currency, such as €1,250.00.

**Use it** for a price, a rate or a budget.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/northern_lights.md) for a quantity people step up and down.
- [Input group](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/northern_lights.md) for an amount of something else, such as a weight.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/northern_lights.md) when a rough amount will do.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Set an hourly rate

Not in Northern Lights: only Minimal has it so far; a text field with the number keyboard takes the amount.

## Shared behaviour

- **Keyboard and focus.** The button for the currency is a Tab stop before or after the amount. A full stop or a comma works as the decimal sign. An amount can be pasted with its sign, in the writing of another country too.
- **Screen readers.** The currency is read by its name, such as "Euro", not by its sign.
- **Direction and type.** The sign, the separators and the digits are those of the reader’s language. With one currency the sign is text, not a button.
- **Mistakes.** An amount below or above what you allow gets its message once the focus has left the field, and so does one that can be read in two ways, such as 1.234 in English.
