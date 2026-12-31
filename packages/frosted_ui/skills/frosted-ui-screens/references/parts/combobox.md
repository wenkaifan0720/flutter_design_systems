# Combobox: `FrostedCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`FrostedSelect`](select.md) for a list short enough to look through.
- [`FrostedMultiSelect`](multi-select.md) for several answers.
- [`FrostedSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`FrostedCombobox<T>(…)`

- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `Iterable<T> options = const []`: The options.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the options for a query, instead of filtering `options`.
- `Duration? debounceDuration`: How long to wait after the last key before `search` is called; null calls it at every change.
- `T? value`: The selected option.
- `ValueChanged<T>? onSelected`: Called with the selected option.
- `bool Function(T)? isOptionEnabled`: Whether an option can be selected; null for all.
- `String Function(T) displayStringForOption`: The label of an option.
- `String? hintText`: The hint in the empty field.
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? errorText`: The error message below it, instead of `helperText`.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `bool requireSelection = false`: Whether only an option can stay in the field.
- `TextEditingController? controller`: The controller of the text; null uses its own.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `double maxListHeight = 300`: The greatest height of the list, before it scrolls.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `labelText != null || label != null`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          value: city,
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
