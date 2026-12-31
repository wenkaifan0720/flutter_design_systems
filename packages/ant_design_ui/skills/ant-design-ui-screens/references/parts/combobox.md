# Combobox: `AntAutoComplete`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`AntSelect`](select.md) for a list short enough to look through.
- [`AntMultiSelect`](multi-select.md) for several answers.
- [`AntSearch`](search-field.md) for narrowing a list on the page.

## How it is made

`AntAutoComplete<T>(…)`

- `required ValueChanged<T>? onSelected`: Called with the selected option.
- `Iterable<T> options = const []`: The options, in order.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the options for the typed text, such as on a server, instead of `options`.
- `Duration? debounceDuration`: How long it waits after a key before it calls `search`; null doesn't wait.
- `String Function(T) displayStringForOption = _words`: The label of an option.
- `String? Function(T)? descriptionOf`: A second line below an option; null for none.
- `Widget? Function(T)? iconOf`: An icon before an option; null for none.
- `T? value`: The selected option.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `Widget? prefix`: What is before the text, such as an icon.
- `bool allowClear = false`: Whether a button that deletes the text is shown when there is some.
- `bool required = false`: Whether it must be filled in.
- `bool enabled = true`: Whether it can be used.
- `bool requireSelection = false`: Whether the field goes back to the selected option when it loses the focus and its text is no option.
- `bool Function(T)? isOptionEnabled`: Whether an option can be selected; all can when null.
- `AntSize? size`: The size; when null, that of its form, or `AntSize.middle` without one.
- `AntFieldVariant? variant`: How the field looks; when null, as in its form.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `AntStyle? popupStyle`: The style of the list, over `AntThemeData.dropdownStyle`.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntAutoComplete<String>(
          labelText: 'Destination',
          hintText: 'Lima, Lisbon or Oslo',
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
