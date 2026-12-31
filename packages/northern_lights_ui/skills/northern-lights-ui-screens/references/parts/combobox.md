# Combobox: `AuroraCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`AuroraSelect`](select.md) for a list short enough to look through.
- [`AuroraTagInput`](multi-select.md) for several answers.
- [`AuroraSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`AuroraCombobox<T>(…)`

- `Iterable<T> options = const []`: The options.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the options for what is typed, such as on a server, in place of `options`.
- `Duration? debounceDuration`: How long to wait after the last letter before `search` is called; null calls it at every letter.
- `String Function(T) displayStringForOption = _words`: The text of an option.
- `required ValueChanged<T>? onSelected`: Called with the chosen option; null disables it.
- `T? value`: The chosen option.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `bool requireSelection = false`: Whether a text that is no option is replaced by the last chosen one when the field loses the focus.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null allows all.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `AuroraStyle? menuStyle`: The style of the list, over `AuroraThemeData.menuStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraCombobox<String>(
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
