# Money field

A money field takes an amount in a currency, such as €1,250.00.

**Use it** for a price, a rate or a budget.

**Use instead:**

- [Number field](../number-field/) for a quantity people step up and down.
- [Input group](../input-group/) for an amount of something else, such as a weight.
- [Slider](../slider/) when a rough amount will do.

## Set an hourly rate

Change the rate to 1250 and leave the field: it becomes 1,250.00. Then choose another currency with the button beside it.

## Shared behaviour

- **Keyboard and focus.** The button for the currency is a Tab stop before or after the amount. A full stop or a comma works as the decimal sign. An amount can be pasted with its sign, in the writing of another country too.
- **Screen readers.** The currency is read by its name, such as "Euro", not by its sign.
- **Direction and type.** The sign, the separators and the digits are those of the reader’s language. With one currency the sign is text, not a button.
- **Mistakes.** An amount below or above what you allow gets its message once the focus has left the field, and so does one that can be read in two ways, such as 1.234 in English.
