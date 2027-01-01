# Combobox

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](../select/) for a list short enough to look through.
- [Multi-select](../multi-select/) for several answers.
- [Search field](../search-field/) for narrowing a list on the page.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

## Take a value that isn’t in the list

Type “11” and press Enter, or leave the field. “Large” is no size, so the field goes back to the last one.

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
