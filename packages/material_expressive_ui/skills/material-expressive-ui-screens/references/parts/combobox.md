# Combobox: `ExpressiveCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`ExpressiveSelect`](select.md) for a list short enough to look through.
- [`ExpressiveMultiSelect`](multi-select.md) for several answers.
- [`ExpressiveSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`ExpressiveCombobox<T>(…)`

- `required List<ExpressiveSelectOption<T>> options`: The options, in order.
- `ValueChanged<ExpressiveSelectOption<T>>? onSelected`: Called with the option the user chose.
- `ValueChanged<String>? onChanged`: Called with the text while the user types.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `ExpressiveComboboxFilter<T>? filter`: Which options fit the text; when null, those with the text in their label.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ExpressiveMenuController? menuController`: Opens and closes the menu.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: Whether it is filled or has a border.
- `bool rounded = false`: Whether it has round ends.
- `bool tonal = false`: Whether it has the tonal colours.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `Widget? leading`: An icon at the start.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The on-screen keyboard to show.
- `TextInputAction? textInputAction`: The button for done on an on-screen keyboard.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the on-screen keyboard makes capital.
- `double? menuMaxHeight`: The largest height of the menu; null for the height of the window.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `FormFieldValidator<String>? validator`: Checks the text in a `Form`, and returns the error text, or null when the text is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs by itself; when null, only with the `Form`.
- `WidgetBuilder? emptyBuilder`: What the menu shows when no option fits; when null, the menu then closes.

## Its pieces

`ExpressiveMenuController()`: Opens and closes an `ExpressiveMenu` or an `ExpressivePopover`.

`ExpressiveSelectOption<T>(value, label, …)`: One option of an `ExpressiveSelect` or an `ExpressiveCombobox`.

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: What the menu shows in place of `label`.
- `Widget? icon`: An icon before the label.
- `Widget? supportingText`: A second line under the label in the menu.
- `bool enabled = true`: Whether it can be selected.

`ExpressiveTextFieldKind`: `filled`, `outlined`

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class FindCity extends StatefulWidget {
  const FindCity({super.key});

  @override
  State<FindCity> createState() => _FindCityState();
}

class _FindCityState extends State<FindCity> {
  String? city;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExpressiveCombobox<String>(
          labelText: 'Destination',
          options: const [
            ExpressiveSelectOption('Lima', 'Lima'),
            ExpressiveSelectOption('Lisbon', 'Lisbon'),
            ExpressiveSelectOption('Oslo', 'Oslo'),
          ],
          onSelected: (option) => setState(() => city = option.value),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
