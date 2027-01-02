# Combobox: `MacOs9Combobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`MacOs9Select`](select.md) for a list short enough to look through.
- [`MacOs9TagInput`](multi-select.md) for several answers.
- [`MacOs9SearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`MacOs9Combobox<T>(…)`

- `Iterable<T> options = const []`: The options it suggests.
- `ValueChanged<T>? onSelected`: Called with the option that is selected.
- `T? value`: The selected option.
- `String Function(T) displayStringForOption`: The text of an option.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the options for a text, perhaps on a server, instead of `options`.
- `Duration? debounceDuration`: How long the typing must rest before `search` is called.
- `String? hintText`: What the empty field shows.
- `String? helperText`: What helps to choose, in small letters under the field.
- `String? errorText`: What is wrong with the choice, in red under the field.
- `String? labelText`: The label.
- `int? labelWidth`: The width of the label before it, as in `MacOs9Field.labelWidth`; null puts it above.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `bool requireSelection = false`: Whether only an option can stay in the field.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `MacOs9Style? menuStyle`: The style of its menu, over `MacOs9ThemeData.menuStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9Combobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          displayStringForOption: (option) => option,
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
