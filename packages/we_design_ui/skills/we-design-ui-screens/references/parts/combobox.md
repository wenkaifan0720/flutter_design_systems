# Combobox: `WeCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`WeSelect`](select.md) for a list short enough to look through.
- [`WeTagInput`](multi-select.md) for several answers.
- [`WeSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`WeCombobox<T>(…)`

- `Iterable<T> options = const []`: The options, in order.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the options for the typed text, such as on a server, instead of `options`.
- `Duration? debounceDuration`: How long it waits after a key before it calls `search`; null doesn't wait.
- `String Function(T) displayStringForOption = _words`: The label of a value, which is also what the typed text is compared with.
- `required ValueChanged<T>? onSelected`: Called with the selected option; when null, none can be selected.
- `T? value`: The selected option; null for none.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `bool enabled = true`: Whether it can be used.
- `bool requireSelection = false`: Whether a text that isn't an option is replaced by the last selected one when the field loses the focus.
- `bool Function(T)? isOptionEnabled`: Whether an option can be selected; all can when null.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WeStyle? menuStyle`: The style of the list, over `WeThemeData.menuStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeCombobox<String>(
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
